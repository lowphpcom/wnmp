# LowPHP 介绍

[English](lowphp-introduction.en.md) · [WNMP 部署指南](docs/lowphp.zh.md) · 2026-12-24

LowPHP 是面向 Linux 多站点部署的 PHP 框架和常驻运行时。开发者用 PHP 编写控制器、模板、数据库事务和后台任务。Go 负责站点管理、SSE 长连接和文件处理等原生工具。每个站点都有独立的 systemd 单元、Unix Socket 和进程池。

以订单系统为例，列表请求可以直接查询数据库，耗时统计交给本站的任务进程。统计结果写入并提交后，PHP 可以发布通知，Go 将事件推给已订阅的浏览器。等待通知的浏览器无需一直占用 PHP 请求进程。

## 请求怎样到达 PHP

Nginx 处理 TLS 和公开静态资源。当前项目的 `config.json` 启用 `"split_http": true`，下图展示分流模式。图中的连线表示调用或消息传递。

```mermaid
flowchart TD
    Client["浏览器 / API 客户端"] --> N["Nginx"]
    N -->|普通 HTTP| P["PHP HTTP Worker"]
    N -->|SSE| G["站点 Go 事件服务"]
    G -->|鉴权、快照、补齐| P
    P -->|提交后发布| R[(Redis)]
    R -->|Pub/Sub| G
    P -->|tasks| B["站点任务队列 Broker"]
    B --> T["PHP Task Worker"]
    P -->|异步 MySQL| D[(MySQL / MariaDB)]
    T -->|异步 MySQL| D
    P -->|RPC| C["Go Core"]
    T -->|RPC| C
```

| 启动器配置 | 普通动态请求 | 已配置的 SSE 路由 |
| --- | --- | --- |
| `split_http: true` | Nginx 通过 `socks/<站点>.sock` 直连 PHP | Nginx 转到 Go 的 `sse/<站点>.sock` |
| 省略或设为 `false` | Nginx 连接 Go 的 `socks/<站点>.sock`，Go 再转到 `php/<站点>.sock` | Go 在同一入口识别事件路由 |

路径均相对 `runtime_dir`。事件协议按站点在 `http_gateway.<站点>.events` 启用。Go 维持订阅和心跳，PHP 用短请求校验权限并提供快照或缺失数据。客户端断线后应退避重连，按游标补齐或重新获取快照。

## 一项工作放在哪里执行

PHP 8.6 NTS CLI 通过多个常驻进程利用多核。每个 HTTP Worker 在单线程内调度多个 Fiber，用 `Io\Poll` 等待 I/O 就绪。一个请求等待数据库或文件操作时，同一 Worker 仍能处理其他请求。同步 SQLite 操作和长时间计算会占用整个 Worker，适合交给独立的 Task Worker。

| 工作 | 执行方式 |
| --- | --- |
| 列表、详情、短事务 | 通过 `$this->M()` 使用异步 MySQL 和原生预处理。连接池按进程复用，事务独占连接。 |
| 站内文件读写 | 业务代码直接写 `file_get_contents()`、`file_put_contents()` 等 PHP 函数。框架加载源码时自动转换支持的调用，由 Go Core 执行磁盘操作。 |
| 同一请求要等多个外部接口 | 用 `go()` 分别调用 `\lowphp::curl_exec()` 等支持协作等待的接口，再用 `join()` 取结果。 |
| 慢查询、报表、批处理 | 用 `\lowphp::tasks()` 提交给本站 Broker，由 Task Worker 执行。需要事务时在同一个处理函数内完成。 |
| 上传转换、HTML 净化、Excel、PDF、二维码 | HTTP 和 Task Worker 都能通过站点专属 Unix Socket 调用 Go Core。 |

### 获取订单统计结果的两种方式

在 `low/common/tasks.php` 注册处理函数。示例假设已有 `orders` 表，实际报表可在这里增加汇总逻辑。

```php
<?php
return [
    'report.summary' => static function (array $args): array {
        return (new \model())
            ->bind(['user_id' => (int) $args['user_id']])
            ->sql('SELECT COUNT(*) AS order_count FROM orders WHERE user_id = :user_id');
    },
];
```

控制器先校验权限，从已认证身份取得 `$currentUserId`。如果当前页面需要显示统计结果，可以直接等待返回值。等待期间只有当前 Fiber 挂起。

```php
$rows = \lowphp::tasks('report.summary', ['user_id' => $currentUserId], timeout: 15);
```

如果报表需要较长时间，可以在后台运行，先把任务 ID 返回给客户端。

```php
$scope = 'orders:user:' . $currentUserId;
$id = \lowphp::tasks(
    'report.summary', ['user_id' => $currentUserId],
    timeout: 15, background: true, scope: $scope
);
```

后续请求重新鉴权并构造相同的 `scope`，用 `\lowphp::taskStatus($id, $scope)` 查询状态和结果。

**排队和保留结果分别计数。** 第一种写法没有幂等键和 `scope`，Broker 交付结果后就释放记录。后台任务、带幂等键或指定了 `scope` 的任务会预留历史名额，默认共 256 个，任务结束后保留 300 秒。历史名额用完时，第一种写法仍可提交，排队和内存上限继续生效。

Broker 在内存中管理队列和限时保留的结果。平滑重载保留队列，整站或 Broker 重启会丢失内存记录。需要跨重启恢复的工作，应在业务事务中持久化任务意图，并按业务唯一键核对执行结果。超时后重试前先检查已发生的写入。

## 数据库与中文全文搜索

业务流程由 PHP 显式执行，数据库负责存储和查询。应用及迁移都不使用触发器或存储过程承载业务逻辑。需要中文全文搜索时，InnoDB 主表保留业务数据，独立的 Mroonga 表保存来源主键和检索字段。

1. **写入**。新增、修改索引字段、删除、批量导入和运维改数时，在同一业务事务中通过 `$db->table('article_search_pending')->sync($kind, $sourceId)` 登记变更。主表和登记记录一起提交或回滚。
2. **建立索引**。PHP 后台进程读取已提交的登记记录，按主键回查主表，更新或删除索引。中文 FULLTEXT 定义固定使用 `COMMENT 'tokenizer "TokenBigramSplitSymbolAlphaDigit"'`。
3. **检索**。Model 的 `search()` 按 Unicode 空白拆分输入，所有词都必须命中。例如 `Win+R 快捷键` 要求同时包含两项，顺序不限。索引可能稍有延迟，返回结果前关联主表核对租户、状态和权限。

## Worker 恢复与运行监控

站点主进程通过心跳检查每个 HTTP Worker 的事件循环。默认连续 15 秒未收到心跳时告警，达到 30 秒时启动回收并补充进程。连续卡死时逐步延长重启间隔。正常的异步等待期间心跳仍在继续，因此长请求本身不会触发回收。

运行日志按分钟汇总 HTTP 请求的 P95、P99 延迟、事件循环延迟和 MySQL 连接池等待时间。Broker 分别记录排队、执行和历史记录数量，以及拒绝任务和省略结果的原因。Go Core 按站点记录连接数、并发执行数和在途字节数的峰值。

### 一次真实数据库测试

在 Debian WSL 2 上，Nginx 将请求转给 2 个 HTTP Worker，1 个 Task Worker 为每次请求执行一次 MariaDB 关联统计。使用 ApacheBench 保持 8 个并发连接，10,000 次请求全部成功，平均每秒完成 856.55 次，客户端测得 P99 为 11 毫秒。这个结果只代表该环境和查询。

## 部署

部署入口见 [WNMP 中文指南](docs/lowphp.zh.md)。站点启动时，Go 根据 CPU、内存、cgroup 限额和站点数计算预算，预留事件服务资源后，PHP 再按站点限制分配 HTTP 与 Task Worker。实际数量见管理日志的 `http_workers` 和 `task_workers`。分配在启动时完成，运行期间不会随请求量自动伸缩。
