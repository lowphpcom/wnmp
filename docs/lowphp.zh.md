# WNMP v1.75 lowphp 部署说明

[English](lowphp.md) · 发布日期：2026-12-01

WNMP 为准备发布的 lowphp 架构提供 PHP 8.6 和 Nginx 接入配置。lowphp 应用需要另行部署并启动；创建虚拟主机不会安装框架或启动应用进程。

## 安装或更新 PHP

以 root 身份执行：

```sh
wnmp update
wnmp install php
```

选择 `php8.6 (lowphp)`。已有 PHP 环境改用 `wnmp update php`；从旧系列切换时输入完整版本 `8.6.0`，已安装 PHP 8.6 则默认选择 `8.6.0`。完成后执行 `php -v` 检查。

PHP 8.6 仍跳过 Swoole/liburing，使用内置 OPcache、固定提交的 Redis/APCu 开发源码及 inotify 稳定版。此次名称变更不改变扩展选择，站点仍可选择 PHP-FPM。

## 新建虚拟主机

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

## 启动应用与权限

让 lowphp 应用监听 `/home/lowphp/runtime/socks/api.example.com.sock`。Nginx worker 使用 `www:www`，需要能遍历 socket 的父目录、连接该 socket，并读取站点静态文件。运行时重启后也须重新设置合适的 socket 权限。应用尚未监听时，代理请求会返回 502，已有静态文件仍可访问。

站点内部目录 `low`、`runtime` 由生成的禁止访问规则保护。脚本不会复制参考站点专属的跨域域名白名单；CORS 响应头及 OPTIONS 请求由应用负责，Nginx 不再附加另一套重复响应头。如果自行改为 Nginx 管理 CORS，请统一由一处输出。

## 更新及密码复用

```sh
wnmp update
wnmp update nginx
nginx -t
nginx -v
```

Nginx 默认仍为本次核验时最新的主线版本 **1.31.10**。仅更新 WNMP 脚本不会升级 Nginx，也不会自动切换已有站点的运行模式。

只要 `/home/passwd/.default` 文件存在，Nginx 安装/更新及 phpMyAdmin 设置就复用原文件，不再询问明文密码、不覆盖原密码。文件不存在且已安装 phpMyAdmin 时，仍须输入并确认密码，访问用户名继续为 `wnmp`。

Nginx 备份包含 `lowphp.conf` 及虚拟主机配置，已有 `lowphp.conf` 自定义内容会保留。在旧安装中创建 lowphp 站点时，如缺少共享文件也会自动生成。已有站点需要切换模式时，先备份自定义规则，再执行 `wnmp vhost` 重建并选择运行模式；原配置会保存为带时间戳的 `.bak` 文件。
