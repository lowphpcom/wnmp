# LowPHP 介绍

[English](lowphp-introduction.en.md) · 更新于 2026-12-03

LowPHP 是面向 Linux 的 PHP 应用框架与常驻运行时，采用 **PHP 8.6 NTS CLI、原生 Io\Poll、Fiber、多进程 worker 和本地 Go Core**。业务开发沿用控制器、Model、模板和 JSON 响应的工作方式，可以通过框架接口并发等待网络 I/O，也可以把报表、导出和文件处理交给独立的站点任务进程。

## 请求与任务怎样执行

```mermaid
flowchart TD
    Client["浏览器或 API 客户端"] <-->|"HTTPS 与 SSE"| Nginx["Nginx"]
    Nginx <-->|"HTTP over Unix socket"| HTTP["PHP HTTP worker · Io Poll + Fiber"]
    Manager["Go 启动器与站点管理"] --> Supervisor["PHP 站点主进程"]
    Supervisor --> HTTP
    Supervisor --> Tasks["PHP 站点任务进程"]
    HTTP -->|"短查询 · PDO"| DB[("MySQL / MariaDB")]
    HTTP <-->|"协程 I/O 与 Pub/Sub"| Redis[("Redis")]
    HTTP <-->|"lowphp::tasks · Unix socket"| Tasks
    Tasks -->|"报表和批处理 · PDO"| DB
    HTTP <-->|"本地 RPC"| Core["Go Core"]
    Tasks <-->|"本地 RPC"| Core
    Core --> Tools["文件、图像、HTML 净化、Excel、PDF"]
```

每个 HTTP worker 在一个线程内调度 Fiber，多个 worker 进程利用多核。`Io\Poll` 等待受支持的 I/O 就绪事件，Fiber 在等待期间挂起。NTS 是与单线程 worker 相匹配的 PHP 构建规格。Unix socket 用于进程间通信，独立于 PHP 的线程安全构建方式。 [PHP I/O Polling](https://www.php.net/manual/en/book.io.php) · [PHP Fibers](https://www.php.net/manual/en/language.fibers.php)

| 业务场景 | 执行方式 |
| --- | --- |
| 在一个请求内并发等多个外部接口 | 用 `go()` 启动 Fiber，通过 `lowphp::curl_exec()` 等框架接口等待，再用 `join()` 收集结果 |
| 普通 MySQL 查询 | `$this->M()` 在当前 worker 内同步执行 PDO，复用连接和服务端预处理 |
| 报表、批处理、邮件、原生文件操作 | 用 `lowphp::tasks()` 把整项工作交给本站点的 PHP 任务进程 |
| 上传转换、HTML 净化、Excel、PDF | HTTP worker 和站点任务进程都可以通过本地 Unix socket 调用 Go Core |

`go()` 启动的是请求内的 Fiber。网络等待能否重叠，取决于调用的接口是否接入调度器。同步 PDO 或原生同步调用占用其所在的进程，直至调用返回。SSE 通过 Redis Pub/Sub 分发事件，心跳与事件发送由相应的 HTTP worker 调度。将耗时工作提交给站点任务进程，可以让 HTTP worker 继续处理接口请求和实时推送。

## 站点任务进程

每个站点默认启动 **2 个常驻 PHP 任务进程**，供该站点的 HTTP worker 共用。进程数和监听队列容量由 `low/common/config.php` 中的 `tasks.workers` 和 `tasks.queue` 配置，默认分别为 `2` 和 `16`，修改后重启站点。同一站点可以并行执行独立任务，每个任务进程一次执行一项工作。

例如，把订单统计注册到 `low/common/tasks.php`。它继续使用 Model、PDO 和服务端参数绑定。

```php
<?php

return [
    'report.summary' => static function (array $args): array {
        return (new \model())
            ->bind(['user_id' => (int)$args['user_id']])
            ->sql('SELECT COUNT(*) AS order_count FROM orders WHERE user_id = :user_id');
    },
];
```

控制器完成鉴权和参数校验后，可以根据接口需要选择一种调用方式。

```php
// 接口需要结果。当前 Fiber 等待，HTTP worker 继续调度。
$result = \lowphp::tasks('report.summary', ['user_id' => $userId], 15);

// 接口只需确认已提交。业务可以把任务 ID 返回给客户端。
$taskId = \lowphp::tasks('report.summary', ['user_id' => $userId], 15, background: true);
```

后台任务使用站点本地的内存队列。提交返回任务 ID，执行状态和结果写入站点的 `low/tasks.log`，可按 ID 查询。站点重启会清空尚未执行的队列。需要事务时，让一个处理函数完成整个事务。邮件任务可以使用站点已有的 SMTP 客户端，导出任务可以调用 `goexcel` 或 `gopdf`，然后返回文件路径和大小。

## 数据库、应用层和运维

Model 在 PHP 进程内构造 SQL、绑定参数、执行原生预处理、管理事务和读取结果。普通查询按站点和 worker 复用连接，活动事务独占连接。查询支持 `?`、`:name` 和数组参数展开。`linker()` 批量读取关联，`page()` 对适用的查询选择索引分页方案。启用 APCu 后，`->cache(30)` 可以将适合复用的查询结果缓存 30 秒。

交互式 API 的响应依赖查询、索引、结果集大小和事务长度。`query_timeout` 默认 8 秒，配置 MariaDB 的 `max_statement_time` 或 MySQL 的 `MAX_EXECUTION_TIME`，后者用于只读 `SELECT`。PHP 在 PDO 调用前后检查截止时间，同步等待的时长取决于数据库与驱动。 [MariaDB 语句时限](https://mariadb.com/docs/server/ha-and-performance/optimization-and-tuning/query-optimizations/aborting-statements) · [MySQL max_execution_time](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html#sysvar_max_execution_time)

控制器提供 `J()`、`P()` 和 `G()` 来读取输入，`enjson()` 和 `dejson()` 默认保留 JSON 值类型。框架管理模板编译缓存、请求输出和上下文。Go Core 提供站点文件操作、图像转换、HTML 白名单净化、Excel、由 Chromium 生成的 PDF、二维码和 Sqids。

应用开发负责权限、业务规则、SQL、事务与任务重试语义。运行时负责请求上下文、进程监管、协作等待与 RPC。部署时可以分别规划 HTTP worker、站点任务进程、数据库连接及 Go 工具资源。容量验证可结合接口 P95/P99、SSE 心跳延迟、任务排队和数据库连接数。

## 与其他 PHP 执行模型对照

| 项目 | 执行模型和应用接入 |
| --- | --- |
| LowPHP | PHP 8.6 NTS 多进程、原生 Poll/Fiber、直接 PDO、站点任务进程和本地 Go Core |
| Swoole | C/C++ 扩展提供网络与协程运行时，Runtime Hook 将受支持的 I/O 接入调度 |
| Workerman / webman | 常驻 worker 和可选协程驱动，按所选驱动配置 I/O 组件和应用层 |
| FrankenPHP | Go 应用服务器内嵌 PHP，提供 classic 和 worker 模式 |

参考各项目的执行模型。 [Swoole Runtime Hook](https://github.com/swoole/docs/blob/main/public/zh-cn/runtime.md) · [Workerman Coroutine](https://manual.workerman.net/doc/en/coroutine/coroutine.html) · [FrankenPHP 内部架构](https://frankenphp.dev/docs/internals/)

## 部署入口

LowPHP 适用于后台管理、账户中心、多站点业务、SSE 通知以及有报表和文档导出需求的 API。WNMP 的 lowphp 站点由 Nginx 提供公开静态资源，经独立域名的 Unix socket 将业务路由转发到常驻 PHP 服务。 [WNMP 部署说明](https://github.com/lowphpcom/wnmp/blob/main/docs/lowphp.zh.md)
