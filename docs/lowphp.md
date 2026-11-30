# lowphp deployment with WNMP v1.75

[中文说明](lowphp.zh.md) · Released 2026-12-01

WNMP prepares PHP 8.6 and Nginx routing for the upcoming lowphp architecture. Install and start the lowphp application separately; creating a virtual host does not install the framework or start its workers.

## Install or update PHP

Run as root:

```sh
wnmp update
wnmp install php
```

Choose `php8.6 (lowphp)`. To update an existing PHP installation, use `wnmp update php` instead. Enter `8.6.0` when switching from an older series; an existing PHP 8.6 installation defaults to `8.6.0`. Verify with `php -v`.

PHP 8.6 still skips Swoole/liburing and uses built-in OPcache, pinned Redis/APCu development sources and stable inotify. The new label does not change these extension choices. PHP-FPM remains available when selected for a site.

## Create a virtual host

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

## Start the application

Configure the lowphp application to listen on `/home/lowphp/runtime/socks/api.example.com.sock`. Nginx workers run as `www:www`: they need permission to traverse the parent directories, connect to the socket, and read the static web root. The runtime must recreate suitable socket permissions after each restart. Without a listening runtime, proxied requests return 502; static files remain available.

Keep application internals under `low` or `runtime` protected by the generated denial rule. WNMP does not copy the reference site's domain-specific CORS allowlist. The application supplies CORS response headers, including OPTIONS responses, so Nginx does not add a duplicate set. If you configure CORS in Nginx yourself, use one authoritative header set.

## Upgrade and password reuse

```sh
wnmp update
wnmp update nginx
nginx -t
nginx -v
```

Nginx still defaults to **1.31.10**, the latest published mainline version checked for this release. Updating the script alone does not upgrade Nginx or change existing sites' runtime modes.

If `/home/passwd/.default` exists, Nginx installation/update and phpMyAdmin setup reuse it without asking for a plaintext password or rewriting it. If it is absent and phpMyAdmin is installed, setup still requires password entry and confirmation; the username remains `wnmp`.

Nginx backups include `lowphp.conf` and the virtual-host configurations. Existing `lowphp.conf` customizations are preserved. Creating a lowphp site on an existing installation also creates the shared file if missing. To change an existing site's runtime, back up any custom rules and recreate it with `wnmp vhost`; the existing configuration is saved as a timestamped `.bak` file.
