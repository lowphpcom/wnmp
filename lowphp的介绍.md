# LowPHP 介绍

> 保持熟悉的 PHP 业务开发方式，由常驻运行时、原生协程调度和本地 Go 工具承接底层能力。

[English](lowphp-introduction.en.md) · 更新于 2026-12-01

LowPHP 是面向 Linux 的 PHP 应用框架与常驻运行时，核心采用 **PHP 8.6 NTS CLI + Io\Poll + Fiber + 多进程 worker + 本地 Go Core** 架构，集成控制器、数据库访问、模板、上传和 SSE 实时推送。

它的核心设计原则是：**业务层开发方式与传统 PHP-FPM 框架应用基本一致，业务开发、框架底层和部署运维各有明确的职责梯队。** PHP 表达业务逻辑，框架管理协作等待与请求生命周期，多进程提供并行处理能力，Go 提供本地工具与运行时管理能力。

## 1. 业务开发保持熟悉的工作方式

日常业务围绕控制器、输入校验、Model 查询、模板渲染和 JSON 输出展开，沿用传统 PHP-FPM 框架应用的开发习惯。事件循环、Fiber、worker 监管和 Unix socket 服务由框架封装为业务接口，开发者直接使用这些接口完成功能。

控制器方法采用熟悉的查询与响应流程。下面的 `$id` 代表已经校验的业务标识：

```php
$user = $this->M()
    ->table('user')
    ->where('id=:id AND status=?')
    ->bind(['id' => $id, 1])
    ->find();

echo enjson($user);
```

业务代码通过文档化 API 和可复用组件完成常规 CRUD，并按接口特点选择显式并发来重叠等待。挂起、恢复、RPC 消息组织和清理由底层团队统一维护。

集成团队将第三方库整理为具有明确 I/O 行为和常驻状态归属的可复用服务，业务团队通过稳定接口调用这些能力。

## 2. 按职责划分开发梯队

LowPHP 将业务开发、框架运行时开发、部署运维划分为三个职责梯队。团队按项目规模安排专人负责或组合角色，每个梯队都有明确的接口和责任。

| 职责梯队 | 负责内容 | 工作接口 |
| --- | --- | --- |
| 业务开发 | 路由、控制器、校验、权限、查询、模板及业务规则 | 框架 API、可复用服务和业务测试 |
| 框架与运行时开发 | Poll/Fiber 调度、请求上下文、连接归属、取消、worker 生命周期和 Go RPC | 稳定的业务接口与组件约定 |
| 部署与运维 | Nginx、进程、socket 权限、CPU/内存预算、监控及发布 | 配置、服务控制和运行指标 |

业务开发者通过现有服务新增接口，底层开发者在服务接口之下迭代调度和 I/O 实现，运维人员通过进程与资源配置完成容量管理和运行观测。

业务侧约定包括请求级数据、受支持的 I/O 接口、集中的事务范围和指定的作业服务，具体实现由对应梯队维护。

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

动态请求经 Nginx 直接进入 PHP HTTP 服务。数据库路径为 **PHP → PDO → 数据库**，由 PHP 管理连接和结果；工具路径为 **PHP → Unix socket RPC → Go Core**，由 Go 执行选定的本地工具。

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

每个 PHP worker 在单线程中调度 Fiber，多个 NTS worker 进程利用多核。运行时适配器在受支持的 I/O 等待期间挂起任务，事件就绪后恢复；同步调用按 worker 的执行流程完成。

### 为什么采用 NTS worker

**LowPHP 选用 NTS 的核心依据，是每个 PHP worker 在单线程中执行业务，并通过 Poll/Fiber 调度任务。** 多核处理由多个 PHP worker 进程与独立 Go 服务承担，Nginx 通过 Unix socket 转发业务请求。

Unix socket 描述进程之间的数据交换路径，NTS/ZTS 描述 PHP 内部的线程安全构建方式，两种构建均可配合这种通信方式。LowPHP 将单线程 PHP worker、协作调度与进程级并行组合起来，以 NTS 作为匹配该执行模型的统一运行规格。

PHP polling RFC 涵盖流就绪事件和内部信号处理等用例。[^php-poll-rfc] LowPHP 在 NTS worker 中运行 polling API，将协作调度与多个 PHP 进程、本地 Go 服务结合起来。

| LowPHP 的 NTS 选型 | 实际价值 |
| --- | --- |
| 每个 worker 一个 PHP 执行线程 | 与 Fiber 的单线程协作调度模型直接匹配 |
| 引擎全局状态直接访问 | 使用直接访问 PHP 引擎状态的执行路径 |
| 固定 NTS 扩展 ABI | PHP 主程序与模块使用明确、一致的构建规格 |
| 进程化监管 | worker 重启、回收和资源核算具有清楚的进程边界 |

PHP 8.6 为 NTS 提供直接的引擎全局访问，为 ZTS 提供线程局部访问宏。[^php-globals] LowPHP 将 NTS 构建与进程化监管结合，使 worker 重启、回收和资源核算具有明确的进程归属。

2026-12-01 的本地 PHP 8.6.0 CLI 能力测试显示：`PHP_ZTS=0`，可以创建后端为 `Epoll` 的 `Io\Poll\Context`，并成功收到流的可读事件，验证了当前环境下的 NTS polling 路径。

PHP 8.6 提供经过优化的 ZTS 全局状态与线程局部访问。[^php86-zts] LowPHP 以 NTS 作为单线程 worker 的统一构建规格，PHP 主程序与扩展保持一致的 ABI。运维团队按 worker 分配内存和数据库容量，并以真实负载下的吞吐量、时延和总内存记录评估部署效果。多线程 PHP 宿主及 ZTS 扩展采用对应的线程安全构建。

### 哪些操作参与协作等待

| 操作 | LowPHP 中的执行路径 |
| --- | --- |
| HTTP socket、框架 Redis、SSE 和 Go RPC | 通过运行时协作等待 |
| `lowphp::sleep()`、`lowphp::usleep()` | 挂起任务，定时条件满足后恢复 |
| `lowphp::curl_exec()` | 通过 cURL multi 协作等待 |
| 框架文件与工具接口 | Go 执行操作，调用方 Fiber 等待结果 |
| PDO 查询和原生同步调用 | 在当前 PHP worker 内执行至调用返回 |
| PHP 计算 | 消耗当前 worker 的执行时间 |

LowPHP 以 PHP 原生 Poll 和 Fiber 构建协程基础。业务团队使用框架接口，底层团队维护调度适配器，PHP 及其扩展按 PHP 8.6 NTS 部署规格完成选型与验证。

集成团队为第三方库选择 I/O 适配器并接入调度器。Guzzle 的集成围绕 handler 及其请求执行流程展开。[^guzzle] 业务开发者通过适配后的服务接口复用 HTTP 能力。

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

两个等待通过调度器重叠执行，`join()` 汇总结果；PHP worker 进程承担业务负载的多核执行。命名空间控制器按项目约定引入 `lowphp`。

## 5. PDO 直连、短查询规范与结果缓存

Model 在 PHP 内完成 SQL 构造、参数绑定、原生预处理、事务和结果处理。常驻对象按站点及 worker 复用连接，活动事务在其生命周期内独占连接。

传统网页与 API 业务通常以数据库返回的结果集作为下一步处理的输入：读取数据、判断结果、执行规则、组织响应。同步 PDO 和协程数据库接口均可表达这一熟悉的业务顺序。

**结果集依赖描述业务流程，数据库客户端决定查询等待期间的 worker 调度方式。** 协程数据库客户端在等待期间可以调度其他就绪任务。[^workerman] LowPHP 的同步 PDO 在当前 worker 内执行至调用返回，随后该 worker 继续处理就绪的 Fiber 和 SSE 心跳；其他 worker 并行服务请求。

**LowPHP 将熟悉的 PDO 语义、常驻连接复用、短查询规范与运行期执行预算组合起来。** 业务团队交付合理的 SQL、匹配的索引、集中的事务和适当的结果集，底层与运维团队配置查询预算及 worker 资源，共同落实接口响应目标。

### 将短查询作为业务交付标准

网页系统与交互式 API 按接口响应预算设定查询时延目标，业务团队通过以下实践落实这些目标：

| 交付项 | 业务开发实践 |
| --- | --- |
| 查询设计 | 使用准确的业务条件、参数绑定、按需字段和列表分页 |
| 索引设计 | 围绕筛选、关联、排序和查询选择性匹配数据访问路径 |
| 执行计划 | 使用 `EXPLAIN` 检查索引访问、预估扫描规模和关联顺序[^mysql-explain] |
| 事务范围 | 将业务操作所需的读取与写入组织为集中的事务 |
| 性能验收 | 使用具有代表性的数据规模和并发量记录查询耗时与数据库访问情况 |

SQL 质量和索引设计由此成为业务开发与验收的明确组成部分，Model 和连接复用层为这些查询提供统一的执行路径。

### 查询时限与 worker 容量

当前 PDO 连接实现读取以秒为单位的 `query_timeout`，默认值为 **8 秒**，并按数据库类型配置会话级语句执行预算：

| 数据库 | 会话设置 | 单位与适用范围 |
| --- | --- | --- |
| MariaDB | `max_statement_time` | 秒，按 MariaDB 支持的语句执行规则应用[^mariadb-timeout] |
| MySQL | `MAX_EXECUTION_TIME` | 毫秒，应用于普通 SQL 执行中的只读 `SELECT`[^mysql-timeout] |

数据库按各自文档约定的中止检查点应用执行预算。部署配置按连接建立、锁等待、驱动网络读写三个环节分别选择并设置对应时限。

LowPHP 在发起 PDO 调用前检查任务 deadline，调用返回后再次校验。返回后的 deadline 超时路径会关闭连接并抛出 `LowphpTimeout`，数据库语句超时也映射为 `LowphpTimeout`。这些检查与数据库端的执行预算配合工作。

运维团队协同配置入口并发、worker 数量、数据库连接和查询预算。SSE 推送连接与报表作业可采用专用站点或进程组，按各自响应目标设置资源；运行验收联合观察 worker 占用、查询耗时、排队和心跳时序。

### 通过 `->cache()` 扩展查询结果复用能力

Model 提供 `->cache()` 链式中间方法，用于查询结果缓存。默认有效期为 1 秒，传入参数可指定秒数。下面的查询将结果复用周期设为 30 秒：

```php
$user = $this->M()
    ->table('user')
    ->where('id=:id AND status=?')
    ->bind(['id' => $id, 1])
    ->cache(30)
    ->find();
```

普通读取在缓存有效期内通过 APCu 复用结果，减少重复数据库工作，为热点数据提供高并发读取能力。事务读取与 `FOR UPDATE` 查询沿数据库执行路径完成，业务团队按数据更新频率和实时性要求设置缓存周期与刷新策略。

首次读取、有效期结束后的回源以及实时数据查询，均通过底层 SQL 与索引计划访问数据。业务验收同时记录这些数据库路径，以及缓存命中时的吞吐量和时延，使数据库查询与缓存结果都具有清楚的性能目标。

**SQL 与索引建立查询质量，连接复用简化执行准备，`->cache()` 扩展热点结果的复用能力。** LowPHP 将这三项职责清晰地组织在业务开发模型中。

业务团队负责 SQL、索引、事务范围、结果集和缓存策略，底层与运维团队配置连接预算、超时、worker 数量及负载分组。报表与长查询进入指定作业服务或进程组，连接总量按站点、worker 和事务活动协同规划。

## 6. Go Core：本地工具与资源配置

Go Core 通过本地 Unix socket 提供文件操作、图像处理、HTML 净化和文档工具，涵盖 WebP 转换、Excel、二维码、Sqids，以及由 Chromium 完成的 PDF 生成。

受支持的 RPC 调用使 PHP Fiber 协作等待，worker 可以继续调度其他就绪任务。工具计算和内存分配位于 PHP worker 之外，使工具服务具备独立的进程生命周期和监控边界。

运维团队为 PHP、Go 和 Chromium 分配 CPU 与内存预算，将 RPC 数据大小、序列化、缓冲、排队和执行期限纳入工具服务配置，通过进程级指标协调工具并发、资源使用与业务需求。

业务开发者调用文件、图片或文档服务，底层与运维团队负责 RPC 接入、执行配置、结果处理和服务部署。

## 7. 集成业务能力，遵循常驻状态约定

| 业务能力 | 框架接口与组织方式 |
| --- | --- |
| 输入与 JSON | `J()`、`P()`、`G()`、`enjson()` 和 `dejson()` |
| 数据访问 | Model 查询、参数绑定、事务、`linker()` 和 `page()` |
| 模板与缓存 | APCu 编译模板缓存和显式数据缓存 |
| 文件与富文本 | 框架上传、文件接口及 Go HTML 净化 |
| Cookie | `$this->S()`、`$this->SD()` 管理的访问接口 |
| 实时响应 | SSE、Redis Pub/Sub 及共享订阅转发 |

框架提供请求上下文、输出处理和子任务生命周期管理。用户数据随请求生命周期组织，常驻服务、连接和缓存具有明确归属、站点键空间和保留设置。

SSE 心跳按 worker 的调度流程执行，运维团队联合观察查询耗时、任务执行时间和心跳时序。推送连接与报表作业可以配置专用站点或进程组，各组按响应目标设置资源。

## 8. 与 Swoole、Workerman/webman、FrankenPHP 比较

各项目具有清楚的集成定位：LowPHP 集成应用框架、运行时和本地工具，Swoole 提供扩展级运行时，Workerman 提供常驻网络框架并由 webman 组织业务约定，FrankenPHP 提供 PHP 应用服务器。下表从执行模型、业务接口和部署方式梳理各自特点。

| 维度 | LowPHP | Swoole | Workerman / webman | FrankenPHP |
| --- | --- | --- | --- | --- |
| 应用模型 | 集成控制器、Model、模板和工具 | 在运行时之上选择应用层 | Workerman 运行时与 webman 业务约定 | 运行 PHP 应用，提供 classic 与可选 worker 模式 |
| 执行基础 | PHP 8.6 NTS CLI、多进程、原生 Poll/Fiber | C/C++ 扩展及其调度器 | 多进程与可选的 Fiber、Swoole、Swow 驱动 | 嵌入式 PHP ZTS 执行线程 |
| I/O 接入 | 连接调度器的框架接口 | 协程 API 和受支持的 Runtime Hook | 选定的协程驱动与配套 I/O 组件 | PHP 扩展与应用选定的客户端 |
| 数据库执行 | worker 内 PDO 查询与站点连接复用 | 协程数据库驱动与受支持的 Runtime Hook | 与驱动配套的数据库组件 | PHP 执行线程处理数据库调用 |
| 日常业务开发 | 熟悉的控制器、Model、模板流程 | 基于 Swoole API 的应用框架 | 熟悉的 webman 控制器与服务流程 | 现有框架约定及对应模式的集成 |
| 工具接入 | 通过 Unix socket RPC 调用本地 Go Core | 按项目选择应用或任务组件 | 按项目选择应用或 worker 组件 | Go 承载 PHP 服务器，工具由应用选择 |
| 运维关注点 | Nginx、PHP worker、Go 服务和资源预算 | 扩展兼容性与运行时配置 | worker、驱动及组件配置 | PHP 服务器线程池和 worker 生命周期 |

Swoole Runtime Hook 将受支持的 I/O 操作接入其协程环境。[^swoole] Workerman 提供 Fiber、Swoole、Swow 驱动，应用为选定驱动配置配套的 I/O 组件和协程接口。[^workerman]

**Go 的集成方式与各项目的执行模型相配合。** FrankenPHP 通过 CGO 嵌入 PHP，并使用 ZTS 执行线程；LowPHP 将 NTS PHP CLI worker 与独立的本地 Go 工具服务组合。[^franken-internals] FrankenPHP classic 模式提供接近 PHP-FPM 的服务方式，worker 模式通过生命周期接口让应用在请求之间保持启动状态。[^franken-classic][^franken-worker]

运行时选型围绕应用框架、组件接口、进程或线程模型及运维目标展开，每种部署通过相应配置组织请求生命周期和 I/O 执行路径。

## 9. 适用场景与验证方法

LowPHP 适合希望保持熟悉 PHP 开发方式，并使用集成常驻运行时的团队，典型场景包括后台系统、账户中心、多站点业务、短查询 API、SSE 通知及文件文档处理。

报表型业务配置专用作业进程，计算型工具使用对应的服务执行池，推送应用按响应目标配置进程组；集成团队将业务依赖整理为可复用的应用服务。

业务团队验证业务行为与组件约定，底层与运维团队在真实负载下观测吞吐量、P95/P99、错误率、worker 内存、查询耗时、SSE 心跳时序、工具排队和数据库连接数。方案比较采用统一的查询、缓存状态、响应大小和资源设置。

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
[^mysql-explain]: [MySQL 8.4 手册：使用 EXPLAIN 检查查询执行计划](https://dev.mysql.com/doc/refman/8.4/en/using-explain.html)。
[^mysql-timeout]: [MySQL 8.4 手册：max_execution_time](https://dev.mysql.com/doc/refman/8.4/en/server-system-variables.html#sysvar_max_execution_time)。
[^mariadb-timeout]: [MariaDB：语句执行时间预算](https://mariadb.com/docs/server/ha-and-performance/optimization-and-tuning/query-optimizations/aborting-statements)。
