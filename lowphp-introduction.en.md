# Introduction to LowPHP

> Familiar PHP application development, backed by a resident runtime, native coroutine scheduling and local Go tools.

[中文版](lowphp的介绍.md) · Updated 2026-12-01

LowPHP is a PHP application framework and resident runtime for Linux. Its architecture combines **PHP 8.6 NTS CLI + Io\Poll + Fiber + multiple worker processes + a local Go Core**. It integrates controllers, database access, templates, uploads and Server-Sent Events (SSE).

Its main design principle is to **give everyday application development essentially the same controller/Model/template workflow as traditional PHP-FPM applications, with separate ownership of runtime internals**. PHP expresses application logic; the framework manages cooperative waiting and request lifecycles; multiple workers provide process-level parallelism; Go provides local tools and runtime management.

## 1. Application developers keep a familiar workflow

Everyday development follows the familiar controller, validation, Model, template and JSON workflow of a PHP-FPM framework application. The framework supplies event-loop, Fiber, worker-supervision and Unix socket services through application-facing interfaces.

A controller method can keep a familiar query-and-response flow. Here, `$id` is an already validated application identifier:

```php
$user = $this->M()
    ->table('user')
    ->where('id=:id AND status=?')
    ->bind(['id' => $id, 1])
    ->find();

echo enjson($user);
```

Application code uses documented APIs and reusable components for routine CRUD. Developers select explicit concurrency for endpoints that benefit from overlapping waits. The runtime team manages suspension, resumption, RPC messages and cleanup behind these interfaces.

The integration team packages third-party libraries as reusable services with documented I/O behavior and resident-state ownership. Application teams use these services through stable interfaces.

## 2. Separate engineering tracks, with clear contracts

LowPHP organizes application development, framework/runtime engineering and deployment operations into three responsibility tracks. Teams assign specialists or combine roles according to project size, with clear interfaces and ownership for every track.

| Track | Owns | Working interface |
| --- | --- | --- |
| Application development | Routes, controllers, validation, authorization, queries, templates and business rules | Framework APIs, reusable services and application tests |
| Framework and runtime engineering | Poll/Fiber scheduling, request context, connection ownership, cancellation, worker lifecycle and Go RPC | Stable application interfaces and component contracts |
| Deployment and operations | Nginx, processes, socket permissions, CPU/memory budgets, monitoring and releases | Configuration, service controls and operational metrics |

Application developers add endpoints through established services. Runtime engineers evolve scheduling and I/O implementations behind those services. Operations sizes and observes the deployment through explicit process and resource controls.

The application-facing contract covers request-scoped data, supported I/O interfaces, focused transactions and designated job services. Each engineering track maintains its implementation and publishes the relevant interface.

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

Requests enter the PHP HTTP service directly through Nginx. Database work follows **PHP → PDO → database**, with PHP managing the connection and results. Tool work follows **PHP → Unix socket RPC → Go Core**, with Go executing the selected local tool.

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

Each PHP worker schedules Fibers within one thread, and multiple NTS worker processes provide multicore execution. Runtime adapters suspend tasks during supported I/O waits and resume them when events are ready. Synchronous calls complete within the worker's execution flow.

### Why LowPHP uses NTS workers

**LowPHP selects NTS because each PHP worker executes application code in one thread and schedules tasks through Poll/Fiber.** Multicore processing is distributed across PHP worker processes and independent Go services, while Nginx forwards application requests through a Unix socket.

Unix socket communication defines how the processes exchange data. NTS and ZTS define PHP's internal thread-safety build, and both builds support this communication pattern. LowPHP's single-threaded PHP workers, cooperative scheduling and process-level parallelism establish NTS as the matching runtime baseline.

The PHP polling RFC covers stream readiness and internal signal-handling use cases.[^php-poll-rfc] LowPHP runs the polling API in NTS workers, combining cooperative scheduling with multiple PHP processes and local Go services.

| NTS choice in LowPHP | Practical value |
| --- | --- |
| One PHP execution thread per worker | Matches the single-threaded Fiber scheduling model |
| Direct engine-global access | Uses a direct access path for PHP engine state |
| A fixed NTS extension ABI | Keeps the PHP binary and its modules on an explicit, consistent build target |
| Process-based supervision | Gives worker restart, recycling and resource accounting clear process boundaries |

PHP 8.6 provides direct engine-global access in NTS and thread-local access macros in ZTS.[^php-globals] LowPHP pairs the NTS build with process-based worker supervision, giving restart, recycling and resource accounting explicit process ownership.

On 2026-12-01, a local PHP 8.6.0 CLI capability check reported `PHP_ZTS=0`, created an `Io\Poll\Context` using `Epoll`, and received a readable-stream event. The result confirms the NTS polling path in the tested environment.

PHP 8.6 includes optimized ZTS global and thread-local access.[^php86-zts] LowPHP standardizes on NTS for its single-threaded workers and keeps the PHP binary and extensions on a consistent ABI. Operations assigns memory and database capacity per worker, and performance evaluation records throughput, latency and total memory under representative load. Threaded PHP hosts and ZTS-based extensions use the corresponding thread-safe build.

### Which operations cooperate

| Operation | LowPHP execution path |
| --- | --- |
| HTTP sockets, framework Redis, SSE and Go RPC | Cooperative waiting through the runtime |
| `lowphp::sleep()` and `lowphp::usleep()` | Suspend the task until its timer is ready |
| `lowphp::curl_exec()` | cURL multi with cooperative waiting |
| Framework file and tool interfaces | Go performs the operation while the calling Fiber waits |
| PDO queries and native synchronous calls | Execute within the current PHP worker until the call returns |
| PHP computation | Uses the current worker's execution time |

LowPHP builds its coroutine foundation on PHP's native Poll and Fiber capabilities. Application teams use framework interfaces, and runtime engineers maintain their scheduling adapters. PHP and its extensions are selected and validated against the PHP 8.6 NTS deployment baseline.

The integration team selects a library's I/O adapter and connects it to the scheduler. For Guzzle, this work centers on the handler and its request-execution flow.[^guzzle] The resulting service gives application developers a reusable interface for HTTP operations.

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

The two waits overlap through the scheduler, and `join()` collects their results. PHP worker processes provide multicore execution for application workloads. In a namespaced controller, import `lowphp` according to the project's conventions.

## 5. Direct PDO queries, short-query discipline and result caching

The Model handles SQL construction, parameter binding, native prepared statements, transactions and results in PHP. Resident objects reuse connections by site and worker, and an active transaction owns its connection for the transaction's lifecycle.

Traditional web and API logic uses a database result set as the input to its next business step: read the data, evaluate the result, apply the rule and generate the response. Synchronous PDO and coroutine-aware database interfaces can both express this familiar application sequence.

**Result dependencies describe the business flow; the database client determines how its worker uses query-wait time.** A coroutine-aware client can schedule other ready work during the wait.[^workerman] LowPHP's synchronous PDO executes within the current worker until the call returns, then that worker continues its ready Fibers and SSE heartbeat work. Other workers serve requests in parallel.

**LowPHP combines familiar PDO semantics, resident connection reuse, short-query standards and runtime execution budgets.** Application teams deliver well-structured SQL, suitable indexes, focused transactions and appropriately sized result sets. Runtime and operations teams configure the query budgets and worker resources that support those application targets.

### Short queries as an application delivery standard

Web pages and interactive APIs set query-latency targets within their response budgets. Application teams apply those targets through the following practices:

| Delivery item | Application practice |
| --- | --- |
| Query shape | Express precise business conditions, bind values, select relevant fields and paginate lists |
| Index design | Match filtering, joins, ordering and query selectivity to the data-access pattern |
| Execution plans | Use `EXPLAIN` to review index access, estimated scan size and join order[^mysql-explain] |
| Transaction scope | Group the reads and writes required by the business operation into a focused transaction |
| Verification | Record query duration and database access with representative data volumes and concurrency |

This makes SQL quality and index design an explicit part of application engineering and acceptance. The Model and connection-reuse layer provide a consistent execution path for those queries.

### Query time budgets and worker capacity

The current PDO connection implementation reads `query_timeout` in seconds, with a default of **8 seconds**. It configures a session-level statement budget according to the database server:

| Database | Session setting | Unit and scope |
| --- | --- | --- |
| MariaDB | `max_statement_time` | Seconds; applies through MariaDB's supported statement-execution rules[^mariadb-timeout] |
| MySQL | `MAX_EXECUTION_TIME` | Milliseconds; applies to read-only `SELECT` in ordinary SQL execution[^mysql-timeout] |

Database servers apply these budgets at their documented cancellation checkpoints. The deployment plan selects and sets the appropriate timeouts for connection establishment, lock waits and driver network I/O.

LowPHP checks a task's deadline before a PDO call and again after it returns. The post-return deadline-expiry path closes the connection and raises `LowphpTimeout`. Database statement-timeout responses also map to `LowphpTimeout`. These checks complement the database-side execution budget.

Operations coordinates ingress concurrency, worker counts, database connections and query budgets. SSE push connections and reporting jobs can use dedicated sites or process groups with settings matched to their response-time targets. Runtime verification observes worker occupancy, query duration, queueing and heartbeat timing together.

### `->cache()` amplifies reusable query results

The Model provides `->cache()` as a chainable query-result caching method. Its default lifetime is one second; an argument sets the lifetime in seconds. The following query reuses its result for 30 seconds:

```php
$user = $this->M()
    ->table('user')
    ->where('id=:id AND status=?')
    ->bind(['id' => $id, 1])
    ->cache(30)
    ->find();
```

Ordinary reads use APCu to serve reusable results during their cache lifetime, reducing repeated database work and supporting high-concurrency reads of popular data. Transactional reads and `FOR UPDATE` queries follow the database execution path. Application teams choose cache lifetimes and refresh policies according to the data's update frequency and freshness requirements.

Initial reads, database refreshes after expiry and fresh-data queries execute the underlying SQL and index plan. Acceptance checks measure these database paths alongside cache-hit throughput and latency. This gives both the database query and its cached result a clear performance target.

**SQL and indexes establish query quality; connection reuse streamlines execution setup; `->cache()` expands the reuse of popular results.** LowPHP makes these three responsibilities explicit in the application development model.

Application teams own SQL, indexes, transaction scope, result size and cache policy. Runtime and operations teams configure connection budgets, timeouts, worker counts and workload groups. Reports and long-running queries use designated job services or process groups, and total connection capacity is planned across sites, workers and transaction activity.

## 6. Go Core: local tools and resource configuration

Go Core exposes file operations, image processing, HTML sanitization and document tools over a local Unix socket. Capabilities include WebP conversion, Excel, QR codes, Sqids and PDF generation driven through Chromium.

The PHP Fiber waits cooperatively for a supported RPC call, allowing its worker to schedule other ready work. The tool's computation and allocations run outside that PHP worker, giving the tool service a separate process lifecycle and monitoring boundary.

Operations assigns CPU and memory budgets to PHP, Go and Chromium. RPC payload sizes, serialization, buffering, queueing and execution deadlines are configured as part of the tool-service plan. Process-level monitoring connects tool concurrency and resource use to application demand.

Application developers call a file, image or document service. Runtime and operations teams maintain its RPC integration, execution settings, result handling and deployment.

## 7. An integrated application layer, with resident-state discipline

| Application capability | Framework interface and organization |
| --- | --- |
| Input and JSON | `J()`, `P()`, `G()`, `enjson()` and `dejson()` |
| Data access | Model queries, parameter binding, transactions, `linker()` and `page()` |
| Templates and caching | APCu-backed compiled templates and explicit data caching |
| Files and rich text | Framework upload/file interfaces and Go-backed HTML sanitization |
| Cookies | Framework-managed access through `$this->S()` and `$this->SD()` |
| Real-time responses | SSE delivery with Redis Pub/Sub and shared subscription forwarding |

The framework provides request context, output handling and child-task lifecycle management. User-specific data follows the request lifecycle. Resident services, connections and caches have explicit ownership, site-specific keys and defined retention settings.

SSE heartbeat work follows the worker's scheduling flow. Operations observes query duration, task execution time and heartbeat timing together. Push connections and reporting jobs can use dedicated sites or process groups, each with settings matched to its response-time target.

## 8. Comparison: LowPHP, Swoole, Workerman/webman and FrankenPHP

Each project has a clear integration focus: LowPHP combines an application framework, runtime and local tools; Swoole provides an extension-level runtime; Workerman provides a resident network framework with webman application conventions; FrankenPHP provides a PHP application server. The following table organizes their execution models, application interfaces and deployment choices.

| Dimension | LowPHP | Swoole | Workerman / webman | FrankenPHP |
| --- | --- | --- | --- | --- |
| Application model | Integrated controllers, Model, templates and tools | Uses an application layer built on the runtime | Workerman runtime with webman application conventions | Runs PHP applications; classic and optional worker modes |
| Execution foundation | PHP 8.6 NTS CLI, worker processes, native Poll/Fiber | C/C++ extension and its scheduler | Worker processes with selectable Fiber, Swoole and Swow drivers | Embedded PHP ZTS execution threads |
| I/O integration | Framework interfaces connected to the scheduler | Coroutine APIs and supported Runtime Hooks | Selected coroutine driver and matching I/O components | PHP extensions and application-selected clients |
| Database execution | Worker-local PDO queries and site connection reuse | Coroutine-compatible drivers and supported Runtime Hooks | Database components matched to the selected driver | Database calls handled by PHP execution threads |
| Everyday business code | Familiar controller/Model/template flow | Application frameworks built on Swoole APIs | Familiar webman controller/service flow | Existing framework conventions and mode integration |
| Tool integration | Local Go Core over Unix socket RPC | Application/task components selected by the project | Application/worker components selected by the project | Go hosts the PHP server; tools remain an application choice |
| Operational focus | Nginx, PHP workers, Go services and resource budgets | Extension compatibility and runtime configuration | Worker/driver/component selection | PHP server thread pool and worker lifecycle |

Swoole's Runtime Hooks connect supported I/O operations to its coroutine environment.[^swoole] Workerman offers Fiber, Swoole and Swow drivers; applications pair the selected driver with suitable I/O components and coroutine interfaces.[^workerman]

**Go integration follows each project's execution model.** FrankenPHP embeds PHP through CGO with ZTS execution threads. LowPHP combines NTS PHP CLI workers with a separate local Go tool service.[^franken-internals] FrankenPHP classic mode provides a PHP-FPM-style serving model, and worker mode keeps the application booted between requests through its lifecycle interface.[^franken-classic][^franken-worker]

Runtime selection brings together the preferred application framework, component interfaces, process or thread model, and operating requirements. Each deployment configures its request lifecycle and I/O execution path through those choices.

## 9. Suitable workloads and evaluation

LowPHP fits teams that want familiar PHP application development with an integrated resident runtime: administration systems, account portals, multiple sites, short-query APIs, SSE notifications and file/document workflows.

Reporting workloads use dedicated job processes, compute-heavy tools use their service execution pools, and push applications use process groups sized for their response-time targets. Integration teams package the required dependencies as reusable application services.

Application teams validate business behavior and component contracts. Runtime and operations teams measure throughput, P95/P99 latency, errors, worker memory, query duration, SSE heartbeat timing, tool queueing and database connections under representative load. Comparisons use matching queries, cache state, response sizes and resource settings.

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
[^mysql-explain]: [MySQL 8.4 manual: using EXPLAIN to review query execution plans](https://dev.mysql.com/doc/refman/8.4/en/using-explain.html).
[^mysql-timeout]: [MySQL 8.4 manual: max_execution_time](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html#sysvar_max_execution_time).
[^mariadb-timeout]: [MariaDB: statement execution time budgets](https://mariadb.com/docs/server/ha-and-performance/optimization-and-tuning/query-optimizations/aborting-statements).
