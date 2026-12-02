# Introduction to LowPHP

[中文版](lowphp的介绍.md) · Updated 2026-12-03

LowPHP is a PHP application framework and persistent runtime for Linux. It uses **PHP 8.6 NTS CLI, native Io\Poll, Fibers, worker processes, and a local Go Core**. Applications follow the familiar controller, Model, template, and JSON workflow. Framework I/O APIs let network waits overlap, and site task processes handle work such as reports, exports, and file operations.

## How requests and tasks run

```mermaid
flowchart TD
    Client["Browser or API client"] <-->|"HTTPS and SSE"| Nginx["Nginx"]
    Nginx <-->|"HTTP over Unix socket"| HTTP["PHP HTTP worker · Io Poll + Fibers"]
    Manager["Go launcher and site management"] --> Supervisor["PHP site supervisor"]
    Supervisor --> HTTP
    Supervisor --> Tasks["PHP site task processes"]
    HTTP -->|"Short queries · PDO"| DB[("MySQL / MariaDB")]
    HTTP <-->|"Cooperative I/O and Pub/Sub"| Redis[("Redis")]
    HTTP <-->|"lowphp::tasks · Unix socket"| Tasks
    Tasks -->|"Reports and batch jobs · PDO"| DB
    HTTP <-->|"Local RPC"| Core["Go Core"]
    Tasks <-->|"Local RPC"| Core
    Core --> Tools["Files, images, HTML sanitization, Excel, PDF"]
```

Each HTTP worker schedules Fibers on a single thread, and multiple worker processes use multiple CPU cores. `Io\Poll` waits for readiness events on supported I/O, letting the waiting Fiber suspend. The NTS build matches the single-threaded worker model. Unix sockets carry messages between processes independently of PHP's thread-safety build. [PHP I/O Polling](https://www.php.net/manual/en/book.io.php) · [PHP Fibers](https://www.php.net/manual/en/language.fibers.php)

| Application need | Execution path |
| --- | --- |
| Wait for several external APIs in one request | Start Fibers with `go()`, wait through a framework API such as `lowphp::curl_exec()`, and collect results with `join()` |
| Run a routine MySQL query | `$this->M()` uses synchronous PDO in the current worker, with connection reuse and native server-side prepared statements |
| Run a report, batch job, mail delivery, or native file operation | Send the whole operation to a PHP task process for the site with `lowphp::tasks()` |
| Transform uploads, sanitize HTML, or generate Excel and PDF files | Call Go Core over a local Unix socket from an HTTP worker or site task process |

`go()` starts a Fiber within the request. I/O waits overlap when the called API participates in the scheduler. Synchronous PDO and other native synchronous calls occupy their current process until they return. SSE uses Redis Pub/Sub to distribute events, with the corresponding HTTP worker scheduling delivery and heartbeats. Moving slow work to a site task process lets the HTTP worker continue serving requests and pushing events.

## Site task processes

Each site starts **two persistent PHP task processes** by default. Its HTTP workers share them. Set `tasks.workers` and `tasks.queue` in `low/common/config.php` to configure the process count and listen backlog, which default to `2` and `16` respectively. Changes take effect when the site restarts. Independent tasks can run in parallel, with one job per task process at a time.

For example, register an order report in `low/common/tasks.php`. The handler uses the Model with PDO and server-side parameter binding.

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

After checking permissions and validating input, a controller can choose the call that fits the endpoint.

```php
// The endpoint needs the result. Its Fiber waits while the HTTP worker continues.
$result = \lowphp::tasks('report.summary', ['user_id' => $userId], 15);

// The endpoint can acknowledge submission and return the task ID to the client.
$taskId = \lowphp::tasks('report.summary', ['user_id' => $userId], 15, background: true);
```

Background jobs use an in-memory queue local to the site. Submission returns a task ID. The site's `low/tasks.log` records execution status and results under that ID. A site restart clears pending jobs. Keep an entire transaction within one handler. Mail jobs can use the site's SMTP client, while export jobs can call `goexcel` or `gopdf` and return the file path and size.

## Database, application layer, and operations

The Model builds SQL, binds values, executes native prepared statements, manages transactions, and reads results within PHP. Ordinary queries reuse a connection per site and worker, and active transactions have dedicated connections. Queries support `?`, `:name`, and expansion of array parameters. `linker()` loads related rows in batches, and `page()` selects index-based pagination strategies for eligible queries. With APCu enabled, `->cache(30)` can reuse eligible query results for 30 seconds.

Interactive API latency depends on the query, indexes, result size, and transaction duration. The default `query_timeout` is eight seconds. It configures MariaDB's `max_statement_time` or MySQL's `MAX_EXECUTION_TIME`, which applies to read-only `SELECT` statements. PHP checks deadlines before and after the PDO call. The time spent blocked depends on the database and driver. [MariaDB statement time limits](https://mariadb.com/docs/server/ha-and-performance/optimization-and-tuning/query-optimizations/aborting-statements) · [MySQL max_execution_time](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html#sysvar_max_execution_time)

Controllers provide `J()`, `P()`, and `G()` for input. `enjson()` and `dejson()` preserve JSON value types by default. The framework manages compiled-template caching, request output, and context. Go Core provides site file operations, image conversion, allowlist-based HTML sanitization, Excel, Chromium-generated PDF, QR codes, and Sqids.

Application developers own permissions, business rules, SQL, transactions, and job retry semantics. The runtime manages request context, process supervision, cooperative waiting, and RPC. Deployments can size HTTP workers, site task processes, database connections, and Go tools separately. Capacity checks can track API P95/P99, SSE heartbeat delay, task queueing, and database connection counts.

## Other PHP execution models

| Project | Execution model and application integration |
| --- | --- |
| LowPHP | Multiple PHP 8.6 NTS processes, native Poll/Fibers, direct PDO, site task processes, and a local Go Core |
| Swoole | A C/C++ extension provides networking and coroutines, with Runtime Hooks for supported I/O |
| Workerman / webman | Persistent workers and selectable coroutine drivers, with I/O components and application conventions matched to the chosen driver |
| FrankenPHP | A Go application server that embeds PHP and provides classic and worker modes |

See the projects' runtime documentation. [Swoole Runtime Hooks](https://github.com/swoole/docs/blob/main/public/zh-cn/runtime.md) · [Workerman Coroutine](https://manual.workerman.net/doc/en/coroutine/coroutine.html) · [FrankenPHP internals](https://frankenphp.dev/docs/internals/)

## Deployment

LowPHP fits admin systems, account portals, multi-site applications, SSE notifications, and APIs that generate reports and documents. In WNMP, Nginx serves public static files and routes application requests over a per-domain Unix socket to the persistent PHP service. [WNMP deployment guide](https://github.com/lowphpcom/wnmp/blob/main/docs/lowphp.md)
