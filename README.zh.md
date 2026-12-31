# 🌀 WNMP 一键安装包-完整教程见官网[wnmp.org](https://wnmp.org/zh.html)
**Windows11(WSL)+Linux(Debian,Ubuntu) · Nginx · Mariadb(Mroonga) · PHP · WebDAV · 内核调优**

![License](https://img.shields.io/badge/License-GPLv3-blue.svg)
![Platform](https://img.shields.io/badge/Platform-Debian%2012%2F13%20%7C%20Ubuntu%2022--25-green.svg)
![Build](https://img.shields.io/badge/Installer-一键安装-orange.svg)

## Debian 13 · Linux 内核紧急安全更新

[DSA-6739-1](https://security-tracker.debian.org/tracker/DSA-6739-1) · Debian 13（trixie）已在 `6.12.123-1` 中修复多项内核漏洞。请尽快升级到该版本或更新版本。

使用 `linux-image-cloud-amd64` 的云主机请在维护窗口重启，再运行 `uname -r`，确认当前内核为 `6.12.123+deb13-cloud-amd64` 或更新版本。

## 已默认支持Let's Encrypt IP证书保护

在 `wnmp ssl` 中选择 **7）强制重新签发 IP 证书**，或运行 `wnmp ssl force-ip`，支持首次申请失败、尚无已部署证书时重新申请。也可用 `wnmp ssl force-ip 你的公网IPv4` 直接指定地址，请将 `你的公网IPv4` 替换为服务器实际使用的公网 IPv4。

首次安装 Nginx 和 IP 证书重签统一按以下顺序识别地址：本机网卡上的公网 IPv4 → 绕过代理查询外网 IP API → 探测失败后直接提示手动输入。识别成功后仍可手动覆盖，输入 `n` 可跳过。需要无交互指定地址时，可使用 `WNMP_PUBLIC_IP=你的公网IPv4 wnmp install nginx`。

内网/NAT 服务器需要将公网 TCP 80 端口转发到本机，供 Let's Encrypt 完成 HTTP 验证。重签成功后会安装并校验 ECC 证书、启用 Nginx 默认站点 HTTPS，并安装每日续签任务。签发或部署失败时恢复原证书和配置，并尝试恢复原本运行中的 Nginx 服务。证书检测、每日续签和 IP 重签会自动清理旧探测失败遗留的 `unknown_ecc`、`unknown` 无效记录，并显示清理结果。

## wnmp.org一键web环境安装包，已得到mroonga搜索引擎官方认可，已在官方页面得到友情链接。
https://mroonga.org/users/


> 轻量 · 稳定 · 可复制  
> 一条命令在Windows11(WSL)+Linux(Debian,Ubuntu)安装 Nginx + PHP + MariaDB（内置 Mroonga 搜索引擎）+ WebDAV，自动完成内核/网络调优与 SSL 证书配置。

---

## WNMP：

## 1、Windows11(WSL)+Nginx+Mariadb(Mroonga)+PHP
(Windows11-WSL运行的Linux子系统部署，不是exe环境包)
## 2、(Linux)WebDav+Nginx+Mariadb(Mroonga)+PHP

## WNMP 的核心目标
WNMP 并不是“把 Nginx + PHP + MariaDB 打成容器”，而是为了在干净的系统环境下，一键完成 宿主级性能调优与安全基线配置（内核网络参数、ulimit 限制、SSH 密钥配置、编译优化等）。

## 为什么不适配 Docker
这些宿主级能力在容器内往往不可控，或需要 --privileged 等高权限运行，反而削弱了容器的隔离初衷。

## 推荐部署方式
因此，WNMP 推荐在 KVM 虚拟机、云服务器，或 Proxmox (PVE) 中开设的 KVM 虚拟系统上使用，以充分发挥其性能调优与系统优化的优势。

> **紧急 Linux 内核安全更新：CVE-2026-98432（CVSS 9.8 / Critical）**
>
> 该漏洞影响多个 Linux 内核分支。请立即为所有 Linux 服务器安装发行版提供的最新安全更新，包括 WNMP 官方中继服务器；自建中继服务器请管理员立即更新。Debian/Ubuntu 系列以 root 执行：
>
> ```sh
> apt-get update && apt-get full-upgrade -y && reboot
> ```
>
> 重启后使用 `uname -r` 检查当前运行内核。上游修复版本包括 5.10.272、5.15.223、6.1.190、6.6.159、6.12.113、6.18.56、7.2.10 及 7.3-rc7。发行版可能以不同版本号回补补丁，请遵循对应安全公告并确认更新已安装。远程服务器重启前请确认有可用的控制台或恢复方式。

<p style="color:#DC2626;"><strong>重要：站点目录权限说明</strong></p>
<p style="color:#DC2626;">NGINX 和 PHP-FPM 默认以 <code>www:www</code> 用户及用户组运行。如果站点目录属于其他用户或用户组，可能导致 PHP 执行、缓存、上传或其他站点操作失败。</p>
<p style="color:#DC2626;">创建或迁移站点后，请将下面命令中的 <code>站点目录</code> 替换为实际目录名，然后执行：</p>
<pre style="color:#DC2626;">chown -R www:www /home/wwwroot/站点目录</pre>
<p style="color:#DC2626;">执行前请确认路径无误。必须完成权限组切换，网站才能正常运行。</p>

## lowphp 部署支持 — WNMP v1.81

PHP 8.6 安装和更新现显示 `php8.6 (lowphp)`。新建虚拟主机在输入域名和站点目录后，新增 **1）PHP-FPM**（默认）、**2）lowphp** 菜单。PHP-FPM 加载 `enable-php.conf`；lowphp 只加载 `lowphp.conf`，自动生成主域名独立上游，转发到 `/home/lowphp/runtime/socks/<主域名>.sock`。HTTP、证书签发成功的 HTTPS，以及签发失败回退 HTTP 均遵循所选模式。

LowPHP 默认将 `/sse` 和 `/sse/…` 转发到 `/home/lowphp/runtime/sse/<主域名>.sock`，别名共用主域名的套接字。SSE 关闭代理缓冲、缓存和 gzip，两次读取之间的超时为 75 秒。请在 LowPHP 运行端启用该站点的事件服务，确保 Nginx 用户能连接套接字，并在空闲时以小于 75 秒的间隔发送心跳。缺少 SSE 套接字时，流请求会返回 502。

脚本只升级已知的原版 `lowphp.conf`，保留自定义文件和符号链接。已有自定义配置请核对 SSE 路由。新建站点默认同源。首页优先返回 `/index.html`，文件不存在时转到 `/home/main/index`。

`/low`、`/runtime` 的目录禁止访问规则放在运行模式处理规则之前。Nginx 备份保留 `lowphp.conf`。只要已有 `/home/passwd/.default`，Nginx 安装/更新及 phpMyAdmin 设置就直接复用，不再询问密码或覆盖文件；没有该文件且安装了 phpMyAdmin 时仍须设置密码。Nginx 默认版本为 **1.31.11**。

生成配置、socket 权限及升级步骤见 [lowphp 部署说明](docs/lowphp.zh.md)。WNMP 负责准备 PHP 和 Nginx 接入；lowphp 应用需要另行部署并启动。

## SSH 与 Nginx Basic Auth 防护

新安装时自动配置 Fail2ban。已有服务器请先运行 `wnmp update`，再运行 `wnmp fail2ban`（菜单 16）。WNMP 会备份并更新能识别的 WebDAV 和 phpMyAdmin 配置，检查 Nginx 和 Fail2ban 配置后再重载。请根据提示检查跳过的自定义配置和符号链接。

Nginx 延迟 2 秒返回 Basic Auth 的 401 响应。`wnmp-nginx-auth` 只累计两个入口的用户名不存在和密码错误，浏览器首次弹出登录框不计数。同一 IP 在 10 分钟内累计失败 5 次，首次封禁 1 小时，重复违规最长封禁 7 天。认证日志 `/var/log/wnmp/nginx_auth_error.log` 按天轮转，保留 7 份。

直连时，防火墙会阻止该 IP 访问本机所有站点的 TCP 80 和 443 端口。Nginx 还会在 WebDAV 路径以及托管 phpMyAdmin 的默认站点和域名虚拟主机上检查访客 IP。使用 Cloudflare 时，可用 `wnmp cf` 维护可信代理网段。启用封禁前请确认日志记录的是真实访客 IP，以免误封代理节点。

WNMP 只为域名站点已有的标准 `/phpmyadmin/` 认证块补齐防护，保留站点目录和密码文件。其他站点不会新增入口。已安装初版 v1.80 的用户，可在下载源同步后执行 `wnmp update force` 获取修订版，再运行 `wnmp fail2ban`。

同版本修复还更新了 `wnmp vhost`。新建站点时，无论先输入裸域名还是 www 域名，HTTP 转 HTTPS 都不会重复添加 www。已有站点的跳转规则保持不变。

运行 `wnmp status` 可查看两项防护状态。手动解封时，请将示例地址换成实际被封禁的 IP。

```sh
fail2ban-client status wnmp-nginx-auth
fail2ban-client set wnmp-nginx-auth unbanip 192.0.2.10
```

## 更新记录

v1.81 2026-12-29 MariaDB 安全更新。全新安装和 `wnmp update mariadb` 的默认版本改为 10.11.20、11.4.14、11.8.10 和 12.3.4，修复 [DSA-6735-1](https://security-tracker.debian.org/tracker/DSA-6735-1) 列出的 13 个漏洞。已有服务器请先运行 `wnmp update` 更新脚本，确认备份可用后，在维护窗口运行 `wnmp update mariadb`，选择当前系列并按回车接受默认版本。升级期间数据库会暂停服务。 [MariaDB 官方安全修复清单](https://mariadb.com/docs/server/security/cve/community-server)

v1.80 2026-12-21 Fail2ban 在 SSH 防护的基础上新增 WebDAV 和 phpMyAdmin 防护。同一 IP 在 10 分钟内输错用户名或密码共 5 次，首次封禁 1 小时，重复违规最长封禁 7 天。LowPHP 的 `/sse` 事件流改用站点独立套接字，新建 LowPHP 站点默认仅允许同源访问。已有服务器请先执行 `wnmp update`，再执行 `wnmp fail2ban`，最后用 `wnmp status` 查看两项防护状态。

v1.79 2026-12-19 acme.sh 证书签发与续签更新。域名、反向代理、IP 短期证书和旧站点补签统一使用 `ec-384`。新建站点签发失败时跳过安装，继续提供 HTTP 服务。已有用户请运行 `wnmp update`。已启用自动续签的服务器还需运行 `wnmp ssl rewrite`，刷新每日续签脚本。

证书管理菜单和命令行均支持域名重签（`wnmp ssl force example.com`）及 IP 重签（`wnmp ssl force-ip`）。已有域名证书沿用原来的 DNS 或 Webroot 验证设置。acme.sh 3.1.9 续签时会将普通 P-256 密钥升级为 P-384，显式指定保留密钥长度或使用自备 CSR 的证书除外。 [Let’s Encrypt 官方建议](https://letsencrypt.org/2026/12/03/crypto-algorithms/)

v1.78 2026-12-17 PHP 安全更新。全新安装、单独安装 PHP 和 `wnmp update php` 的默认版本已更新为 PHP 8.2.37、8.3.38、8.4.29、8.5.14 和 8.6.1。已有用户请先运行 `wnmp update` 更新脚本，再运行 `wnmp update php`，按回车升级到当前 PHP 分支的安全版本。完成后用 `php -v` 核验。 [PHP 官方公告](https://www.php.net/archive/2026.php#2026-12-17-1)

v1.77 2026-12-10 Nginx 安全更新。全新安装、单独安装 Nginx 和 `wnmp update nginx` 现默认使用 Nginx 1.31.11。Nginx 于 2026-12-09 发布该主线版本，修复 6 个安全问题，涉及请求体处理（CVE-2026-137663）、TLS 1.3 长连接（CVE-2026-141128）、`underscores_in_headers`（CVE-2026-141132）、`$document_root` 内存泄露（CVE-2026-141133）、HTTP/3 结合 OCSP 使用（CVE-2026-141135）及 MP4 处理（CVE-2026-141138）。该版本还修复了 HTTP/2 流量控制问题，并包含解析器和 HTTP/3 的修复与改进。已有用户先执行 `wnmp update`，再执行 `wnmp update nginx`，回车选择 1.31.11，完成后用 `nginx -v` 核验。 [Nginx 官方更新说明](https://nginx.org/en/CHANGES)

v1.76 2026-12-09 菜单 11 新增选项 4「升级 Mroonga 到最新版」（`wnmp update mroonga`）。每次运行都从上游下载并编译最新版 Groonga 和 Mroonga，无需输入版本号。停库前仅备份 Mroonga 表的结构和数据，备份保存在 `/home/wnmp-backups/mroonga/<时间戳>/tables.sql.gz`。脚本先重装 Groonga，再重装 Mroonga，随后启动原有 MariaDB 并核验实际加载的版本。安装或核验失败时，脚本会尝试还原升级前的引擎文件并启动 MariaDB。

v1.75 2026-12-01 预备 lowphp 架构部署：PHP 8.6 安装/更新标识改为 php8.6 (lowphp)，新建虚拟主机新增 PHP-FPM/lowphp 菜单，HTTP/HTTPS 均按选择自动注入独立域名 Unix socket 上游及 lowphp.conf，lowphp 站点不加载 enable-php.conf。在运行模式处理规则前保护 /low 和 /runtime。Nginx 备份保留 lowphp.conf，已有 /home/passwd/.default 时直接复用，不再提示密码或覆盖文件。Nginx 继续使用当前最新主线版本 1.31.10。中英文脚本及说明文档同步更新为 v1.75。

v1.74 2026-11-24 Nginx 安全更新：中英文脚本的全量/独立安装和 wnmp update nginx 默认版本统一更新为 1.31.10。该版本于 2026-11-23 发布，修复 TLS 1.3 启用 ssl_early_data 时 CPU 过度消耗漏洞（CVE-2026-132779），并修复与 SSL 后端建立连接时可能持续占用 CPU 的问题。稳定分支对应修复版本为 1.30.8，可在升级提示中手动输入。已有用户先执行 wnmp update，再执行 wnmp update nginx，回车接受 1.31.10，完成后使用 nginx -v 核验；仅更新脚本不会自动升级已安装的 Nginx。源码缓存仍使用带版本号文件名，PHP 默认版本、扩展选择及安全源码固定提交保持不变。中英文脚本、README、官网页面及版本元数据统一更新为 v1.74。

v1.73 2026-11-19 新增 PHP 8.6.0 正式版的全量/独立安装、组件升级及 PHP/FPM 配置分支，PHP 8.2–8.5 默认版本继续为 8.2.36、8.3.37、8.4.28、8.5.13。PHP 8.6 下的 6 次 Swoole 构建实测全部失败（v6.1.4、v6.2.6 完整/最小配置、v6.3.0-rc1、master 完整/最小配置），菜单标为 php8.6(没有swoole)，跳过 Swoole/liburing，并清理恢复配置中的 Swoole 加载指令。PHP 8.6 使用内置 OPcache。Redis 6.3.0、APCu 5.1.28 同样编译失败，PHP 8.6 改用已实测、固定提交并校验 SHA256 的上游开发快照：Redis 5b60b125aba3、APCu fb2c942552a3；inotify 3.0.1 稳定版通过。隔离 PHP-FPM/FastCGI、APCu 读写和 inotify 监听实测通过。已有用户先执行 wnmp update，再执行 wnmp update php；旧系列切换时输入 8.6.0，已安装 8.6 则可直接回车。依赖 Swoole 的应用请保留 PHP 8.2–8.5。中英文脚本、README、官网页面及版本元数据同步为 v1.73。

v1.72 2026-11-19 PHP 安全更新：全量安装、独立 PHP 安装及 wnmp update php 的四个系列默认版本统一更新为 PHP 8.5.13、8.4.28、8.3.37、8.2.36，均为 PHP 官方于 2026-11-19 发布的安全版本。修复包括 PHP-FPM 请求走私（CVE-2026-129289）、PHP-FPM epoll 释放后使用导致的本地提权（CVE-2026-129291），以及时区缓存释放后使用导致的远程代码执行（CVE-2026-129496）；完整修复清单及受影响分支请查阅 PHP 官方 ChangeLog。已有用户请先执行 wnmp update，再执行 wnmp update php，回车接受当前已安装 PHP 系列对应的默认安全补丁版本，完成后使用 php -v 核验。仅更新 WNMP 脚本不会自动升级已安装的 PHP。PHP 支持范围仍为 8.2–8.5。中英文脚本、README、官网版本标识、下载示例及版本元数据同步更新为 v1.72。

PHP 官方更新说明：https://www.php.net/ChangeLog-8.php

v1.71 2026-11-19 紧急 Nginx 安全更新：全量安装、独立安装及 wnmp update nginx 的默认 Nginx 版本统一升级为 1.31.9。Nginx 官方于 2026-11-18 发布 1.31.9，修复 try_files/alias 缓冲区溢出（CVE-2026-125283）、HTTP/2 流控制窗口溢出（CVE-2026-123007）、HTTP/2 和 HTTP/3 释放后使用（CVE-2026-123633、CVE-2026-121810）、resolver 释放后使用（CVE-2026-123634）、邮件代理释放后使用（CVE-2026-113425）、stream 客户端证书校验问题（CVE-2026-120967）、PROXY 协议 v2 崩溃（CVE-2026-120993）、stream ssl_preread 安全限制绕过（CVE-2026-123640）及 TLS 请求体读取死循环（CVE-2026-118899）。同时拒绝缺少冒号的请求头及分块请求体中过多的框架开销。Nginx 与 PHP 的下载、缓存判断和解压统一使用带目标版本号的源码包文件名，例如 nginx-1.31.9.tar.gz 和 php-8.5.12.tar.gz。安装时仅复用目标版本对应的压缩包，不再读取旧的 nginx.tar.gz、php.tar.gz；源码目录及后续编译、安装和配置流程沿用原逻辑。已有用户请先运行 wnmp update，再运行 wnmp update nginx 并接受默认版本 1.31.9，完成后使用 nginx -v 核验；仅更新 WNMP 脚本不会自动升级已安装的 Nginx。中英文脚本版本、说明文档、官网页面及版本元数据同步更新为 v1.71。

官方更新说明: https://nginx.org/en/CHANGES

v1.70 2026-11-06 SSL 管理新增第 7 项及 wnmp ssl force-ip [IPv4]，支持强制重签 IP 证书，也支持首次申请失败、尚无证书时重新申请。首次安装 Nginx 与 IP 重签统一优先读取本机网卡公网 IPv4，再绕过代理查询外网 IP API；探测失败后直接提示输入公网 IPv4。识别结果可手动覆盖，命令行参数或 WNMP_PUBLIC_IP 可显式指定 NAT 映射地址。校验并拒绝无效、内网及保留地址，避免将 unknown 用于证书申请。签发明确使用 ECC 和 Let's Encrypt shortlived 短效证书配置。恢复成功后校验证书有效期、IP 和私钥匹配，启用 Nginx 默认站点 HTTPS，记录当前 IP 并安装每日续签任务。签发、部署或 Nginx 配置检查失败时恢复原文件并尝试恢复原服务；Nginx 启动失败也会尝试回滚。每日续签支持恢复缺失的 IP 证书，并跳过非当前 IP 的旧记录。证书检测、每日续签及 IP 重签自动清理名称恰为 unknown_ecc、unknown 的无效 ACME 记录并报告清理结果。内网/NAT 服务器仍需保证公网 TCP 80 端口能访问本机。域名证书签发流程保持不变。同步中英文脚本、说明文档、本地官网页面及版本元数据。

v1.69 2026-10-23 菜单 11 组件更新新增 MariaDB 升级和降级（wnmp update mariadb）。全新安装与更新统一提供 MariaDB 10.11、11.4、11.8、12.3，默认完整版本分别为 10.11.19、11.4.13、11.8.9、12.3.3。超出 Mroonga 兼容系列、版本号不完整或与所选系列不一致、源码包无效时友好提示并中止；MariaDB 12.3 要求 Mroonga 16.12 或更新版本，并检查 Mroonga 源码包缓存。更新使用现有本地管理凭据，不再要求输入 root 密码；停库前编译并核验目标版本，在 /home/wnmp-backups/mariadb/ 保留全库 SQL、程序、配置及停库后的数据目录备份。恢复期间暂停数据库访问，使用目标版本初始化的系统表，自动恢复业务数据库、存储过程、事件、触发器、账户、角色和权限，失败时尝试恢复旧版本。自定义时区表、复制配置和第三方插件/UDF 等额外系统元数据需要单独迁移；Mroonga 会自动重编译。菜单 20 新增修改 root 密码（wnmp mysqlpass），隐藏输入并二次确认，保留本地 socket 认证；全新安装仍要求设置 root 密码。同步中英文脚本及文档。

v1.68 2026-10-22 Nginx 全新安装和 wnmp update nginx 的默认版本更新为 1.31.8。完善全新安装及备份恢复后的 PHP 安全配置：memory_limit = -1、post_max_size = 32M，单文件上传上限为 16M，保留已有更小限制。仅 PHP 8.5 设置 fatal_error_backtraces = 0。保留已有会话参数及其他自定义配置，仅幂等补齐缺失的 session.upload_progress.enabled = 0 和 session.use_strict_mode = 1。PHP-FPM 在管理层强制应用内存、POST 限制及 PHP 8.5 回溯设置，组件升级后检查 worker 重启状态。生成的 Nginx 默认站点、HTTP/HTTPS 站点及反向代理配置统一使用 client_max_body_size 32M。新 PHP 模板移除已弃用的会话 ID 调整及 E_STRICT 默认配置。这些措施作为升级到已修复 PHP 版本的补充。

v1.67 2026-10-21 更新 PHP 版本至 8.5.12、8.4.27、8.3.36 和 8.2.35。这些 PHP 紧急安全更新修复了两个可能导致未经身份验证的远程代码执行的严重漏洞，强烈建议所有 PHP 用户立即更新。

v1.66 2026-10-14 nginx-1.31.7 主线版本已发布， 修复了使用别名重写时的缓冲区溢出漏洞（CVE-2026-15176），以及变量字符串表达式评估时缓冲区溢出漏洞 （CVE-2026-93479）、HTTP/3 中的请求体注入漏洞（CVE-2026-95101）、使用 TLS 会话工单密钥轮换时的会话伪造漏洞（CVE-2026-97629），以及使用ngx_http_ssi_module配合 AIO 时的“释放后使用”漏洞（CVE-2026-97205）。

v1.65 2026-10-01 修复开启站点公开目录时，Nginx 主配置缺少 `$dl_site_root` 映射而导致配置检查失败的问题。新安装会在内网和公网 Nginx 配置模板中写入该映射，已有安装在启用公开目录时也会自动、幂等补齐。

v1.64 2026-09-27  PHP版本更新8.5.11,8.4.26,8.3.35,8.2.34。

v1.63 2026-09-22 新增时间管理菜单，提供系统时间同步和时区设置。时间同步会安装并启用 `systemd-timesyncd` 后开启 NTP；时区设置默认 `Asia/Shanghai`，并支持输入其他 IANA 时区。

v1.62 2026-09-21 加固 PHP 和 Nginx 组件升级流程。现在会先确认远端资源返回 HTTP 200，完整下载并验证 `tar.gz` 压缩包可读取，然后才允许清理旧 PHP 或 Nginx 更新工作目录。输入 PHP `8.5` 等不存在的版本号时会友好提示并保留已安装组件；下载、解压、配置、编译、安装及安装后检查失败时会正确返回错误，不再误报升级完成。

v1.61 2026-09-18 更新生成的 Nginx `block.conf` 安全规则。默认规则现在统一拦截异常双斜杠请求、敏感文件和目录、备份及数据库文件、PHPUnit 和 storage 路径、常见 WebShell 入口、目录遍历和编码后的目录遍历请求，并关闭被拦截请求的访问日志。

v1.60 2026-09-18 新增 phpMyAdmin 独立安装和删除命令，并在正常安装时增加是否安装 phpMyAdmin 的选择。仅在安装 phpMyAdmin，或升级 Nginx 时检测到已有 phpMyAdmin 的情况下提示访问密码；MariaDB root 密码与 phpMyAdmin 访问密码分开设置。组件删除菜单和 `wnmp remove` 也支持清理 phpMyAdmin。

v1.59 2026-09-15 nginx-1.31.6 主线版已发布，修复了 使用 ngx_http_v3_module 时 出现的缓冲区溢出漏洞 (CVE-2026-90439)。

v1.58 2026-09-14：创建虚拟主机时支持可选自定义 /home/wwwroot 下的站点目录名；仅在明确选择开启 WebDAV 时注入配置；修复已失效隧道IP。

v1.57 2026-09-13：新增 ACME DNS API 交互配置菜单，支持 Cloudflare、DNSPod、ClouDNS、GoDaddy、AWS、阿里云、Linode、FreeDNS、HE.net、NameSilo、DigitalOcean 和 Name.com。

v1.56 2026-09-05: 更新 nginx-1.31.5 主线版本已发布，具有控制 API、谓词位置和 ngx_http_json_module 模块。

v1.55 2026-09-02 更新内置 PHP 版本至 PHP 8.5.10 和 PHP 8.4.25。

v1.54 2026-08-27 修复精简系统写入 PATH 配置时可能导致安装退出的问题；新增 Nginx、PHP、MariaDB 独立安装，并收纳组件删除/升级菜单。反向代理现可通过 Webroot HTTP-01 申请 SSL 证书，已部署证书会纳入 SSL 管理和续签。

v1.53 2026-08-24 nginx 默认版本升级到 nginx-1.31.4。

v1.52 2026-08-06 新增 SSL 证书管理和 Nginx 反向代理管理菜单。SSL 工具会扫描 /usr/local/nginx/ssl 下已部署的全部证书，支持续签检测和单域名强制重新签发；反向代理支持新增、修改、删除和列表操作。代理配置会透传任意静态资源，并将上游跳转地址和 Cookie 域重写为对外域名，用户访问时保持代理域名不变。

v1.51 2026-08-01 PHP版本更新8.5.9,8.4.24,8.3.33,8.2.33.并修复已失效的SSH隧道代理服务器.

v1.50 2026-07-25 新增 wnmp 一级交互菜单；新增 wnmp fail2ban 独立安装配置 fail2ban（含默认配置修改：allowipv6 = auto，以及 sshd jail 的 backend = systemd）；新增 wnmp update 通过 https://www.wnmp.org/version.json 升级 WNMP 脚本本体（支持中英文 notes）。完整安装也可执行 wnmp install

v1.49 2026-07-15 NGINX 稳定版 nginx-1.30.4 和主线版 nginx-1.31.3 已发布。这些版本修复了以下漏洞：使用带有正则表达式的 map 指令时的缓冲区溢出漏洞 (CVE-2026-42533)、使用 ngx_http_slice_module 时的内存泄露漏洞 (CVE-2026-60005) 以及使用 ngx_http_ssi_module 时的释放后使用 (use-after-free) 漏洞 (CVE-2026-56434)

v1.48 2026-07-03 PHP版本更新8.5.8,8.4.23,8.3.32,8.2.32

v1.47 2026-06-17 nginx 1.30.3 稳定版和 nginx 1.31.2 主线版本已发布，修复了 ngx_http_proxy_v2_module 和 ngx_http_grpc_module 中的 缓冲区溢出漏洞 (CVE-2026-42055)，以及 ngx_http_charset_module 中的缓冲区读取漏洞 (CVE-2026-48142)。此外， nginx 1.31.2 还修复了 ngx_http_v3_module 中的释放后使用 漏洞 (CVE-2026-42530)。

v1.46 2026-06-07 PHP版本更新8.5.7,8.4.22。

v1.45 2026-05-22 默认 Nginx 版本更新为 nginx-1.31.1。根据 Nginx 官方发布说明，nginx-1.30.2 稳定版和 nginx-1.31.1 主线版已发布，修复了 ngx_http_rewrite_module 中的缓冲区溢出漏洞 (CVE-2026-9256)。`wnmp update nginx` 在不输入目标版本号时也默认使用 nginx-1.31.1。单独安装或更新 Nginx 时，会先要求设置 phpMyAdmin 访问密码，默认账号仍为 `wnmp`，不再使用 `needpasswd` 作为默认密码。

v1.44 2026-05-20 新增 `wnmp vhost del`，输入域名后删除对应虚拟主机。删除前可选择备份 Nginx 配置、SSL 文件和站点数据到 `/home/wnmp_site_back/<域名>`，随后删除 `/usr/local/nginx/vhost`、`/usr/local/nginx/ssl`、`/home/wwwroot` 下对应内容并重启 Nginx。同时优化 `wnmp status` 的服务检测方式，使其更准确匹配 systemd 已加载服务。

v1.43 2026-05-16 新增 `wnmp update nginx` 和 `wnmp update php`，支持单独升级 Nginx 与 PHP。升级命令会先备份现有配置，安装所需编译依赖，按提示输入目标版本后重新编译对应组件，重启相关服务，并在完成后自动清理临时代理隧道设置。

v1.42 2026-05-13 nginx-1.30.1 稳定版和 nginx-1.31.0 主线版已发布，修复了 ngx_http_proxy_module 中的 HTTP/2 请求注入漏洞 (CVE-2026-42926)、 ngx_http_rewrite_module 中的 缓冲区溢出漏洞 (CVE-2026-42945)、 ngx_http_scgi_module 和 ngx_http_uwsgi_module 中的缓冲区 读取漏洞 (CVE-2026-42946)、ngx_http_charset_module 中的缓冲区读取漏洞 (CVE-2026-42934)、 HTTP/3 中的地址欺骗漏洞(CVE-2026-40460) 以及 OCSP 请求解析器中的释放后使用漏洞 (CVE-2026-40701)。此外，nginx-1.31.0 主线版本支持 HTTP 转发代理。 同时更新php到最新版本8.5.6，8.4.21，8.3.21，8.2.21

v1.41 修复webdav单独启动功能

v1.40 NGINX升级到1.30.0版本，PHP 8.5.5，PHP 8.4.20,默认开启ssl隧道选择，脚本执行最后自动清理隧道代理设置！

v1.39 http3 恢复为可选配置，在网络丢包情况下不能利用linux内核bbr拥塞算法，导致静态资源请求卡顿。如需开启请取消站点nginx配置文件注释！

v1.38 NGINX默认使用v1.29.5版本，修复已知漏洞并启用h3协议。如果存在防火墙，请注意开放udp协议下443端口才能正常启用http3!

v1.37 新增 `wnmp cf` 可独立安装nginx日志获取真实cloudflare CDN代理后的客户端真实IP，并部署自动更新CF官方IP列表定时任务

v1.36 提供nginx 开放目录纯净下载站点UI支持，它不是额外程序，而是nginx autoindex 的UI 增强，只需要执行 `wnmp vhost` 是否公开目录选择[yes] 就可以体验。演示：[bb.wnmp.org](https://bb.wnmp.org)

v1.35 新增 block.conf 默认屏蔽僵尸网络扫描常见漏洞程序请求，让nginx日志更干净。加入NGINX全局变量，其他脚本程序可正常检查到NGINX环境！

v1.34 新增 `wnmp sslcheck`,`wnmp ssltest` 自定义的sslcheck cron任务替换acme.sh默认cron任务，为域名和IP短效证书启用智能证书续期功能。acme官方续签脚本无法识别IP证书6天有效期，并无法自动重启nginx，导致IP证书续签失败

v1.33 加入 `wnmp devssl` 自签证书，适合Win11-WSL子系统本地开发环境走HTTPS请求

v1.28 加入全局变量 `wnmp` 所有指令在任意目录可执行

v1.26 php开启fileinfo,soap,sodium内置组件支持

v1.21 优化中国大陆网络下载软件安装包网络不稳定掉线问题

v1.20 所有软件下载到/root/sourcewnmp目录，覆盖安装检测存在软件压缩包直接解压安装，不再重新下载

v1.16 PHP官方已停止维护pecl扩展安装器，改用pie扩展安装器安装C语言扩展。pie完整扩展列表：https://packagist.org/extensions

v1.15 取消default函数，已默认申请Let's Encrypt IP证书保护，并生成NGINX BASIC AUTH 加固保护；可直接https://[ip]/phpmyadmin 访问数据库

v1.13 进一步优化内核参数提高系统并发能力

v1.12 新增Mariadb 11.8.5 支持，优化my.cnf 更合理的默认配置

v1.10 修改sshkey代码逻辑，重复申请ssh密钥只允许最新公钥密钥对有效，旧公钥备份保存

v1.09 删除默认站点.pem文件，避免误会。默认站点正式申请证书后才会生成.pem证书文件

v1.05 覆盖安装或执行 `wnmp remariadb` 先全库备份在：/home/all_databases_backup_[time].sql.gz

v1.04 纯网盘站点屏蔽.php文件,防止被下载源代码

v1.03 优化Nginx参数以加速SSL证书验证

v1.02 加入--pcntl扩展，兼容workerman

v1.01 支持swoole最新版本 例如6.2.0-dev 安装部署在PHP8.5，官网和pecl还不支持部署在php8.5,但wnmp支持





## 🚀 概述

**WNMP** 通过一条命令安装 Nginx、PHP、MariaDB，集成 `acme.sh` 自动申请证书，配置 WebDAV、开启 BBR/FQ、关闭 THP，为中小网站、边缘节点、私有化项目提供开箱即用的生产环境。

---

## ✨ 核心特性

- **即装即用的 Web 运行环境**  
  编译安装 Nginx 1.31.11（含 dav-ext/http2/stream 模块），支持 PHP 8.2–8.6（PHP 8.6 没有 Swoole）与 MariaDB 10.6 / 10.11 / 11.8。

- **内核 / 网络调优**  
  启用 BBR/FQ，优化 `somaxconn` 与文件句柄，关闭 THP，自动写入 sysctl 与 limits。

- **证书自动化**  
  使用 acme.sh 申请 `ec-384` 证书。已配置的 DNS 服务可用时使用 DNS 验证，否则使用 Webroot 验证。

- **多站点与 WebDAV 支持**  
  一键创建虚拟主机，内置 phpMyAdmin 保护与 WebDAV 账号管理，每个域名独立密码文件 `/home/passwd/`。

- **可维护的目录结构**
  ```
  /usr/local/nginx
  /usr/local/php
  /home/wwwroot
  ```

- **安全默认值**
  禁用隐蔽目录与危险后缀，合理的超时与缓存配置，关闭不必要的 PHP 选项。

---

## ⚙️ 安装方法

```bash
cd /root && apt update && apt install -y curl
curl -fL https://wnmp.org/zh/wnmp.sh -o wnmp.sh
chmod +x wnmp.sh
bash wnmp.sh
```

```bash
cd /root && apt update && apt install -y curl
curl -fL https://raw.githubusercontent.com/lowphpcom/wnmp/main/zh/wnmp.sh -o wnmp.sh
chmod +x wnmp.sh
bash wnmp.sh
```

请在完全干净的系统中使用root账号执行。  
脚本协议：**GPLv3**。

---

## 💡 常用命令-下载执行过bash wnmp.sh 以下指令可在任意目录执行

| 功能 | 命令 |
|------|------|
| 正常安装 | `wnmp` |
| 独立安装 | `wnmp install nginx` / `wnmp install php` / `wnmp install mariadb` / `wnmp install phpmyadmin` |
| 查看状态 | `wnmp status` |
| SSH 与 Nginx Basic Auth 防护 | `wnmp fail2ban` |
| SSH 密钥登录 | `wnmp sshkey` |
| 添加 WebDAV 账号 | `wnmp webdav` |
| 创建虚拟主机（含证书） | `wnmp vhost` |
| 仅执行内核/网络调优 | `wnmp tool` # 验证指令： ulimit -n && ulimit -u && sysctl --system |
| 重启所有服务 | `wnmp restart` |
| 升级 Nginx | `wnmp update nginx` # 下一步输入目标 Nginx 版本号；已安装 phpMyAdmin 时会要求输入访问密码 |
| 升级 PHP | `wnmp update php` # 下一步输入目标 PHP 版本号 |
| 升级或降级 MariaDB | `wnmp update mariadb` # 全库备份后自动恢复数据、账户和权限 |
| 单独升级 Mroonga | 菜单 11 → 4，或 `wnmp update mroonga` |
| 修改 MariaDB root 密码 | 菜单 20 或 `wnmp mysqlpass` # 隐藏输入并二次确认，保留本地 socket 认证 |
| 清理 | `wnmp remove` / `wnmp renginx` / `wnmp rephp` / `wnmp remariadb` / `wnmp rephpmyadmin` |
| SSL续签 | `wnmp sshcheck` / `wnmp sshtest` |
---

MariaDB 全新安装和菜单 11 的组件更新统一提供 10.11、11.4、11.8、12.3，默认完整版本分别为 10.11.20、11.4.14、11.8.10、12.3.4。先选择系列，再输入完整版本号或回车使用默认值。超出当前 Mroonga 兼容系列时会提示并退出；12.3 要求 Mroonga 16.12 或更新版本，脚本会检查源码包缓存。

全新安装要求设置 root 密码。更新使用现有本地管理凭据，不再要求输入密码；凭据不可用或备份失败时中止。更新前保存全库 SQL、程序、配置和停库后的数据目录，备份位于 `/home/wnmp-backups/mariadb/`。目标版本重新初始化系统表，再自动导入业务数据库、存储过程、事件、账户、角色和权限；恢复期间暂停数据库访问，失败时尝试恢复旧版本。跨版本降级遇到目标版本不支持的 SQL 或配置时会触发恢复，不直接复用新版数据文件。

`mysql` 中额外定制的系统元数据（如时区表、复制配置或第三方插件/UDF）保留在完整备份中，需要单独迁移；Mroonga 会自动重新编译安装。

单独升级 Mroonga 时，WNMP 每次从上游下载最新版 Groonga 和 Mroonga 源码，无需输入版本号。编译完成后，脚本仅导出 Mroonga 表的结构和数据，备份位于 `/home/wnmp-backups/mroonga/<时间戳>/tables.sql.gz`。随后暂停 MariaDB 服务，依次重装 Groonga 和 Mroonga，再启动原有的 MariaDB 并核验已加载的版本。

## 🌐 可选页脚标识

```html
<small>本服务器由 <a href="https://wnmp.org" target="_blank" rel="noopener">wnmp.org</a> 一键包构建</small>
```
---
是否支持一键生成SSH登录密钥？
可以的。执行wnmp sshkey

=====================================================================

⚠️ 强提醒：在你确认【已把私钥保存到你自己的电脑】之前

⚠️ 请不要断开当前 SSH 会话，否则你将无法再次登录服务器！

=====================================================================

保存私钥到本地电脑，可以使用SSH客户端载入密钥免密码登录

配置密钥登录后，服务器将禁止一切账号密码登录
---

## ❓ 为什么 WNMP 不提供面板？
**因为最安全的服务器，是没有面板的那一台。**

面板类软件（例如 BT 宝塔）以图形化方式管理服务器，虽然方便，但同时也带来了：
- 🔓 开放额外端口（如 8888），扩大攻击面；
- ⚠️ 保留 SSH 密码登录，增加暴力破解风险；
- 🧩 长期常驻的面板守护进程，可能被提权或注入；
- 🔄 自动更新与插件系统，降低可审计性。

而 **WNMP 的设计理念完全不同**：

- ✅ **默认启用 SSH 密钥登录**（最安全的登录方式）；  
- ✅ **不开放任何 Web 面板端口**，部署完成后几乎零常驻进程；  
- ✅ **系统配置完全透明，可脚本化、可版本化、可审计**；  
- ✅ **追求宿主级性能与安全基线**，而非图形界面的便利。

WNMP 的目标不是“替代宝塔”，而是提供一份**面向工程师的纯净环境模板**——  
**命令行即控制面板，安全性与可控性永远优先。**
> 面板适合入门者；WNMP 属于工程师。
---




## Win系统如何安装使用WNMP？

确认你是win11系统。首先需要安装wsl子系统

Win+R 组合键打开运行输入框，输入cmd # 键盘组合键shift+ctrl+enter 进入管理员模式控制台。

wsl -l -o # 查看是否能读取远程系统列表，如果能正常读取，表示wsl正常

`wsl --install debian` # 或者 `wsl --install debian --web-download` # (开始安装debian13子系统，第一次执行命令会要求重启电脑，或提示未开启CPU虚拟化支持等，请根据提示操作)

正常安装后会要求配置一个普通账号+密码，配置成功后直接：exit 退出子系统


`wsl -d debian -u root` # 以root账号身份登录debian系统

以Debian13为例，中国大陆需要切换系统更新源
```bash
cp /etc/apt/sources.list /etc/apt/sources.list.bak
cat > /etc/apt/sources.list << EOF
deb http://mirrors.aliyun.com/debian/ trixie main contrib non-free non-free-firmware
deb http://mirrors.aliyun.com/debian/ trixie-updates main contrib non-free non-free-firmware
deb http://mirrors.aliyun.com/debian-security/ trixie-security main contrib non-free non-free-firmware
deb http://mirrors.aliyun.com/debian/ trixie-backports main contrib non-free non-free-firmware
EOF
```

```bash
mv /etc/apt/sources.list.d/0000debian.sources \
   /etc/apt/sources.list.d/0000debian.sources.disabled
```

```bash
cd /root && apt update && apt install -y curl
curl -fL https://wnmp.org/zh/wnmp.sh -o wnmp.sh
chmod +x wnmp.sh
bash wnmp.sh
```

```bash
cd /root && apt update && apt install -y curl
curl -fL https://raw.githubusercontent.com/lowphpcom/wnmp/main/zh/wnmp.sh -o wnmp.sh
chmod +x wnmp.sh
bash wnmp.sh
```

按 Win + R 打开运行窗口，输入 shell:startup 回车，进入开机启动目录

新建一个wsl.vbs文件并写入内容：
```bash
Set ws = CreateObject("Wscript.Shell")
ws.run "wsl -d debian", 0
' (ws.run "wsl -d ubuntu", 0)
```
初始化完成后，子系统已安装SSH服务端，根据提示重启电脑后，你可以像正常服务器VPS一样用SSH客户端登录你的wsl debian 子系统

登录地址:127.0.0.1 端口:22

更多wsl命令：在windows cmd环境下，非子系统shell控制台

`wsl -l -v` # 查看已安装系统列表

`wsl --shutdown` # 停止子系统

`wsl --unregister debian` # 卸载子系统

如需要局域网访问子系统，打开`C:\Users\[username]`目录 # 请用windows登录的真实账号名代替[username]

新建一个.wslconfig文件并写入内容：
```bash
[wsl2]
networkingMode=Mirrored
dnsTunneling=true
firewall=true
autoProxy=true
[experimental]
hostAddressLoopback=true
```
在管理员权限 PowerShell 窗口中运行以下命令,以配置 Hyper-V 防火墙 设置以允许入站连接：

`Set-NetFirewallHyperVVMSetting -Name '{40E0AC32-46A5-438A-A0B2-2B479E8F2E90}' -DefaultInboundAction Allow`

再次重启电脑。现在你可以登录与你本机win系统相同局域网IP地址登录子系统。请在cmd命令控制台输入ipconfig 查看你的本机局域网IP

重启电脑后，用ssh客户端工具进入子系统直接执行 wnmp 开始部署web环境

---

## 关于 WSL 性能低下的错误言论解释

**WNMP 推荐生产环境优先使用原生 Linux；需要在 Windows 中运行时，推荐使用 WSL 2，并将网站源码和数据库存放在 Linux 内部的文件系统中。** 选择合适的运行环境与存储位置，比仅凭“Windows”或“虚拟机”的印象判断性能更有意义。

### 1. 为什么优先选择 Linux？

Linux 是主流 Web 服务器平台，Nginx、PHP、MariaDB 以及 WNMP 提供的 Mroonga 全文搜索引擎，在这一生态中有成熟的部署、扩展与维护方案。各组件对 Windows 的支持程度并不相同，提供 Windows 可执行文件，也不代表功能与并发能力完全一致。例如，[Nginx 官方明确说明](https://nginx.org/en/docs/windows.html)其 Windows 版本仍属于 beta，不应期待与 Unix 版本相同的高性能和扩展能力。因此，追求高并发和更直接的系统调优时，WNMP 首选原生 Linux；实际性能仍应结合业务负载测试。

### 2. Windows Server 与授权成本

这里所说的“Windows 服务器”，指运行 Windows Server 服务端版本的服务器。与 Linux 相比，Windows Server 通常涉及额外的商业授权费用，云服务商也可能将授权费包含在实例价格中。请使用合法授权；未授权使用可能违反微软许可条款和服务商规定，并面临停用风险，具体处理取决于服务商政策。启用 WSL 并不会免除 Windows 本身的授权要求。

### 3. WSL 2 的性能关键在于文件放在哪里

WSL 2 基于 Hyper-V 虚拟化技术，在轻量级虚拟机中运行真正的 Linux 内核。它与 Windows 之间的文件互访，是为了方便协作；通过 `/mnt/c`、`/mnt/d` 访问 Windows 盘符时，文件操作会跨越两套文件系统。频繁读取源码、小文件或数据库时，这种跨系统访问可能成为性能瓶颈，不能据此断言 WSL 2 本身不适合高并发。

**正确做法是将站点部署在 WSL 2 内部的 Linux 文件系统中，例如 WNMP 默认的 `/home/wwwroot`，数据库也应使用 Linux 内部的数据目录。** 不要将 `/mnt/d/网站目录` 这类 Windows 挂载路径作为追求高性能时的默认存储位置。即使 WSL 2 的虚拟磁盘文件实际保存在 Windows 的 D 盘，只要应用访问的是虚拟磁盘内部的 Linux 文件系统，也不同于通过 `/mnt/d` 读写 Windows 文件。[微软官方同样建议](https://learn.microsoft.com/zh-cn/windows/wsl/filesystems)：使用 Linux 工具时，将项目文件保存在 Linux 文件系统中，以获得更好的性能。

### 4. 通过 SSH 像管理 Linux 服务器一样使用

按照上一项安装教程完成 WNMP 的 WSL 初始化与 SSH 配置后，即可通过 SSH 客户端登录子系统，在 Linux 内部部署源码、安装组件和管理服务，使用习惯与远程 Linux 服务器一致。SSH 提供的是管理入口；Linux 运行环境由 WSL 2 提供，文件系统性能取决于数据存储位置，启用 SSH 本身不会提升磁盘性能。

### 5. 区分系统版本，并持续维护更新

Windows 提供 WSL 功能，不代表所有版本都支持相同能力。Windows 10 的部分版本支持 WSL 2；Windows Server 2019 提供 WSL 1，不支持 WSL 2。建议使用仍在支持周期内的 Windows 11，或已更新且支持 WSL 2 的 Windows Server 2022 / 2025，并确认硬件虚拟化可用；若 Windows 本身运行在云主机或虚拟机中，还需确认平台支持嵌套虚拟化。具体安装条件见[微软的 Windows Server 安装说明](https://learn.microsoft.com/zh-cn/windows/wsl/install-on-server)。

请正常维护 Windows、WSL、Linux 发行版和各组件的安全更新，不建议使用会禁用必要组件或长期屏蔽安全更新的精简系统。WSL 自身也在持续更新，可通过 `wsl --update` 更新；生产环境应结合维护窗口验证后升级。

### 6. 本机、局域网和公网如何访问？

在服务已启动、监听地址正确、对应端口无冲突且本机转发正常的情况下，Windows 本机通常可通过 `127.0.0.1:服务端口` 访问 WSL 服务，例如 SSH 使用 `127.0.0.1:22`。这属于对应端口的访问转发，并不是启用 WSL 后将整个 `127.0.0.1` 地址自动重定向给 Linux。

局域网访问取决于网络模式：WSL 2 默认的 NAT 模式通常需要配置端口转发；在支持镜像网络的 Windows 11 22H2 及以上系统中，可按上一项教程配置镜像网络，并允许 Windows / Hyper-V 防火墙的相应入站端口，之后通过 Windows 主机的局域网 IP 访问。服务也必须监听可接受外部连接的地址。

公网访问可使用 Windows 主机对外提供服务的公网 IP，但需要打通从公网到 WSL 服务的访问路径，包括云安全组、宿主机防火墙，以及适用时的路由器端口映射或 NAT 转发。** 启用 WSL 不等于自动开放公网访问。** 不同版本和网络模式的差异，请参阅[微软 WSL 网络说明](https://learn.microsoft.com/zh-cn/windows/wsl/networking)。

### 补充：CJK 是什么？

CJK 是 Chinese、Japanese、Korean 的缩写，指中文、日文和韩文。WNMP 提供的 Mroonga 是基于 Groonga 的全文搜索存储引擎，支持这三类语言的全文检索。

---

## 📖 开源协议

本项目以 **GNU GPLv3** 协议开源，允许在相同协议下使用、修改与再发布。

---

---

本项目面向可控环境与高级用户，包含对系统与内核的主动调优。
若你不接受该设计取向，请勿使用本项目。
Issues 仅用于提交可复现的功能性 BUG。

---


## 🤝 社区

- **官网:** [https://wnmp.org](https://wnmp.org)
- **QQ群:** 1075305476  
- **Telegram:** [t.me/wnmps](https://t.me/wnmps)
- **License:** [GNU GPLv3](https://www.gnu.org/licenses/gpl-3.0.html)
