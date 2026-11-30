# WNMP v1.75 lowphp deployment / 部署说明

[English](#english) · [中文说明](#chinese) · 2026-12-01

<a id="english"></a>

## English

WNMP prepares PHP 8.6 and Nginx routing for the upcoming lowphp architecture. Install and start the lowphp application separately; creating a virtual host does not install the framework or start its workers.

### Install or update PHP

Run as root:

```sh
wnmp update
wnmp install php
```

Choose `php8.6 (lowphp)`. To update an existing PHP installation, use `wnmp update php` instead. Enter `8.6.0` when switching from an older series; an existing PHP 8.6 installation defaults to `8.6.0`. Verify with `php -v`.

PHP 8.6 still skips Swoole/liburing and uses built-in OPcache, pinned Redis/APCu development sources and stable inotify. The new label does not change these extension choices. PHP-FPM remains available when selected for a site.

### Create a virtual host

Run `wnmp vhost`, enter the domain names and web-root directory, then select:

```text
1) PHP-FPM
2) lowphp
```

Press Enter for PHP-FPM, or enter `2` for lowphp. Continue with the existing certificate prompts. The runtime selection applies before the first Nginx reload and after HTTPS issuance. Failed issuance leaves the HTTP site in the same runtime mode.

For primary domain `api.example.com`, lowphp mode generates `/usr/local/nginx/vhost/api.example.com.conf` with:

```nginx
upstream wnmp_lowphp_api.example.com {
    server unix:/home/lowphp/runtime/socks/api.example.com.sock;
    keepalive 32;
}

server {
    listen 80;
    server_name api.example.com;
    set $lowphp_upstream wnmp_lowphp_api.example.com;
    root /home/wwwroot/api.example.com;
    index index.html index.php;
    # Other WNMP security, static-file, logging and optional SSL rules omitted.
    location ~* ^/(low|runtime)(/|$) { deny all; }
    include lowphp.conf;
}
```

This excerpt shows the runtime integration; WNMP generates the complete configuration. A lowphp site has **no `include enable-php.conf;`**. PHP-FPM sites retain that include, placed after the `/low` and `/runtime` denial. The old `location ~* /(low)/` rule is removed.

The shared `/usr/local/nginx/lowphp.conf` serves existing static files and forwards other requests to `@lowphp`. PHP paths also go to the runtime, preventing PHP source disclosure. Forwarding uses HTTP/1.1 with keepalive and preserves Host, Authorization, client IP and forwarded protocol. Timeouts are 5 seconds for connect and 60 seconds for send/read, following the supplied `api.locrdp.cn.conf` example.

All aliases entered for one virtual host share the **first domain's socket**, even when the web-root name is customized or the first domain starts with `www.`. Separate virtual hosts get separate upstreams and sockets. New lowphp sites skip the public-directory download toggle so it cannot reintroduce PHP-FPM routing. WebDAV remains optional.

### Start the application

Configure the lowphp application to listen on `/home/lowphp/runtime/socks/api.example.com.sock`. Nginx workers run as `www:www`: they need permission to traverse the parent directories, connect to the socket, and read the static web root. The runtime must recreate suitable socket permissions after each restart. Without a listening runtime, proxied requests return 502; static files remain available.

Keep application internals under `low` or `runtime` protected by the generated denial rule. WNMP does not copy the reference site's domain-specific CORS allowlist. The application supplies CORS response headers, including OPTIONS responses, so Nginx does not add a duplicate set. If you configure CORS in Nginx yourself, use one authoritative header set.

### Upgrade and password reuse

```sh
wnmp update
wnmp update nginx
nginx -t
nginx -v
```

Nginx still defaults to **1.31.10**, the latest published mainline version checked for this release. Updating the script alone does not upgrade Nginx or change existing sites' runtime modes.

If `/home/passwd/.default` exists, Nginx installation/update and phpMyAdmin setup reuse it without asking for a plaintext password or rewriting it. If it is absent and phpMyAdmin is installed, setup still requires password entry and confirmation; the username remains `wnmp`.

Nginx backups include `lowphp.conf` and the virtual-host configurations. Existing `lowphp.conf` customizations are preserved. Creating a lowphp site on an existing installation also creates the shared file if missing. To change an existing site's runtime, back up any custom rules and recreate it with `wnmp vhost`; the existing configuration is saved as a timestamped `.bak` file.


---

<a id="chinese"></a>

## 中文说明

WNMP 为准备发布的 lowphp 架构提供 PHP 8.6 和 Nginx 接入配置。lowphp 应用需要另行部署并启动；创建虚拟主机不会安装框架或启动应用进程。

### 安装或更新 PHP

以 root 身份执行：

```sh
wnmp update
wnmp install php
```

选择 `php8.6 (lowphp)`。已有 PHP 环境改用 `wnmp update php`；从旧系列切换时输入完整版本 `8.6.0`，已安装 PHP 8.6 则默认选择 `8.6.0`。完成后执行 `php -v` 检查。

PHP 8.6 仍跳过 Swoole/liburing，使用内置 OPcache、固定提交的 Redis/APCu 开发源码及 inotify 稳定版。此次名称变更不改变扩展选择，站点仍可选择 PHP-FPM。

### 新建虚拟主机

执行 `wnmp vhost`，输入域名和站点目录后，新增菜单：

```text
1) PHP-FPM
2) lowphp
```

回车默认 PHP-FPM，输入 `2` 选择 lowphp，然后按原流程处理证书。首次 Nginx 重载前以及证书成功后的 HTTPS 配置都会应用所选模式；证书失败回退 HTTP 时也保持该模式。

以主域名 `api.example.com` 为例，lowphp 模式生成 `/usr/local/nginx/vhost/api.example.com.conf`，自动注入：

```nginx
upstream wnmp_lowphp_api.example.com {
    server unix:/home/lowphp/runtime/socks/api.example.com.sock;
    keepalive 32;
}

server {
    listen 80;
    server_name api.example.com;
    set $lowphp_upstream wnmp_lowphp_api.example.com;
    root /home/wwwroot/api.example.com;
    index index.html index.php;
    # 此处省略 WNMP 生成的其他安全、静态文件、日志及可选 SSL 规则。
    location ~* ^/(low|runtime)(/|$) { deny all; }
    include lowphp.conf;
}
```

以上是运行模式接入片段，完整配置由脚本生成。lowphp 站点明确**不加载 `include enable-php.conf;`**；PHP-FPM 站点保留该 include，并将 `/low`、`/runtime` 的禁止访问规则放在其前面。旧的 `location ~* /(low)/` 规则已删除。

共享文件 `/usr/local/nginx/lowphp.conf` 优先处理已有静态文件，其余请求交给 `@lowphp`。PHP 路径也转发给运行时，避免直接暴露 PHP 源码。代理沿用参考 `api.locrdp.cn.conf` 的 HTTP/1.1、keepalive、Host、Authorization、真实 IP、转发协议，以及连接 5 秒、发送和读取 60 秒的超时配置。

同一次输入的多个域名共用**第一个域名对应的 socket**，不受自定义站点目录名或第一个域名包含 `www.` 的影响；分别创建的站点使用各自独立的上游和 socket。lowphp 站点跳过公开目录下载模式选项，避免后续步骤重新写入 PHP-FPM 配置；仍可按原流程选择 WebDAV。

### 启动应用与权限

让 lowphp 应用监听 `/home/lowphp/runtime/socks/api.example.com.sock`。Nginx worker 使用 `www:www`，需要能遍历 socket 的父目录、连接该 socket，并读取站点静态文件。运行时重启后也须重新设置合适的 socket 权限。应用尚未监听时，代理请求会返回 502，已有静态文件仍可访问。

站点内部目录 `low`、`runtime` 由生成的禁止访问规则保护。脚本不会复制参考站点专属的跨域域名白名单；CORS 响应头及 OPTIONS 请求由应用负责，Nginx 不再附加另一套重复响应头。如果自行改为 Nginx 管理 CORS，请统一由一处输出。

### 更新及密码复用

```sh
wnmp update
wnmp update nginx
nginx -t
nginx -v
```

Nginx 默认仍为本次核验时最新的主线版本 **1.31.10**。仅更新 WNMP 脚本不会升级 Nginx，也不会自动切换已有站点的运行模式。

只要 `/home/passwd/.default` 文件存在，Nginx 安装/更新及 phpMyAdmin 设置就复用原文件，不再询问明文密码、不覆盖原密码。文件不存在且已安装 phpMyAdmin 时，仍须输入并确认密码，访问用户名继续为 `wnmp`。

Nginx 备份包含 `lowphp.conf` 及虚拟主机配置，已有 `lowphp.conf` 自定义内容会保留。在旧安装中创建 lowphp 站点时，如缺少共享文件也会自动生成。已有站点需要切换模式时，先备份自定义规则，再执行 `wnmp vhost` 重建并选择运行模式；原配置会保存为带时间戳的 `.bak` 文件。
