# WNMP v1.81 lowphp 部署说明

[English](lowphp.md) · 更新于 2026-12-29

WNMP 为 lowphp 应用提供 PHP 8.6 和 Nginx 接入环境。Nginx 负责 HTTPS、静态文件和请求转发，lowphp 应用通过 Unix socket 提供常驻服务。应用使用自身的启动器部署并启动。

框架架构见 [LowPHP 介绍](../lowphp的介绍.md)。

## 1. 准备环境

使用 WNMP 支持的 Debian 或 Ubuntu 系统，以 root 身份安装。先按照 [WNMP 安装说明](../README.zh.md)准备好 `wnmp` 命令。

完整安装执行：

```sh
wnmp install
```

选择 `php8.6 (lowphp)`，并安装 Nginx。WNMP v1.81 默认提供 PHP 8.6.1 和 Nginx 1.31.11，其他组件按应用需求选择。

MariaDB 安全更新。全新安装和 `wnmp update mariadb` 的默认版本改为 10.11.20、11.4.14、11.8.10 和 12.3.4，修复 [DSA-6735-1](https://security-tracker.debian.org/tracker/DSA-6735-1) 列出的 13 个漏洞。已有服务器请先运行 `wnmp update` 更新脚本，确认备份可用后，在维护窗口运行 `wnmp update mariadb`，选择当前系列并按回车接受默认版本。升级期间数据库会暂停服务。 [MariaDB 官方安全修复清单](https://mariadb.com/docs/server/security/cve/community-server)

也可以分别安装组件：

```sh
wnmp install php
wnmp install nginx
```

PHP 8.6 使用内置 OPcache、固定提交并校验 SHA256 的 Redis/APCu 开发源码，以及 inotify 稳定版。该 PHP 配置不加载 Swoole。每次安装 PHP 时都会下载并验证 PIE。

WNMP v1.80 新增 WebDAV 和 phpMyAdmin 的 Fail2ban 防护。已有服务器请依次执行 `wnmp update`、`wnmp fail2ban`，再用 `wnmp status` 核对 `sshd` 和 `wnmp-nginx-auth`。[封禁规则和手动解封](../README.zh.md#ssh-与-nginx-basic-auth-防护)

## 2. 创建虚拟主机

执行：

```sh
wnmp vhost
```

输入域名和站点目录后，选择运行模式：

```text
1) PHP-FPM
2) lowphp
```

输入 `2` 选择 lowphp，再按提示设置证书；直接回车选择 PHP-FPM。lowphp 站点加载 `lowphp.conf`，PHP-FPM 站点加载 `enable-php.conf`。

HTTP 和 HTTPS 均使用所选运行模式。新证书使用 `ec-384`。证书安装成功后才启用 HTTPS，签发或安装失败时站点保留 HTTP 服务。已启用自动续签的服务器升级后请运行 `wnmp ssl rewrite` 刷新续签脚本。

同一次输入的多个域名共用第一个域名对应的 socket。自定义站点目录名不会改变 socket 名称，分别创建的站点使用各自独立的上游和 socket。

## 3. Nginx 生成配置

以主域名 `api.example.com` 为例，WNMP 生成 `/usr/local/nginx/vhost/api.example.com.conf`，运行模式接入部分如下：

```nginx
upstream wnmp_lowphp_api.example.com {
    server unix:/home/lowphp/runtime/socks/api.example.com.sock;
    keepalive 32;
}

server {
    listen 80;
    if ($uri ~* "\.php(?:/|$)") {
        return 403;
    }
    server_name api.example.com;
    set $lowphp_upstream wnmp_lowphp_api.example.com;
    root /home/wwwroot/api.example.com;
    index index.html;
    location ~* ^/(low|runtime)(/|$) { deny all; }
    proxy_hide_header Access-Control-Allow-Origin;
    proxy_hide_header Access-Control-Allow-Credentials;
    proxy_hide_header Access-Control-Allow-Methods;
    proxy_hide_header Access-Control-Allow-Headers;
    proxy_hide_header Access-Control-Max-Age;
    proxy_hide_header Access-Control-Expose-Headers;
    include lowphp.conf;
}
```

以上片段省略了脚本同时生成的其他安全、日志、静态文件和可选 HTTPS 配置。

共享文件 `/usr/local/nginx/lowphp.conf` 优先处理已有静态文件，应用请求经 `@lowphp` 转发。该文件对 PHP 路径直接返回 **403**；虚拟主机还会在跳转和 location 处理前进行 PHP 路径检查，覆盖大小写扩展名、PATH_INFO 和 OPTIONS 请求。PHP 请求不会执行、不会转发给应用，也不会作为源码下载。

`low` 和 `runtime` 目录由禁止访问规则保护。lowphp 虚拟主机不加载 `enable-php.conf`，不启用公开目录下载模式，可按需选择 WebDAV。

常规代理使用 HTTP/1.1 和 keepalive，转发 Host、Authorization、客户端 IP 和协议信息。连接超时为 5 秒，发送和读取超时为 60 秒。访问首页时，Nginx 优先返回 `/index.html`，文件不存在时保留查询参数并转到 `/home/main/index`。`/home/mian/index` 别名也会转到该路由。

新建 LowPHP 站点默认隐藏上游的 CORS 响应头。需要跨域时，请在虚拟主机中配置允许的来源和预检响应。WNMP 只升级能识别的原版 `lowphp.conf`，保留自定义文件和符号链接。已有虚拟主机请单独核对相关规则。

`/sse` 和 `/sse/…` 请求使用 `/home/lowphp/runtime/sse/api.example.com.sock`，别名与主域名共用该套接字。Nginx 对事件流关闭响应缓冲、缓存和 gzip。请启用站点的事件服务，心跳间隔应小于 75 秒。缺少套接字时，事件流请求会返回 502。

## 4. 启动应用与设置权限

让 lowphp 应用监听：

```text
/home/lowphp/runtime/socks/api.example.com.sock
```

将 `api.example.com` 替换为创建站点时输入的第一个域名；如果第一个域名包含 `www.`，socket 名称也包含该前缀。

Nginx worker 使用 `www:www`，需要能遍历 socket 的父目录、连接 socket，并读取站点静态文件。应用每次重启后也应设置合适的 socket 权限。

应用尚未监听时，代理请求返回 502，已有静态文件仍可访问。业务路由通过常驻运行时处理，直接访问 `.php` URL 返回 403。

## 5. 验收部署

```sh
php -v
php --ini
php -m
nginx -t
curl -I http://api.example.com/index.php
```

请求中使用实际站点域名。确认 PHP 版本为 8.6、配置文件已加载、Redis/APCu/inotify 和内置 OPcache 可用，且 Nginx 配置检查通过。PHP 不应加载 Swoole，`.php` 请求应返回 **403**。

最后分别访问业务路由和静态文件，确认两条路径均正常。业务请求返回 502 时，检查应用进程、socket 路径及权限。
