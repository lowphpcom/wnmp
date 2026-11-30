# Introduction to LowPHP

> A resident application framework for PHP 8.6, bringing PHP application development, native coroutine scheduling, and Go tools together.

[中文版](lowphp的介绍.md) · Updated 2026-12-01

## 1. What is LowPHP?

LowPHP is a PHP application framework and resident runtime for Linux. It integrates HTTP services, coroutine scheduling, a database model, templates, upload processing, and Server-Sent Events (SSE).

Its architecture combines **PHP 8.6 NTS CLI + Io\Poll + Fiber + multiple worker processes + a local Go Core**. PHP handles routing, application logic, data access, and page rendering. Go manages site runtimes and provides file services and tools for standalone computational work.

This design combines familiar PHP development with resident execution, cooperative I/O, real-time events, and cross-language collaboration. It suits API services, administration systems, account portals, and real-time business applications.

## 2. A modern baseline and focused design

LowPHP starts with PHP 8.6's native capabilities and builds its event loop, request lifecycle, and application interfaces around one consistent environment.

A clearly defined baseline keeps architecture, deployment, and validation focused:

- **PHP 8.6 NTS CLI** establishes a consistent language version and execution model.
- **Native Poll and Fiber** provide the foundation for event waiting, scheduling, and coroutine lifecycles.
- **Local PHP database access** uses native PDO prepared statements and connection reuse.
- **Local Go tools** handle file, image, and document operations according to their requirements.
- **APCu template caching** stores compiled code with site-specific expiry settings.
- **Stable application interfaces** connect controllers, the Model, templates, and tools through consistent conventions.

PHP expresses application logic, Poll/Fiber manages waiting, worker processes use multiple CPU cores, and Go executes standalone tools. Each layer has a clear purpose and a direct calling path.

## 3. Architecture and request flow

```mermaid
flowchart TD
    Client[Browser or API client] --> Nginx[Nginx: HTTPS, static files, proxy]
    Nginx -->|HTTP over Unix socket| Workers[Resident PHP 8.6 NTS workers]
    Manager[Go launcher and site manager] -.manages.-> Runtime[PHP site supervisor]
    Runtime -.forks, reloads, reaps.-> Workers
    Workers --> Loop[Io Poll and Fiber scheduler]
    Loop --> App[Controllers, Model, templates, application]
    App -->|Synchronous PDO and native prepares| MySQL[(MySQL / MariaDB)]
    App -->|Cooperative network I/O| Redis[(Redis / PubSub)]
    App -->|Unix socket RPC| Core[Go Core tools]
    Core --> Tools[Files, images, HTML sanitization, documents]
    App -->|Event stream| SSE[SSE clients]
```

| Layer | Responsibility |
| --- | --- |
| Nginx | HTTPS, public static resources, reverse proxying, and protection of internal directories |
| Go launcher and manager | Site discovery, runtime startup, reloads, and file ownership management |
| PHP site supervisor | Worker creation, supervision, shutdown, and reloads |
| PHP worker | HTTP requests, application logic, Model queries, templates, and coroutine scheduling |
| Go Core | File operations, upload conversion, HTML sanitization, and document tools |
| MySQL / MariaDB | Application data, native prepared statements, and transactions |
| Redis | Caching, Pub/Sub, and real-time message distribution |

Nginx sends dynamic requests directly to the PHP HTTP service over a Unix socket. Database queries follow PHP → PDO → MySQL. Tool calls follow PHP → Unix socket RPC → Go Core. Each task uses the execution path suited to its role.

## 4. PHP 8.6 and the NTS execution model

### Native event waiting and coroutine scheduling

PHP 8.6 provides the **Io\Poll** API for I/O event multiplexing. LowPHP uses it to wait for network readiness and resume the appropriate Fiber.

Poll supplies readiness events, Fiber supplies suspendable call stacks, and LowPHP organizes task queues, timed waits, deadlines, cancellation, and Channels above them. Process signals enter the runtime through pcntl and a wakeup mechanism.

The division is straightforward: **Poll tracks readiness, Fiber preserves execution state, and LowPHP schedules the continuation.**

### Language capabilities and caching

LowPHP combines PHP 8.6's Poll API with Fibers, available since PHP 8.1, modern types, exceptions, and OPcache. APCu provides memory caching for compiled templates and explicitly cached query results.

| Technology | Application value |
| --- | --- |
| Native Io\Poll | Network event waiting through a native PHP interface |
| Native Fiber | Sequential code for coroutine tasks and their waiting relationships |
| A unified PHP 8.6 baseline | Focused maintenance, deployment, and regression validation |
| OPcache and APCu | Reuse of bytecode, compiled templates, and selected application data |
| Types and exceptions | Clear input contracts, task results, and error propagation |

### Deploying PHP 8.6 NTS CLI

**LowPHP's runtime specification is PHP 8.6 NTS CLI.** Each worker schedules Fibers within a single thread, while multiple worker processes use multiple CPU cores. NTS matches this process model directly. Startup checks validate the runtime version and required capabilities.

Worker defaults account for CPU affinity, cpusets, and cgroup CPU quotas. `LOWPHP_WORKERS` provides an explicit setting. Memory, site counts, and database connection budgets guide deployment sizing.

The base runtime uses `pcntl`, `posix`, and `sockets`; MySQL uses `pdo_mysql`. Other extensions are selected for the application. APCu caching in CLI uses `apc.enabled=1` and `apc.enable_cli=1`. The current runtime has been validated on Debian under WSL.

## 5. Developing with coroutines

The global `go()` function creates a task and returns a `LowphpTask` handle with `join()`, timeout, and cancellation operations. The `lowphp::` interfaces expose cooperative waiting, file operations, cURL execution, and subprocess handling.

Place this example inside a controller method and add `use lowphp;` at the top of its namespaced source file:

```php
// Two sequential waits of 200 ms each.
$started = hrtime(true);
lowphp::sleep(0.2);
lowphp::sleep(0.2);
$sequentialMs = (hrtime(true) - $started) / 1_000_000;

// Create both tasks before collecting their results so their waits overlap.
$started = hrtime(true);
$first = go(function () {
    lowphp::sleep(0.2);
    return 'A';
});
$second = go(function () {
    lowphp::sleep(0.2);
    return 'B';
});
$results = [$first->join(), $second->join()];
$concurrentMs = (hrtime(true) - $started) / 1_000_000;

echo enjson([
    'sequential_ms' => round($sequentialMs, 2),
    'concurrent_ms' => round($concurrentMs, 2),
    'results' => $results,
]);
```

The example demonstrates overlapping waits: sequential execution typically takes around 400 ms, while concurrent execution takes around 200 ms. Actual timings include scheduling overhead and machine load.

| Task | Execution model |
| --- | --- |
| HTTP sockets, framework Redis, SSE, Go RPC | Poll/Fiber schedules waiting and resumption |
| `lowphp::sleep()` and `usleep()` | Suspend the current task until its deadline |
| `lowphp::file_put_contents()` and related APIs | Go performs the file operation while the PHP Fiber waits |
| `lowphp::curl_exec()` | cURL multi handles requests with cooperative waiting |
| `lowphp::exec()` | Starts a subprocess using an argument array and cooperatively waits for output and completion |
| PDO MySQL and PDO SQLite | Execute synchronously, occupying the current worker during the query |
| PHP computation and native synchronous calls | Execute sequentially within the current worker |

Coroutines overlap I/O waits, processes provide multicore execution, and Go tools handle suitable standalone work. These roles give application developers a clear way to organize queries, network requests, and computation.

Child tasks share their parent request's lifecycle: normal completion gathers results, and early termination triggers cancellation and cleanup. Durable background work can use a dedicated job system.

## 6. Database and application features

### Direct PDO connections and native prepares

The Model builds SQL, binds parameters, executes queries, manages transactions, and processes results within PHP. Normal queries reuse a PDO connection per site and worker, held by a resident object. Active transactions own their connections, giving queries and transaction state clear ownership.

Queries support `?`, `:name`, and array parameter expansion. Condition values use native server-side prepared statements. Server-side structure validation and application allowlists manage table names, fields, and ordering.

```php
$user = $this->M()
    ->table('user')
    ->where('id=:id AND status=?')
    ->bind(['id' => $id, 1])
    ->find();
```

PDO executes synchronously, so query duration contributes directly to the worker's execution time. Short transactions, suitable indexes, and focused result sets help keep requests and SSE heartbeats responsive. Database connections are managed per site and worker, while Redis uses connection management suited to cooperative access and Pub/Sub.

### Sites, templates, and input

| Capability | Design and usage |
| --- | --- |
| Site organization | Database connections, template settings, cache keys, and Redis prefixes are scoped by site |
| Templates | APCu stores compiled code with expiry settings from each site's `config.php`; on-demand compilation also takes place in memory |
| Relationships | `linker()` fetches related records in batches and selects query strategies using indexes and relationship sizes |
| Pagination | `page()` retains page-number navigation and chooses backend anchors and deferred field loading for suitable indexed queries |
| Input | `J()`, `P()`, and `G()` organize JSON, form, and path parameters |
| JSON | `enjson()` and `dejson()` preserve numbers, booleans, null, and strings by default |
| Rich text | `$this->allow()->P()` or `J()` uses Go allowlist sanitization for HTML body fragments |
| Cookies | `$this->S()` and `$this->SD()` provide framework-managed Cookie access |
| Request lifecycle | The framework manages request output, context, child tasks, and request-scoped `exit` / `die` |

## 7. Go tools and real-time SSE applications

Go Core exposes local tools over a Unix socket. A calling PHP Fiber waits for the result while its worker continues scheduling other tasks.

- **File services:** reading, writing, appending, directory creation, renaming, and metadata queries within site-root boundaries.
- **Image processing:** content validation, resizing, and WebP encoding; GIF animation is preserved, and SVG uses restricted rasterization before encoding.
- **HTML sanitization:** allowlist policies for rich text accepted by the application.
- **Documents and utilities:** Excel, QR codes, Sqids, and PDF generation driven by Go using Chromium.
- **Task resource management:** tool-specific concurrency, resource budgets, and execution deadlines.

SSE delivers events through persistent HTTP responses. Redis Pub/Sub distributes messages, and a shared subscription Hub forwards them to the appropriate connections. The runtime handles waiting, heartbeats, disconnect cleanup, and message-service reconnection. This supports device status, account changes, and progress notifications.

## 8. Architectural characteristics alongside Swoole and Workerman

All three approaches support resident PHP services, with distinct choices for runtime integration, event loops, and application organization. Workerman's coroutine interfaces in this comparison follow its official 5.1+ documentation.

| Dimension | LowPHP | Swoole | Workerman |
| --- | --- | --- | --- |
| Role | PHP 8.6 application framework, runtime, and integrated Go tools | C/C++ extension for asynchronous networking and coroutines | PHP resident network-service framework |
| Runtime baseline | PHP 8.6 NTS CLI | A PHP environment matched to the extension version | A PHP environment matched to the framework version and driver |
| Event loop | Native Io\Poll and a custom Fiber scheduler | Extension-managed event loop and scheduler | Selectable event loops; Fiber uses Revolt, with Swoole/Swow drivers also available |
| Tasks | `go()` returns a joinable task handle | Coroutine creation, scheduling, and synchronization primitives | A common Coroutine API for Fiber, Swoole, and Swow |
| I/O integration | Explicit framework interfaces participate in scheduling | Coroutine APIs and Runtime Hooks for supported I/O | Driver-specific coroutine interfaces and I/O capabilities |
| MySQL | Synchronous PDO with site/worker connection reuse | Supported hooks or coroutine database implementations | Synchronous or asynchronous database components selected for the application |
| Multicore execution | PHP worker processes and Go tool tasks | Multi-process services and task mechanisms | Worker processes and supporting components |
| Application organization | Integrated Model, templates, input, uploads, and SSE | Can be combined with an application framework | Can be combined with application frameworks such as webman |

LowPHP starts from a unified PHP 8.6 baseline and integrates native event waiting, application features, and local Go tools. Swoole emphasizes extension-level runtime integration and I/O coroutine support. Workerman offers flexible event-loop and component composition.

Selection can follow application structure, deployment preferences, and the team's maintenance approach. Performance evaluation can hold queries, response sizes, cache state, worker counts, and connection settings constant, then assess throughput, P95/P99 latency, errors, and resource use together.

## 9. Application scenarios

LowPHP suits applications that combine PHP business logic, resident Linux deployment, database access, real-time events, and file tools. Examples include:

- Administration systems, account portals, and multi-site applications.
- API services centered on short queries and cached reads.
- Platforms delivering device status, account changes, and progress updates over SSE.
- Business workflows involving image uploads, Excel, PDF, and QR codes.
- Teams seeking consistent management of PHP runtimes and local Go tools.

Starting from PHP 8.6's native capabilities, LowPHP gives application logic, I/O waiting, multicore execution, and tool computation dedicated roles, keeping the architecture direct and application development familiar.

## References

Project implementation and usage:

- [PHP runtime core](master.php)
- [PHP PDO Model](docs/model-legacy-compatibility.md)
- [Requests, templates, input, and coroutines](docs/request-compatibility.md)
- [Cooperative I/O and uploads](docs/async-io-uploads.md)
- [Pagination optimization](docs/page-pagination.md)
- [Coroutine comparison example](examples/coroutines/coroutine.php)

External documentation, consulted on 2026-12-01:

- [PHP manual: I/O Polling](https://www.php.net/manual/en/book.io.php)
- [PHP manual: Fibers](https://www.php.net/manual/en/language.fibers.php)
- [Swoole documentation: Runtime Hooks](https://github.com/swoole/docs/blob/master/public/zh-cn/runtime.md)
- [Workerman documentation: Coroutine](https://manual.workerman.net/doc/en/coroutine/coroutine.html)
