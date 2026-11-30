# LowPHP 介绍

> 保持熟悉的 PHP 业务开发方式，由常驻运行时、原生协程调度和本地 Go 工具承接底层能力。

[English](lowphp-introduction.en.md) · 更新于 2026-12-01

LowPHP 是面向 Linux 的 PHP 应用框架与常驻运行时，核心采用 **PHP 8.6 NTS CLI + Io\Poll + Fiber + 多进程 worker + 本地 Go Core** 架构，集成控制器、数据库访问、模板、上传和 SSE 实时推送。

它的核心设计原则是：**业务层开发方式与传统 PHP-FPM 框架应用基本一致，将框架底层与业务开发划分为不同的职责梯队。** PHP 表达业务逻辑，框架管理协作等待与请求生命周期，多进程提供并行处理能力，Go 提供本地工具与运行时管理能力。

## 1. 业务开发保持熟悉的工作方式

日常业务仍然围绕控制器、输入校验、Model 查询、模板渲染和 JSON 输出展开，开发习惯与传统 PHP-FPM 下的框架应用接近。开发者无需理解事件循环、Fiber 实现、worker 监管或 Unix socket 协议，就能完成这些功能。

控制器方法仍可使用熟悉的查询与响应流程。下面的 `$id` 代表已经校验的业务标识：

```php
$user = $this->M()
    ->table('user')
    ->where('id=:id AND status=?')
    ->bind(['id' => $id, 1])
    ->find();

echo enjson($user);
```

并发是按业务需要使用的工具，不是每个接口都必须学习的前置知识。常规 CRUD 不需要直接调用 `Fiber::suspend()`、编写 socket 轮询或构造 RPC 消息。业务代码按框架文档使用接口和经过适配的组件，等待、恢复与清理由底层团队负责。

这里的“接近传统 PHP-FPM”指开发流程和代码组织方式；已有第三方库的接入仍需核对其 I/O 行为及常驻进程中的状态管理。

## 2. 按职责划分开发梯队

LowPHP 将业务开发、框架运行时开发、部署运维划分为不同的职责梯队。团队可以由专人分别负责，小团队也可以由同一人承担多个角色，但各层的接口与责任应保持清楚。

| 职责梯队 | 负责内容 | 工作接口 |
| --- | --- | --- |
| 业务开发 | 路由、控制器、校验、权限、查询、模板及业务规则 | 框架 API、可复用服务和业务测试 |
| 框架与运行时开发 | Poll/Fiber 调度、请求上下文、连接归属、取消、worker 生命周期和 Go RPC | 稳定的业务接口与组件约定 |
| 部署与运维 | Nginx、进程、socket 权限、CPU/内存预算、监控及发布 | 配置、服务控制和运行指标 |

业务开发者新增接口时，无需重新设计调度器；底层开发者调整 I/O 实现时，无需改写业务规则；运维人员通过明确的进程和资源边界完成容量配置与观测。

业务侧需要遵守的约定保持简洁：正确使用请求级数据，使用受支持的 I/O 接口，控制事务范围，将长时间任务交给团队约定的作业接口。具体机制由对应梯队维护。

## 3. 整体架构与执行路径

```mermaid
flowchart TD
    Client[浏览器或 API 客户端] <-->|HTTPS 与 SSE| Nginx[Nginx]
    Nginx <-->|Unix socket 上的 HTTP| Workers[PHP 8.6 NTS workers]
    Manager[Go 启动器与站点管理器] -.管理.-> Supervisor[PHP 站点主进程]
    Supervisor -.创建与监管.-> Workers
    Workers --> Scheduler[Io Poll 与 Fiber 调度器]
    Scheduler --> App[控制器、Model、模板]
    App -->|同步 PDO| Database[(MySQL / MariaDB)]
    App <-->|协作 I/O 与 PubSub| Redis[(Redis)]
    App <-->|Unix socket RPC| Core[Go Core]
    Core --> Tools[文件、图像、HTML 与文档工具]
```

动态请求经 Nginx 直接进入 PHP HTTP 服务。数据库路径是 **PHP → PDO → 数据库**，工具调用路径是 **PHP → Unix socket RPC → Go Core**。Go 不位于每一次 SQL 查询的中间。

| 层次 | 主要职责 |
| --- | --- |
| Nginx | HTTPS、公开静态资源、反向代理和内部目录保护 |
| Go 启动器与 PHP 主进程 | 站点启动、worker 监管、重载与退出 |
| PHP worker | 请求处理、业务代码、数据库访问、模板及协作调度 |
| Go Core | 本地文件服务和可独立执行的工具任务 |
| 数据库与 Redis | 持久数据、缓存和消息分发 |

这套分工让进程承担多核执行，让协程重叠受支持的等待，让 Go 在 PHP worker 之外处理特定工具任务。

## 4. 将原生能力封装在普通业务接口之下

PHP 原生 polling API 用于等待流的就绪事件，Fiber 提供可挂起的调用栈。LowPHP 在这些基础能力之上组织任务调度、期限、取消和 Channel。[^php-io][^php-fibers]

每个 PHP worker 在单线程中调度 Fiber，多个 NTS worker 进程利用多核。Fiber 本身不会把阻塞操作自动变成异步 I/O，只有接入运行时调度约定的操作，才能在等待时让出执行机会。

### 为什么采用 NTS worker

PHP polling RFC 将 ZTS 信号处理列为引入 polling 的一个内部动机，这不代表用户态 polling API 只能在 ZTS 下使用。[^php-poll-rfc] LowPHP 在 NTS worker 中使用该 API，通过多个 PHP 进程和本地 Go 服务利用多核。

| LowPHP 的 NTS 选型 | 实际价值 |
| --- | --- |
| 每个 worker 只有一个 PHP 执行线程 | 与 Fiber 协作调度直接匹配，无需维护嵌入式 PHP 线程池 |
| 引擎全局状态直接访问 | 省去 ZTS 的线程局部全局访问路径，具体性能差异取决于构建和负载 |
| 固定 NTS 扩展 ABI | PHP 主程序与模块使用明确、一致的构建规格 |
| 进程化监管 | worker 重启、回收和资源核算具有清楚的进程边界 |

PHP 8.6 源码中，NTS 直接访问相关引擎全局变量，ZTS 使用线程局部访问宏。[^php-globals] 进程化监管属于 LowPHP 多进程模型的收益，不是 NTS 独占的能力；ZTS 同样可以采用多进程。

2026-12-01 的本地 PHP 8.6.0 CLI 能力测试显示：`PHP_ZTS=false`，可以创建后端为 `Epoll` 的 `Io\Poll\Context`，并成功收到流的可读事件。该结果验证了当前环境下的 NTS polling 路径，不是 NTS 与 ZTS 的性能对照测试。

PHP 8.6 也优化了 ZTS 的全局状态与线程局部访问。[^php86-zts] 因此，NTS 的价值应理解为与当前 worker 模型匹配，不能承诺任何应用都更快或总内存更低。多个进程需要分别预算内存，同步 PDO 仍然占用所在 worker；如果设计需要将 PHP 嵌入多线程宿主，或使用要求 ZTS 的扩展，则需要另一套构建与集成方案。

### 哪些操作参与协作等待

| 操作 | LowPHP 中的执行路径 |
| --- | --- |
| HTTP socket、框架 Redis、SSE 和 Go RPC | 通过运行时协作等待 |
| `lowphp::sleep()`、`lowphp::usleep()` | 挂起任务，定时条件满足后恢复 |
| `lowphp::curl_exec()` | 通过 cURL multi 协作等待 |
| 框架文件与工具接口 | Go 执行操作，调用方 Fiber 等待结果 |
| PDO 查询和普通阻塞调用 | 执行期间占用当前 PHP worker |
| PHP 计算 | 消耗当前 worker 的执行时间 |

LowPHP 的协程基础不依赖 Swoole，也不假设一个全局 Runtime Hook 能覆盖所有第三方代码。业务团队使用受支持的接口，底层团队维护适配器；PHP 本身及启用的扩展仍有各自的兼容性和资源要求。

以 Guzzle 为例，能否协作等待取决于实际 handler 及其与调度器的接入方式，不能仅凭包名或 Promise 接口判断。[^guzzle] 因此，引入新的重 I/O 组件属于集成工作；普通业务开发者使用适配完成后的服务接口即可。

当接口确实需要显式重叠等待时，可以创建任务后汇总结果：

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

两个等待可以重叠。示例用于说明调度行为，不代表吞吐量测试，也不代表 CPU 计算并行；命名空间控制器按项目要求引入 `lowphp`。

## 5. 同步 PDO：明确收益，也明确边界

Model 在 PHP 内完成 SQL 构造、参数绑定、原生预处理、事务和结果处理。常驻对象按站点及 worker 复用连接，活动事务需要独占其连接。

这样可以保留 PHP 开发者熟悉的数据库语义，并减少在业务执行链路中维护异步 MySQL 协议的复杂度。对应代价同样明确：**同步查询在返回之前会占用所在 PHP worker。**

如果一条查询耗时两秒，这次同步调用期间，同一 worker 内的其他 Fiber 无法继续被调度，包括该 worker 上的 SSE 心跳代码；其他 worker 仍可处理请求。增加 worker 能扩展处理容量，但不会让这条查询自动变成异步。

业务团队负责查询方式、索引、事务范围和结果集；底层与运维团队负责连接预算、超时、worker 规模及负载分离。报表或长查询可以交给专门的后台作业、独立进程组，既不应一概禁止，也不能认为放进协程就没有影响。

数据库容量需要覆盖所有站点、worker 及额外事务连接。增加 worker 数量时，应同时评估数据库压力。

## 6. Go Core：本地工具服务与资源边界

Go Core 通过本地 Unix socket 提供文件操作、图像处理、HTML 净化和文档工具，涵盖 WebP 转换、Excel、二维码、Sqids，以及由 Chromium 完成的 PDF 生成。

受支持的 RPC 调用使 PHP Fiber 协作等待，worker 可以继续调度其他就绪任务。工具计算和内存分配位于 PHP worker 之外，使工具服务具备独立的进程生命周期和监控边界。

进程边界本身不等于资源配额。PHP、Go 和 Chromium 仍共享主机资源；大数据传输可能产生序列化、复制和缓冲成本，一个过载的工具服务也可能影响多个调用方。工具并发、输入大小、排队和执行期限需要明确预算，部署层可通过 CPU、内存限制进一步约束资源。

业务开发者调用文件、图片或文档服务，底层与运维团队负责 RPC 接入、执行限制、失败处理和服务部署。

## 7. 集成业务能力，遵循常驻状态约定

| 业务能力 | 框架接口与组织方式 |
| --- | --- |
| 输入与 JSON | `J()`、`P()`、`G()`、`enjson()` 和 `dejson()` |
| 数据访问 | Model 查询、参数绑定、事务、`linker()` 和 `page()` |
| 模板与缓存 | APCu 编译模板缓存和显式数据缓存 |
| 文件与富文本 | 框架上传、文件接口及 Go HTML 净化 |
| Cookie | `$this->S()`、`$this->SD()` 管理的访问接口 |
| 实时响应 | SSE、Redis Pub/Sub 及共享订阅转发 |

框架提供请求上下文、输出处理和子任务生命周期管理。业务代码将用户数据保留在请求上下文中，避免写入跨请求存活的全局变量、静态属性或共享服务状态；可复用连接和缓存需要明确归属与键空间。

SSE 会直接暴露调度延迟。查询、阻塞依赖和长时间 PHP 计算，都可能延迟所在 worker 的心跳。推送连接与报表业务的时延要求不同时，可按部署方案放入不同站点或进程组；这种分离需要团队明确安排，不是自动获得的保证。

## 8. 与 Swoole、Workerman/webman、FrankenPHP 比较

这些项目覆盖的层次并不完全相同：LowPHP 集成应用框架、运行时和本地工具；Swoole 提供扩展级运行时；Workerman 是常驻网络框架，webman 提供其上的应用框架；FrankenPHP 是 PHP 应用服务器。以下比较聚焦架构和接入方式，不作为性能排名。

| 维度 | LowPHP | Swoole | Workerman / webman | FrankenPHP |
| --- | --- | --- | --- | --- |
| 应用模型 | 集成控制器、Model、模板和工具 | 在运行时之上选择应用层 | Workerman 运行时与 webman 业务约定 | 运行 PHP 应用，提供 classic 与可选 worker 模式 |
| 执行基础 | PHP 8.6 NTS CLI、多进程、原生 Poll/Fiber | C/C++ 扩展及其调度器 | 多进程，协程行为取决于驱动 | 嵌入式 PHP ZTS 执行线程 |
| 协作 I/O | 显式接入的框架接口 | 协程 API 及受支持 I/O 的 Runtime Hook | 取决于 Fiber、Swoole、Swow 驱动和组件 | worker 常驻本身不会让 PHP 调用自动协程化 |
| 同步数据库调用 | 占用当前 PHP worker | 取决于 Hook 支持和配置 | 取决于驱动与数据库组件 | 占用执行该调用的 PHP 线程 |
| 日常业务开发 | 熟悉的控制器、Model、模板流程 | 取决于选用的上层框架 | 熟悉的 webman 控制器与服务流程 | 现有框架约定及对应模式的集成 |
| 工具接入 | 通过 Unix socket RPC 调用本地 Go Core | 按项目选择应用或任务组件 | 按项目选择应用或 worker 组件 | Go 承载 PHP 服务器，工具由应用选择 |
| 运维关注点 | Nginx、PHP worker、Go 服务和资源预算 | 扩展兼容性与运行时配置 | worker、驱动及组件配置 | PHP 服务器线程池和 worker 生命周期 |

Swoole Runtime Hook 在协程环境中适配受支持的阻塞操作，不代表任意第三方库都无条件兼容。[^swoole] Workerman 协程接口支持 Fiber、Swoole、Swow，不同驱动具有不同 I/O 行为，Fiber 驱动不会自动接管 PHP 阻塞调用。[^workerman]

**FrankenPHP 中的 Go 与 LowPHP 的 Go Core 承担不同职责。** FrankenPHP 通过 CGO 嵌入 PHP，并使用 ZTS 执行线程；LowPHP 使用 NTS PHP CLI worker 和独立的本地 Go 工具服务。[^franken-internals] FrankenPHP classic 模式提供接近 PHP-FPM 的服务方式，worker 模式让应用在多个请求之间保持启动状态，需要相应的生命周期集成。[^franken-classic][^franken-worker]

无论采用哪种常驻 worker，实现常驻都不等于任意数据库或网络调用自动非阻塞。选型应结合所需应用框架、依赖行为、部署方式和运维要求。

## 9. 适用场景与验证方法

LowPHP 适合希望保持熟悉 PHP 开发方式，并使用集成常驻运行时的团队，典型场景包括后台系统、账户中心、多站点业务、短查询 API、SSE 通知及文件文档处理。

如果业务频繁执行慢 SQL、大量计算，或依赖许多尚未适配的阻塞组件，需要进行集成与容量设计，按负载选择独立作业进程、专用推送服务或其他运行组合。

业务团队验证业务正确性及组件约定，底层与运维团队在真实负载下检查吞吐量、P95/P99、错误率、worker 内存、查询耗时、SSE 心跳延迟、工具排队和数据库连接数。比较不同方案时，应统一查询、缓存状态、响应大小和资源限制。

## 10. 部署与分层协作

基础环境为 PHP 8.6 NTS CLI、所需 PHP 扩展、Nginx 和本地 Go 服务。worker 规模结合 CPU、内存、站点数和数据库连接容量设置，CLI 使用 APCu 时需要相应的 CLI 配置。

WNMP 的 lowphp 站点配置由 Nginx 处理公开静态文件，通过独立域名 Unix socket 转发业务路由，直接访问 `.php` 返回 403。部署流程由平台与运维梯队负责，业务团队围绕路由、数据和用户可见行为开展开发。

安装、站点创建、socket 权限和验收步骤见 [lowphp 部署说明](docs/lowphp.zh.md)。

## 技术参考

外部资料用于说明各项目自身的运行机制与 API；LowPHP 的架构与业务接口由本文说明。资料查阅日期：2026-12-01。

[^php-io]: [PHP：I/O Polling](https://www.php.net/manual/en/book.io.php)。
[^php-fibers]: [PHP：Fibers](https://www.php.net/manual/en/language.fibers.php)。
[^guzzle]: [Guzzle：Handlers and Middleware](https://docs.guzzlephp.org/en/stable/handlers-and-middleware.html)。
[^swoole]: [Swoole：Runtime Hook](https://github.com/swoole/docs/blob/main/public/zh-cn/runtime.md)。
[^workerman]: [Workerman：协程与驱动](https://manual.workerman.net/doc/en/coroutine/coroutine.html)。
[^franken-internals]: [FrankenPHP：内部架构](https://frankenphp.dev/docs/internals/)。
[^franken-classic]: [FrankenPHP：classic 模式](https://frankenphp.dev/docs/classic/)。
[^franken-worker]: [FrankenPHP：worker 模式](https://frankenphp.dev/docs/worker/)。
[^php-poll-rfc]: [PHP RFC：Polling API](https://wiki.php.net/rfc/poll_api)。
[^php-globals]: [PHP 8.6.0 源码：引擎全局访问宏](https://github.com/php/php-src/blob/php-8.6.0/Zend/zend_globals_macros.h)。
[^php86-zts]: [PHP 8.6.0 ChangeLog：ZTS 与 TSRM 优化](https://www.php.net/ChangeLog-8.php#PHP_8_6)。
