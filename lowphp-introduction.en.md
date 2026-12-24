# Introduction to LowPHP

[中文](lowphp的介绍.md) · [WNMP deployment guide](docs/lowphp.md) · 2026-12-24

LowPHP is a PHP framework and persistent runtime for hosting multiple sites on Linux. Developers write controllers, templates, database transactions, and task handlers in PHP. Go manages sites, maintains Server-Sent Events (SSE) connections, and provides native tools for operations such as file processing. Each site has its own systemd unit, Unix sockets, and worker pools.

Consider an order management application. A list view can query the database directly while a task worker runs a longer report. Once the report transaction commits, PHP can publish a notification. Go delivers it to subscribed browsers without tying up a PHP request worker while they wait.

## How requests reach PHP

Nginx handles TLS and public static files. The project's current `config.json` enables `"split_http": true`. The diagram shows calls and messages in this split configuration.

```mermaid
flowchart TD
    Client["Browser / API client"] --> N["Nginx"]
    N -->|HTTP| P["PHP HTTP worker"]
    N -->|SSE| G["Go event service"]
    G -->|Authorization, snapshots, replay| P
    P -->|Publish after commit| R[(Redis)]
    R -->|Pub/Sub| G
    P -->|tasks| B["Site task broker"]
    B --> T["PHP task worker"]
    P -->|Async MySQL| D[(MySQL / MariaDB)]
    T -->|Async MySQL| D
    P -->|RPC| C["Go Core"]
    T -->|RPC| C
```

| Launcher setting | Ordinary dynamic requests | Configured SSE routes |
| --- | --- | --- |
| `split_http: true` | Nginx connects directly to PHP at `socks/<site>.sock` | Nginx routes events to Go at `sse/<site>.sock` |
| Omitted or `false` | Nginx connects to Go at `socks/<site>.sock`. Go forwards requests to PHP at `php/<site>.sock`. | Go identifies event routes on the same listener. |

All paths are relative to `runtime_dir`. Enable a site's event protocol under `http_gateway.<site>.events`. Go manages subscriptions and heartbeats. Short PHP requests check access and supply snapshots or missed updates. After disconnecting, clients should reconnect with backoff and resume from a cursor or fetch a fresh snapshot.

## Where work runs

LowPHP runs multiple persistent PHP 8.6 NTS CLI processes across CPU cores. Each HTTP worker schedules Fibers on one thread and uses `Io\Poll` to wait for I/O readiness. While one request waits for a database query or a file operation, the same worker can serve other requests. Synchronous SQLite calls and long computations block the entire worker, so they belong in a separate task worker.

| Workload | Execution |
| --- | --- |
| Lists, detail views, short transactions | `$this->M()` uses nonblocking MySQL with server-side prepared statements. Each worker maintains its own connection pool. Each transaction has exclusive use of its connection. |
| Reading and writing site files | Use PHP functions such as `file_get_contents()` and `file_put_contents()` directly. As the framework loads application code, it rewrites supported calls to let Go Core perform the disk I/O. |
| Several external calls in one request | Start each call with `go()` using a scheduler-aware API such as `\lowphp::curl_exec()`. Collect the results with `join()`. |
| Slow queries, reports, batch jobs | Submit work to the site's broker with `\lowphp::tasks()`. A task worker runs the handler. Keep each transaction inside one handler. |
| Upload conversion, HTML sanitization, Excel, PDF, QR codes | Both worker pools can call Go Core over a site-specific Unix socket. |

### Two ways to get an order report

Register a handler in `low/common/tasks.php`. This example assumes an `orders` table and uses a count to illustrate where the reporting query runs.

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

After authorizing the request, derive `$currentUserId` from the authenticated identity. If the page needs the report immediately, wait for the return value. Only the calling Fiber suspends.

```php
$rows = \lowphp::tasks('report.summary', ['user_id' => $currentUserId], timeout: 15);
```

For a longer report, run the job in the background and return its ID to the client.

```php
$scope = 'orders:user:' . $currentUserId;
$id = \lowphp::tasks(
    'report.summary', ['user_id' => $currentUserId],
    timeout: 15, background: true, scope: $scope
);
```

On a later request, check access again, rebuild the same `scope`, and call `\lowphp::taskStatus($id, $scope)` to retrieve the status and result.

**The broker tracks queue capacity and result retention separately.** The first example uses neither an idempotency key nor a `scope`, so the broker releases the record after delivering the result. Background jobs and calls with an idempotency key or a `scope` reserve a history slot. By default, the broker has 256 slots and retains records for 300 seconds after completion. Even when all slots are full, the broker can still accept calls like the first example, subject to queue and memory limits.

The broker keeps the queue and time-limited results in memory. A graceful worker reload preserves the queue. Restarting the broker or the entire site clears it. For jobs that must survive restarts, record the intent in the business transaction and track execution by a unique business key. Check for completed writes before retrying a timed-out job.

## Database and Chinese full-text search

PHP implements business workflows explicitly. The database stores and queries data. Keep business logic out of triggers and stored procedures in both application code and migrations. For Chinese full-text search, keep authoritative records in InnoDB and store source keys and searchable fields in a separate Mroonga table.

1. **Record changes.** For inserts, changes to indexed fields, deletes, bulk imports, and maintenance edits, call `$db->table('article_search_pending')->sync($kind, $sourceId)` in the same transaction as the write. Both changes commit or roll back together.
2. **Update the index.** A PHP background process reads committed changes, looks up each source key, and updates or removes the index entry. Always use `COMMENT 'tokenizer "TokenBigramSplitSymbolAlphaDigit"'` in the Chinese FULLTEXT index definition.
3. **Search.** The Model's `search()` splits input on Unicode whitespace and requires every term to match. For example, `Win+R 快捷键` requires both terms in either order. Index updates can lag behind writes. Join back to the source table to enforce tenant, status, and access checks.

## Worker recovery and monitoring

The site supervisor monitors heartbeats from each HTTP worker's event loop. By default, it logs a warning after 15 seconds of silence and starts replacing the worker after 30 seconds. Repeated stalls trigger progressively longer restart delays. The event loop keeps sending heartbeats during asynchronous waits, so a long request alone does not trigger a restart.

Runtime logs summarize HTTP P95 and P99 latency, event loop lag, and MySQL connection pool wait times every minute. The broker reports queued, running, and retained job counts, along with reasons for rejecting jobs or omitting results. Go Core reports peak connections, concurrent calls, and bytes in flight for each site.

### A database benchmark

On Debian under WSL 2, Nginx routed requests to two HTTP workers. One task worker ran a MariaDB aggregate query with a join for each request. With eight concurrent connections, ApacheBench recorded 10,000 successful requests out of 10,000, averaging 856.55 requests per second with a client-side P99 of 11 ms. These figures apply to this environment and query.

## Deployment

For installation, see the [WNMP deployment guide](docs/lowphp.md). At startup, Go calculates a budget based on CPU, memory, cgroup limits, and site count. After reserving resources for the event service, PHP sizes the HTTP and task worker pools within site limits. Check `http_workers` and `task_workers` in the manager log. These counts are set at startup and stay fixed as traffic changes.
