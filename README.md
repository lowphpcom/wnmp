# 🌀 WNMP — One-Click Web Stack-For the complete tutorial, visit the official website at [wnmp.org](https://wnmp.org).
**Windows11(WSL)+Linux(Debian,Ubuntu) · Nginx · Mariadb(Mroonga) · PHP · WebDav · Kernel Optimization**
---
[🇨🇳 中文版说明](./README.zh.md)
---
![License](https://img.shields.io/badge/License-GPLv3-blue.svg)
![Platform](https://img.shields.io/badge/Platform-Debian%2012%2F13%20%7C%20Ubuntu%2022--25-green.svg)
![Build](https://img.shields.io/badge/Installer-One%20Command-orange.svg)

## Debian 13 · Urgent Linux kernel security update

[DSA-6739-1](https://security-tracker.debian.org/tracker/DSA-6739-1) · Debian 13 (trixie) fixes multiple kernel vulnerabilities in `6.12.123-1`. Upgrade to this version or later as soon as possible.

On cloud hosts using `linux-image-cloud-amd64`, reboot during a maintenance window and run `uname -r` to confirm the running kernel is `6.12.123+deb13-cloud-amd64` or later.

##  Let's Encrypt IP certificate protection is now supported by default.

Use option **7** in `wnmp ssl`, or run `wnmp ssl force-ip`, to issue or force reissue an IP certificate, including recovery after a failed first request. To specify the address directly, run `wnmp ssl force-ip YOUR_PUBLIC_IPV4`, replacing `YOUR_PUBLIC_IPV4` with your server's public IPv4 address.

Initial Nginx installation and IP certificate recovery first inspect local network interfaces for a public IPv4 address, then query external IP APIs without using configured proxies. If detection fails, the script prompts for the public IPv4 address. You can override a detected address or enter `n` to skip. To provide the address without this prompt during installation, use `WNMP_PUBLIC_IP=YOUR_PUBLIC_IPV4 wnmp install nginx`.

For servers behind NAT, public TCP port 80 must forward to this server for Let's Encrypt HTTP validation. Successful recovery installs and verifies the ECC certificate, enables HTTPS on the default Nginx site, and installs the daily renewal task. Failed issuance or deployment restores the previous certificate/configuration and attempts to restore the running Nginx service. Certificate checks, daily renewal and IP reissuance automatically remove the invalid `unknown_ecc` and `unknown` records left by older detection failures, and report what was removed.

## The wnmp.org one-click web environment installation package has been officially recognized by the Mroonga search engine and has been listed with a backlink on the official Mroonga users page.
https://mroonga.org/users/




> Lightweight · Stable · Reproducible  
> A one-click shell On Windows11(WSL)+Linux(Debian,Ubuntu) installer for building a production-ready web stack with **Nginx, PHP, MariaDB (Mroonga engine),WebDAV** and automatic kernel/network tuning.

---

## WNMP：

## 1、Windows11(WSL)+Nginx+Mariadb(Mroonga)+PHP
<span style="color:#DC2626;">(Deployed in a Linux subsystem running on Windows 11 - WSL, **not** an .exe environment package)</span>
## 2、(Linux)WebDav+Nginx+Mariadb(Mroonga)+PHP

## Core Objectives of WNMP
WNMP is not merely about “packaging Nginx + PHP + MariaDB into a container.” Its purpose is to achieve host-level performance tuning and baseline security configuration (kernel network parameters, ulimit restrictions, SSH key setup, compilation optimizations, etc.) with a single click in a clean system environment.

## Why Docker is Not Suitable
These host-level capabilities are often uncontrollable within containers or require high privileges like --privileged, which undermines the fundamental purpose of container isolation.

## Recommended Deployment Methods
Therefore, WNMP is recommended for use on KVM virtual machines, cloud servers, or KVM virtual systems running within Proxmox (PVE) to fully leverage its performance tuning and system optimization advantages.

> **Urgent Linux kernel security update: CVE-2026-98432 (CVSS 9.8 / Critical)**
>
> This vulnerability affects multiple Linux kernel branches. Immediately install the latest security updates provided by your distribution on every Linux server, including WNMP's official relay servers. Administrators of self-hosted relays must update them immediately. On Debian/Ubuntu, run as root:
>
> ```sh
> apt-get update && apt-get full-upgrade -y && reboot
> ```
>
> After reboot, check the running kernel with `uname -r`. Upstream fixed versions include 5.10.272, 5.15.223, 6.1.190, 6.6.159, 6.12.113, 6.18.56, 7.2.10, and 7.3-rc7. Distributions may backport the patch under different version numbers; follow your distribution's security advisories and verify that updates are installed. For remote servers, ensure console or recovery access before rebooting.

<p style="color:#DC2626;"><strong>Important: site ownership and runtime permissions</strong></p>
<p style="color:#DC2626;">NGINX and PHP-FPM run as the <code>www:www</code> user and group. If a site directory is owned by another user or group, PHP execution, cache, uploads, or other site operations may fail.</p>
<p style="color:#DC2626;">After creating or moving a site, replace <code>your-site</code> with the actual directory name and run:</p>
<pre style="color:#DC2626;">chown -R www:www /home/wwwroot/your-site</pre>
<p style="color:#DC2626;">Confirm that the path is correct before running the command. The ownership change must be applied for the site to run normally.</p>

## lowphp Deployment — WNMP v1.81

PHP 8.6 installation and update now display `php8.6 (lowphp)`. New virtual hosts offer **1) PHP-FPM** (default) and **2) lowphp** after the domain and web-root prompts. PHP-FPM includes `enable-php.conf`; lowphp includes only `lowphp.conf`, creates a named upstream for the primary domain, and forwards requests through `/home/lowphp/runtime/socks/<primary-domain>.sock`. The selection applies to HTTP, successful HTTPS issuance and certificate-failure fallback.

LowPHP routes `/sse` and `/sse/…` to `/home/lowphp/runtime/sse/<primary-domain>.sock` by default. Aliases share the primary socket. SSE disables response buffering, caching and gzip. Enable the site's event service in LowPHP, grant the Nginx worker access to its socket and send idle heartbeats more frequently than the 75-second read timeout. A missing SSE socket causes a 502 for stream requests.

WNMP upgrades only known stock versions of `lowphp.conf`. It preserves custom files and symlinks, so check SSE routing separately for those configurations. New sites default to same-origin access. The home page serves `/index.html` when present and falls back to `/home/main/index`.

The `/low` and `/runtime` directory-denial rule now precedes runtime handlers. Nginx backups preserve `lowphp.conf`. If `/home/passwd/.default` already exists, Nginx installation/update and phpMyAdmin setup reuse it without prompting for or overwriting the password. A missing file still requires a new password when phpMyAdmin is installed. The default Nginx version is **1.31.11**.

See the [lowphp deployment guide](docs/lowphp.md) for the generated configuration, socket permissions and upgrade steps. WNMP prepares PHP and Nginx integration; deploy and start the lowphp application separately.

## Fail2ban for SSH and Nginx Basic Auth

New installations configure Fail2ban automatically. On existing servers, run `wnmp update`, then `wnmp fail2ban` (menu 16). WNMP backs up recognized WebDAV and phpMyAdmin settings before updating them. It checks both configurations before reloading. Review any warnings for customized locations or symlinks.

Nginx delays Basic Auth 401 responses by two seconds. The `wnmp-nginx-auth` jail counts unknown users and incorrect passwords across both services. The initial browser challenge does not count. Five failures from one IP in 10 minutes trigger a one-hour ban. Repeat bans can grow to seven days. The authentication log at `/var/log/wnmp/nginx_auth_error.log` rotates daily with seven archives.

Direct connections from a banned IP are blocked on TCP ports 80 and 443 across all sites. Nginx also checks the client IP on WebDAV paths and on default and named virtual hosts that serve phpMyAdmin. Behind Cloudflare, keep the trusted proxy ranges current with `wnmp cf`. Check that the log shows the visitor IP before enabling bans. An incorrect proxy setup can block other visitors.

For named virtual hosts, WNMP protects existing standard `/phpmyadmin/` authentication blocks and keeps the current document root and password file. It does not expose phpMyAdmin on other sites. If you already have v1.80, run `wnmp update force` once your download source carries the fix, then run `wnmp fail2ban`.

This revision also fixes `wnmp vhost`. New HTTP-to-HTTPS redirects add the www prefix only once, regardless of which domain you enter first. Existing redirects are unchanged.

Use `wnmp status` to inspect both jails. To lift a ban, replace the example address with the blocked IP.

```sh
fail2ban-client status wnmp-nginx-auth
fail2ban-client set wnmp-nginx-auth unbanip 192.0.2.10
```

## Update Log

v1.81 2026-12-29 MariaDB security update. New installations and `wnmp update mariadb` now default to 10.11.20, 11.4.14, 11.8.10 and 12.3.4. These releases fix all 13 vulnerabilities in [DSA-6735-1](https://security-tracker.debian.org/tracker/DSA-6735-1). On existing servers, run `wnmp update` to refresh the script. Verify your backup, then run `wnmp update mariadb` during a maintenance window. Select your current series and press Enter to accept the default version. The database will be offline during part of the upgrade. [MariaDB security fixes](https://mariadb.com/docs/server/security/cve/community-server)

v1.80 2026-12-21 Fail2ban now protects WebDAV and phpMyAdmin alongside SSH. Five failed Basic Auth attempts from one IP in 10 minutes trigger a one-hour ban. Repeat bans can last up to seven days. LowPHP now routes `/sse` streams through a per-site socket. New LowPHP sites default to same-origin access. On existing servers, run `wnmp update`, then `wnmp fail2ban`. Check both jails with `wnmp status`.

v1.79 2026-12-19 acme.sh certificate issuance and renewal. WNMP now requests `ec-384` keys for domains, reverse proxies, short-lived IP certificates and sites missing an acme.sh record. If issuance fails, new sites skip certificate installation and keep serving HTTP. Run `wnmp update` to upgrade. If automatic renewal is enabled, run `wnmp ssl rewrite` afterwards to refresh the daily renewal script.

Use the SSL menu or run `wnmp ssl force example.com` for a deployed domain or `wnmp ssl force-ip` for an IP address. Domain renewals reuse the saved DNS or Webroot settings. On renewal, acme.sh 3.1.9 migrates P-256 keys to P-384 unless the key length was explicitly pinned or the certificate uses a custom CSR. [Let’s Encrypt recommendations](https://letsencrypt.org/2026/12/03/crypto-algorithms/)

v1.78 2026-12-17 PHP security update. Full installations, standalone PHP installations and `wnmp update php` now default to PHP 8.2.37, 8.3.38, 8.4.29, 8.5.14 and 8.6.1. To upgrade an existing installation, run `wnmp update` and then `wnmp update php`. Press Enter to stay on your current PHP series. Verify the result with `php -v`. [Official PHP announcement](https://www.php.net/archive/2026.php#2026-12-17-1)

v1.77 2026-12-10 Nginx security update. Full installations, standalone Nginx installations and `wnmp update nginx` now default to Nginx 1.31.11. Nginx released this mainline version on 2026-12-09 with six security fixes covering request-body handling (CVE-2026-137663), TLS 1.3 keepalive (CVE-2026-141128), `underscores_in_headers` (CVE-2026-141132), memory disclosure via `$document_root` (CVE-2026-141133), HTTP/3 with OCSP (CVE-2026-141135) and MP4 processing (CVE-2026-141138). It also fixes HTTP/2 flow control and includes resolver and HTTP/3 fixes and improvements. Existing installations can run `wnmp update`, then `wnmp update nginx`, press Enter to select 1.31.11, and verify with `nginx -v`. [Official Nginx changelog](https://nginx.org/en/CHANGES)

v1.76 2026-12-09 Add an independent Mroonga upgrade in menu 11, option 4 (`wnmp update mroonga`). Each run downloads and builds the latest upstream Groonga and Mroonga without a version prompt. Before stopping MariaDB, WNMP backs up only the Mroonga table definitions and rows to `/home/wnmp-backups/mroonga/<timestamp>/tables.sql.gz`. WNMP reinstalls Groonga first, then Mroonga, and restarts the existing MariaDB server to verify the loaded versions. If installation or verification fails, WNMP attempts to restore the previous engine files and restart MariaDB.

v1.75 2026-12-01 Prepare lowphp deployment: rename the PHP 8.6 installation/update label to php8.6 (lowphp), add PHP-FPM/lowphp selection to new virtual hosts, and inject per-domain Unix socket upstreams with lowphp.conf instead of enable-php.conf for both HTTP and HTTPS. Protect /low and /runtime before runtime handlers. Preserve lowphp.conf in Nginx backups and reuse an existing /home/passwd/.default without prompting or overwriting it. Nginx remains at the latest published mainline 1.31.10. English/Chinese scripts and documentation are synchronized to v1.75.

v1.74 2026-11-24 Nginx security update: full/standalone installations and wnmp update nginx now default to 1.31.10 in both the English and Chinese scripts. Released on 2026-11-23, 1.31.10 fixes excessive CPU usage in TLS 1.3 with ssl_early_data (CVE-2026-132779) and a separate CPU hogging issue with SSL upstream connections. The fixed stable release is 1.30.8, available by entering it manually at the upgrade prompt. Run wnmp update, then wnmp update nginx; accept 1.31.10 and verify with nginx -v. Updating the script alone does not upgrade an installed Nginx. Versioned source cache filenames, PHP defaults, extension choices and pinned security sources are unchanged. English/Chinese scripts, READMEs, website pages and release metadata are synchronized to v1.74.

v1.73 2026-11-19 Added PHP 8.6.0 final to full/standalone installation, component upgrades and PHP/FPM configuration. PHP 8.2–8.5 defaults remain 8.2.36, 8.3.37, 8.4.28 and 8.5.13. All six PHP 8.6 Swoole builds tested (v6.1.4, v6.2.6 full/minimal, v6.3.0-rc1, and master full/minimal) failed, so its menu reads php8.6 (no Swoole), skips Swoole/liburing and removes restored Swoole loading directives. PHP 8.6 uses built-in OPcache. Redis 6.3.0 and APCu 5.1.28 also failed to compile; PHP 8.6 instead builds tested, SHA256-verified upstream development snapshots pinned to Redis 5b60b125aba3 and APCu fb2c942552a3. Stable inotify 3.0.1 passed. Isolated PHP-FPM/FastCGI, APCu read/write and inotify watch tests passed. Run wnmp update, then wnmp update php; enter 8.6.0 to switch an older series, or press Enter if already on 8.6. Applications requiring Swoole should stay on PHP 8.2–8.5. English/Chinese scripts, READMEs, website pages and release metadata are synchronized to v1.73.

v1.72 2026-11-19 PHP security update: changed the PHP defaults for full installations, standalone PHP installations and wnmp update php to 8.5.13, 8.4.28, 8.3.37 and 8.2.36, released by PHP on 2026-11-19. Fixes include PHP-FPM request smuggling (CVE-2026-129289), PHP-FPM epoll use-after-free/local privilege escalation (CVE-2026-129291), and timezone-cache use-after-free/remote code execution (CVE-2026-129496); consult the official PHP ChangeLog for all fixes and affected branches. Existing users should run wnmp update, then wnmp update php, accept the default patch release for their installed PHP series, and verify with php -v. Updating the WNMP script alone does not upgrade an installed PHP. PHP remains limited to series 8.2–8.5. Synchronized English/Chinese scripts, READMEs, website version badges, download examples and release metadata to v1.72.

Official PHP ChangeLog: https://www.php.net/ChangeLog-8.php

v1.71 2026-11-19 Urgent Nginx security update: changed the default Nginx version to 1.31.9 for full/standalone installations and wnmp update nginx. Nginx 1.31.9 was released on 2026-11-18 with fixes for try_files/alias buffer overflow (CVE-2026-125283), HTTP/2 flow-control overflow (CVE-2026-123007), HTTP/2 and HTTP/3 use-after-free (CVE-2026-123633, CVE-2026-121810), resolver use-after-free (CVE-2026-123634), mail proxy use-after-free (CVE-2026-113425), stream client-certificate verification (CVE-2026-120967), PROXY protocol v2 crashes (CVE-2026-120993), stream ssl_preread security restriction bypass (CVE-2026-123640), and TLS request-body infinite loops (CVE-2026-118899). It also rejects header lines without a colon and excessive chunked-body framing overhead. Nginx and PHP use versioned source archive filenames for downloading, cache lookup and extraction (for example, nginx-1.31.9.tar.gz and php-8.5.12.tar.gz). Installation reuses only an archive matching the selected version; legacy nginx.tar.gz and php.tar.gz are ignored. Source directories and subsequent build, installation and configuration steps are unchanged. Run wnmp update, then wnmp update nginx and accept 1.31.9; verify with nginx -v. Updating the WNMP script alone does not upgrade an installed Nginx. English/Chinese script versions, documentation, website pages and release metadata are synchronized to v1.71.

Official release notes: https://nginx.org/en/CHANGES

v1.70 2026-11-06 Added SSL menu option 7 and wnmp ssl force-ip [IPv4] to issue or force reissue IP certificates, including recovery after a failed first request without an existing certificate. Initial Nginx installation and IP reissuance now prefer public IPv4 addresses on local interfaces, then query external IP APIs while bypassing proxies, and prompt for a public IPv4 address if detection fails. Detected addresses can be overridden; command arguments or WNMP_PUBLIC_IP support an explicitly configured NAT address. Invalid, private and reserved addresses are rejected instead of requesting a certificate for unknown. Issuance explicitly uses ECC and the Let's Encrypt shortlived profile. Successful recovery verifies certificate validity, IP coverage and key matching, enables HTTPS on the default Nginx site, records the active IP and installs daily renewal. Failed issuance, deployment or Nginx configuration checks restore the previous files and attempt to restore the running service; failed Nginx startup also attempts rollback. Daily renewal can recover missing IP certificates and skips inactive IP records. Certificate checks, daily renewal and IP reissuance automatically clean up the exact invalid unknown_ecc and unknown ACME records, reporting removals. NAT servers still require public TCP port 80 to reach this server. Domain certificate issuance remains unchanged. English and Chinese scripts, documentation, local website pages and release metadata are synchronized.

v1.69 2026-10-23 Added MariaDB upgrade/downgrade to component updates in menu 11 (wnmp update mariadb). Fresh installations and updates now share MariaDB series 10.11, 11.4, 11.8 and 12.3, with default complete versions 10.11.19, 11.4.13, 11.8.9 and 12.3.3. MariaDB series outside Mroonga compatibility, incomplete or mismatched versions and invalid source archives are rejected; MariaDB 12.3 requires Mroonga 16.12 or later, and cached Mroonga archives are checked. Updates use existing local administrative credentials without prompting for a root password, compile and verify the target version before stopping the database, and retain full SQL, program, configuration and stopped-server data backups under /home/wnmp-backups/mariadb/. Application databases, routines, events, triggers, accounts, roles and grants are restored automatically into newly initialized system tables while database access is paused; failed updates attempt to restore the previous version. Custom system metadata such as time zone tables, replication settings and third-party plugins/UDFs requires separate migration; Mroonga is rebuilt automatically. Added root password changes in menu 20 (wnmp mysqlpass) with hidden input, confirmation and preserved local socket authentication; fresh installations still require a root password. English and Chinese scripts and documentation are synchronized.

v1.68 2026-10-22 Updated the default Nginx version to 1.31.8 for new installations and wnmp update nginx. Completed PHP security configuration for new installations and after restoring a backed-up php.ini: memory_limit = -1, post_max_size = 32M, and an individual upload limit of 16M while preserving smaller limits. Only PHP 8.5 receives fatal_error_backtraces = 0. Existing session settings and unrelated customizations are preserved; missing session.upload_progress.enabled = 0 and session.use_strict_mode = 1 directives are added idempotently. PHP-FPM enforces the memory and POST limits and the PHP 8.5 backtrace setting, and component updates verify worker restart. Generated Nginx default, HTTP/HTTPS site, and reverse-proxy configurations use client_max_body_size 32M. Deprecated session ID tuning and E_STRICT defaults were removed from new PHP templates. These measures supplement upgrading to patched PHP releases.

v1.67 2026-10-21 Updated PHP versions to 8.5.12, 8.4.27, 8.3.36, and 8.2.35. These PHP security releases fix two critical vulnerabilities that can allow unauthenticated remote code execution. All PHP users are strongly encouraged to update immediately.

v1.66 2026-10-14 nginx-1.31.7 mainline versions have been released, with fixes for buffer overflow vulnerability when using alias with rewrite (CVE-2026-15176), buffer overflow vulnerability when evaluating string expressions with variables (CVE-2026-93479), request body injection vulnerability in HTTP/3 (CVE-2026-95101), session forgery vulnerability when using TLS session ticket key rotation (CVE-2026-97629), and use-after-free vulnerability when using ngx_http_ssi_module with AIO (CVE-2026-97205).

v1.65 2026-10-01 Fixed an Nginx configuration test failure when enabling a public directory because the main configuration lacked the `$dl_site_root` map. New installations now include the map in both LAN and public Nginx templates, while existing installations add it automatically and idempotently when public directory mode is enabled.

v1.64 2026-09-27 Updated PHP versions to 8.5.11,8.4.26,8.3.35,8.2.34.

v1.63 2026-09-22 Added a Time Management menu with system time synchronization and timezone settings. Time sync installs and enables `systemd-timesyncd`, then enables NTP; timezone settings default to `UTC` and accept custom IANA timezone values.

v1.62 2026-09-21 Hardened PHP and Nginx component upgrades. The requested source archive is now checked for HTTP 200, fully downloaded, and validated as a readable `tar.gz` before any PHP purge or Nginx update workspace cleanup begins. Invalid versions such as PHP `8.5` now stop with a clear error and preserve the installed component. Download, extraction, configuration, compilation, installation, and post-install checks now return errors instead of reporting a false success.

v1.61 2026-09-18 Updated the generated Nginx `block.conf` security rules. The default rules now consistently block malformed double-slash requests, sensitive files and directories, backup and database artifacts, PHPUnit and storage paths, webshell entry points, directory traversal, and encoded traversal attempts, while disabling access logs for blocked requests.

v1.60 2026-09-18 Added standalone phpMyAdmin installation and deletion commands, plus a phpMyAdmin choice during normal installation. The phpMyAdmin access password is requested only when phpMyAdmin is installed or already present during an Nginx upgrade; MariaDB root and phpMyAdmin passwords are configured separately. The component deletion menu and `wnmp remove` also support cleaning phpMyAdmin.

v1.59 2026-09-15 nginx-1.31.6 mainline versions have been released, with fixes for buffer overflow vulnerability when using ngx_http_v3_module (CVE-2026-90439).

v1.58 2026-09-14: Added an optional custom web root directory name under /home/wwwroot for virtual host creation; WebDAV is injected only when explicitly enabled; fixed inactive tunnel IP addresses.

v1.57 2026-09-13: Added interactive ACME DNS API provider configuration for Cloudflare, DNSPod, ClouDNS, GoDaddy, AWS, Aliyun, Linode, FreeDNS, HE.net, NameSilo, DigitalOcean, and Name.com.

v1.56 2026-09-05: Updated nginx-1.31.5 mainline version has been released, featuring control API, predicate locations, and the ngx_http_json_module module.

v1.55 2026-09-02 Updated the bundled PHP versions to PHP 8.5.10 and PHP 8.4.25.

v1.54 2026-08-27 Fixed the PATH helper write failure that could stop installation on minimal systems. Added standalone Nginx, PHP, and MariaDB installation, consolidated component delete/upgrade menus, and enabled webroot HTTP-01 SSL issuance for reverse proxies. Reverse-proxy certificates are now visible to SSL management and renewal.

v1.53 2026-08-24 The default Nginx version has been upgraded to nginx-1.31.4.

v1.52 2026-08-06 Added SSL certificate management and Nginx reverse proxy management menus. SSL tools now scan deployed certificates under /usr/local/nginx/ssl, support renewal checks and single-domain force reissue, while reverse proxies support create, edit, delete, and list operations. Proxy configurations pass through arbitrary static resources and rewrite upstream redirects and cookie domains to keep visitors on the public domain.

v1.51 2026-08-01 Updated PHP versions to 8.5.9, 8.4.24, 8.3.33, and 8.2.33. Also fixed inactive SSH tunnel proxy servers.

v1.50 2026-07-25 Added an interactive level-1 menu when running wnmp. Added wnmp fail2ban to install and configure fail2ban (including default overrides: allowipv6 = auto and sshd jail with backend = systemd). Added wnmp update to self-update the WNMP script via https://www.wnmp.org/version.json (with English/Chinese notes). Full installation can also be started with wnmp install.

v1.49 2026-07-15 NGINX version nginx-1.30.4 stable and nginx-1.31.3 mainline versions have been released, with fixes for buffer overflow vulnerability when using map with regex (CVE-2026-42533), memory disclosure vulnerability when using ngx_http_slice_module (CVE-2026-60005), and use-after-free vulnerability when using ngx_http_ssi_module (CVE-2026-56434).

v1.48 2026-07-03 PHP version updated 8.5.8,8.4.23,8.3.32,8.2.32

v1.47 2026-06-17 nginx-1.30.3 stable and nginx-1.31.2 mainline versions have been released, with fixes for buffer overflow vulnerability in the ngx_http_proxy_v2_module and ngx_http_grpc_module (CVE-2026-42055), and buffer overread vulnerability in the ngx_http_charset_module (CVE-2026-48142). Additionally, nginx-1.31.2 includes a fix for use-after-free vulnerability in the ngx_http_v3_module (CVE-2026-42530).

v1.46 2026-06-07 PHP version updated to 8.5.7, 8.4.22.

v1.45 2026-05-22 Updated the default Nginx version to nginx-1.31.1. According to the official Nginx release notes, nginx-1.30.2 stable and nginx-1.31.1 mainline were released with a fix for the buffer overflow vulnerability in ngx_http_rewrite_module (CVE-2026-9256). `wnmp update nginx` also defaults to nginx-1.31.1 when no target version is entered. Standalone Nginx installation and update now require setting the phpMyAdmin access password before continuing; the default account remains `wnmp`, and the old `needpasswd` fallback is no longer used.

v1.44 2026-05-20 Added `wnmp vhost del` for deleting a virtual host after entering a domain name. The command can back up Nginx configuration, SSL files, and site data to `/home/wnmp_site_back/<domain>` before deleting `/usr/local/nginx/vhost`, `/usr/local/nginx/ssl`, and `/home/wwwroot` entries, then restarts Nginx. Also improved `wnmp status` service detection to match systemd loaded units more reliably.

v1.43 2026-05-16 Added `wnmp update nginx` and `wnmp update php` for standalone Nginx and PHP upgrades. The update command backs up existing configuration, installs required build dependencies, lets you enter the target version, recompiles the selected component, restarts the related service, and cleans up temporary proxy tunnel settings after completion.

v1.42 2026-05-13 nginx-1.30.1 stable and nginx-1.31.0 mainline versions have been released, with fixes for HTTP/2 request injection vulnerability in the ngx_http_proxy_module (CVE-2026-42926), buffer overflow vulnerability in the ngx_http_rewrite_module (CVE-2026-42945), buffer overread vulnerabilities in the ngx_http_scgi_module and ngx_http_uwsgi_module (CVE-2026-42946), buffer overread vulnerability in the ngx_http_charset_module (CVE-2026-42934), address spoofing vulnerability in HTTP/3 (CVE-2026-40460), and use-after-free vulnerability in OCSP requests to resolver (CVE-2026-40701). Additionally, nginx-1.31.0 mainline version features support for HTTP forward proxy. At the same time, update PHP to the latest versions: 8.5.6, 8.4.21, 8.3.21, and 8.2.21

v1.41 Fixed the issue with the WebDAV standalone launch feature

v1.40 Upgrades NGINX to version 1.30.0, PHP 8.5.5，PHP 8.4.20,enables SSL tunnel selection by default, and automatically clears tunnel proxy settings upon script completion!

v1.39 HTTP/3 has been reverted to an optional configuration. Under packet loss conditions, it cannot leverage the Linux kernel BBR congestion control algorithm, which may cause static resource requests to stall. If you need to enable it, please uncomment the relevant settings in the site’s Nginx configuration file.

v1.38 NGINX defaults to version v1.29.5, fixes known vulnerabilities, and enables the h3 protocol.If a firewall is present, please ensure UDP port 443 is open to enable HTTP/3 properly!

v1.37 Added `wnmp cf` for standalone installation to capture Nginx logs revealing genuine client IPs after Cloudflare CDN proxy, with scheduled tasks for automatic updates to the official CF IP list.

v1.36 Provides UI support for Nginx open directory clean download sites. It is not an additional program but a UI enhancement for Nginx autoindex. Simply execute `wnmp vhost` and select [yes] for the open directory option to experience it. Demo:[bb.wnmp.org](https://bb.wnmp.org)

v1.35 Added block.conf to default block common botnet scan requests, keeping Nginx logs cleaner. Added Nginx global variables so other scripts can properly detect the Nginx environment!

v1.34 Added custom SSL check cron tasks `wnmp sslcheck` and `wnmp ssltest` to replace the default `acme.sh` cron job. These enable intelligent certificate renewal for short-lived domain and IP certificates. The official ACME renewal script fails to recognize the 6-day validity period for IP certificates and cannot automatically restart Nginx, resulting in failed IP certificate renewals.

v1.33 Added `wnmp devssl` self-signed certificate, suitable for local development environments on Windows 11 WSL subsystem to handle HTTPS requests.

v1.28 Added global variable `wnmp` all commands can now be executed from any directory

v1.26 Enables built-in PHP support for fileinfo, soap, and sodium extensions.

v1.20 All software downloads are saved to the /root/sourcewnmp directory. During installation, existing software packages are detected and extracted directly for installation, eliminating the need for re-downloading.

v1.16 The official PHP PECL extension installer is no longer maintained. C-based PHP extensions are now installed using the pie extension installer.The complete list of available pie extensions can be found at:https://packagist.org/extensions

v1.15 Removed the default function. Let's Encrypt IP certificates are automatically issued by default, with NGINX BASIC AUTH enabled for additional security. The database is accessible directly at https://[ip]/phpmyadmin.

v1.13 introduces further kernel parameter tuning to enhance system concurrency.

v1.12 Added support for MariaDB 11.8.5 and optimized my.cnf with more reasonable default configurations.

v1.10 Modify SSH key logic: When multiple SSH keys are requested, only the latest public-private key pair remains valid. Older public keys are backed up and preserved.

v1.09 Delete the default site's .pem file to avoid confusion. The default site will only generate a .pem certificate file after formally applying for a certificate.

v1.05 Perform an overlay installation or execute `wnmp remariadb`. First, create a full database backup at: /home/all_databases_backup_[time].sql.gz

v1.04 Pure Cloud Storage Site Blocking.php File, Preventing Source Code Download

v1.03 Optimize Nginx parameters to accelerate SSL certificate validation

v1.02 Added --pcntl extension, compatible with workerman

v1.01 Supports the latest Swoole version, e.g.6.2.0-dev . Installed and deployed on PHP 8.5. The official website and PECL do not yet support deployment on PHP 8.5, but WNMP does.


---
## 🚀 Overview

**WNMP** installs Nginx, PHP, and MariaDB with a single command, configures SSL via `acme.sh`, sets up WebDAV, applies BBR/FQ tuning, and safely disables THP.

It’s designed for **small to medium websites, edge nodes, and private deployments**, providing a stable and reproducible runtime environment.

---

## ✨ Core Features

- **Ready-to-Use Web Runtime**  
  Compiles Nginx 1.31.11 with `dav-ext`, `http2`, and `stream` modules.
  Supports PHP 8.2–8.6 (PHP 8.6 has no Swoole) and MariaDB 10.6 / 10.11 / 11.8.

- **Kernel & Network Optimization**  
  Enables BBR/FQ, tunes `somaxconn` and file descriptors, disables THP.  
  Auto-writes to `/etc/sysctl.conf` and `/etc/security/limits.conf`.

- **Automatic SSL Certificates**  
  WNMP requests `ec-384` certificates with acme.sh. It uses DNS validation when the configured DNS provider is available and Webroot otherwise.

- **Multi-Site & WebDAV**  
  One-click vhost creation, built-in phpMyAdmin protection, and WebDAV account management.  
  Each domain uses an independent password file under `/home/passwd/`.

- **Maintainable Directory Layout**
  ```
  /usr/local/nginx
  /usr/local/php
  /home/wwwroot
  ```

- **Security by Default**
  - Hidden & sensitive file types disabled  
  - Reasonable timeouts/caching  
  - Unused PHP options turned off  

---

## ⚙️ Installation

```bash
cd /root && apt update && apt install -y curl
curl -fL https://wnmp.org/wnmp.sh -o wnmp.sh
chmod +x wnmp.sh
bash wnmp.sh
```

```bash
cd /root && apt update && apt install -y curl
curl -fL https://raw.githubusercontent.com/lowphpcom/wnmp/main/wnmp.sh -o wnmp.sh
chmod +x wnmp.sh
bash wnmp.sh
```

License: **GPLv3**  
Please execute commands using the root account on a completely clean system.

---

## 💡 Common Commands - Download and run bash wnmp.sh. The following commands can be executed from any directory.

| Purpose | Command |
|----------|----------|
| Normal Installation | `wnmp` |
| Standalone Installation | `wnmp install nginx` / `wnmp install php` / `wnmp install mariadb` / `wnmp install phpmyadmin` |
| Check Status | `wnmp status` |
| Fail2ban for SSH and Nginx Basic Auth | `wnmp fail2ban` |
| SSH Key Login | `wnmp sshkey` |
| Add WebDAV Account | `wnmp webdav` |
| Create New Virtual Host (with SSL) | `wnmp vhost` |
| Kernel/Network Optimization Only | `wnmp tool` #Verification command: ulimit -n && ulimit -u && sysctl --system | 
| Restart All Services | `wnmp restart` |
| Update Nginx | `wnmp update nginx` # If phpMyAdmin is installed, enter its access password |
| Update PHP | `wnmp update php` # Then enter the target PHP version |
| Upgrade or downgrade MariaDB | `wnmp update mariadb` # Full backup followed by automatic data, account and grant restoration |
| Upgrade Mroonga independently | Menu 11 → 4, or `wnmp update mroonga` |
| Change MariaDB root password | Menu 20 or `wnmp mysqlpass` # Hidden input with confirmation; keeps local socket authentication |
| Cleanup | `wnmp remove` / `wnmp renginx` / `wnmp rephp` / `wnmp remariadb` / `wnmp rephpmyadmin` |
| SSL Renewal | `wnmp sshcheck` / `wnmp sshtest`  |
---

Fresh MariaDB installations and component updates in menu 11 offer the same series: 10.11, 11.4, 11.8 and 12.3. Their default complete versions are 10.11.20, 11.4.14, 11.8.10 and 12.3.4. Select a series, then enter a complete version or accept its default. A series outside the current Mroonga compatibility range is rejected. MariaDB 12.3 requires Mroonga 16.12 or later; cached source archives are checked.

Fresh installations require a root password. Updates use existing local administrative credentials without another password prompt, and stop if authentication or backup fails. Full SQL, program, configuration and stopped-server data backups are retained in `/home/wnmp-backups/mariadb/`. The target version initializes its own system tables, then restores application databases, routines, events, accounts, roles and grants automatically. Database access is paused during restoration. Failed updates attempt to restore the previous version, including when a downgrade encounters unsupported SQL or configuration. Newer database files are not opened directly by an older server.

Custom system metadata in `mysql` (such as time zone tables, replication settings or third-party plugins/UDFs) remains in the full backup and requires separate migration; Mroonga is rebuilt automatically.

An independent Mroonga upgrade downloads the latest upstream Groonga and Mroonga source archives on every run without asking for a version. After compiling both, WNMP dumps only the Mroonga table definitions and rows to `/home/wnmp-backups/mroonga/<timestamp>/tables.sql.gz`. It then stops MariaDB, reinstalls Groonga followed by Mroonga, and starts the existing MariaDB server to verify the loaded versions.

## 🌐 Optional Footer Badge

```html
<small>This server is built by <a href="https://wnmp.org" target="_blank" rel="noopener">wnmp.org</a> one-click installer</small>
```

---
Does it support one-click generation of SSH login keys?
Yes. Run wnmp sshkey

=====================================================================

⚠️ Important reminder: Before confirming you have saved the private key to your own computer

⚠️ Do not disconnect the current SSH session, or you will be unable to log back into the server!

=====================================================================

Save the private key to your local computer. You can then load the key in an SSH client for password-less login.

After configuring key-based login, the server will block all username/password logins.
---

---

## ❓ Why doesn’t WNMP provide a control panel?
**Because the most secure server is the one without a control panel.**

GUI-based panels (such as BT Panel) make server management easier,  
but they also introduce serious security and performance trade-offs:

- 🔓 Extra open ports (e.g. 8888) increase the attack surface;  
- ⚠️ Password-based SSH login invites brute-force attacks;  
- 🧩 Persistent daemons may lead to privilege escalation risks;  
- 🔄 Auto-updates and plugin systems reduce auditability.

**WNMP takes a completely different philosophy:**

- ✅ **SSH key-only authentication by default** — the industry’s most secure method;  
- ✅ **No web panel ports**, no long-running background processes;  
- ✅ **Fully transparent, scriptable, and version-controllable system**;  
- ✅ **Focus on host-level performance and security baseline**, not GUI convenience.

WNMP is not a replacement for BT Panel —  
it’s an **engineer-oriented deployment template** designed for transparency, control, and maximum security.  
**In WNMP, the command line *is* your control panel.**

> Panels trade security for convenience — WNMP restores control and trust.

## How to Install and Use WNMP on Windows?

Ensure you are using Windows 11. First, install the WSL subsystem.

Press Win+R to open the Run dialog, type `cmd`. Press Shift+Ctrl+Enter to open the Administrator Command Prompt.

`wsl -l -o` # to check if remote system lists are accessible. If successful, WSL is functioning properly.

`wsl --install debian` # or `wsl --install debian --web-download` # (Begin installing the Debian 13 subsystem. The first command execution may require a system restart or prompt for missing CPU virtualization support. Follow the on-screen instructions.)

After successful installation, you will be prompted to configure a standard account and password. Once configured, simply type: exit to exit the subsystem.

`wsl -d debian -u root` # Log into the Debian system as root

```bash
cd /root && apt update && apt install -y curl
curl -fL https://wnmp.org/wnmp.sh -o wnmp.sh
chmod +x wnmp.sh
bash wnmp.sh
```

```bash
cd /root && apt update && apt install -y curl
curl -fL https://raw.githubusercontent.com/lowphpcom/wnmp/main/wnmp.sh -o wnmp.sh
chmod +x wnmp.sh
bash wnmp.sh
```

Press Win + R to open the Run window, enter shell:startup and press Enter to enter the startup directory

Create a new wsl.vbs file and add the following content:
```bash
Set ws = CreateObject("Wscript.Shell")
ws.run "wsl -d debian", 0
' (ws.run "wsl -d ubuntu", 0)
```
After initialization completes, the subsystem will have the SSH server installed. Restart your computer as prompted, then you can log into your WSL Debian subsystem using an SSH client just like a regular server VPS.

Login address: 127.0.0.1 Port: 22

Additional WSL commands: In the Windows cmd environment (not the subsystem shell console):

`wsl -l -v` # View list of installed systems
`wsl --shutdown` # Stop the subsystem
`wsl --unregister debian` # Unregister the subsystem

To enable LAN access to the subsystem, navigate to the `C:\Users\[username]` directory. Replace [username] with your actual Windows login name.

Create a new .wslconfig file and add the following content:
```bash
[wsl2]
networkingMode=Mirrored
dnsTunneling=true
firewall=true
autoProxy=true
[experimental]
hostAddressLoopback=true
```
Run the following command in an administrator PowerShell window to configure Hyper-V firewall settings for inbound connections:

`Set-NetFirewallHyperVVMSetting -Name '{40E0AC32-46A5-438A-A0B2-2B479E8F2E90}' -DefaultInboundAction Allow`

Restart your computer again. You can now log into the subsystem using the same LAN IP address as your local Windows system. Enter `ipconfig` in the cmd console to view your local LAN IP.

After restarting the computer, use an SSH client tool to access the subsystem and directly execute wnmp to begin deploying the web environment.

## Clarifying misconceptions about poor WSL performance

**WNMP recommends native Linux for production. When running on Windows, use WSL 2 and keep website source code and database files inside its Linux filesystem.** Choosing the right runtime and storage location is more useful than judging performance by the labels “Windows” or “virtual machine.”

### 1. Why prefer Linux?

Linux is a mainstream platform for web servers, with mature deployment, extension, and maintenance practices for Nginx, PHP, MariaDB, and the Mroonga full-text search engine provided by WNMP. Windows support differs between components; offering Windows executables does not imply identical features or concurrency capabilities. For example, [Nginx explicitly describes its Windows version](https://nginx.org/en/docs/windows.html) as beta and says that high performance and scalability should not be expected. WNMP therefore prefers native Linux for high concurrency and direct system tuning. Measure actual performance against your workload.

### 2. Windows Server and licensing costs

Here, “Windows server” means a server running a Windows Server edition. Compared with Linux, Windows Server generally adds commercial licensing costs, which a cloud provider may include in its instance pricing. Use a valid license: unauthorized use may breach Microsoft’s license terms and the provider’s policies, with possible service suspension depending on the provider. Enabling WSL does not remove the Windows licensing requirement.

### 3. File location is critical to WSL 2 performance

WSL 2 uses Hyper-V virtualization to run a real Linux kernel in a lightweight virtual machine. File access between Windows and Linux is convenient for interoperability, but accessing Windows drives through `/mnt/c` or `/mnt/d` crosses filesystem boundaries. Frequent source-code, small-file, or database operations can make this a bottleneck. Such results alone do not establish that WSL 2 is unsuitable for high concurrency.

**Deploy sites inside the WSL 2 Linux filesystem, such as WNMP’s default `/home/wwwroot`, and keep database data in a Linux directory as well.** A Windows mount such as `/mnt/d/your-site` should not be the default storage choice when optimizing performance. Even if the WSL 2 virtual disk file is physically stored on the Windows D: drive, accessing the Linux filesystem inside that disk is different from accessing Windows files through `/mnt/d`. [Microsoft also recommends](https://learn.microsoft.com/en-us/windows/wsl/filesystems) keeping project files in the Linux filesystem when using Linux tools for better performance.

### 4. Use SSH to manage WSL like a Linux server

After completing WNMP’s WSL initialization and SSH setup in the preceding installation guide, connect with an SSH client to deploy source code, install components, and manage services inside Linux, just as you would on a remote Linux server. SSH provides the management connection; WSL 2 provides the Linux runtime, and storage location affects filesystem performance. Enabling SSH does not itself improve disk performance.

### 5. Check version requirements and maintain updates

Availability of WSL does not mean every Windows version supports the same features. Some Windows 10 versions support WSL 2; Windows Server 2019 provides WSL 1 and does not support WSL 2. Prefer a Windows 11 release that is still supported, or an updated Windows Server 2022 / 2025 system with WSL 2 support. Hardware virtualization must be available; if Windows itself runs in a cloud instance or virtual machine, the platform must also support nested virtualization. See [Microsoft’s Windows Server installation guide](https://learn.microsoft.com/en-us/windows/wsl/install-on-server) for the requirements.

Maintain security updates for Windows, WSL, the Linux distribution, and the installed components. Avoid stripped-down systems that disable required components or indefinitely block security updates. WSL itself continues to receive improvements and can be updated with `wsl --update`. Validate production upgrades during a planned maintenance window.

### 6. How do local, LAN, and public access work?

With the service running, the correct listening address, no conflicting port, and working localhost forwarding, Windows applications can usually reach WSL services at `127.0.0.1:service-port`, such as `127.0.0.1:22` for SSH. This forwards access to individual service ports; enabling WSL does not redirect the entire `127.0.0.1` address to Linux.

LAN access depends on the network mode. WSL 2’s default NAT mode generally requires port forwarding. On Windows 11 22H2 or later with mirrored networking support, configure mirrored mode as described in the preceding guide and allow the required inbound ports through the Windows / Hyper-V firewalls. Services can then be reached through the Windows host’s LAN IP address, provided they listen on an address that accepts external connections.

Public access can use the public IP through which the Windows host serves traffic, but the complete path to the WSL service must be configured, including cloud security groups, host firewalls, and router port mappings or NAT forwarding where applicable. **Enabling WSL does not automatically expose services to the internet.** See [Microsoft’s WSL networking documentation](https://learn.microsoft.com/en-us/windows/wsl/networking) for differences between versions and network modes.

### What does CJK mean?

CJK stands for Chinese, Japanese, and Korean. Mroonga, provided by WNMP, is a Groonga-based full-text search storage engine that supports full-text search in these languages.

---

## 📖 License

Released under the **GNU General Public License v3.0 (GPLv3)**  
You may use, modify, and redistribute under the same license terms.

---

---

This project targets controlled environments and experienced users, and intentionally performs system- and kernel-level tuning.
Users who are not comfortable with these design decisions are advised not to use this project.
The issue tracker is reserved for reproducible functional bugs only.

---



## 🤝 Community

- **Official Site:** [https://wnmp.org](https://wnmp.org)
- **QQ Group:** 1075305476  
- **Telegram:** [t.me/wnmps](https://t.me/wnmps)
- **License:** [GNU GPLv3](https://www.gnu.org/licenses/gpl-3.0.html)
