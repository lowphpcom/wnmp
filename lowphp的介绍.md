# LowPHP 介绍

[English](lowphp-introduction.en.md) · [WNMP 部署指南](docs/lowphp.zh.md) · 2026-12-17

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

PHP 8.6 NTS CLI 以多个常驻进程利用多核。每个 HTTP Worker 在单线程内用 `Io\Poll` 等待 I/O 就绪，用 Fiber 切换执行。同步 SQLite、原生阻塞调用和持续计算都会占用当前进程。

| 工作 | 执行方式 |
| --- | --- |
| 列表、详情、短事务 | 通过 `$this->M()` 使用异步 MySQL 和原生预处理。连接池按进程复用，事务独占连接。 |
| 同一请求要等多个外部接口 | 用 `go()` 分别调用 `\lowphp::curl_exec()` 等支持协作等待的接口，再用 `join()` 取结果。 |
| 慢查询、报表、批处理 | 用 `\lowphp::tasks()` 提交给本站 Broker，由 Task Worker 执行。需要事务时在同一个处理函数内完成。 |
| 上传转换、HTML 净化、Excel、PDF、二维码 | HTTP 和 Task Worker 都能通过站点专属 Unix Socket 调用 Go Core。 |

### 示例：提交订单统计并查询状态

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

控制器校验权限后，从已认证身份取得 `$currentUserId`，提交任务并把 ID 返回给客户端。

```php
$scope = 'orders:user:' . $currentUserId;
$id = \lowphp::tasks(
    'report.summary', ['user_id' => $currentUserId],
    timeout: 15, background: true, scope: $scope
);
```

后续请求重新鉴权并构造相同的 `scope`，用 `\lowphp::taskStatus($id, $scope)` 查询。需要在本次响应中返回统计结果时，省略 `background: true` 即可，等待期间当前 Fiber 让出执行权。

Broker 在内存中管理队列和限时保留的结果。平滑重载保留队列，整站或 Broker 重启会丢失内存记录。需要跨重启恢复的工作，应在业务事务中持久化任务意图，并按业务唯一键核对执行结果。超时后重试前先检查已发生的写入。

## 数据库与中文全文搜索

业务流程由 PHP 显式执行，数据库负责存储和查询。应用及迁移都不使用触发器或存储过程承载业务逻辑。需要中文全文搜索时，InnoDB 主表保留业务数据，独立的 Mroonga 表保存来源主键和检索字段。

1. **写入**。新增、修改索引字段、删除、批量导入和运维改数时，在同一业务事务中通过 `$db->table('article_search_pending')->sync($kind, $sourceId)` 登记变更。主表和登记记录一起提交或回滚。
2. **建立索引**。PHP 后台进程读取已提交的登记记录，按主键回查主表，更新或删除索引。中文 FULLTEXT 定义固定使用 `COMMENT 'tokenizer "TokenBigramSplitSymbolAlphaDigit"'`。
3. **检索**。Model 的 `search()` 按 Unicode 空白拆分输入，所有词都必须命中。例如 `Win+R 快捷键` 要求同时包含两项，顺序不限。索引可能稍有延迟，返回结果前关联主表核对租户、状态和权限。

## 开发规范与部署

LowPHP 框架项目内的 `docs/LowPHP-完整使用教程与开发规范.md` 包含建站示例、路由与模板、Model、检索、任务和上线检查。以下约定适用于新站点。

- **代码组织**。控制器通过命名空间和自动加载引用模型。共用组件放在 `low/common/component/`，站点运行代码不加载 `vendor/`。
- **路由与输入**。站内业务 GET 参数使用 `/参数名/值` 路径段，模板用 `<{U ...}>` 生成链接。用 `G()`、`P()`、`J()`、`F()` 分别读取路径参数、表单、JSON 和上传文件。
- **数据与权限**。每个操作校验请求方法、身份和对象归属。SQL 值用 `bind()` 或 `data()`，动态字段和排序使用白名单。JSON 统一用 `\enjson()` 和 `\dejson()`。上传走框架接口，文件只写入本站 `upload/` 目录及其子目录。

部署入口见 [WNMP 中文指南](docs/lowphp.zh.md)。站点启动时，Go 根据 CPU、内存、cgroup 限额和站点数计算预算，预留事件服务资源后，PHP 再按站点限制分配 HTTP 与 Task Worker。实际数量见管理日志的 `http_workers` 和 `task_workers`。分配在启动时完成，运行期间不会随请求量自动伸缩。

框架项目本地另有 `docs/runtime-optimization.md`（资源预算）、`docs/tasks.md`（任务生命周期）和 `docs/go-core.md`（工具与权限）。这些开发文档保留在 LowPHP 项目目录中。
