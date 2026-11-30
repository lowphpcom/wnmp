# LowPHP 介绍

> 面向 PHP 8.6 的常驻应用框架，让 PHP 业务开发、原生协程调度与 Go 工具服务高效协作。

[English](lowphp-introduction.en.md) · 更新于 2026-12-01

## 1. LowPHP 是什么

LowPHP 是面向 Linux 的 PHP 常驻应用框架与运行时，集成 HTTP 服务、协程调度、数据库模型、模板引擎、上传处理及 SSE 实时推送。

核心采用 **PHP 8.6 NTS CLI + Io\Poll + Fiber + 多进程 worker + 本地 Go Core** 架构。PHP 负责路由、业务编排、数据访问和页面渲染；Go 负责站点管理、文件服务及可独立处理的计算任务。

这套设计让业务保持熟悉的 PHP 开发方式，同时获得常驻执行、协程 I/O、实时事件和多语言协作能力，适合 API 服务、管理系统、账户中心及实时业务平台。

## 2. 现代基线，轻装设计

LowPHP 从 PHP 8.6 的原生能力出发，围绕统一的运行环境设计事件循环、请求生命周期和业务接口。

明确的技术基线使架构选型更集中，部署和验证路径更清晰：

- **PHP 8.6 NTS CLI**：统一语言版本与运行模式。
- **原生 Poll 与 Fiber**：由框架管理事件等待、任务调度和协程生命周期。
- **PHP 本地数据库访问**：Model 直接使用 PDO 原生预处理和连接复用。
- **本地 Go 工具服务**：按任务特点处理文件、图像和文档。
- **APCu 内存模板缓存**：按站点配置保存编译代码与有效期。
- **稳定的业务接口**：控制器、Model、模板和工具围绕一致的调用方式协作。

PHP 专注业务，Poll/Fiber 管理等待，多进程利用多核，Go 承担独立工具任务，各层职责清楚、调用路径直接。

## 3. 架构与请求路径

```mermaid
flowchart TD
    Client[浏览器或 API 客户端] --> Nginx[Nginx：HTTPS、静态资源、反向代理]
    Nginx -->|HTTP over Unix Socket| Workers[PHP 8.6 NTS 常驻 workers]
    Manager[Go 启动器与站点管理器] -.管理.-> Runtime[PHP 站点主进程]
    Runtime -.fork、重载与回收.-> Workers
    Workers --> Loop[Io Poll + Fiber 调度器]
    Loop --> Business[控制器、Model、模板与业务逻辑]
    Business -->|同步 PDO、原生预处理| MySQL[(MySQL / MariaDB)]
    Business -->|协程网络 I/O| Redis[(Redis / PubSub)]
    Business -->|Unix Socket RPC| Core[Go Core 工具服务]
    Core --> Tools[文件、图像、HTML 净化、Excel、PDF、二维码]
    Business -->|事件流响应| SSE[SSE 客户端]
```

| 层次 | 职责 |
| --- | --- |
| Nginx | HTTPS、公开静态资源、反向代理及内部目录保护 |
| Go 启动器与管理器 | 站点发现、运行时启动、重载及文件归属处理 |
| PHP 站点主进程 | 创建和监管 PHP worker，管理进程退出与重载 |
| PHP worker | HTTP 请求、业务逻辑、Model、模板和协程调度 |
| Go Core | 文件操作、上传转换、HTML 净化和文档工具 |
| MySQL / MariaDB | 业务数据、原生预处理和事务 |
| Redis | 缓存、发布订阅与实时消息分发 |

动态请求从 Nginx 经 Unix Socket 直接进入 PHP HTTP 服务。数据库查询采用 PHP → PDO → MySQL 路径；工具调用采用 PHP → Unix Socket RPC → Go Core 路径。两类任务分别沿各自的执行链路完成。

## 4. PHP 8.6 的价值与 NTS 选型

### 原生事件等待与协程调度

PHP 8.6 提供 **Io\Poll** 事件多路复用接口，LowPHP 通过它等待网络读写事件，并恢复对应的 Fiber。

Poll 提供底层事件等待能力，Fiber 提供可挂起、可恢复的调用栈，LowPHP 在两者之上组织任务队列、定时等待、超时、取消和 Channel。进程信号通过 pcntl 与唤醒机制接入运行时。

三者分工明确：**Poll 关注就绪事件，Fiber 保存执行现场，LowPHP 决定任务何时继续。**

### 统一语言能力与缓存体系

LowPHP 将 PHP 8.6 的 Poll API，与 PHP 自 8.1 起提供的 Fiber、现代类型系统、异常机制和 OPcache 结合，形成统一的开发与运行基础。APCu 为模板编译代码及显式查询结果提供内存缓存。

| 技术选择 | 对业务的价值 |
| --- | --- |
| 原生 Io\Poll | 通过 PHP 原生接口组织网络事件等待 |
| 原生 Fiber | 用顺序代码表达协程任务与等待关系 |
| PHP 8.6 统一基线 | 集中维护、部署和回归验证 |
| OPcache 与 APCu | 复用字节码、模板编译代码和按需缓存的数据 |
| 类型与异常机制 | 明确输入、任务结果及错误传播方式 |

### PHP 8.6 NTS CLI 部署

**LowPHP 的运行规格为 PHP 8.6 NTS CLI。** 每个 worker 在单线程中调度 Fiber，多个 worker 共同利用多核 CPU。NTS 与这一进程模型直接匹配，版本与能力检查在启动阶段完成。

worker 数量默认综合 CPU 亲和性、cpuset 和 cgroup CPU 配额计算，也可通过 `LOWPHP_WORKERS` 设置。部署时结合内存、站点数量和数据库连接预算确定规模。

基础运行时使用 `pcntl`、`posix`、`sockets`，MySQL 使用 `pdo_mysql`，其他扩展按业务启用。CLI 的 APCu 缓存配置为 `apc.enabled=1` 和 `apc.enable_cli=1`。当前运行环境已在 WSL Debian 上完成验证。

## 5. 协程开发方式

业务通过全局 `go()` 创建任务，返回的 `LowphpTask` 提供 `join()`、超时及取消操作。`lowphp::` 提供参与调度的等待、文件、cURL 和子进程接口。

下面的代码可放在控制器方法中；命名空间文件顶部添加 `use lowphp;`：

```php
// 顺序等待两次，每次 200 ms。
$started = hrtime(true);
lowphp::sleep(0.2);
lowphp::sleep(0.2);
$sequentialMs = (hrtime(true) - $started) / 1_000_000;

// 先创建任务，再汇总结果，两个等待可以重叠。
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

这个示例展示等待重叠：顺序执行通常约 400 ms，协程执行通常约 200 ms，实际耗时包含任务调度和机器负载。

| 任务类型 | 执行方式 |
| --- | --- |
| HTTP Socket、框架 Redis、SSE、Go RPC | 由 Poll/Fiber 调度等待与恢复 |
| `lowphp::sleep()` / `usleep()` | 挂起当前任务，到期恢复 |
| `lowphp::file_put_contents()` 等文件接口 | Go 执行文件操作，PHP Fiber 等待结果 |
| `lowphp::curl_exec()` | 通过 cURL multi 组织请求与协作等待 |
| `lowphp::exec()` | 以参数数组启动子进程，协作等待输出与执行结果 |
| PDO MySQL、PDO SQLite | 同步执行，查询期间占用当前 worker |
| PHP 计算和原生同步调用 | 在当前 worker 顺序执行 |

协程负责重叠 I/O 等待，多进程负责多核执行，Go 工具负责适合独立封装的任务。业务可以据此安排查询、网络请求和计算工作。

子任务与所属请求共同管理生命周期：正常返回时汇总结果，提前结束时执行取消和清理。持久后台作业可接入独立任务系统。

## 6. 数据库与应用能力

### PDO 直连复用与原生预处理

Model 在 PHP 内完成 SQL 构造、参数绑定、查询、事务和结果处理。普通查询按站点、按 worker 复用 PDO 连接，由常驻对象持有连接。活动事务独占连接，事务间的查询和状态保持清晰归属。

查询支持 `?`、`:name` 及数组参数展开。条件值通过服务端预处理绑定，表名、字段和排序由服务端结构校验与业务白名单共同管理。

```php
$user = $this->M()
    ->table('user')
    ->where('id=:id AND status=?')
    ->bind(['id' => $id, 1])
    ->find();
```

PDO 采用同步执行模型，查询耗时直接计入所在 worker 的执行时间。短事务、合适索引和精简结果集有助于保持请求响应与 SSE 心跳及时。数据库连接按站点及 worker 管理，Redis 则采用适合协程访问和发布订阅的连接管理方式。

### 站点、模板与输入

| 能力 | 设计与用法 |
| --- | --- |
| 站点组织 | 数据库连接、模板配置、缓存键及 Redis 前缀按站点区分 |
| 模板引擎 | APCu 保存编译代码，按站点 `config.php` 设置有效期；按需编译路径在内存中完成 |
| 关联查询 | `linker()` 批量获取关联记录，按索引和关联数量选择查询方案 |
| 分页 | `page()` 保留页码接口，为适用的索引查询选择后端锚点和延迟取字段方案 |
| 输入接口 | `J()`、`P()`、`G()` 分别组织 JSON、表单和路径参数 |
| JSON | `enjson()` / `dejson()` 默认保留数字、布尔值、null 和字符串类型 |
| 富文本 | `$this->allow()->P()` / `J()` 使用 Go 白名单净化 HTML 正文片段 |
| Cookie | `$this->S()` / `$this->SD()` 提供框架管理的 Cookie 访问 |
| 请求生命周期 | 框架管理请求级输出、上下文、子任务以及 `exit` / `die` |

## 7. Go 工具与 SSE 实时业务

Go Core 通过本地 Unix Socket 提供工具服务。PHP 发起调用后，当前 Fiber 等待结果，worker 可以继续调度其他任务。

- **文件服务**：读写、追加、目录创建、重命名及文件信息查询，操作范围按站点根目录管理。
- **图片处理**：内容校验、缩放和 WebP 编码；GIF 保留动画，SVG 经受限栅格化后生成 WebP。
- **HTML 净化**：通过白名单策略处理业务接收的富文本。
- **文档与通用工具**：Excel、二维码、Sqids，以及由 Go 驱动 Chromium 的 PDF 生成。
- **任务资源管理**：按工具类型设置并发和资源额度，配合期限管理执行过程。

SSE 使用持续 HTTP 响应推送事件，Redis Pub/Sub 负责消息分发，共享订阅 Hub 负责向对应连接转发消息。运行时处理等待、心跳、断开清理和消息服务重连，适合设备状态、账户变化和业务进度通知。

## 8. 与 Swoole、Workerman 的架构特点对照

三者都能承载 PHP 常驻服务，各自在运行时集成、事件循环和应用组织上具有鲜明特点。下表中 Workerman 的协程接口以官方 5.1+ 文档为参考。

| 维度 | LowPHP | Swoole | Workerman |
| --- | --- | --- | --- |
| 定位 | PHP 8.6 应用框架、运行时与 Go 工具集成 | C/C++ 扩展提供的异步网络与协程运行时 | PHP 常驻网络服务框架 |
| 运行基线 | PHP 8.6 NTS CLI | 按扩展版本选择匹配的 PHP 环境 | 按框架版本和驱动选择 PHP 环境 |
| 事件循环 | 原生 Io\Poll 与自有 Fiber 调度器 | 扩展内的事件循环及调度器 | 可选择事件循环，Fiber 路径使用 Revolt，也可采用 Swoole/Swow 驱动 |
| 任务接口 | `go()` 创建可 join 的任务句柄 | 提供协程创建、调度及同步原语 | 提供统一 Coroutine API，支持 Fiber/Swoole/Swow |
| I/O 接入 | 通过框架协程接口明确接入调度 | 通过协程 API 和受支持 I/O 的 Runtime Hook 接入 | 按驱动选用协程接口及对应 I/O 能力 |
| MySQL | 同步 PDO、站点与 worker 内直连复用 | 可使用受支持的 Hook 或协程数据库方案 | 可结合业务选用同步或异步数据库组件 |
| 多核执行 | PHP 多进程 worker 与 Go 工具任务 | 多进程服务及任务机制 | 多进程 worker 与配套组件 |
| 应用组织 | 集成 Model、模板、输入、上传和 SSE | 可组合相应的上层应用框架 | 可组合 webman 等上层应用框架 |

LowPHP 的特点是以 PHP 8.6 为统一起点，把原生事件等待、业务框架与 Go 工具服务组织在一套架构中。Swoole 强调扩展级运行时集成与 I/O 协程化；Workerman 提供灵活的事件循环和组件组合方式。

选型可以围绕业务结构、部署偏好和团队维护方式展开。性能评价可统一查询、响应体、缓存状态、worker 数和连接设置，并结合吞吐量、P95/P99 延迟、错误率及资源占用共同分析。

## 9. 适用场景

LowPHP 适合以 PHP 编写业务、采用 Linux 常驻部署，并需要数据库访问、实时事件及文件工具的应用，例如：

- 管理后台、账户中心和多站点业务系统。
- 以短查询与缓存读取为主的 API 服务。
- 使用 SSE 推送设备状态、账户变化和任务进度的平台。
- 涉及图片上传、Excel、PDF 和二维码的业务流程。
- 希望统一管理 PHP 运行时与本地 Go 工具的团队。

从 PHP 8.6 原生能力出发，LowPHP 将业务表达、I/O 等待、多核执行和工具计算分别交给适合的层次，让架构保持直接，让业务开发保持熟悉。

## 参考资料

项目实现与用法：

- [PHP 运行时核心](master.php)
- [PHP PDO Model](docs/model-legacy-compatibility.md)
- [请求、模板、输入与协程接口](docs/request-compatibility.md)
- [协程 I/O 与上传处理](docs/async-io-uploads.md)
- [page() 分页优化](docs/page-pagination.md)
- [协程比较示例](examples/coroutines/coroutine.php)

外部技术资料，查阅于 2026-12-01：

- [PHP：I/O Polling](https://www.php.net/manual/en/book.io.php)
- [PHP：Fibers](https://www.php.net/manual/en/language.fibers.php)
- [Swoole：Runtime Hook](https://github.com/swoole/docs/blob/master/public/zh-cn/runtime.md)
- [Workerman：Coroutine](https://manual.workerman.net/doc/en/coroutine/coroutine.html)
