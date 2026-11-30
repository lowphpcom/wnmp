# Introduction to LowPHP

> Familiar PHP application development, backed by a resident runtime, native coroutine scheduling and local Go tools.

[中文版](lowphp的介绍.md) · Updated 2026-12-01

LowPHP is a PHP application framework and resident runtime for Linux. Its architecture combines **PHP 8.6 NTS CLI + Io\Poll + Fiber + multiple worker processes + a local Go Core**. It integrates controllers, database access, templates, uploads and Server-Sent Events (SSE).

Its main design principle is to **give everyday application development essentially the same controller/Model/template workflow as traditional PHP-FPM applications, with separate ownership of runtime internals**. PHP expresses application logic; the framework manages cooperative waiting and request lifecycles; multiple workers provide process-level parallelism; Go provides local tools and runtime management.

## 1. Application developers keep a familiar workflow

For ordinary application work, developers write controllers, validate input, query a Model, render templates and return JSON. The coding style is close to a conventional PHP-FPM application built with a framework. Developers do not need to understand the event loop, Fiber implementation, worker supervision or Unix socket protocol to build these features.

A controller method can keep a familiar query-and-response flow. Here, `$id` is an already validated application identifier:

```php
$user = $this->M()
    ->table('user')
    ->where('id=:id AND status=?')
    ->bind(['id' => $id, 1])
    ->find();

echo enjson($user);
```

Concurrency is an optional application tool, not a prerequisite for writing every endpoint. Routine CRUD does not require calls to `Fiber::suspend()`, socket polling or RPC message construction. Application code uses the framework's documented APIs and approved components; the runtime team owns how those APIs wait, resume and clean up.

This familiarity describes the development workflow. Compatibility with an existing library still depends on its I/O behavior and its handling of state in a resident process.

## 2. Separate engineering tracks, with clear contracts

LowPHP separates application development, framework/runtime engineering and deployment operations into distinct responsibility tracks. Teams can divide these roles among specialists, even when a small team assigns several roles to one person.

| Track | Owns | Working interface |
| --- | --- | --- |
| Application development | Routes, controllers, validation, authorization, queries, templates and business rules | Framework APIs, reusable services and application tests |
| Framework and runtime engineering | Poll/Fiber scheduling, request context, connection ownership, cancellation, worker lifecycle and Go RPC | Stable application interfaces and component contracts |
| Deployment and operations | Nginx, processes, socket permissions, CPU/memory budgets, monitoring and releases | Configuration, service controls and operational metrics |

Application developers should not need to redesign the scheduler when adding an endpoint. Runtime engineers should not need to rewrite business rules when changing an I/O implementation. Operations should be able to size and observe the service through explicit process and resource boundaries.

The application-facing contract remains small: use request-scoped data correctly, use supported I/O interfaces, keep transactions focused and send long-running work through the team's designated job interface. The underlying implementation belongs to the appropriate engineering track.

## 3. Architecture and execution paths

```mermaid
flowchart TD
    Client[Browser or API client] <-->|HTTPS and SSE| Nginx[Nginx]
    Nginx <-->|HTTP over Unix socket| Workers[PHP 8.6 NTS workers]
    Manager[Go launcher and site manager] -.manages.-> Supervisor[PHP site supervisor]
    Supervisor -.starts and supervises.-> Workers
    Workers --> Scheduler[Io Poll and Fiber scheduler]
    Scheduler --> App[Controllers, Model, templates]
    App -->|Synchronous PDO| Database[(MySQL / MariaDB)]
    App <-->|Cooperative I/O and PubSub| Redis[(Redis)]
    App <-->|Unix socket RPC| Core[Go Core]
    Core --> Tools[Files, images, HTML and document tools]
```

Requests enter the PHP HTTP service directly through Nginx. Database work follows **PHP → PDO → database**. Tool work follows **PHP → Unix socket RPC → Go Core**. Go does not sit between PHP and every SQL query.

| Layer | Purpose |
| --- | --- |
| Nginx | HTTPS, public static resources, reverse proxying and internal-directory protection |
| Go launcher and PHP supervisor | Site startup, worker supervision, reloads and shutdown |
| PHP workers | Requests, application code, database access, templates and cooperative scheduling |
| Go Core | Local file services and independently executable tool tasks |
| Database and Redis | Persistent data, caching and message distribution |

This division assigns different execution mechanisms to different tasks: processes use multiple cores, coroutines overlap supported waits, and Go handles selected tools outside the PHP worker.

## 4. Native PHP capabilities beneath ordinary application code

PHP's native polling API waits for stream readiness, while Fibers provide suspendable call stacks. LowPHP uses these building blocks to organize scheduling, deadlines, cancellation and Channels.[^php-io][^php-fibers]

Each PHP worker schedules Fibers within one thread. Multiple NTS worker processes provide multicore execution. A Fiber does not turn a blocking operation into asynchronous I/O by itself; an operation must participate in the runtime's scheduling contract to yield while waiting.

### Why LowPHP uses NTS workers

The PHP polling RFC discusses ZTS signal handling as one internal motivation. That is not a ZTS-only requirement for the user-facing polling API.[^php-poll-rfc] LowPHP uses the API in NTS workers and obtains multicore execution from multiple PHP processes and local Go services.

| NTS choice in LowPHP | Practical value |
| --- | --- |
| One PHP execution thread per worker | Matches cooperative Fiber scheduling without an embedded PHP thread pool |
| Direct engine-global access | Avoids the ZTS thread-local global-access path; the actual performance difference depends on the build and workload |
| A fixed NTS extension ABI | Keeps the PHP binary and its modules on an explicit, consistent build target |
| Process-based supervision | Gives worker restart, recycling and resource accounting clear process boundaries |

PHP 8.6 source uses direct global access in NTS and thread-local access macros in ZTS.[^php-globals] Process supervision is a benefit of LowPHP's process model, not a property exclusive to NTS: a ZTS build can also run multiple processes.

On 2026-12-01, a local PHP 8.6.0 CLI capability check reported `PHP_ZTS=false`, created an `Io\Poll\Context` using `Epoll`, and received a readable-stream event. This verifies the NTS polling path in that environment; it is not an NTS-versus-ZTS performance benchmark.

PHP 8.6 also optimizes ZTS global and thread-local access.[^php86-zts] NTS should therefore be understood as a fit for this worker model, not a promise of higher throughput or lower total memory in every application. Multiple processes require their own memory budgets, and synchronous PDO still occupies its worker. Designs that embed PHP in a threaded host or use extensions requiring ZTS need a different build and integration plan.

### Which operations cooperate

| Operation | LowPHP execution path |
| --- | --- |
| HTTP sockets, framework Redis, SSE and Go RPC | Cooperative waiting through the runtime |
| `lowphp::sleep()` and `lowphp::usleep()` | Suspend the task until its timer is ready |
| `lowphp::curl_exec()` | cURL multi with cooperative waiting |
| Framework file and tool interfaces | Go performs the operation while the calling Fiber waits |
| PDO queries and ordinary blocking calls | Occupy the current PHP worker during execution |
| PHP computation | Uses the current worker's execution time |

LowPHP does not require Swoole as its coroutine foundation or assume a global Runtime Hook covers third-party code. Application teams use supported interfaces; framework engineers maintain the adapters. Native PHP and enabled extensions still have their own compatibility and resource requirements.

For a library such as Guzzle, cooperative behavior depends on the selected handler and its integration with the scheduler, not just the package name or use of a Promise.[^guzzle] Introducing a new I/O-heavy package is therefore an integration task; ordinary application developers can keep using the resulting approved service interface.

When an endpoint benefits from explicit parallel waiting, it can create tasks and collect their results:

```php
$first = go(function () {
    lowphp::sleep(0.2);
    return 'A';
});
$second = go(function () {
    lowphp::sleep(0.2);
    return 'B';
});

$results = [$first->join(), $second->join()];
echo enjson($results);
```

These waits can overlap. This example demonstrates scheduling behavior, not a throughput benchmark or parallel CPU execution. In a namespaced controller, import `lowphp` as required by the application.

## 5. Synchronous PDO is a deliberate, visible tradeoff

The Model keeps SQL construction, parameter binding, native prepared statements, transactions and result processing in PHP. Resident objects reuse connections by site and worker, while active transactions require exclusive connection ownership.

This keeps database behavior familiar to PHP developers and avoids adding an asynchronous MySQL protocol implementation to the application's execution path. The corresponding cost is explicit: **a synchronous query occupies its PHP worker until the call returns**.

If a query takes two seconds, other Fibers on that worker cannot be scheduled during that synchronous call, including SSE heartbeat code on the same worker. Other workers can continue serving requests. Increasing the worker count adds capacity, but does not make the query asynchronous.

Application teams own query shape, indexes, transaction scope and result size. Runtime and operations teams own connection budgets, timeouts, worker sizing and workload separation. Reports or long queries can use designated background jobs or separate process groups; the architecture does not make them universally forbidden or automatically harmless.

Database capacity planning must account for all sites, workers and any additional transaction connections. A larger worker count can increase database pressure as well as request capacity.

## 6. Go Core provides local tools with explicit resource boundaries

Go Core exposes file operations, image processing, HTML sanitization and document tools over a local Unix socket. Capabilities include WebP conversion, Excel, QR codes, Sqids and PDF generation driven through Chromium.

The PHP Fiber waits cooperatively for a supported RPC call, allowing its worker to schedule other ready work. The tool's computation and allocations run outside that PHP worker, giving the tool service a separate process lifecycle and monitoring boundary.

A process boundary is not a resource quota. PHP, Go and Chromium still share host resources. Large payloads can incur serialization, copying and buffering costs, and one overloaded tool service can affect several callers. Tool concurrency, payload sizes, queueing and execution deadlines need explicit budgets; deployment-level CPU and memory limits provide additional control.

Application developers call a file, image or document service. Runtime and operations teams maintain its RPC integration, execution limits, failure handling and deployment.

## 7. An integrated application layer, with resident-state discipline

| Application capability | Framework interface and organization |
| --- | --- |
| Input and JSON | `J()`, `P()`, `G()`, `enjson()` and `dejson()` |
| Data access | Model queries, parameter binding, transactions, `linker()` and `page()` |
| Templates and caching | APCu-backed compiled templates and explicit data caching |
| Files and rich text | Framework upload/file interfaces and Go-backed HTML sanitization |
| Cookies | Framework-managed access through `$this->S()` and `$this->SD()` |
| Real-time responses | SSE delivery with Redis Pub/Sub and shared subscription forwarding |

The framework provides request context, output handling and child-task lifecycle management. Application code keeps user-specific data within that context and avoids putting it into persistent globals, static properties or shared service state. Reusable connections and caches need clear ownership and keys.

SSE makes scheduling latency visible. Query latency, blocking dependencies and long PHP computations can delay heartbeats on their worker. A team can place push connections and reporting work in separate sites or process groups when their latency requirements differ; this is a deployment design choice, not an automatic guarantee.

## 8. Comparison: LowPHP, Swoole, Workerman/webman and FrankenPHP

These projects operate at different layers. LowPHP combines an application framework, runtime and local tools. Swoole provides an extension-level runtime. Workerman is a resident network framework, with webman providing an application framework above it. FrankenPHP is a PHP application server. The comparison describes architecture and integration choices rather than a performance ranking.

| Dimension | LowPHP | Swoole | Workerman / webman | FrankenPHP |
| --- | --- | --- | --- | --- |
| Application model | Integrated controllers, Model, templates and tools | Uses an application layer built on the runtime | Workerman runtime with webman application conventions | Runs PHP applications; classic and optional worker modes |
| Execution foundation | PHP 8.6 NTS CLI, worker processes, native Poll/Fiber | C/C++ extension and its scheduler | Worker processes; coroutine behavior depends on driver | Embedded PHP ZTS execution threads |
| Cooperative I/O | Explicit supported framework interfaces | Coroutine APIs and Runtime Hooks for supported I/O | Depends on Fiber, Swoole or Swow driver and components | Worker persistence alone does not coroutine PHP calls |
| Synchronous database calls | Occupy the current PHP worker | Behavior depends on supported hooks and configuration | Depends on driver and database component | Occupy the PHP execution thread handling the call |
| Everyday business code | Familiar controller/Model/template flow | Depends on the application framework | Familiar webman controller/service flow | Existing framework conventions and mode integration |
| Tool integration | Local Go Core over Unix socket RPC | Application/task components selected by the project | Application/worker components selected by the project | Go hosts the PHP server; tools remain an application choice |
| Operational focus | Nginx, PHP workers, Go services and resource budgets | Extension compatibility and runtime configuration | Worker/driver/component selection | PHP server thread pool and worker lifecycle |

Swoole's Runtime Hooks adapt supported blocking operations inside its coroutine environment; they are not a blanket promise for every library.[^swoole] Workerman's coroutine interface supports Fiber, Swoole and Swow drivers, with different I/O behavior; its Fiber driver does not automatically adapt blocking PHP calls.[^workerman]

**FrankenPHP's Go integration and LowPHP's Go Core serve different roles.** FrankenPHP embeds PHP through CGO with ZTS execution threads. LowPHP keeps NTS PHP CLI workers and a separate local Go tool service.[^franken-internals] FrankenPHP classic mode offers a PHP-FPM-style serving model; worker mode keeps an application booted between requests and requires appropriate lifecycle integration.[^franken-classic][^franken-worker]

Running a persistent worker in either design does not make arbitrary database or network code nonblocking. Selection should follow the desired application framework, dependency behavior, deployment model and operating requirements.

## 9. Suitable workloads and evaluation

LowPHP fits teams that want familiar PHP application development with an integrated resident runtime: administration systems, account portals, multiple sites, short-query APIs, SSE notifications and file/document workflows.

Workloads with frequent slow SQL, large computations or many unadapted blocking dependencies need deliberate integration and capacity planning. They may use separated job processes, dedicated push services or a different runtime arrangement according to the workload.

Application teams should validate business correctness and the documented component contract. Runtime and operations teams should measure throughput, P95/P99 latency, errors, worker memory, query duration, SSE heartbeat delay, tool queueing and database connections under representative load. Compare alternatives using the same queries, cache state, response sizes and resource limits.

## 10. Deployment and responsibilities in practice

The runtime baseline is PHP 8.6 NTS CLI with the required PHP extensions, Nginx and the local Go services. Worker sizing must account for CPU, memory, site count and database connection capacity. APCu use in CLI requires the appropriate CLI configuration.

In the WNMP lowphp site configuration, Nginx serves public static files and forwards application routes through a per-domain Unix socket. Direct `.php` requests return 403. The deployment workflow belongs to the platform/operations track; the application team focuses on routes, data and user-visible behavior.

See the [lowphp deployment guide](docs/lowphp.md) for installation, site creation, socket permissions and verification.

## Technical references

The external references describe their respective runtimes and APIs. LowPHP-specific architecture and interfaces are described in this project. Reference date: 2026-12-01.

[^php-io]: [PHP manual: I/O polling](https://www.php.net/manual/en/book.io.php).
[^php-fibers]: [PHP manual: Fibers](https://www.php.net/manual/en/language.fibers.php).
[^guzzle]: [Guzzle: handlers and middleware](https://docs.guzzlephp.org/en/stable/handlers-and-middleware.html).
[^swoole]: [Swoole: Runtime Hooks](https://github.com/swoole/docs/blob/main/public/zh-cn/runtime.md).
[^workerman]: [Workerman: coroutines and drivers](https://manual.workerman.net/doc/en/coroutine/coroutine.html).
[^franken-internals]: [FrankenPHP: internals](https://frankenphp.dev/docs/internals/).
[^franken-classic]: [FrankenPHP: classic mode](https://frankenphp.dev/docs/classic/).
[^franken-worker]: [FrankenPHP: worker mode](https://frankenphp.dev/docs/worker/).
[^php-poll-rfc]: [PHP RFC: Polling API](https://wiki.php.net/rfc/poll_api).
[^php-globals]: [PHP 8.6.0 source: engine global-access macros](https://github.com/php/php-src/blob/php-8.6.0/Zend/zend_globals_macros.h).
[^php86-zts]: [PHP 8.6.0 ChangeLog: ZTS and TSRM optimizations](https://www.php.net/ChangeLog-8.php#PHP_8_6).
