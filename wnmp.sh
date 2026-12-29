#!/usr/bin/env bash
# WNMP Setup Script
# Copyright (C) 2026 wnmp.org
# Website: https://wnmp.org
# License: GNU General Public License v3.0 (GPLv3)
# Version: 1.81
# v1.81 2026-12-29 MariaDB security update. New installations and wnmp update mariadb now default to 10.11.20, 11.4.14, 11.8.10 and 12.3.4. These releases fix all 13 vulnerabilities in DSA-6735-1. On existing servers, run wnmp update to refresh the script. Verify your backup, then run wnmp update mariadb during a maintenance window. Select your current series and press Enter to accept the default version. The database will be offline during part of the upgrade. https://mariadb.com/docs/server/security/cve/community-server
# v1.80 2026-12-21 Fail2ban now protects WebDAV and phpMyAdmin alongside SSH. Five failed Basic Auth attempts from one IP in 10 minutes trigger a one-hour ban. Repeat bans can last up to seven days. LowPHP now routes /sse streams through a per-site socket. New LowPHP sites default to same-origin access. On existing servers, run wnmp update, then wnmp fail2ban. Check both jails with wnmp status.
# v1.79 2026-12-19 acme.sh certificate issuance and renewal. WNMP now requests ec-384 keys for domains, reverse proxies, short-lived IP certificates and sites missing an acme.sh record. If issuance fails, new sites skip certificate installation and keep serving HTTP. Run wnmp update to upgrade. If automatic renewal is enabled, run wnmp ssl rewrite afterwards to refresh the daily renewal script. https://letsencrypt.org/2026/12/03/crypto-algorithms/
# v1.78 2026-12-17 PHP security update. Full installations, standalone PHP installations and wnmp update php now default to PHP 8.2.37, 8.3.38, 8.4.29, 8.5.14 and 8.6.1. To upgrade an existing installation, run wnmp update and then wnmp update php. Press Enter to stay on your current PHP series. Verify the result with php -v. https://www.php.net/archive/2026.php#2026-12-17-1
# v1.77 2026-12-10 Default to Nginx 1.31.11 for full installations, standalone Nginx installations and wnmp update nginx. The official Nginx changelog lists the six security fixes. https://nginx.org/en/CHANGES
# v1.76 2026-12-09 Add an independent Mroonga upgrade in menu 11, option 4 (wnmp update mroonga). Back up only Mroonga tables, reinstall the latest upstream Groonga and Mroonga, and verify the loaded versions after restarting MariaDB.
# 2026-12-01 lowphp routing: reject PHP paths with HTTP 403 before redirects or static-file handling; PHP-FPM sites are unchanged.
# 2026-12-01 PHP repair: always download and validate PIE, remove its cache when purging PHP, and strip Swoole loaders from restored PHP 8.6 configuration.
# v1.75 2026-12-01 Prepare lowphp deployment: rename the PHP 8.6 installation/update label to php8.6 (lowphp), add PHP-FPM/lowphp selection to new virtual hosts, and inject per-domain Unix socket upstreams with lowphp.conf instead of enable-php.conf for both HTTP and HTTPS. Protect /low and /runtime before runtime handlers. Preserve lowphp.conf in Nginx backups and reuse an existing /home/passwd/.default without prompting or overwriting it. Nginx remains at the latest published mainline 1.31.10. English/Chinese scripts and documentation are synchronized to v1.75.
# v1.74 2026-11-24 Nginx security update: full/standalone installations and wnmp update nginx now default to 1.31.10 in both the English and Chinese scripts. Released on 2026-11-23, 1.31.10 fixes excessive CPU usage in TLS 1.3 with ssl_early_data (CVE-2026-132779) and a separate CPU hogging issue with SSL upstream connections. The fixed stable release is 1.30.8, available by entering it manually at the upgrade prompt. Run wnmp update, then wnmp update nginx; accept 1.31.10 and verify with nginx -v. Updating the script alone does not upgrade an installed Nginx. Versioned source cache filenames, PHP defaults, extension choices and pinned security sources are unchanged. English/Chinese scripts, READMEs, website pages and release metadata are synchronized to v1.74.
# v1.73 2026-11-19 Added PHP 8.6.0 final to full/standalone installation, component upgrades and PHP/FPM configuration. PHP 8.2–8.5 defaults remain 8.2.36, 8.3.37, 8.4.28 and 8.5.13. All six PHP 8.6 Swoole builds tested (v6.1.4, v6.2.6 full/minimal, v6.3.0-rc1, and master full/minimal) failed, so its menu reads php8.6 (no Swoole), skips Swoole/liburing and removes restored Swoole loading directives. PHP 8.6 uses built-in OPcache. Redis 6.3.0 and APCu 5.1.28 also failed to compile; PHP 8.6 instead builds tested, SHA256-verified upstream development snapshots pinned to Redis 5b60b125aba3 and APCu fb2c942552a3. Stable inotify 3.0.1 passed. Isolated PHP-FPM/FastCGI, APCu read/write and inotify watch tests passed. Run wnmp update, then wnmp update php; enter 8.6.0 to switch an older series, or press Enter if already on 8.6. Applications requiring Swoole should stay on PHP 8.2–8.5. English/Chinese scripts, READMEs, website pages and release metadata are synchronized to v1.73.
# v1.72 2026-11-19 PHP security update: changed the PHP defaults for full installations, standalone PHP installations and wnmp update php to 8.5.13, 8.4.28, 8.3.37 and 8.2.36, released by PHP on 2026-11-19. Fixes include PHP-FPM request smuggling (CVE-2026-129289), PHP-FPM epoll use-after-free/local privilege escalation (CVE-2026-129291), and timezone-cache use-after-free/remote code execution (CVE-2026-129496); consult the official PHP ChangeLog for all fixes and affected branches. Existing users should run wnmp update, then wnmp update php, accept the default patch release for their installed PHP series, and verify with php -v. Updating the WNMP script alone does not upgrade an installed PHP. PHP remains limited to series 8.2–8.5. Synchronized English/Chinese scripts, READMEs, website version badges, download examples and release metadata to v1.72.
# v1.71 2026-11-19 Urgent Nginx security update: changed the default Nginx version to 1.31.9 for full/standalone installations and wnmp update nginx. Nginx 1.31.9 was released on 2026-11-18 with fixes for try_files/alias buffer overflow (CVE-2026-125283), HTTP/2 flow-control overflow (CVE-2026-123007), HTTP/2 and HTTP/3 use-after-free (CVE-2026-123633, CVE-2026-121810), resolver use-after-free (CVE-2026-123634), mail proxy use-after-free (CVE-2026-113425), stream client-certificate verification (CVE-2026-120967), PROXY protocol v2 crashes (CVE-2026-120993), stream ssl_preread security restriction bypass (CVE-2026-123640), and TLS request-body infinite loops (CVE-2026-118899). It also rejects header lines without a colon and excessive chunked-body framing overhead. Nginx and PHP use versioned source archive filenames for downloading, cache lookup and extraction (for example, nginx-1.31.9.tar.gz and php-8.5.12.tar.gz). Installation reuses only an archive matching the selected version; legacy nginx.tar.gz and php.tar.gz are ignored. Source directories and subsequent build, installation and configuration steps are unchanged. Run wnmp update, then wnmp update nginx and accept 1.31.9; verify with nginx -v. Updating the WNMP script alone does not upgrade an installed Nginx. English/Chinese script versions, documentation, website pages and release metadata are synchronized to v1.71.
# v1.70 2026-11-06 Added SSL menu option 7 and wnmp ssl force-ip [IPv4] to issue or force reissue IP certificates, including recovery after a failed first request without an existing certificate. Initial Nginx installation and IP reissuance now prefer public IPv4 addresses on local interfaces, then query external IP APIs while bypassing proxies, and prompt for a public IPv4 address if detection fails. Detected addresses can be overridden; command arguments or WNMP_PUBLIC_IP support an explicitly configured NAT address. Invalid, private and reserved addresses are rejected instead of requesting a certificate for unknown. Issuance explicitly uses ECC and the Let's Encrypt shortlived profile. Successful recovery verifies certificate validity, IP coverage and key matching, enables HTTPS on the default Nginx site, records the active IP and installs daily renewal. Failed issuance, deployment or Nginx configuration checks restore the previous files and attempt to restore the running service; failed Nginx startup also attempts rollback. Daily renewal can recover missing IP certificates and skips inactive IP records. Certificate checks, daily renewal and IP reissuance automatically clean up the exact invalid unknown_ecc and unknown ACME records, reporting removals. NAT servers still require public TCP port 80 to reach this server. Domain certificate issuance remains unchanged. English and Chinese scripts, documentation, local website pages and release metadata are synchronized.
# v1.69 2026-10-23 Added MariaDB upgrade/downgrade to component updates in menu 11 (wnmp update mariadb). Fresh installations and updates now share MariaDB series 10.11, 11.4, 11.8 and 12.3, with default complete versions 10.11.19, 11.4.13, 11.8.9 and 12.3.3. MariaDB series outside Mroonga compatibility, incomplete or mismatched versions and invalid source archives are rejected; MariaDB 12.3 requires Mroonga 16.12 or later, and cached Mroonga archives are checked. Updates use existing local administrative credentials without prompting for a root password, compile and verify the target version before stopping the database, and retain full SQL, program, configuration and stopped-server data backups under /home/wnmp-backups/mariadb/. Application databases, routines, events, triggers, accounts, roles and grants are restored automatically into newly initialized system tables while database access is paused; failed updates attempt to restore the previous version. Custom system metadata such as time zone tables, replication settings and third-party plugins/UDFs requires separate migration; Mroonga is rebuilt automatically. Added root password changes in menu 20 (wnmp mysqlpass) with hidden input, confirmation and preserved local socket authentication; fresh installations still require a root password. English and Chinese scripts and documentation are synchronized.
# v1.68 2026-10-22 Updated the default Nginx version to 1.31.8 for new installations and wnmp update nginx. Completed PHP security configuration for new installations and after restoring a backed-up php.ini: memory_limit = -1, post_max_size = 32M, and an individual upload limit of 16M while preserving smaller limits. Only PHP 8.5 receives fatal_error_backtraces = 0. Existing session settings and unrelated customizations are preserved; missing session.upload_progress.enabled = 0 and session.use_strict_mode = 1 directives are added idempotently. PHP-FPM enforces the memory and POST limits and the PHP 8.5 backtrace setting, and component updates verify worker restart. Generated Nginx default, HTTP/HTTPS site, and reverse-proxy configurations use client_max_body_size 32M. Deprecated session ID tuning and E_STRICT defaults were removed from new PHP templates. These measures supplement upgrading to patched PHP releases.
# Language channel: en
WNMP_LANG="en"

set -euo pipefail

set +u
: "${DEBUGINFOD_IMA_CERT_PATH:=}"
set -u
for v in WSL_DISTRO_NAME WSL_INTEROP WSLENV; do
  eval "export $v=\"\${$v:-}\""
done

export DEBIAN_FRONTEND=noninteractive

if [ "$(id -u)" -ne 0 ]; then
  echo "[-] Please run as root"
  exit 1
fi
IS_LAN=1
PUBLIC_IP=""
IS_CN=0
PROXY_MODE=${PROXY_MODE:-}
WNMP_INSTALL_COMPONENT="all"
SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
TARGET_PATH="/usr/local/bin/wnmp"

# Check before replacing the global command or changing any startup files.
wnmp_check_global_version() {
  local local_version global_version global_path
  local_version="$(sed -n 's/^# Version:[[:space:]]*//p' "$SCRIPT_PATH" | head -n1 | tr -d '\r')"
  [[ "$local_version" =~ ^[0-9]+(\.[0-9]+)*$ ]] || return 0

  for global_path in "$TARGET_PATH" "$(type -P wnmp || true)"; do
    [[ -f "$global_path" && -r "$global_path" && ! "$global_path" -ef "$SCRIPT_PATH" ]] || continue
    global_version="$(sed -n 's/^# Version:[[:space:]]*//p' "$global_path" | head -n1 | tr -d '\r')"
    [[ "$global_version" =~ ^[0-9]+(\.[0-9]+)*$ ]] || continue
    if [[ "$global_version" != "$local_version" &&
          "$(printf '%s\n%s\n' "$local_version" "$global_version" | sort -V | tail -n1)" == "$global_version" ]]; then
      echo "[init][ERROR] Refusing to run this older WNMP script (${local_version}); the global command is newer (${global_version}): ${global_path}" >&2
      echo "[init] Run the global command instead: ${global_path}" >&2
      return 1
    fi
  done
  return 0
}

wnmp_check_global_version || exit 1
rm -rf /tmp/wnmp_proxy_choice

[ -e "${TARGET_PATH}" ] && [ "$(readlink -f "${TARGET_PATH}")" != "${SCRIPT_PATH}" ] && rm -f "${TARGET_PATH}"
[ ! -e "${TARGET_PATH}" ] && cp "${SCRIPT_PATH}" "${TARGET_PATH}" && chmod +x "${TARGET_PATH}"


LOGFILE="/root/logwnmp.log"

if [[ -f "$LOGFILE" ]]; then
  mv -f "$LOGFILE" "${LOGFILE%.*}-$(date +%F-%H%M%S).log"
fi

export LC_BYOBU="${LC_BYOBU-}"

export PATH="/usr/local/php/bin:/usr/local/mariadb/bin:${PATH}"

if [[ -t 1 && -z "${WNMP_UNDER_SCRIPT:-}" ]]; then
  if command -v script >/dev/null 2>&1; then
    export WNMP_UNDER_SCRIPT=1
    exec script -qef -c "env PATH=\"$PATH\" SYSTEMD_COLORS=1 SYSTEMD_PAGER=cat bash --noprofile --norc '$0' $*" "$LOGFILE"
  else
    echo "[WARN] 'script' not found; continuing without logging to file."
  fi
fi
WNMPDIR="/root/sourcewnmp"
mkdir -p "$WNMPDIR"

red()    { echo -e "\033[31m$*\033[0m"; }
green()  { echo -e "\033[32m$*\033[0m"; }
yellow() { echo -e "\033[33m$*\033[0m"; }
blue()   { echo -e "\033[36m$*\033[0m"; }

echo
green  "============================================================"
green  " [init] WNMP one-click installer started"
green  " [init] https://wnmp.org"
green  " [init] Logs saved to: ${LOGFILE}"
green  " [init] Start time: $(date '+%F %T')"
  green  " [init] Version: 1.81"
green  "============================================================"
echo
sleep 1

usage() {
  cat <<'USAGE'
Usage:
  wnmp               # Show interactive menu
  wnmp install       # Normal installation
  wnmp install [nginx|php|mariadb|phpmyadmin] # Install one component only
  wnmp status        # Show service status
  wnmp sshkey        # Manage SSH key login or restore password login
  wnmp webdav [domain]        # Add a WebDAV account
  wnmp vhost         # Create a virtual host (with SSL certificate)
  wnmp vhost del     # Delete a virtual host
  wnmp proxy         # Manage Nginx reverse proxy entries
  wnmp proxy edit    # Modify an existing reverse proxy
  wnmp proxy del     # Delete a reverse proxy configuration
  wnmp proxy ssl [domain] # Issue/configure SSL for a reverse proxy
  wnmp tool          # Kernel / network tuning only
  wnmp restart       # Restart services
  wnmp update        # Update WNMP script itself
  wnmp update nginx  # Update Nginx, then enter the target version
  wnmp update php    # Update PHP, then enter the target version
  wnmp update mariadb # Upgrade/downgrade MariaDB with full backup and restore
  wnmp update mroonga # Reinstall the latest Groonga and Mroonga with a Mroonga table backup
  wnmp mysqlpass     # Change the MariaDB root password
  wnmp remove        # Uninstall everything
  wnmp renginx       # Uninstall Nginx
  wnmp rephp         # Uninstall PHP
  wnmp remariadb     # Uninstall MariaDB
  wnmp rephpmyadmin  # Uninstall phpMyAdmin
  wnmp fixsshd       # Self-check and attempt to fix sshd
  wnmp ssl [rewrite|check|run|force [domain]|force-ip [IPv4]] # SSL certificate management
  WNMP_PUBLIC_IP=YOUR_PUBLIC_IPV4 wnmp install nginx # Specify the public IPv4 behind NAT
  wnmp dns [provider] # Configure ACME DNS API credentials (cf, dp, cx, gd, aws, ali, linode, freedns, he, namesilo, dgon, namecom)
  wnmp devssl        # Self-signed certificate
  wnmp sslcheck      # Install Certificate Renewal Script
  wnmp ssltest       # Perform SSL detection
  wnmp cf            # Install Cloudflare real IP update task
  wnmp fail2ban      # Protect SSH and Nginx Basic Auth with Fail2ban
  wnmp time sync     # Install and enable system time synchronization
  wnmp time timezone [Region/City] # Set the system timezone (default: UTC)
  wnmp -h|--help     # Show help
USAGE
}

# Configure acme.sh DNS API credentials. Values are stored in account.conf with
# restrictive permissions so subsequent vhost issuance and renewals can reuse them.
dns_provider_menu() {
  local requested_provider="${1:-}"
  local acme_home="${ACME_HOME:-$HOME/.acme.sh}"
  local conf="${acme_home}/account.conf"
  mkdir -p "$acme_home"
  touch "$conf"
  chmod 600 "$conf"
  _dns_set() {
    local key="$1" value="$2" escaped full_key
    full_key="SAVED_${key}"
    escaped="${value//\\/\\\\}"
    escaped="${escaped//\'/\\\'}"
    sed -i "/^${full_key}=/{d;}" "$conf"
    printf "%s='%s'\n" "$full_key" "$escaped" >> "$conf"
  }
  _dns_read() {
    local key="$1" value=""
    value="${!key:-}"
    if [[ -z "$value" && -f "$conf" ]]; then
      value="$(sed -n "s/^SAVED_${key}='\\(.*\\)'$/\\1/p" "$conf" | tail -n1)"
    fi
    printf '%s' "$value"
  }
  while true; do
    echo
    green "============================================================"
    green " ACME DNS API Provider"
    green "============================================================"
    cat <<'DNS_MENU'
  1) Cloudflare (cf)      - CF_Token
  2) DNSPod (dp)          - DP_Id + DP_Key
  3) ClouDNS (cx)         - CLOUDNS_AUTH_ID + CLOUDNS_AUTH_PASSWORD
  4) GoDaddy (gd)         - GD_Key + GD_Secret
  5) AWS Route53 (aws)    - AWS_ACCESS_KEY_ID + AWS_SECRET_ACCESS_KEY
  6) Aliyun (ali)         - Ali_Key + Ali_Secret
  7) Linode (linode)      - LINODE_V4_API_KEY
  8) FreeDNS (freedns)    - FREEDSNS_User + FREEDSNS_Password
  9) HE.net (he)          - HE_Username + HE_Password
 10) NameSilo (namesilo)  - Namesilo_Key
 11) DigitalOcean (dgon) - DO_API_KEY
 12) Name.com (namecom)   - Namecom_Username + Namecom_Token
 13) Webroot only (disable DNS API)
  0) Back
DNS_MENU
    local choice provider v1 v2
    if [[ -n "$requested_provider" ]]; then
      case "$requested_provider" in cf) choice=1;; dp) choice=2;; cx|cloudns) choice=3;; gd) choice=4;; aws) choice=5;; ali) choice=6;; linode) choice=7;; freedns) choice=8;; he) choice=9;; namesilo) choice=10;; dgon|do|digitalocean) choice=11;; namecom) choice=12;; webroot) choice=13;; *) choice="";; esac
      requested_provider=""
    else
      read -rp "Please select [0-13]: " choice || true
    fi
    case "$choice" in
      1)
        provider=cf
        read -rp "Cloudflare credential type [token/key] (token): " mode
        mode="${mode:-token}"
        if [[ "${mode,,}" == "key" ]]; then
          read -rsp "Cloudflare Global API Key: " v1; echo
          read -rp "Cloudflare account email: " v2
          [[ -n "$v1" && -n "$v2" ]] || { echo "[dns] API key and email are required."; continue; }
          _dns_set CF_Key "$v1"; _dns_set CF_Email "$v2"
          echo "[dns] Cloudflare key/email saved (masked)."
        else
          read -rsp "Cloudflare API Token: " v1; echo
          [[ -n "$v1" ]] || { echo "[dns] Token cannot be empty."; continue; }
          _dns_set CF_Token "$v1"
          echo "[dns] Cloudflare token saved (masked)."
        fi
        ;;
      2)
        provider=dp
        read -rp "DNSPod API ID: " v1
        read -rsp "DNSPod API Token: " v2; echo
        [[ -n "$v1" && -n "$v2" ]] || { echo "[dns] ID and token are required."; continue; }
        _dns_set DP_Id "$v1"; _dns_set DP_Key "$v2"
        echo "[dns] DNSPod credentials saved (masked)."
        ;;
      3)
        provider=cloudns
        read -rp "ClouDNS Auth ID: " v1
        read -rsp "ClouDNS Auth Password: " v2; echo
        [[ -n "$v1" && -n "$v2" ]] || { echo "[dns] Key and secret are required."; continue; }
        _dns_set CLOUDNS_AUTH_ID "$v1"; _dns_set CLOUDNS_AUTH_PASSWORD "$v2"
        echo "[dns] ClouDNS credentials saved (masked)."
        ;;
      4)
        provider=gd
        read -rp "GoDaddy API Key: " v1
        read -rsp "GoDaddy API Secret: " v2; echo
        [[ -n "$v1" && -n "$v2" ]] || { echo "[dns] Key and secret are required."; continue; }
        _dns_set GD_Key "$v1"; _dns_set GD_Secret "$v2"
        echo "[dns] GoDaddy credentials saved (masked)."
        ;;
      5)
        provider=aws
        read -rp "AWS Access Key ID: " v1
        read -rsp "AWS Secret Access Key: " v2; echo
        [[ -n "$v1" && -n "$v2" ]] || { echo "[dns] Access key and secret are required."; continue; }
        _dns_set AWS_ACCESS_KEY_ID "$v1"; _dns_set AWS_SECRET_ACCESS_KEY "$v2"
        echo "[dns] AWS credentials saved (masked)."
        ;;
      6)
        provider=ali
        read -rp "Aliyun AccessKey ID: " v1
        read -rsp "Aliyun AccessKey Secret: " v2; echo
        [[ -n "$v1" && -n "$v2" ]] || { echo "[dns] AccessKey ID and secret are required."; continue; }
        _dns_set Ali_Key "$v1"; _dns_set Ali_Secret "$v2"
        echo "[dns] Aliyun credentials saved (masked)."
        ;;
      7)
        provider=linode_v4
        read -rsp "Linode API Token: " v1; echo
        [[ -n "$v1" ]] || { echo "[dns] Token cannot be empty."; continue; }
        _dns_set LINODE_V4_API_KEY "$v1"
        echo "[dns] Linode token saved (masked)."
        ;;
      8)
        provider=freedns
        read -rp "FreeDNS username: " v1
        read -rsp "FreeDNS password: " v2; echo
        [[ -n "$v1" && -n "$v2" ]] || { echo "[dns] Username and password are required."; continue; }
        _dns_set FREEDSNS_User "$v1"; _dns_set FREEDSNS_Password "$v2"
        echo "[dns] FreeDNS credentials saved (masked)."
        ;;
      9)
        provider=he
        read -rp "HE.net username: " v1
        read -rsp "HE.net password: " v2; echo
        [[ -n "$v1" && -n "$v2" ]] || { echo "[dns] Username and password are required."; continue; }
        _dns_set HE_Username "$v1"; _dns_set HE_Password "$v2"
        echo "[dns] HE.net credentials saved (masked)."
        ;;
      10)
        provider=namesilo
        read -rsp "NameSilo API Key: " v1; echo
        [[ -n "$v1" ]] || { echo "[dns] API key cannot be empty."; continue; }
        _dns_set Namesilo_Key "$v1"
        echo "[dns] NameSilo key saved (masked)."
        ;;
      11)
        provider=dgon
        read -rsp "DigitalOcean API Token: " v1; echo
        [[ -n "$v1" ]] || { echo "[dns] Token cannot be empty."; continue; }
        _dns_set DO_API_KEY "$v1"
        echo "[dns] DigitalOcean token saved (masked)."
        ;;
      12)
        provider=namecom
        read -rp "Name.com username: " v1
        read -rsp "Name.com token: " v2; echo
        [[ -n "$v1" && -n "$v2" ]] || { echo "[dns] Username and token are required."; continue; }
        _dns_set Namecom_Username "$v1"; _dns_set Namecom_Token "$v2"
        echo "[dns] Name.com credentials saved (masked)."
        ;;
      13)
        provider=webroot
        ;;
      0) return 0 ;;
      *) echo "[dns] Invalid selection: $choice"; continue ;;
    esac
    _dns_set WNMP_DNS_PROVIDER "$provider"
    echo "[dns] Provider selected: $provider"
    return 0
  done
}

dns_provider_command() {
  case "${1:-}" in
    cf|dp|cx|cloudns|gd|aws|ali|linode|linode_v4|freedns|he|namesilo|dgon|do|digitalocean|namecom|webroot)
      local wanted="$1"
      dns_provider_menu "$wanted"
      ;;
    *) dns_provider_menu ;;
  esac
}

dns_get_value() {
  local key="$1" conf="${ACME_HOME:-$HOME/.acme.sh}/account.conf" value=""
  value="${!key:-}"
  if [[ -z "$value" && -f "$conf" ]]; then
    value="$(sed -n "s/^SAVED_${key}='\\(.*\\)'$/\\1/p" "$conf" | tail -n1)"
  fi
  printf '%s' "$value"
}
# Keep authentication logs outside the web server's writable site directories.
wnmp_prepare_auth_log() {
  local log=/var/log/wnmp/nginx_auth_error.log
  install -d -m 0751 /var/log/wnmp || return 1
  [[ ! -L "$log" ]] || return 1
  [[ -f "$log" ]] || install -m 0600 /dev/null "$log"
}

# Only migrate WNMP's own Basic Auth locations. Validate both services before reloading.
wnmp_configure_nginx_auth() {
  wnmp_prepare_auth_log || return 1
  python3 - <<'PY'
import os
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

root = Path('/usr/local/nginx')
nginx = str(root / 'sbin/nginx')
guard = 'if (-f /run/fail2ban/wnmp-nginx-auth/$remote_addr) { return 403; }'
location = re.compile(r'^(?P<indent>[ \t]*)location \^~ /(?P<app>webdav|phpmyadmin)/ \{[ \t]*\n'
                      r'(?P<body>.*?)^(?P=indent)\}[ \t]*$', re.M | re.S)
changes = {}

def protect(match):
    block, indent, app, body = match.group(0, 'indent', 'app', 'body')
    userfile = '.default' if app == 'phpmyadmin' else '.$host'
    key = 'auth_basic_user_file /home/passwd/' + userfile + ';'
    lines = [line.strip() for line in body.splitlines()]
    if 'auth_basic "WebDAV Authentication";' not in lines or key not in lines:
        print('[WARN] Custom auth settings, skipped', path)
        return block
    if 'error_log /var/log/wnmp/nginx_auth_error.log error;' in lines and 'auth_delay 2s;' in lines:
        return block
    # A domain must already serve phpMyAdmin with WNMP's standard PHP handler.
    if app == 'phpmyadmin' and path != root / 'nginx.conf':
        expected = ['include enable-php.conf;', 'auth_basic "WebDAV Authentication";', key]
        if sorted(line for line in lines if line and not line.startswith('#')) != sorted(expected):
            print('[WARN] Custom auth settings, skipped', path)
            return block
    if re.search(r'^\s*(?:auth_delay|error_log|open_file_cache|auth_request|satisfy|location)\s', body, re.M):
        print('[WARN] Custom auth settings, skipped', path)
        return block
    # PHP has a nested regex location. A parent location's rewrite rules do not run there.
    prefix = indent if app == 'phpmyadmin' else indent + '    '
    check = prefix + 'open_file_cache off;\n' + prefix + guard + '\n'
    if app == 'phpmyadmin':
        block = check + block
    else:
        block = block.replace('\n', '\n' + check, 1)
    extra = ('\n' + indent + '    auth_delay 2s;\n' + indent +
             '    error_log /var/log/wnmp/nginx_auth_error.log error;')
    return re.sub(r'^[ \t]*' + re.escape(key) + r'[ \t]*$', lambda m: m[0] + extra,
                  block, count=1, flags=re.M)

for path in [root / 'nginx.conf', *sorted((root / 'vhost').glob('*.conf'))]:
    if path.is_symlink() or not path.is_file():
        print('[WARN] Not a regular file, skipped', path)
        continue
    original = path.read_bytes().decode('utf-8', 'surrogateescape')
    updated = location.sub(protect, original)
    if original != updated:
        changes[path] = updated

reload_nginx = bool(changes)
changes[Path('/etc/fail2ban/action.d/wnmp-nginx-auth.conf')] = """[Definition]
actionstart = install -d -m 0755 /run/fail2ban/wnmp-nginx-auth
actionban = touch /run/fail2ban/wnmp-nginx-auth/<ip>
actionunban = rm -f /run/fail2ban/wnmp-nginx-auth/<ip>
"""
changes[Path('/etc/fail2ban/jail.d/wnmp-nginx-auth.local')] = """[wnmp-nginx-auth]
enabled = true
filter = nginx-http-auth
backend = auto
logpath = /var/log/wnmp/nginx_auth_error.log
usedns = no
port = http,https
maxretry = 5
findtime = 600
bantime = 3600
bantime.increment = true
bantime.maxtime = 604800
action = wnmp-nginx-auth
         %(action_)s
"""
changes[Path('/etc/logrotate.d/wnmp-nginx-auth')] = """/var/log/wnmp/nginx_auth_error.log {
    daily
    rotate 7
    missingok
    notifempty
    compress
    delaycompress
    create 0600 root root
    postrotate
        if [ -s /usr/local/nginx/nginx.pid ]; then
            /usr/local/nginx/sbin/nginx -s reopen
        fi
    endscript
}
"""

backups = {}
try:
    for path, content in changes.items():
        if path.is_symlink():
            raise RuntimeError(str(path))
        data = content.encode('utf-8', 'surrogateescape')
        if path.exists() and path.read_bytes() == data:
            continue
        path.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
            tmp.write(data)
        try:
            backup = None
            if path.exists():
                backup = str(path) + '.wnmp-' + Path(tmp.name).name + '.bak'
                original = path.stat()
                os.chown(tmp.name, original.st_uid, original.st_gid)
                shutil.copymode(path, tmp.name)
                os.link(path, backup)
            else:
                os.chmod(tmp.name, 0o644)
            os.replace(tmp.name, path)
            backups[path] = backup
        finally:
            if os.path.exists(tmp.name):
                os.unlink(tmp.name)
    subprocess.run([nginx, '-t'], check=True)
    subprocess.run(['fail2ban-client', '-t'], check=True)
    pid = root / 'nginx.pid'
    if reload_nginx and pid.is_file() and pid.read_text().strip().isdigit():
        subprocess.run([nginx, '-s', 'reload'], check=True)
except BaseException:
    for path, backup in backups.items():
        if backup:
            os.replace(backup, path)
        else:
            path.unlink()
    raise
for backup in backups.values():
    if backup:
        print('[backup]', backup)
PY
}

configure_fail2ban() {
  echo "=========================================="
  echo "[+] Installing and configuring fail2ban..."
  echo "=========================================="

  export DEBIAN_FRONTEND=noninteractive
  if command -v apt-get >/dev/null 2>&1; then
    env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY -u ALL_PROXY -u all_proxy \
      apt-get update >/dev/null 2>&1 || true
    env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY -u ALL_PROXY -u all_proxy \
      apt-get install -y fail2ban python3-systemd logrotate >/dev/null 2>&1 || \
    env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY -u ALL_PROXY -u all_proxy \
      apt-get install -y fail2ban python3-systemd logrotate || true
  else
    echo "[WARN] apt-get not found; skip fail2ban package install."
  fi

  if ! command -v fail2ban-client >/dev/null 2>&1; then
    echo "[WARN] fail2ban-client not found; package install may have failed."
    return 1
  fi

  local FAIL2BAN_CONFIG_DIR="/etc/fail2ban/fail2ban.d"
  local FAIL2BAN_CONFIG_FILE="${FAIL2BAN_CONFIG_DIR}/wnmp.local"
  local FAIL2BAN_JAIL_DIR="/etc/fail2ban/jail.d"
  local FAIL2BAN_JAIL_FILE="${FAIL2BAN_JAIL_DIR}/wnmp-sshd.local"

  install -d -m 0755 "$FAIL2BAN_CONFIG_DIR" "$FAIL2BAN_JAIL_DIR" || return 1
  install -d -m 0755 /run/fail2ban /var/run/fail2ban 2>/dev/null || true

  cat >"$FAIL2BAN_CONFIG_FILE" <<'EOF' || return 1
[Definition]
allowipv6 = auto
EOF
  cat >"$FAIL2BAN_JAIL_FILE" <<'EOF' || return 1
[sshd]
enabled = true
backend = systemd
EOF

  local nginx_auth=0 auth_error=0
  if [[ -x /usr/local/nginx/sbin/nginx && -f /usr/local/nginx/nginx.conf ]]; then
    if wnmp_configure_nginx_auth; then
      nginx_auth=1
    else
      echo "[WARN] Could not configure Nginx authentication protection." >&2
      auth_error=1
    fi
  fi
  if (( ! nginx_auth )) && ! fail2ban-client -t; then
    echo "[WARN] fail2ban configuration test failed."
    return 1
  fi

  systemctl daemon-reload 2>/dev/null || true
  systemctl unmask fail2ban 2>/dev/null || true
  systemctl reset-failed fail2ban 2>/dev/null || true
  systemctl enable fail2ban >/dev/null 2>&1 || systemctl enable fail2ban || true

  if systemctl is-active --quiet fail2ban; then
    fail2ban-client reload || return 1
  else
    systemctl start fail2ban || systemctl restart fail2ban || true
  fi

  local i
  for i in $(seq 1 30); do
    if fail2ban-client status sshd >/dev/null 2>&1 &&
       { (( nginx_auth == 0 )) || fail2ban-client status wnmp-nginx-auth >/dev/null 2>&1; }; then
      if (( auth_error )); then
        fail2ban-client status sshd || true
        return 1
      fi
      echo "[OK] fail2ban is configured and running."
      echo "  - ${FAIL2BAN_CONFIG_FILE}"
      echo "  - ${FAIL2BAN_JAIL_FILE}"
      if (( nginx_auth )); then echo "  - /etc/fail2ban/jail.d/wnmp-nginx-auth.local"; fi
      echo
      fail2ban-client status sshd || return 1
      if (( nginx_auth )); then
        fail2ban-client status wnmp-nginx-auth || return 1
      fi
      return 0
    fi
    systemctl is-active --quiet fail2ban 2>/dev/null || systemctl start fail2ban 2>/dev/null || true
    sleep 0.5
  done

  echo "[WARN] fail2ban configure failed or service not ready."
  echo "[*] fail2ban service status:"
  systemctl --no-pager --full status fail2ban 2>/dev/null || true
  echo "[*] Recent fail2ban logs:"
  journalctl -u fail2ban --no-pager -n 40 2>/dev/null || true
  return 1
}

time_sync() {
  echo "[+] Installing and enabling system time synchronization..."
  apt update
  apt install -y systemd-timesyncd
  if ! systemctl enable --now systemd-timesyncd; then
    red "[ERROR] Unable to enable systemd-timesyncd."
    return 1
  fi

  local can_ntp=""
  can_ntp="$(timedatectl show --property=CanNTP --value 2>/dev/null || true)"
  if [[ "$can_ntp" == "yes" ]]; then
    if timedatectl set-ntp true; then
      echo "[OK] System time synchronization is enabled."
    else
      yellow "[WARN] Unable to enable NTP through timedatectl."
    fi
  else
    yellow "[WARN] NTP is not controllable through timedatectl in this environment."
    yellow "[INFO] This is common in containers or WSL without CAP_SYS_TIME; synchronize time from the host instead."
  fi
  timedatectl status || true
}

set_timezone() {
  local timezone="${1:-}"

  if [[ -z "$timezone" ]]; then
    local input=""
    if [[ -r /dev/tty ]]; then
      read -rp "Timezone [UTC]: " input </dev/tty || true
    else
      read -rp "Timezone [UTC]: " input || true
    fi
    timezone="${input:-UTC}"
  fi

  timedatectl set-timezone "$timezone"
  echo "[OK] Timezone set to: $timezone"
  timedatectl status
}

time_management_menu() {
  local choice=""

  while true; do
    echo
    green "============================================================"
    green " Time Management"
    green "============================================================"
    timedatectl status 2>/dev/null || true
    cat <<'TIME_MENU'
  1) Synchronize system time (install and enable systemd-timesyncd)
  2) Set timezone (default: UTC)
  0) Return
TIME_MENU
    echo
    if [[ -r /dev/tty ]]; then
      read -rp "Please select [0-2]: " choice </dev/tty || true
    else
      read -rp "Please select [0-2]: " choice || true
    fi

    case "$choice" in
      1) time_sync ;;
      2) set_timezone ;;
      0) return 0 ;;
      *) echo "[setup] Invalid selection: $choice" ;;
    esac
  done
}

ssl_certificate_menu() {
  while true; do
    echo
    green "============================================================"
    green " SSL Certificate Management"
    green "============================================================"
    cat <<'SSL_MENU'
  1) Rewrite sslcheck and install the daily task
  2) SSL certificate detection (report only)
  3) Run sslcheck now (renew and install expiring certificates)
  4) Force reissue a deployed domain certificate
  5) Create a self-signed certificate
  6) Configure ACME DNS API provider
  7) Force reissue an IP certificate (supports first issuance)
  0) Back
SSL_MENU
    local choice=""
    if [[ -r /dev/tty ]]; then
      read -rp "Please select [0-7]: " choice </dev/tty || true
    else
      read -rp "Please select [0-7]: " choice || true
    fi
    case "$choice" in
      1) wnmp_sslcheck ;;
      2) wnmp_ssltest ;;
      3)
        if [[ -x /root/.acme.sh/sslcheck ]]; then
          /root/.acme.sh/sslcheck
        else
          echo "[ssl] sslcheck is not installed. Select option 1 first."
        fi
        ;;
      4) wnmp_ssl_force_issue ;;
      5) devssl ;;
      6) dns_provider_menu ;;
      7) wnmp_ssl_force_ip_issue || true ;;
      0) return 0 ;;
      *) echo "[ssl] Invalid selection: $choice" ;;
    esac
  done
}

ssl_certificate_command() {
  local action="${1:-}"
  shift || true
  case "$action" in
    rewrite|install|setup) wnmp_sslcheck ;;
    check|test|detect) wnmp_ssltest ;;
    run|renew|execute)
      if [[ -x /root/.acme.sh/sslcheck ]]; then
        /root/.acme.sh/sslcheck
      else
        echo "[ssl] sslcheck is not installed. Run: wnmp ssl rewrite"
        return 1
      fi
      ;;
    force|reissue) wnmp_ssl_force_issue "${1:-}" ;;
    force-ip|reissue-ip) wnmp_ssl_force_ip_issue "${1:-}" ;;
    dev|devssl|self-signed) devssl ;;
    *) ssl_certificate_menu ;;
  esac
}

delete_components_menu() {
  while true; do
    echo
    green "============================================================"
    green " Delete Components"
    green "============================================================"
    cat <<'DELETE_MENU'
  1) Clean everything                 (wnmp remove)
  2) Clean Nginx only                 (wnmp renginx)
  3) Clean PHP only                   (wnmp rephp)
  4) Clean MariaDB only               (wnmp remariadb)
  5) Clean phpMyAdmin only            (wnmp rephpmyadmin)
  0) Back
DELETE_MENU
    echo
    local choice=""
    if [[ -r /dev/tty ]]; then
      read -rp "Please select [0-5]: " choice </dev/tty || true
    else
      read -rp "Please select [0-5]: " choice || true
    fi
    case "${choice}" in
      1) remove ;;
      2) renginx ;;
      3) rephp ;;
      4) remariadb ;;
      5) rephpmyadmin ;;
      0) return 0 ;;
      *) echo "[setup] Invalid selection: ${choice}" ;;
    esac
  done
}

upgrade_components_menu() {
  while true; do
    echo
    green "============================================================"
    green " Upgrade Components"
    green "============================================================"
    cat <<'UPGRADE_MENU'
  1) Upgrade or downgrade Nginx       (wnmp update nginx)
  2) Upgrade or downgrade PHP         (wnmp update php)
  3) Upgrade or downgrade MariaDB     (wnmp update mariadb)
  4) Upgrade Mroonga to the latest    (wnmp update mroonga)
  0) Back
UPGRADE_MENU
    echo
    local choice=""
    if [[ -r /dev/tty ]]; then
      read -rp "Please select [0-4]: " choice </dev/tty || true
    else
      read -rp "Please select [0-4]: " choice || true
    fi
    case "${choice}" in
      1) wnmp_update nginx; exit 0 ;;
      2) wnmp_update php; exit 0 ;;
      3) wnmp_update mariadb; exit 0 ;;
      4) wnmp_update mroonga; exit $? ;;
      0) return 0 ;;
      *) echo "[setup] Invalid selection: ${choice}" ;;
    esac
  done
}

install_components_menu() {
  while true; do
    echo
    green "============================================================"
    green " Install Components Separately"
    green "============================================================"
    cat <<'INSTALL_MENU'
  1) Install Nginx only               (wnmp install nginx)
  2) Install PHP only                 (wnmp install php)
  3) Install MariaDB only             (wnmp install mariadb)
  4) Install phpMyAdmin only          (wnmp install phpmyadmin)
  0) Back
INSTALL_MENU
    echo
    local choice=""
    if [[ -r /dev/tty ]]; then
      read -rp "Please select [0-4]: " choice </dev/tty || true
    else
      read -rp "Please select [0-4]: " choice || true
    fi
    case "${choice}" in
      1) WNMP_INSTALL_COMPONENT="nginx"; return 0 ;;
      2) WNMP_INSTALL_COMPONENT="php"; return 0 ;;
      3) WNMP_INSTALL_COMPONENT="mariadb"; return 0 ;;
      4) WNMP_INSTALL_COMPONENT="phpmyadmin"; return 0 ;;
      0) return 1 ;;
      *) echo "[setup] Invalid selection: ${choice}" ;;
    esac
  done
}

main_menu() {
  echo
  green "============================================================"
  green " WNMP Main Menu"
  green "============================================================"
  cat <<'MENU'
  1) Normal installation                 (wnmp install)
  2) Install components separately       (Nginx / PHP / MariaDB / phpMyAdmin)
  3) Show service status                 (wnmp status)
  4) Manage SSH login                    (wnmp sshkey)
  5) Add a WebDAV account                (wnmp webdav)
  6) Create a virtual host (with SSL)    (wnmp vhost)
  7) Delete a virtual host               (wnmp vhost del)
  8) Kernel / network tuning only        (wnmp tool)
  9) Restart services                    (wnmp restart)
 10) Delete components                   (wnmp remove / renginx / rephp / remariadb / rephpmyadmin)
 11) Update components                  (Nginx / PHP / MariaDB)
 12) Self-check and attempt to fix sshd  (wnmp fixsshd)
 13) SSL certificate management          (wnmp ssl)
 14) Configure ACME DNS API provider     (wnmp dns)
 15) Install Cloudflare real IP task     (wnmp cf)
 16) Fail2ban for SSH and Nginx          (wnmp fail2ban)
 17) Nginx reverse proxy management      (wnmp proxy)
 18) Update WNMP script                  (wnmp update / wnmp update force)
 19) Time management                     (wnmp time)
 20) Change MariaDB root password        (wnmp mysqlpass)
  0) Exit
MENU
  echo
  local choice=""
  if [[ -r /dev/tty ]]; then
      read -rp "Please select [0-20]: " choice </dev/tty || true
  else
      read -rp "Please select [0-20]: " choice || true
  fi

  case "${choice}" in
    1) return 0 ;;
    2) if install_components_menu; then return 0; else main_menu; exit 0; fi ;;
    3) status ;;
    4) sshkey; main_menu; exit 0 ;;
    5) webdav; exit 0 ;;
    6) vhost; exit 0 ;;
    7) vhost_del; exit 0 ;;
    8) tool ;;
    9) restart ;;
    10) delete_components_menu; main_menu; exit 0 ;;
    11) upgrade_components_menu; main_menu; exit 0 ;;
    12) fixsshd; exit 0 ;;
    13) ssl_certificate_menu; main_menu; exit 0 ;;
    14) dns_provider_menu; main_menu; exit 0 ;;
    15) cf; exit 0 ;;
    16) configure_fail2ban; exit 0 ;;
    17) reverse_proxy_menu; main_menu; exit 0 ;;
    18) wnmp_update; exit 0 ;;
    19) time_management_menu; main_menu; exit 0 ;;
    20) wnmp_change_mysql_password; main_menu; exit 0 ;;
    0) echo "[info] Bye."; exit 0 ;;
    *) echo "[setup] Invalid selection: ${choice}"; usage; exit 1 ;;
  esac
}


service_exists() {
  local svc="$1"
  local load_state
  load_state="$(systemctl show "${svc}.service" --property=LoadState --value 2>/dev/null || true)"
  [[ -n "$load_state" && "$load_state" != "not-found" ]]
}

status() {

  for svc in nginx php-fpm mariadb; do
    if service_exists "$svc"; then
      echo "▶ ${svc} status:"
      systemctl --no-pager --full status "$svc" || true
      echo
    else
      echo "⚠️  ${svc} service not found, skipped."
    fi
  done

  echo "▶ fail2ban status:"
  if service_exists fail2ban; then
    systemctl --no-pager --full status fail2ban || true
    if command -v fail2ban-client >/dev/null 2>&1; then
      echo
      fail2ban-client status || true
      echo
      echo "▶ fail2ban sshd jail status:"
      fail2ban-client status sshd || true
      if [[ -f /etc/fail2ban/jail.d/wnmp-nginx-auth.local ]]; then
        echo "▶ fail2ban Nginx Basic Auth jail status:"
        fail2ban-client status wnmp-nginx-auth || true
      fi
    fi
  else
    echo "⚠️  fail2ban service not found."
  fi

  exit 0
}
restart() {

  for svc in nginx php-fpm mariadb; do
    if service_exists "$svc"; then
      echo "▶ restarting ${svc}..."
      systemctl restart "$svc"
      systemctl --no-pager status "$svc"
      echo
    else
      echo "⚠️  ${svc} service not found, skipped."
    fi
  done

  echo "✅ Service restart completed"
  exit 0
}
echo "[setup] args: $*"






fixsshd() {
  echo "=========================================="
  echo "[+] Beginning repair of SSHD configuration and key permissions..."
  echo "=========================================="
  set -euo pipefail


  mkdir -p /etc/ssh/sshd_config.d
  chown -R root:root /etc/ssh
  chmod 755 /etc/ssh /etc/ssh/sshd_config.d
  find /etc/ssh/sshd_config.d -type f -exec chown root:root {} \; -exec chmod 0644 {} \;
  echo "[OK] Directory permissions have been restored."


  rm -f /etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub || true
  ssh-keygen -A >/dev/null
  chown root:root /etc/ssh/ssh_host_*_key
  chmod 600 /etc/ssh/ssh_host_*_key
  echo "[OK] SSH HostKey Regenerated."


  echo "[*] Verify the sshd configuration is correct...."
  if ! /usr/sbin/sshd -t; then
    echo "[!] sshd Configuration detection failed. Output detailed logs.："
    /usr/sbin/sshd -t -E /tmp/sshd-check.log || true
    tail -n +1 /tmp/sshd-check.log
    echo "=========================================="
    echo "[X] sshd The configuration still contains errors. Please check the log above.。"
    echo "=========================================="
    return 1
  fi
  echo "[OK] sshd Configuration check passed."


  systemctl daemon-reload
  systemctl restart ssh || systemctl restart sshd || true
  echo "[OK] sshd Attempted startup, current status："
  systemctl status ssh --no-pager --full || systemctl status sshd --no-pager --full || true
  echo "=========================================="
  echo "[✓] SSH The repair process is complete."
  echo "=========================================="
}

wslinit() {

  if [ "$(id -u)" -ne 0 ]; then
    echo "[-] Please run as root or with sudo privileges.："
    echo "    sudo bash $0"
    return 1
  fi

  

  echo "[3/7] Update the index and upgrade the system...."
  export DEBIAN_FRONTEND=noninteractive
  apt update
  apt -y full-upgrade

  echo "[4/7] Install common tools and openssh-server..."
  apt install -y \
    build-essential ca-certificates \
    curl wget unzip git cmake pkg-config \
    htop net-tools iproute2 \
    openssh-server
  update-ca-certificates || true

  echo "[5/7] Configure SSH (Allow root & password login; can be changed to a more secure policy)..."
  SSHD_CFG="/etc/ssh/sshd_config"
  set_sshd_option() {
    local key="$1" value="$2"
    if grep -qE "^[#[:space:]]*${key}\b" "$SSHD_CFG"; then
      sed -i "s/^[#[:space:]]*${key}.*/${key} ${value}/" "$SSHD_CFG"
    else
      echo "${key} ${value}" >>"$SSHD_CFG"
    fi
  }
  install -d -m 0755 /run/sshd
  ssh-keygen -A

  set_sshd_option "PermitRootLogin" "yes" 
  set_sshd_option "PasswordAuthentication" "yes"
  set_sshd_option "PermitEmptyPasswords" "no"
  set_sshd_option "PubkeyAuthentication" "yes"
  set_sshd_option "UsePAM" "yes"

  echo "[6/7] Start/Restart the SSH service..."
  if command -v systemctl >/dev/null 2>&1; then

    systemctl enable ssh >/dev/null 2>&1 || systemctl enable sshd >/dev/null 2>&1 || true
    systemctl restart ssh >/dev/null 2>&1 || systemctl restart sshd >/dev/null 2>&1 || true
  elif command -v service >/dev/null 2>&1; then
    service ssh restart 2>/dev/null || service sshd restart 2>/dev/null || true
  else
    /usr/sbin/sshd || true
  fi

  echo "[7/7] Set the root password (enter it twice as prompted; if already set, you can skip this step without error)...."
  (passwd root || true)

  echo "[7.1/7] Write /etc/wsl.conf（Enable systemd, default user root）..."
  cat >/etc/wsl.conf <<'EOF'
[boot]
systemd=true
[user]
default=root
EOF
  fixsshd || echo "[WARN] sshd Self-check failed. Please manually run wnmp fixsshd to view the cause.。"
  echo
  echo "================= Complete ================="
  echo "[OK] System upgraded, common tools and openssh-server installed."
  echo "[OK] SSH root + password login enabled."
  echo
  echo "Tips:"
  echo "  1) In WSL2, if ssh isn't running, start it manually with:"
  echo "       systemctl start sshd"
  echo
  echo "  2) To test connection locally (within WSL), use:"
  echo "       ssh root@127.0.0.1"
  echo
  echo "  3) For cloud servers, use:"
  echo "       ssh root@serverIP"
  echo
  echo "  4) To restore old sources, check the backup:"
  echo "       /etc/apt/sources.list.bak.*"
  echo
  echo "  5) WSL initialization is complete. You must run the startup script and reboot your hardware computer for it to function properly."
  echo
  echo "  6) Please restart your Windows 11 computer and execute [wnmp] again within the Linux subsystem to actually install the web environment."
  echo
  echo "========================================"
  exit 1
}





# Shared public IPv4 selection for installation and IP certificate recovery.
wnmp_is_ipv4() {
  local value="${1:-}" octet
  local -a octets
  [[ "$value" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || return 1
  IFS=. read -r -a octets <<< "$value"
  for octet in "${octets[@]}"; do
    [[ "$octet" == 0 || "$octet" != 0* ]] || return 1
    (( 10#$octet <= 255 )) || return 1
  done
}

wnmp_is_public_ipv4() {
  local a b c d
  wnmp_is_ipv4 "${1:-}" || return 1
  IFS=. read -r a b c d <<< "$1"
  (( a != 0 && a != 10 && a != 127 && a < 224 )) || return 1
  (( !(a == 100 && b >= 64 && b <= 127) )) || return 1
  (( !(a == 169 && b == 254) && !(a == 172 && b >= 16 && b <= 31) )) || return 1
  (( !(a == 192 && b == 168) && !(a == 192 && b == 0 && (c == 0 || c == 2)) )) || return 1
  (( !(a == 198 && (b == 18 || b == 19)) && !(a == 198 && b == 51 && c == 100) )) || return 1
  (( !(a == 203 && b == 0 && c == 113) ))
}

wnmp_interface_ipv4() {
  local out
  out="$(ip -4 -o addr show scope global 2>/dev/null | awk '{sub(/\/.*/, "", $4); print $4}' || true)"
  if [ -z "$out" ]; then out="$(hostname -I 2>/dev/null || true)"; fi
  if [ -z "$out" ]; then
    out="$(ifconfig 2>/dev/null | awk '$1 == "inet" {sub(/^addr:/, "", $2); print $2}' || true)"
  fi
  printf '%s\n' "$out"
}

wnmp_detect_public_ipv4() {
  local api out candidate
  # Prefer a public address assigned to a local interface. Private addresses
  # must never become ACME identifiers; behind NAT, try direct public APIs.
  out="$(wnmp_interface_ipv4)"
  for candidate in $out; do
    if wnmp_is_public_ipv4 "$candidate"; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  # Ignore HTTP(S)/ALL_PROXY: a proxy's egress IP is not this server's IP.
  for api in https://api.ipify.org https://ifconfig.me/ip https://checkip.amazonaws.com https://icanhazip.com; do
    out=""
    if command -v curl >/dev/null 2>&1; then
      out="$(curl --noproxy '*' -4fsS --connect-timeout 2 --max-time 3 "$api" 2>/dev/null || true)"
    elif command -v wget >/dev/null 2>&1; then
      out="$(wget --no-proxy -4qO- --timeout=3 --tries=1 "$api" 2>/dev/null || true)"
    fi
    out="$(printf '%s' "$out" | tr -d '\r\n ')"
    if wnmp_is_public_ipv4 "$out"; then
      printf '%s\n' "$out"
      return 0
    fi
  done
  return 1
}

wnmp_select_public_ipv4() {
  local selected="${1:-${WNMP_PUBLIC_IP:-}}" detected="" input=""
  if [ -n "$selected" ]; then
    if ! wnmp_is_public_ipv4 "$selected"; then
      echo "[ssl] Invalid public IPv4 address: $selected" >&2
      return 1
    fi
  else
    detected="$(wnmp_detect_public_ipv4 || true)"
    if [ -z "$detected" ]; then
      echo "[ssl] Public IP detection failed. Enter the public IPv4 address." >&2
    else
      echo "[ssl] Detected public IPv4: $detected" >&2
    fi
    while true; do
      input=""
      local prompt="Public IPv4 (n to skip): "
      [ -z "$detected" ] || prompt="Public IPv4 [$detected] (Enter to accept, n to skip): "
      if [[ -r /dev/tty && -w /dev/tty ]]; then
        read -rp "$prompt" input </dev/tty || return 1
      else
        printf '%s' "$prompt" >&2
        read -r input || return 1
      fi
      [[ "$input" != n && "$input" != N ]] || return 1
      selected="${input:-$detected}"
      if wnmp_is_public_ipv4 "$selected"; then break; fi
      echo "[ssl] Invalid public IPv4 address: $selected" >&2
    done
  fi
  PUBLIC_IP="$selected"
  echo "[ssl] Using public IPv4: $PUBLIC_IP" >&2
  echo "[ssl] Public TCP port 80 must reach this server; configure NAT forwarding if needed." >&2
}

# Add HTTPS only to the default server; preserve all other server blocks.
wnmp_enable_default_ip_https() {
  local conf="/usr/local/nginx/nginx.conf" tmp
  tmp="$(mktemp)" || return 1
  if ! awk '
    function emit( i) {
      for (i=1; i<=n; i++) {
        if (is_default && lines[i] ~ /^[[:space:]]*ssl_certificate[[:space:]]/) {
          print "        ssl_certificate /usr/local/nginx/ssl/default/cert.pem;"
        } else if (is_default && lines[i] ~ /^[[:space:]]*ssl_certificate_key[[:space:]]/) {
          print "        ssl_certificate_key /usr/local/nginx/ssl/default/key.pem;"
        } else print lines[i]
        if (is_default && i == name_line) {
          if (!https) print "        listen 443 ssl default_server;\n        listen [::]:443 ssl default_server;"
          if (!cert) print "        ssl_certificate /usr/local/nginx/ssl/default/cert.pem;"
          if (!key) print "        ssl_certificate_key /usr/local/nginx/ssl/default/key.pem;"
        }
      }
      if (is_default) found=1
      n=0; in_server=0
    }
    /^[[:space:]]*server[[:space:]]*\{/ && !in_server {
      in_server=1; depth=0; n=0; is_default=0; https=0; cert=0; key=0; name_line=0
    }
    in_server {
      lines[++n]=$0
      if ($0 ~ /^[[:space:]]*server_name[[:space:]]+_[[:space:]]*;/) {is_default=1; name_line=n}
      if ($0 ~ /^[[:space:]]*listen[[:space:]].*443.*ssl/) https=1
      if ($1 == "ssl_certificate") cert=1
      if ($1 == "ssl_certificate_key") key=1
      line=$0; sub(/#.*/, "", line)
      depth += gsub(/\{/, "{", line) - gsub(/\}/, "}", line)
      if (depth <= 0) emit()
      next
    }
    { print }
    END { if (!found || in_server) exit 1 }
  ' "$conf" > "$tmp"; then
    rm -f "$tmp"
    echo "[ssl] Cannot configure HTTPS: default server_name _ block not found." >&2
    return 1
  fi
  cat "$tmp" > "$conf"
  local status=$?
  rm -f "$tmp"
  return "$status"
}

wnmp_cert_covers_ip() {
  openssl x509 -in "$1" -noout -ext subjectAltName 2>/dev/null \
    | tr ',' '\n' | sed 's/^[[:space:]]*//' | grep -Fxq "IP Address:$2"
}

wnmp_install_ip_certificate() {
  local ip="$1" ssl_dir="/usr/local/nginx/ssl/default"
  local acme_bin="/root/.acme.sh/acme.sh" cert_pub key_pub
  mkdir -p "$ssl_dir" || return 1
  "$acme_bin" --install-cert -d "$ip" --ecc \
    --key-file "$ssl_dir/key.pem" --fullchain-file "$ssl_dir/cert.pem" --reloadcmd true || return 1
  wnmp_cert_covers_ip "$ssl_dir/cert.pem" "$ip" || return 1
  openssl x509 -in "$ssl_dir/cert.pem" -noout -checkend 0 >/dev/null 2>&1 || return 1
  cert_pub="$(openssl x509 -in "$ssl_dir/cert.pem" -pubkey -noout)" || return 1
  key_pub="$(openssl pkey -in "$ssl_dir/key.pem" -pubout)" || return 1
  [ -n "$cert_pub" ] && [ "$cert_pub" = "$key_pub" ] || return 1
  echo "[ssl] IP certificate installed and verified: $ip"
}

# A subshell confines cleanup traps to this operation, including Ctrl-C/failure.
wnmp_issue_ip_certificate() (
  local ip="$1" deploy="${2:-0}" force="${3:-0}"
  local acme_bin="/root/.acme.sh/acme.sh" ssl_dir="/usr/local/nginx/ssl/default"
  local conf="/usr/local/nginx/nginx.conf" backup="" stopped=0 committed=0 item
  local -a args=(--issue --server letsencrypt -d "$ip" --certificate-profile shortlived --standalone --keylength ec-384)
  wnmp_is_public_ipv4 "$ip" || { echo "[ssl] Invalid public IPv4 address: $ip"; return 1; }
  [ -x "$acme_bin" ] || { echo "[ssl] acme.sh is missing. Install Nginx/acme.sh first."; return 1; }
  if [ "$deploy" = 1 ]; then
    [ -f "$conf" ] || { echo "[ssl] Nginx configuration not found."; return 1; }
    backup="$(mktemp -d)" || return 1
    cp -p "$conf" "$backup/nginx.conf" || { rm -rf "$backup"; return 1; }
    for item in cert.pem key.pem; do
      if [ -e "$ssl_dir/$item" ]; then
        cp -p "$ssl_dir/$item" "$backup/$item" || { rm -rf "$backup"; return 1; }
      fi
    done
    if [ -f /root/.acme.sh/wnmp-ip ]; then
      cp -p /root/.acme.sh/wnmp-ip "$backup/wnmp-ip" || { rm -rf "$backup"; return 1; }
    fi
  fi
  restore_ip_files() {
    cp -p "$backup/nginx.conf" "$conf" || return 1
    for item in cert.pem key.pem; do
      if [ -e "$backup/$item" ]; then
        cp -p "$backup/$item" "$ssl_dir/$item" || return 1
      else
        rm -f "$ssl_dir/$item" || return 1
      fi
    done
    if [ -f "$backup/wnmp-ip" ]; then
      cp -p "$backup/wnmp-ip" /root/.acme.sh/wnmp-ip || return 1
    else
      rm -f /root/.acme.sh/wnmp-ip || return 1
    fi
  }
  cleanup_ip_issue() {
    local status=$?
    trap - EXIT INT TERM
    set +e
    if [ -n "$backup" ] && [ "$committed" = 0 ]; then
      if ! restore_ip_files; then
        echo "[ssl] Failed to restore the previous certificate/configuration." >&2
        status=1
      fi
    fi
    if [ "$stopped" = 1 ] && ! systemctl start nginx; then
      echo "[ssl] Failed to restore the running Nginx service." >&2
      status=1
      if [ -n "$backup" ] && [ "$committed" = 1 ]; then
        restore_ip_files
        systemctl start nginx
      fi
    fi
    [ -z "$backup" ] || rm -rf "$backup"
    exit "$status"
  }
  trap cleanup_ip_issue EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  if systemctl is-active --quiet nginx; then
    systemctl stop nginx || return 1
    stopped=1
  fi
  [ "$force" != 1 ] || args+=(--force)
  if ! "$acme_bin" "${args[@]}"; then
    echo "[ssl] IP certificate issuance failed. Check the public IP, NAT/firewall TCP port 80 and the ACME log above." >&2
    return 1
  fi
  if [ "$deploy" = 1 ]; then
    wnmp_install_ip_certificate "$ip" || return 1
    wnmp_enable_default_ip_https || return 1
    /usr/local/nginx/sbin/nginx -t || return 1
    printf '%s\n' "$ip" > /root/.acme.sh/wnmp-ip || return 1
  fi
  committed=1
)

wnmp_cleanup_invalid_acme_records() {
  local record
  # These exact names were created by older IP detection failures.
  for record in /root/.acme.sh/unknown_ecc /root/.acme.sh/unknown; do
    if [ -e "$record" ] || [ -L "$record" ]; then
      if rm -rf -- "$record"; then
        echo "[ssl] Removed invalid ACME record: $record"
      else
        echo "[ssl] Failed to remove invalid ACME record: $record" >&2
        return 1
      fi
    fi
  done
}

wnmp_ssl_force_ip_issue() {
  wnmp_cleanup_invalid_acme_records || return 1
  wnmp_select_public_ipv4 "${1:-}" || return 1
  wnmp_issue_ip_certificate "$PUBLIC_IP" 1 1 || return 1
  wnmp_sslcheck || return 1
  echo "[ssl] IP certificate reissued; daily renewal task installed: $PUBLIC_IP"
}

is_lan() {
  local candidate
  # Keep the local-network classification used by domain/vhost menus.
  IS_LAN=1
  for candidate in $(wnmp_interface_ipv4); do
    if wnmp_is_public_ipv4 "$candidate"; then IS_LAN=0; break; fi
  done
  PUBLIC_IP="${WNMP_PUBLIC_IP:-}"
  if ! wnmp_is_public_ipv4 "$PUBLIC_IP"; then
    PUBLIC_IP="$(wnmp_detect_public_ipv4 || true)"
  fi
  printf '%s\n' "$PUBLIC_IP"
  return 0
}

detect_cn_ip() {
  IS_CN=0
  local country=""
  local PUBLIC_IP_LOCAL="${PUBLIC_IP:-}"


  if [[ -z "$PUBLIC_IP_LOCAL" || "$PUBLIC_IP_LOCAL" == "unknown" ]]; then
    return 0
  fi


  is_valid_ipv4() {
    local ip="$1"
    local ipv4_regex='^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$'
    [[ "$ip" =~ $ipv4_regex ]]
  }

  if ! is_valid_ipv4 "$PUBLIC_IP_LOCAL"; then
    return 0
  fi


  local _restore_errexit=0
  case "$-" in *e*) _restore_errexit=1; set +e ;; esac

  _fetch_country() {
    local ip="$1"
    local out=""

    if command -v curl >/dev/null 2>&1; then
     
      local CURL_BASE=(curl -fsS --max-time 3 --connect-timeout 2 --retry 2 --retry-delay 0 --retry-max-time 6)

      out="$("${CURL_BASE[@]}" "https://ipinfo.io/${ip}/country" 2>/dev/null | tr -d '\r\n ')" || true
      [[ -n "$out" ]] && { echo "$out"; return 0; }

      out="$("${CURL_BASE[@]}" "http://ip-api.com/line/${ip}?fields=countryCode" 2>/dev/null | tr -d '\r\n ')" || true
      [[ -n "$out" ]] && { echo "$out"; return 0; }

 
      out="$("${CURL_BASE[@]}" "https://ifconfig.co/country-iso?ip=${ip}" 2>/dev/null | tr -d '\r\n ')" || true
      [[ -n "$out" ]] && { echo "$out"; return 0; }

    
      out="$("${CURL_BASE[@]}" "https://ipwho.is/${ip}" 2>/dev/null \
            | sed -n 's/.*"country_code":"\([^"]*\)".*/\1/p' | head -n1 | tr -d '\r\n ')" || true
      [[ -n "$out" ]] && { echo "$out"; return 0; }

    elif command -v wget >/dev/null 2>&1; then

      out="$(wget -qO- --timeout=3 --tries=2 "https://ipinfo.io/${ip}/country" 2>/dev/null | tr -d '\r\n ')" || true
      [[ -n "$out" ]] && { echo "$out"; return 0; }

      out="$(wget -qO- --timeout=3 --tries=2 "http://ip-api.com/line/${ip}?fields=countryCode" 2>/dev/null | tr -d '\r\n ')" || true
      [[ -n "$out" ]] && { echo "$out"; return 0; }

      out="$(wget -qO- --timeout=3 --tries=2 "https://ifconfig.co/country-iso?ip=${ip}" 2>/dev/null | tr -d '\r\n ')" || true
      [[ -n "$out" ]] && { echo "$out"; return 0; }
    fi
    if [[ "${IS_CN:-0}" -eq 0 ]]; then
      disable_proxy "127.0.0.1" "32000" >/dev/null 2>&1 || true
      PROXY_MODE="DIRECT"
    fi
    return 1
  }

  country="$(_fetch_country "$PUBLIC_IP_LOCAL")" || true

  [[ $_restore_errexit -eq 1 ]] && set -e


  country="${country^^}" 

  if [[ "$country" == "CN" ]]; then
    IS_CN=1
  fi

  return 0
}

git_clone_wnmp() {
  local repo="$1"
  local dir="${2:-}"

  [[ -z "$repo" ]] && { echo "[git] repo empty"; return 2; }

  local depth=1
  local tries=3
  local timeout_s=120

  local low_speed=128
  local low_time=30
 
  local -a GIT_ENV=()
  local -a GIT_PROXY_CONFIG=()
  local git_proxy=""
  if [[ "${PROXY_MODE:-}" == "DIRECT" || "${IS_CN:-0}" -eq 0 ]]; then
    GIT_ENV=(env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY -u ALL_PROXY -u all_proxy)
    GIT_PROXY_CONFIG=(-c http.proxy= -c https.proxy=)
  else
    git_proxy="${ALL_PROXY:-${all_proxy:-${HTTPS_PROXY:-${https_proxy:-${HTTP_PROXY:-${http_proxy:-}}}}}}"
    git_proxy="${git_proxy:-socks5h://127.0.0.1:32000}"
    GIT_ENV=(env "http_proxy=$git_proxy" "https_proxy=$git_proxy" "HTTP_PROXY=$git_proxy" "HTTPS_PROXY=$git_proxy" "ALL_PROXY=$git_proxy" "all_proxy=$git_proxy")
    GIT_PROXY_CONFIG=(-c "http.proxy=$git_proxy" -c "https.proxy=$git_proxy")
  fi

  local repo_norm="${repo%/}"
  local repo_no_git="${repo_norm%.git}"

  local is_github=0 owner_repo=""
  if [[ "$repo_no_git" =~ ^https?://github\.com/([^/]+/[^/]+)$ ]]; then
    is_github=1; owner_repo="${BASH_REMATCH[1]}"
  elif [[ "$repo_no_git" =~ ^git@github\.com:([^/]+/[^/]+)$ ]]; then
    is_github=1; owner_repo="${BASH_REMATCH[1]}"
  fi

  local -a sources=("$repo_norm")
  if [[ $is_github -eq 1 ]]; then
    sources+=(
      "https://ghproxy.com/https://github.com/${owner_repo}.git"
      "https://github.com.cnpmjs.org/${owner_repo}.git"
    )
  fi


  _verify_ok() {
    local target="${1:-}"
    [[ -z "$target" ]] && target="${owner_repo##*/}"
    [[ -d "$target" ]] || return 1

    # Must contain at least one file
    [[ -n "$(ls -A "$target" 2>/dev/null)" ]] || return 1

    # If this is a git clone, it must have at least one commit
    if [[ -d "$target/.git" ]]; then
      git -C "$target" rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 1
      git -C "$target" rev-list -n 1 HEAD >/dev/null 2>&1 || return 1
    fi

    return 0
  }


  _do_git_clone() {
    local src="$1"
    local target="${dir:-${owner_repo##*/}}"

    rm -rf "$target" 2>/dev/null || true

    if command -v timeout >/dev/null 2>&1; then
      "${GIT_ENV[@]}" timeout "$timeout_s" git \
        "${GIT_PROXY_CONFIG[@]}" \
        -c http.lowSpeedLimit="$low_speed" \
        -c http.lowSpeedTime="$low_time" \
        -c http.postBuffer=524288000 \
        -c http.followRedirects=true \
        clone --depth="$depth" "$src" ${dir:+ "$dir"}
    else
      "${GIT_ENV[@]}" git \
        "${GIT_PROXY_CONFIG[@]}" \
        -c http.lowSpeedLimit="$low_speed" \
        -c http.lowSpeedTime="$low_time" \
        -c http.postBuffer=524288000 \
        -c http.followRedirects=true \
        clone --depth="$depth" "$src" ${dir:+ "$dir"}
    fi

    _verify_ok "$target"
  }


  _zip_fallback() {
    [[ $is_github -ne 1 ]] && return 1
    command -v curl >/dev/null 2>&1 || return 1
    command -v unzip >/dev/null 2>&1 || return 1

    local target="${dir:-${owner_repo##*/}}"
    rm -rf "$target" 2>/dev/null || true

    local tmpzip tmpdir
    tmpzip="$(mktemp -t wnmp_git.XXXX.zip)"
    tmpdir="$(mktemp -d -t wnmp_git.XXXX)"

    for br in master main; do
      local url="https://codeload.github.com/${owner_repo}/zip/refs/heads/${br}"
      echo "[git] zip fallback: $url"
      if "${GIT_ENV[@]}" curl -fL --connect-timeout 10 --max-time 180 -o "$tmpzip" "$url"; then
        unzip -q "$tmpzip" -d "$tmpdir" || continue
        local srcdir
        srcdir="$(find "$tmpdir" -maxdepth 1 -type d -name "*-${br}" | head -n1)"
        [[ -z "$srcdir" ]] && continue

        mkdir -p "$target"
        cp -a "$srcdir"/. "$target"/

        rm -rf "$tmpzip" "$tmpdir"
        _verify_ok "$target"
        return $?
      fi
    done

    rm -rf "$tmpzip" "$tmpdir"
    return 1
  }


  local src i
  for src in "${sources[@]}"; do
    for ((i=1; i<=tries; i++)); do
      echo "[git] clone try $i/$tries: $src"
      if _do_git_clone "$src"; then
        echo "[git] success: $src"
        return 0
      fi
      echo "[git] failed, sleep $((i*2))s..."
      sleep $((i*2))
    done
  done

  echo "[git] git clone failed, try zip..."
  if _zip_fallback; then
    echo "[git] zip fallback success"
    return 0
  fi

  echo "[git] all failed: $repo_norm"
  return 1
}

clear_php_tool_proxy() {
    pecl config-set http_proxy "" >/dev/null 2>&1 || true
    pear config-set http_proxy "" >/dev/null 2>&1 || true
}

download_with_mirrors() {
  local url="$1"
  local out="$2"
  local label="${3:-download}"
  local ua="Mozilla/5.0"
  local tmp="${out}.part"

  local MAX_ROUNDS=3
  local ROUND_SLEEP=5

  
  local LOCAL_SOCKS_BIND="127.0.0.1"
  local LOCAL_SOCKS_PORT="32000"

  mkdir -p "$(dirname "$out")" 2>/dev/null || true



  _ensure_socks_ready() {
    local retry=3
    while (( retry > 0 )); do
      if proxy_healthcheck 2>/dev/null; then
        return 0
      fi

      echo "[$label][INFO] Attempt to start an SSH tunnel..."
      enable_proxy >/dev/null 2>&1 || true
      sleep 5
      (( retry-- ))
    done

    proxy_healthcheck 2>/dev/null
  }

  
  _curl_force_direct_opts() {
    
    echo "--proxy" "" "--noproxy" "*"
  }


  _curl_proxy_opts() {
    if (( USE_SOCKS == 1 )); then
      echo "--socks5-hostname" "${LOCAL_SOCKS_BIND}:${LOCAL_SOCKS_PORT}"
    else
      echo
    fi
  }


  _wget_proxy_env_on() {
    export http_proxy="socks5h://${LOCAL_SOCKS_BIND}:${LOCAL_SOCKS_PORT}"
    export https_proxy="socks5h://${LOCAL_SOCKS_BIND}:${LOCAL_SOCKS_PORT}"
    export HTTP_PROXY="$http_proxy"
    export HTTPS_PROXY="$https_proxy"
    export ALL_PROXY="socks5h://${LOCAL_SOCKS_BIND}:${LOCAL_SOCKS_PORT}"
    export all_proxy="$ALL_PROXY"
    export WGETRC="/dev/null"
  }
  _wget_proxy_env_off() {
    unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY all_proxy WGETRC
  }


  _aria2_proxy_opts() {
    if (( USE_SOCKS == 1 )); then
      printf '%s ' \
        "--all-proxy=socks5h://${LOCAL_SOCKS_BIND}:${LOCAL_SOCKS_PORT}" \
        "--all-proxy-connect-timeout=10" \
        "--all-proxy-timeout=60"
    fi
  }



  local final_url="$url"

if command -v curl >/dev/null 2>&1; then

  final_url="$(
    env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY -u ALL_PROXY -u all_proxy \
      curl -A "$ua" -fsSLI \
        --proxy "" --noproxy "*" \
        --connect-timeout 10 --max-time 30 \
        -o /dev/null -w '%{url_effective}' "$url" 2>/dev/null \
    || true
  )"

elif command -v wget >/dev/null 2>&1; then
  local loc=""

  loc="$(
    env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY -u ALL_PROXY -u all_proxy \
      wget -S --spider -O /dev/null \
        --timeout=10 --tries=2 \
        --no-proxy \
        "$url" 2>&1 | \
      awk -F': ' '/^  Location: /{print $2}' | tail -n1 | tr -d '\r' \
    || true
  )"
  [[ -n "$loc" ]] && final_url="$loc"
fi

[[ -z "$final_url" ]] && final_url="$url"

 
  local candidates=()
  candidates+=("$final_url" "$url")

  # uniq
  local uniq=() x y seen
  for x in "${candidates[@]}"; do
    [[ -z "$x" ]] && continue
    seen=0
    for y in "${uniq[@]}"; do
      [[ "$y" == "$x" ]] && seen=1 && break
    done
    [[ $seen -eq 0 ]] && uniq+=("$x")
  done
  candidates=("${uniq[@]}")



  local USE_SOCKS=0
  local round try_url ok

  for ((round=1; round<=MAX_ROUNDS; round++)); do
    echo "[$label] ===== Round $round / $MAX_ROUNDS ====="
    rm -f "$tmp"

   
    if [[ "${PROXY_MODE:-}" == "DIRECT" ]]; then
      USE_SOCKS=0
      _wget_proxy_env_off
      echo "[$label][INFO] Direct connection selected: Force direct connection (no proxy used)"

    else
    
      if _ensure_socks_ready; then
        USE_SOCKS=1
        echo "[$label][INFO]  tunneling available; download using SOCKS5 proxy."
      else
        USE_SOCKS=0
        _wget_proxy_env_off
        echo "[$label][WARN]  tunneling unavailable; please attempt direct connection for download."
      fi
    fi

    for try_url in "${candidates[@]}"; do
      echo "[$label] trying: $try_url (socks=$USE_SOCKS)"

      ok=0
      if command -v aria2c >/dev/null 2>&1; then
        if (( USE_SOCKS == 1 )); then
          aria2c -c -x 8 -s 8 -k 1M \
            --connect-timeout=10 --timeout=60 --retry-wait=1 --max-tries=5 \
            --allow-overwrite=true \
            --user-agent="$ua" \
            $(_aria2_proxy_opts) \
            -o "$(basename "$tmp")" -d "$(dirname "$tmp")" \
            "$try_url" && ok=1 || ok=0
        else
    
          aria2c -c -x 8 -s 8 -k 1M \
            --connect-timeout=10 --timeout=60 --retry-wait=1 --max-tries=5 \
            --allow-overwrite=true \
            --user-agent="$ua" \
            --all-proxy="" \
            -o "$(basename "$tmp")" -d "$(dirname "$tmp")" \
            "$try_url" && ok=1 || ok=0
        fi

      elif command -v curl >/dev/null 2>&1; then
        if (( USE_SOCKS == 1 )); then
          curl -A "$ua" -fL --http1.1 \
            --socks5-hostname "${LOCAL_SOCKS_BIND}:${LOCAL_SOCKS_PORT}" \
            --connect-timeout 10 --max-time 900 \
            --retry 5 --retry-delay 1 --retry-connrefused \
            -C - -o "$tmp" "$try_url" && ok=1 || ok=0
        else
     
          env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY -u ALL_PROXY -u all_proxy \
            curl -A "$ua" -fL --http1.1 \
            --proxy "" --noproxy "*" \
            --connect-timeout 10 --max-time 900 \
            --retry 5 --retry-delay 1 --retry-connrefused \
            -C - -o "$tmp" "$try_url" && ok=1 || ok=0
        fi

      else
      
        if (( USE_SOCKS == 1 )); then
          _wget_proxy_env_on
        else
          _wget_proxy_env_off
        fi

        wget -c --timeout=10 --tries=5 --waitretry=1 \
          --header="User-Agent: $ua" \
          -O "$tmp" "$try_url" && ok=1 || ok=0
      fi

      if [[ $ok -eq 1 && -s "$tmp" ]]; then
        mv -f "$tmp" "$out"
        echo "[$label][OK] -> $out"
        return 0
      fi
    done

    if (( round < MAX_ROUNDS )); then
      echo "[$label][WARN] round $round failed, retry after ${ROUND_SLEEP}s..."
      sleep "$ROUND_SLEEP"
    fi
  done

  rm -f "$tmp"
  echo "[$label][ERROR] download failed after $MAX_ROUNDS rounds (candidates exhausted)."
  return 1
}


aptinit() {
    local ORIG_IS_CN="${IS_CN:-0}" 
    local APT_USE_CN_MIRROR=0 

    echo "Current IP: $PUBLIC_IP, IS_CN=$IS_CN"

    local MIRROR_CHOICE=""
    local MIRROR_NAME=""
    local UBUNTU_MIRROR=""
    local DEBIAN_MIRROR=""
    local SECURITY_MIRROR=""

   
    if [[ "${IS_CN:-0}" -eq 1 ]]; then
        echo
        echo "Detected mainland IP address. You may switch to domestic APT mirror sources:"
        echo
        echo "  1) (aliyun)"
        echo "  2) (tsinghua)"
        echo "  3) (163)"
        echo "  4) (huawei)"
        echo "  5) Do not switch; keep the current source."
        echo

        if [[ -n "${APT_MIRROR:-}" ]]; then
            MIRROR_CHOICE="$APT_MIRROR"
            echo "Specify the image using environment variables:$MIRROR_CHOICE"
        else
            read -rp "Please select an image source. [1-5],Press Enter to accept the default setting. 5: " MIRROR_CHOICE
            MIRROR_CHOICE="${MIRROR_CHOICE:-5}"
        fi

        echo "Final selected image serial number:$MIRROR_CHOICE"

        case "$MIRROR_CHOICE" in
            1|aliyun)
                APT_USE_CN_MIRROR=1
                MIRROR_NAME="aliyun"
                UBUNTU_MIRROR="https://mirrors.aliyun.com/ubuntu/"
                DEBIAN_MIRROR="https://mirrors.aliyun.com/debian/"
                SECURITY_MIRROR="https://mirrors.aliyun.com/debian-security/"
                ;;
            2|tsinghua)
                APT_USE_CN_MIRROR=1
                MIRROR_NAME="tsinghua"
                UBUNTU_MIRROR="https://mirrors.tuna.tsinghua.edu.cn/ubuntu/"
                DEBIAN_MIRROR="https://mirrors.tuna.tsinghua.edu.cn/debian/"
                SECURITY_MIRROR="https://mirrors.tuna.tsinghua.edu.cn/debian-security/"
                ;;
            3|163)
                APT_USE_CN_MIRROR=1
                MIRROR_NAME="163"
                UBUNTU_MIRROR="https://mirrors.163.com/ubuntu/"
                DEBIAN_MIRROR="https://mirrors.163.com/debian/"
                SECURITY_MIRROR="https://mirrors.163.com/debian-security/"
                ;;
            4|huawei)
                APT_USE_CN_MIRROR=1
                MIRROR_NAME="huawei"
                UBUNTU_MIRROR="https://repo.huaweicloud.com/ubuntu/"
                DEBIAN_MIRROR="https://repo.huaweicloud.com/debian/"
                SECURITY_MIRROR="https://repo.huaweicloud.com/debian-security/"
                ;;
            5|keep|"")
                APT_USE_CN_MIRROR=0
                echo "Keep the current APT sources and do not switch them."
                ;;
            *)
                APT_USE_CN_MIRROR=0
                echo "Invalid selection, keep current source."
                ;;
        esac
    else
        echo "Non-CN IP, using default source..."
    fi

   
    if [[ "$APT_USE_CN_MIRROR" -eq 1 ]]; then
        echo
        echo "Using the image:$MIRROR_NAME"
        echo "Detection System..."

        . /etc/os-release 2>/dev/null || {
            echo "Unable to read /etc/os-release,Skip mirror source settings"
            APT_USE_CN_MIRROR=0
        }
    fi

    if [[ "$APT_USE_CN_MIRROR" -eq 1 ]]; then
        local ID_LOWER
        ID_LOWER="$(echo "${ID:-}" | tr '[:upper:]' '[:lower:]')"
        local CODENAME="${VERSION_CODENAME:-}"

        echo "    ID=${ID_LOWER}, CODENAME=${CODENAME}"
        echo "Back up and write to the image source..."

        [ -f /etc/apt/sources.list ] && \
            cp /etc/apt/sources.list "/etc/apt/sources.list.bak.$(date +%Y%m%d-%H%M%S)"

        if [ -d /etc/apt/sources.list.d ]; then
            mkdir -p /etc/apt/sources.list.d/backup
            mv /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/backup/ 2>/dev/null || true
            mv /etc/apt/sources.list.d/*.sources /etc/apt/sources.list.d/backup/ 2>/dev/null || true
        fi

        if [[ "$ID_LOWER" = "ubuntu" ]]; then
            CODENAME="${CODENAME:-noble}"
            cat >/etc/apt/sources.list <<EOF
deb ${UBUNTU_MIRROR} ${CODENAME} main restricted universe multiverse
deb ${UBUNTU_MIRROR} ${CODENAME}-updates main restricted universe multiverse
deb ${UBUNTU_MIRROR} ${CODENAME}-security main restricted universe multiverse
deb ${UBUNTU_MIRROR} ${CODENAME}-backports main restricted universe multiverse
EOF
            echo "Ubuntu Source has been switched to:$MIRROR_NAME (${CODENAME})"

        elif [[ "$ID_LOWER" = "debian" ]]; then
            CODENAME="${CODENAME:-trixie}"
            cat >/etc/apt/sources.list <<EOF
deb ${DEBIAN_MIRROR} ${CODENAME} main contrib non-free non-free-firmware
deb ${DEBIAN_MIRROR} ${CODENAME}-updates main contrib non-free non-free-firmware
deb ${SECURITY_MIRROR} ${CODENAME}-security main contrib non-free non-free-firmware
deb ${DEBIAN_MIRROR} ${CODENAME}-backports main contrib non-free non-free-firmware
EOF
            echo "Debian Source has been switched to:$MIRROR_NAME (${CODENAME})"
        else
            echo "Unidentified distribution:$ID_LOWER,Do not modify the source."
        fi
    fi

    echo
    echo "Update the index and upgrade the system...."
    export DEBIAN_FRONTEND=noninteractive
    apt update || echo "apt update Failure, continue execution..."
    apt -y full-upgrade || echo "apt upgrade Failure, continue execution..."
    update-ca-certificates 2>/dev/null || true


    IS_CN="$ORIG_IS_CN"
    echo "aptinit Completed"
    return 0
}



enable_proxy() {

  local SSH_USER="wnmp"
  local SSH_PASS="passwdwnmp"
  local SSH_PORT="22"

  local SSH_HOSTS=(
    "82.25.56.121"
    "66.187.4.123"
    "152.67.200.38"
  )
  local SSH_HOST_COUNT="${#SSH_HOSTS[@]}"

  local LOCAL_BIND="127.0.0.1"
  local LOCAL_PORT="32000"

  local CONNECT_TIMEOUT=10
  local TUNNEL_WAIT=3

  local TUN_LOG="/tmp/wnmp_ssh_socks_tunnel.log"
  local SSHPASS_PATH

  local CHOICE_FILE="/tmp/wnmp_proxy_choice"
  local arg_mode="${1:-}"

  unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY all_proxy NO_PROXY no_proxy
  clear_php_tool_proxy
  if ! command -v sshpass >/dev/null 2>&1; then
    
    if command -v apt-get >/dev/null 2>&1; then
      apt-get update -y >/dev/null 2>&1 || true
      apt-get install -y sshpass >/dev/null 2>&1 || true
    fi
  fi

  SSHPASS_PATH="$(command -v sshpass)"
  if [[ -z "$SSHPASS_PATH" ]]; then
    
    return 1
  fi

  _port_in_use() {
    if command -v ss >/dev/null 2>&1; then
      ss -lnt | grep -qE "${LOCAL_BIND}:${LOCAL_PORT}([[:space:]]|$)"
    else
      netstat -lnt 2>/dev/null | grep -qE "${LOCAL_BIND}:${LOCAL_PORT}([[:space:]]|$)"
    fi
  }

  _kill_old_tunnel() {
    fuser -k "${LOCAL_BIND}:${LOCAL_PORT}/tcp" 2>/dev/null || true
    pkill -9 -f "ssh.*-D[[:space:]]*${LOCAL_BIND}:${LOCAL_PORT}" 2>/dev/null || true
    pkill -9 -f "sshpass.*ssh.*-D[[:space:]]*${LOCAL_BIND}:${LOCAL_PORT}" 2>/dev/null || true
    sleep 0.3
  }

  _start_tunnel() {
    local host="$1"
    echo "[proxy][INFO] Launch Tunnel:${host}"

    "$SSHPASS_PATH" -p "$SSH_PASS" ssh \
      -p "$SSH_PORT" \
      -o StrictHostKeyChecking=no \
      -o UserKnownHostsFile=/dev/null \
      -o ConnectTimeout="$CONNECT_TIMEOUT" \
      -o ExitOnForwardFailure=yes \
      -o PreferredAuthentications=password \
      -o PubkeyAuthentication=no \
      -o PasswordAuthentication=yes \
      -o TCPKeepAlive=yes \
      -o ServerAliveInterval=15 \
      -o ServerAliveCountMax=3 \
      -o LogLevel=ERROR \
      -fN \
      -D "${LOCAL_BIND}:${LOCAL_PORT}" \
    "${SSH_USER}@${host}" >>"$TUN_LOG" 2>&1

    local i=0
    while ! _port_in_use && (( i < TUNNEL_WAIT * 10 )); do
      sleep 0.1
      ((i++))
    done

    if _port_in_use; then
   
      if proxy_healthcheck "$LOCAL_BIND" "$LOCAL_PORT" "https://github.com" 6; then
        echo "[proxy][OK] Tunnel available ${LOCAL_BIND}:${LOCAL_PORT}"
        return 0
      fi

      echo "[proxy][WARN] Port is listening but failed to detect. Restart the tunnel...."
      _kill_old_tunnel
      return 1
    else
      echo "[proxy][ERROR] Tunnel launch failed"
      tail -n 30 "$TUN_LOG" 2>/dev/null || true
      return 1
    fi
  }

  _apply_env() {
    local proxy_addr="socks5h://${LOCAL_BIND}:${LOCAL_PORT}"

    export ALL_PROXY="$proxy_addr"
    export all_proxy="$proxy_addr"
    export HTTP_PROXY="$proxy_addr"
    export HTTPS_PROXY="$proxy_addr"
    export http_proxy="$proxy_addr"
    export https_proxy="$proxy_addr"

    git config --global http.proxy "$proxy_addr" >/dev/null 2>&1 || true
    git config --global https.proxy "$proxy_addr" >/dev/null 2>&1 || true

    export NO_PROXY="127.0.0.1,localhost,::1,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16"
    export no_proxy="$NO_PROXY"

mkdir -p /etc/apt/apt.conf.d
tee /etc/apt/apt.conf.d/99-no-proxy >/dev/null <<EOF
Acquire::http::Proxy "DIRECT";
Acquire::https::Proxy "DIRECT";
Acquire::ftp::Proxy "DIRECT";
Acquire::socks::Proxy "DIRECT";
EOF

    echo "[proxy][OK] Proxy enabled:$proxy_addr"
  }

  local choice="" choice_num=""


  if [[ -n "$arg_mode" ]]; then
    choice="$arg_mode"
  elif [[ -n "${WNMP_PROXY_MODE:-}" ]]; then
    choice="${WNMP_PROXY_MODE}"
  elif [[ -s "$CHOICE_FILE" ]]; then
    choice="$(cat "$CHOICE_FILE" 2>/dev/null | tr -d '\r\n ')"
  fi

 
  if [[ -z "$choice" ]]; then
    if [[ -t 0 ]]; then
      while true; do
        echo
        echo "=== Please select proxy mode ==="
        echo "0) Direct connection (without using any proxy)"
        for i in "${!SSH_HOSTS[@]}"; do
          echo "$((i+1))) Using proxy nodes: ${SSH_HOSTS[$i]}"
        done
        read -rp "Please enter your selection. (0-${SSH_HOST_COUNT}): " choice
        if [[ "$choice" =~ ^[0-9]+$ ]]; then
          choice_num=$((10#$choice))
          (( choice_num >= 0 && choice_num <= SSH_HOST_COUNT )) && break
        fi
        echo "[proxy][WARN] Invalid input. Please enter 0-${SSH_HOST_COUNT}"
      done
    else
      choice="AUTO"
    fi
  fi

   if [[ "$choice" == "0" || "${choice^^}" == "DIRECT" ]]; then
    echo "[proxy][INFO] Direct connection selected, disabling proxy..."

    _kill_old_tunnel

   
    unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY all_proxy NO_PROXY no_proxy || true
    git config --global --unset-all http.proxy  2>/dev/null || true
    git config --global --unset-all https.proxy 2>/dev/null || true
    git config --global --unset-all http.https://github.com.proxy  2>/dev/null || true
    git config --global --unset-all https.https://github.com.proxy 2>/dev/null || true

    PROXY_MODE="DIRECT"
    echo "DIRECT" >"$CHOICE_FILE" 2>/dev/null || true
    echo "[proxy][OK] Direct mode enabled (git/env proxy cleared)"
    return 0
  fi


  local host=""
  case "${choice^^}" in
    AUTO)
     
      ;;
    *)
      if [[ "$choice" =~ ^[0-9]+$ ]]; then
        choice_num=$((10#$choice))
        if (( choice_num >= 1 && choice_num <= SSH_HOST_COUNT )); then
          host="${SSH_HOSTS[$((choice_num-1))]}"
        else
          host="$choice"
        fi
      else
        host="$choice"
      fi
      ;;
  esac

  _kill_old_tunnel
  : >"$TUN_LOG" 2>/dev/null || true

  if [[ "${choice^^}" == "AUTO" ]]; then
    local i
    for i in "${!SSH_HOSTS[@]}"; do
      if _start_tunnel "${SSH_HOSTS[$i]}"; then
        host="${SSH_HOSTS[$i]}"
        echo "$((i+1))" >"$CHOICE_FILE" 2>/dev/null || true
        _apply_env
        PROXY_MODE="SOCKS"
        return 0
      fi
    done
    echo "[proxy][ERROR] AUTO: All nodes failed to start."
    return 1
  fi

  echo "[proxy][OK] Selected node:$host"
  if ! _start_tunnel "$host"; then
    return 1
  fi


  echo "$choice" >"$CHOICE_FILE" 2>/dev/null || true

  _apply_env
  PROXY_MODE="SOCKS"
  return 0
}




disable_proxy() {
   
    set +e
    
    local LOCAL_BIND="${1:-127.0.0.1}"
    local LOCAL_PORT="${2:-32000}"
   
    local SAFE_PORT=$(echo "$LOCAL_PORT" | sed 's/[^0-9]//g')
    local WD_SCRIPT="/tmp/wnmp_socks_watchdog_${SAFE_PORT}.sh"

    local ssh_pattern="ssh[[:space:]]*(-D)[[:space:]]*${LOCAL_BIND}:${SAFE_PORT}([[:space:]]|$)"
    local sshpass_pattern="sshpass[[:space:]]*ssh[[:space:]]*(-D)[[:space:]]*${LOCAL_BIND}:${SAFE_PORT}([[:space:]]|$)"


    unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY all_proxy NO_PROXY no_proxy || true
    clear_php_tool_proxy
  
    git config --global --unset-all http.proxy  2>/dev/null || true
    git config --global --unset-all https.proxy 2>/dev/null || true
    git config --global --unset-all http.https://github.com.proxy  2>/dev/null || true
    git config --global --unset-all https.https://github.com.proxy 2>/dev/null || true


    if pgrep -f "$WD_SCRIPT" >/dev/null 2>&1; then
        pkill -TERM -f "$WD_SCRIPT" 2>/dev/null || true
        sleep 0.5
       
        if pgrep -f "$WD_SCRIPT" >/dev/null 2>&1; then
            pkill -9 -f "$WD_SCRIPT" 2>/dev/null || true
        fi
    fi

    pkill -9 -f "wnmp_socks_watchdog.*${LOCAL_BIND}:${SAFE_PORT}\b" 2>/dev/null || true
    rm -f "$WD_SCRIPT" 2>/dev/null || true

   
    pkill -TERM -f "$ssh_pattern" 2>/dev/null || true
    pkill -TERM -f "$sshpass_pattern" 2>/dev/null || true
    sleep 0.5
   
    if pgrep -f "$ssh_pattern" >/dev/null 2>&1; then
        pkill -9 -f "$ssh_pattern" 2>/dev/null || true
    fi
    if pgrep -f "$sshpass_pattern" >/dev/null 2>&1; then
        pkill -9 -f "$sshpass_pattern" 2>/dev/null || true
    fi

   
    if command -v fuser >/dev/null 2>&1; then
        fuser -k -n tcp "${LOCAL_BIND}:${SAFE_PORT}" 2>/dev/null || true
    else
       
        local pid_list
        pid_list=$(ss -lntp 2>/dev/null | grep -E "${LOCAL_BIND}:${SAFE_PORT}\b" | awk -F'[,=]' '{for(i=1;i<=NF;i++){if($i~/pid/){print $(i+1);break}}}' | sed 's/[^0-9]//g')
       
        if [ -n "$pid_list" ]; then
            for pid in $pid_list; do
                kill -TERM "$pid" 2>/dev/null || kill -9 "$pid" 2>/dev/null || true
            done
        fi
    fi


    sleep 1
    if command -v ss >/dev/null 2>&1; then
        if ss -lnt 2>/dev/null | grep -qE "${LOCAL_BIND}:${SAFE_PORT}\b"; then
            echo "[proxy][WARN] Port ${LOCAL_BIND}:${SAFE_PORT} Still occupied:"
            ss -lntp | grep -E "${LOCAL_BIND}:${SAFE_PORT}\b" 2>/dev/null || true
        fi
    fi
mkdir -p /etc/apt/apt.conf.d
tee /etc/apt/apt.conf.d/99-no-proxy >/dev/null <<EOF
Acquire::http::Proxy "DIRECT";
Acquire::https::Proxy "DIRECT";
Acquire::ftp::Proxy "DIRECT";
Acquire::socks::Proxy "DIRECT";
EOF
    set -e
}


proxy_healthcheck() {
  local LOCAL_BIND="${1:-127.0.0.1}"
  local LOCAL_PORT="${2:-32000}"
  local TEST_URL="${3:-https://github.com}"
  local MAX_TIME="${4:-8}"

 
  if command -v ss >/dev/null 2>&1; then
    ss -lnt 2>/dev/null | grep -qE "${LOCAL_BIND}:${LOCAL_PORT}([[:space:]]|$)" || return 1
  else
    netstat -lnt 2>/dev/null | grep -qE "${LOCAL_BIND}:${LOCAL_PORT}([[:space:]]|$)" || return 1
  fi


  if ! pgrep -f "ssh( |.* )-D[[:space:]]*${LOCAL_BIND}:${LOCAL_PORT}([[:space:]]|$)" >/dev/null 2>&1 &&
     ! pgrep -f "sshpass( |.* )ssh( |.* )-D[[:space:]]*${LOCAL_BIND}:${LOCAL_PORT}([[:space:]]|$)" >/dev/null 2>&1; then
    return 1
  fi

  # Check the response headers without waiting for a full page download.
  curl -fsS --head \
    --noproxy '' \
    --retry 1 --retry-delay 1 \
    --connect-timeout 5 \
    --max-time "$MAX_TIME" \
    --socks5-hostname "${LOCAL_BIND}:${LOCAL_PORT}" \
    "$TEST_URL" >/dev/null 2>&1
}





wnmp_vhost_site_root_from_conf() {
  local conf="$1" configured_root site_dir_name
  [[ -f "$conf" ]] || return 1
  configured_root="$(awk '$1 == "root" { path=$2; sub(/;$/, "", path); if (path ~ /^\/home\/wwwroot\/[A-Za-z0-9._-]+$/) { print path; exit } }' "$conf" 2>/dev/null || true)"
  site_dir_name="${configured_root#/home/wwwroot/}"
  [[ -n "$configured_root" && "$configured_root" == /home/wwwroot/* && "$site_dir_name" =~ ^[A-Za-z0-9._-]+$ && "$site_dir_name" != "." && "$site_dir_name" != ".." ]] || return 1
  printf '%s\n' "$configured_root"
}

wnmp_webdav_conf_has_ssl() {
  local conf="$1"
  local cert key

  grep -qE '^[[:space:]]*listen[[:space:]]+([^;[:space:]]+:)?443([^;]*[[:space:]])?ssl([^;]*)?;' "$conf" || return 1
  cert="$(awk '$1=="ssl_certificate" {gsub(/;$/, "", $2); print $2; exit}' "$conf")"
  key="$(awk '$1=="ssl_certificate_key" {gsub(/;$/, "", $2); print $2; exit}' "$conf")"

  [[ -n "$cert" && -n "$key" ]] || return 1
  [[ -s "$cert" && -s "$key" ]] || return 1
}

wnmp_webdav_conf_has_location() {
  local conf="$1"
  grep -qE '^[[:space:]]*location[[:space:]]+=+[[:space:]]+/webdav[[:space:]]*\{' "$conf" &&
    grep -qE '^[[:space:]]*location[[:space:]]+\^~[[:space:]]+/webdav/[[:space:]]*\{' "$conf"
}

wnmp_webdav_remove_location_blocks() {
  local conf="$1"
  local tmp_out
  tmp_out="$(mktemp)"

  awk '
    function brace_delta(s, t) {
      t=s
      return gsub(/\{/, "{", t) - gsub(/\}/, "}", s)
    }
    BEGIN { skipping=0; depth=0 }
    {
      if (skipping==0 && ($0 ~ /^[[:space:]]*location[[:space:]]+=+[[:space:]]+\/webdav[[:space:]]*\{/ || $0 ~ /^[[:space:]]*location[[:space:]]+\^~[[:space:]]+\/webdav\/[[:space:]]*\{/)) {
        skipping=1
        depth=brace_delta($0)
        if (depth <= 0) skipping=0
        next
      }
      if (skipping==1) {
        depth += brace_delta($0)
        if (depth <= 0) skipping=0
        next
      }
      print $0
    }
  ' "$conf" > "$tmp_out" && mv "$tmp_out" "$conf"
  local rc=$?
  rm -f "$tmp_out" 2>/dev/null || true
  return "$rc"
}

wnmp_webdav_inject_location() {
  local conf="$1"
  local tmp_block tmp_out site_root

  wnmp_webdav_conf_has_location "$conf" && return 0

  wnmp_prepare_auth_log || return 1
  wnmp_webdav_remove_location_blocks "$conf" || return 1

  site_root="$(wnmp_vhost_site_root_from_conf "$conf" || true)"
  [[ -n "$site_root" ]] || site_root="/home/wwwroot/default"

  tmp_block="$(mktemp)"
  tmp_out="$(mktemp)"
  cat > "$tmp_block" <<'EOF'

    location = /webdav {
        return 301 /webdav/;
    }

    location ^~ /webdav/ {
        open_file_cache off;
        if (-f /run/fail2ban/wnmp-nginx-auth/$remote_addr) { return 403; }
        if ($server_port != 443) { return 403; }
        set $site_root __WNMP_SITE_ROOT__;
        alias $site_root/;

        types { }

        default_type application/octet-stream;
        auth_basic "WebDAV Authentication";
        auth_basic_user_file /home/passwd/.$host;
        auth_delay 2s;
        error_log /var/log/wnmp/nginx_auth_error.log error;
        dav_methods PUT DELETE MKCOL COPY MOVE;
        dav_ext_methods PROPFIND OPTIONS LOCK UNLOCK;
        create_full_put_path on;
        dav_access user:rw group:rw all:r;
        dav_ext_lock zone=webdav_locks;

    }
EOF
  sed -i "s#__WNMP_SITE_ROOT__#${site_root}#g" "$tmp_block"

  awk -v BLOCK="$tmp_block" '
    function brace_delta(s, t) {
      t=s
      return gsub(/\{/, "{", t) - gsub(/\}/, "}", s)
    }
    function print_block() {
      while ((getline line < BLOCK) > 0) print line
      close(BLOCK)
    }
    BEGIN { in_server=0; depth=0; inserted=0 }
    {
      if (inserted==0 && in_server==1 && depth==1 && $0 ~ /^[[:space:]]*}[[:space:]]*$/) {
        print_block()
        inserted=1
      }
      print $0
      if (inserted==0) {
        if (in_server==0 && $0 ~ /^[[:space:]]*server[[:space:]]*{[[:space:]]*$/) {
          in_server=1
          depth=1
        } else if (in_server==1) {
          depth += brace_delta($0)
          if (depth <= 0) in_server=0
        }
      }
    }
    END { exit inserted ? 0 : 1 }
  ' "$conf" > "$tmp_out" && mv "$tmp_out" "$conf"
  local rc=$?
  rm -f "$tmp_block" "$tmp_out" 2>/dev/null || true
  return "$rc"
}

webdav() {

  local domain="${1:-${domain:-}}"
  local user pass passwd_file ans

  if [[ -z "$domain" ]]; then
    read -rp "Please enter the domain name you want to add for WebDAV:" domain || true
  fi
  domain="${domain,,}"
  if [[ -z "$domain" ]]; then
    echo "[webdav][ERROR] The domain name cannot be empty. Usage：wnmp webdav example.com"
    return 1
  fi

  read -rp "Should WebDAV be enabled?[y/N] " ans
  ans="${ans:-N}"
  if [[ ! "$ans" =~ ^[Yy]$ ]]; then
    echo "[webdav] Skipped."
    return 0
  fi

  local VHOST_DIR="/usr/local/nginx/vhost"
  local domain_lc conf_path backup
  domain_lc="$(echo "$domain" | tr '[:upper:]' '[:lower:]')"
  conf_path="$VHOST_DIR/${domain_lc}.conf"
  if [[ ! -f "$conf_path" && "$domain_lc" =~ ^www\. ]]; then
    conf_path="$VHOST_DIR/${domain_lc#www.}.conf"
  fi
  if [[ ! -f "$conf_path" ]]; then
    echo "[webdav][ERROR] Configuration not found: $VHOST_DIR/${domain_lc}.conf or ${domain_lc#www.}.conf"
    return 1
  fi

  if ! wnmp_webdav_conf_has_ssl "$conf_path"; then
    echo "[webdav][ERROR] This site does not have an SSL certificate configured, so WebDAV cannot be enabled. Please configure an SSL certificate for ${domain_lc} first."
    return 1
  fi

  local NGINX_BIN=""
  if command -v nginx >/dev/null 2>&1; then
    NGINX_BIN="$(command -v nginx)"
  elif [[ -x /usr/local/nginx/sbin/nginx ]]; then
    NGINX_BIN="/usr/local/nginx/sbin/nginx"
  elif [[ -x /usr/sbin/nginx ]]; then
    NGINX_BIN="/usr/sbin/nginx"
  else
    echo "[webdav][ERROR] The nginx executable file was not found."
    return 1
  fi

  backup="${conf_path}.bak-$(date +%Y%m%d-%H%M%S)"
  cp -a "$conf_path" "$backup" || { echo "[webdav][ERROR] Backup failed:$backup"; return 1; }
  if wnmp_webdav_conf_has_location "$conf_path"; then
    echo "[webdav] A WebDAV location already exists in the configuration; skip the injection."
  else
    wnmp_webdav_inject_location "$conf_path" || {
      echo "[webdav][ERROR] Failed to inject WebDAV configuration; rolling back to:$backup"
      cp -a "$backup" "$conf_path" >/dev/null 2>&1 || true
      return 1
    }
    echo "[webdav] The WebDAV location configuration has been added."
  fi

  if "$NGINX_BIN" -t; then
    if systemctl >/dev/null 2>&1; then
      systemctl reload nginx 2>/dev/null || "$NGINX_BIN" -s reload
    else
      "$NGINX_BIN" -s reload
    fi
    echo "[webdav] ✅ The configuration has taken effect."
  else
    echo "[webdav][ERROR] nginx -t Failure, rollback to:$backup"
    cp -a "$backup" "$conf_path" >/dev/null 2>&1 || true
    return 1
  fi

  local passwd_dir="/home/passwd"
  mkdir -p "$passwd_dir"
  passwd_file="${passwd_dir}/.${domain}"

  while :; do
    read -rp "Please enter your WebDAV account name:" user
    [[ -n "$user" ]] && break
    echo "[webdav][WARN] The account cannot be empty."
  done

  read -rs -p "Please enter your WebDAV password:" pass; echo

  if [[ -f "$passwd_file" ]]; then
    echo "[webdav] An existing password file has been detected; accounts will be appended...."
    htpasswd -bB "$passwd_file" "$user" "$pass"
  else
    echo "[webdav] Password file not found, creating......"
    htpasswd -cbB "$passwd_file" "$user" "$pass"
  fi

  chown www:www "$passwd_file" 2>/dev/null || true
  chmod 640 "$passwd_file" 2>/dev/null || true

  echo "[webdav] ✅ Accounts written:$user -> $passwd_file"
}



_wnmp_pick_best_ipv4() {
  local x private="" ip_list=""
  if command -v hostname >/dev/null 2>&1; then
    ip_list="$(hostname -I 2>/dev/null || true)"
  fi
  if [[ -z "$ip_list" ]] && command -v ip >/dev/null 2>&1; then
    ip_list="$(ip -4 addr show 2>/dev/null | grep -oP 'inet \K[\d.]+' || true)"
  fi
  for x in $ip_list; do
    [[ -z "$x" ]] && continue
    [[ "$x" =~ ^127\. ]] && continue
    if [[ "$x" =~ ^10\. ]] || [[ "$x" =~ ^172\.(1[6-9]|2[0-9]|3[0-1])\. ]] || [[ "$x" =~ ^192\.168\. ]] || [[ "$x" =~ ^169\.254\. ]]; then
      [[ -z "$private" ]] && private="$x"
      continue
    fi
    echo "$x"; return 0
  done
  [[ -n "$private" ]] && echo "$private" || echo ""
}

_wnmp_nginx_inject_after_server_name() {
  local conf="$1"
  local snip="$2"
  local tmp_snip tmp_out

  tmp_snip="$(mktemp)"
  tmp_out="$(mktemp)"

  printf "%s\n" "$snip" > "$tmp_snip"

  awk -v SNIPFILE="$tmp_snip" '
    BEGIN { inserted=0 }
    {
      print $0
      if (inserted==0 && $0 ~ /server_name[ \t].*;/) {
        while ((getline line < SNIPFILE) > 0) print line
        close(SNIPFILE)
        inserted=1
      }
    }
  ' "$conf" > "$tmp_out" && mv "$tmp_out" "$conf"

  rm -f "$tmp_snip" "$tmp_out" 2>/dev/null || true
}


_wnmp_nginx_remove_block() {
  local conf="$1" tag="$2"
  sed -i "/^[[:space:]]*# BEGIN ${tag}[[:space:]]*$/,/^[[:space:]]*# END ${tag}[[:space:]]*$/d" "$conf" 2>/dev/null || true
}


_wnmp_nginx_ensure_https_core() {
  local conf="$1"

  if ! grep -qE '^[[:space:]]*listen[[:space:]]+443[[:space:]]+ssl;[[:space:]]*$' "$conf"; then

    if grep -qE '^[[:space:]]*listen[[:space:]]+80;[[:space:]]*$' "$conf"; then
    
      sed -i "0,/^[[:space:]]*listen[[:space:]]\+80;[[:space:]]*$/{/^[[:space:]]*listen[[:space:]]\+80;[[:space:]]*$/c\
    listen 80;\
    listen 443 ssl;\
    listen [::]:443 ssl;\
    #listen 443 quic;\
    #listen [::]:443 quic;
}" "$conf"
    else
   
      sed -i "0,/^[[:space:]]*server[[:space:]]*{[[:space:]]*$/{/^[[:space:]]*server[[:space:]]*{[[:space:]]*$/a\
    listen 80;\
    listen 443 ssl;\
    listen [::]:443 ssl;\
    #listen 443 quic;\
    #listen [::]:443 quic;
}" "$conf"
    fi
  fi

  if ! grep -qE '^[[:space:]]*http2[[:space:]]+on;[[:space:]]*$' "$conf"; then
    _wnmp_nginx_inject_after_server_name "$conf" '    http2 on;'
  fi
  if ! grep -qE '^[[:space:]]*http3[[:space:]]+on;[[:space:]]*$' "$conf"; then
    _wnmp_nginx_inject_after_server_name "$conf" '    #http3 on;'
  fi

  if ! grep -qE '^[[:space:]]*add_header[[:space:]]+Alt-Svc[[:space:]]+' "$conf"; then
    _wnmp_nginx_inject_after_server_name "$conf" '    #add_header Alt-Svc '\''h3=":443"; ma=86400'\'' always;'
  fi
  if ! grep -qE '^[[:space:]]*add_header[[:space:]]+QUIC-Status[[:space:]]+' "$conf"; then
    _wnmp_nginx_inject_after_server_name "$conf" '    #add_header QUIC-Status $http3 always;'
  fi
}



_wnmp_nginx_set_ssl_paths_devssl() {
  local conf="$1" ssl_dir="$2" ca="${3:-}"
  local cert="${ssl_dir}/cert.pem"
  local key="${ssl_dir}/key.pem"

  _wnmp_nginx_remove_block "$conf" "WNMP-DEVSSL"

  local block
  block="$(cat <<EOF
# BEGIN WNMP-DEVSSL
    # mkcert self-signed for LAN/dev
    ssl_certificate     ${cert};
    ssl_certificate_key ${key};
EOF
)"

  if [ -n "$ca" ]; then
    block+=$'\n'"    ssl_trusted_certificate ${ca};"
  fi

  block+=$'\n'"    ssl_session_cache   shared:SSL:20m;"
  block+=$'\n'"    ssl_protocols TLSv1.2 TLSv1.3;"
  block+=$'\n'"    ssl_ciphers 'ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305';"
  block+=$'\n'"    ssl_prefer_server_ciphers on;"
  block+=$'\n'"    ssl_session_timeout 10m;"
  block+=$'\n'"    ssl_early_data off;"
  block+=$'\n'"    #quic_retry on;"
  block+=$'\n'"# END WNMP-DEVSSL"

  _wnmp_nginx_inject_after_server_name "$conf" "$block"
}


_wnmp_nginx_set_http_to_https_redirect_devssl() {

  local conf="$1"


  sed -i '/# BEGIN WNMP-DEVSSL-REDIRECT/,/# END WNMP-DEVSSL-REDIRECT/d' "$conf" 2>/dev/null || true

  local block
  block="$(cat <<'EOF'
# BEGIN WNMP-DEVSSL-REDIRECT
    # devssl: force http -> https
    if ($server_port = 80) {
        return 301 https://$host$request_uri;
    }
# END WNMP-DEVSSL-REDIRECT
EOF
)"


  awk -v SNIP="$block" '
    BEGIN{inserted=0}
    {
      print $0
      if (inserted==0 && $0 ~ /server_name[ \t].*;/) {
        print SNIP
        inserted=1
      }
    }
  ' "$conf" > "$conf.tmp" && mv "$conf.tmp" "$conf"
}


devssl() {
  echo
  green "============================================================"
  green " [devssl] mkcert: Local/LAN self-signed certificates + automatic injection into vhost HTTPS"
  green "============================================================"
  echo


  if ! command -v mkcert >/dev/null 2>&1; then
    echo "[devssl] mkcert not detected. Beginning installation...."
    apt update
    apt install -y libnss3-tools curl ca-certificates
    curl -fsSL "https://github.com/FiloSottile/mkcert/releases/latest/download/mkcert-v1.4.4-linux-amd64" \
      -o /usr/local/bin/mkcert
    chmod +x /usr/local/bin/mkcert
  fi


  echo "[devssl] Initialize Root CA (only once)..."
  mkcert -install >/dev/null 2>&1 || true

  local CAROOT
  CAROOT="$(mkcert -CAROOT 2>/dev/null || true)"
  if [[ -z "$CAROOT" || ! -f "$CAROOT/rootCA.pem" ]]; then
    red "[devssl][ERROR] rootCA.pem not found (mkcert -CAROOT failed). Please verify that mkcert is functioning correctly."
    return 1
  fi


  local DOMAINS=()
  shift || true
  if [[ $# -gt 0 ]]; then
    DOMAINS=("$@")
  else
    read -rp "Please enter the domain names to be used for HTTPS development (multiple entries separated by spaces, e.g., a.lan www.a.lan): " -a DOMAINS
  fi
  [[ ${#DOMAINS[@]} -gt 0 ]] || { red "[devssl] No domain name entered. Exiting."; return 1; }


  local LAN_IP
  LAN_IP="$(_wnmp_pick_best_ipv4)"
  local SAN_LIST=("${DOMAINS[@]}" "localhost" "127.0.0.1")
  [[ -n "$LAN_IP" ]] && SAN_LIST+=("$LAN_IP")

  local primary="${DOMAINS[0]}"
  local vhost_dir="/usr/local/nginx/vhost"
  local ssl_dir="/usr/local/nginx/ssl/${primary}"

  mkdir -p "$ssl_dir"
  if [[ -n "$ssl_dir" && "$ssl_dir" != "/" && -d "$ssl_dir" ]]; then
    rm -rf "${ssl_dir:?}/"*
  fi
  cd "$ssl_dir"

  echo
  echo "[devssl] Generate Certificate (SAN):${SAN_LIST[*]}"

  mkcert "${SAN_LIST[@]}" >/dev/null

  local certfile keyfile
  certfile="$(ls -1 *.pem 2>/dev/null | grep -v -- '-key\.pem$' | head -n1 || true)"
  keyfile="$(ls -1 *-key.pem 2>/dev/null | head -n1 || true)"

  if [[ -z "$certfile" || -z "$keyfile" ]]; then
    red "[devssl][ERROR] mkcert Output file not found（*.pem / *-key.pem），Generation failed."
    return 1
  fi


  mv -f "$certfile" cert.pem
  mv -f "$keyfile"  key.pem

  cp -f "$CAROOT/rootCA.pem" ca.pem

  echo "[devssl][OK] Certificate Documents:"
  echo "  $ssl_dir/cert.pem"
  echo "  $ssl_dir/key.pem"


  local conf1="$vhost_dir/${primary}.conf"
  local conf2="$vhost_dir/${primary#www.}.conf"
  local conf=""

  if [[ -f "$conf1" ]]; then
    conf="$conf1"
  elif [[ -f "$conf2" ]]; then
    conf="$conf2"
  else
    yellow "[devssl][WARN] No vhost configuration found:"
    echo "  $conf1"
    echo "  $conf2"
    echo "[devssl] You can first run: wnmp vhost to create a site, then execute wnmp devssl followed by the domain name..."
  fi

  if [[ -n "$conf" ]]; then
    cp -a "$conf" "${conf}.bak-devssl-$(date +%Y%m%d-%H%M%S)" || true


    _wnmp_nginx_ensure_https_core "$conf"

    _wnmp_nginx_set_ssl_paths_devssl "$conf" "$ssl_dir"

    _wnmp_nginx_set_http_to_https_redirect_devssl "$conf"

    sed -i '/Strict-Transport-Security/d' "$conf" 2>/dev/null || true

    if /usr/local/nginx/sbin/nginx -t; then
      /usr/local/nginx/sbin/nginx -s reload || systemctl reload nginx || true
      green "[devssl][OK] Injected and overloaded nginx：$conf"
    else
      red "[devssl][ERROR] nginx -t Failed, backup retained:${conf}.bak-devssl-*"
      return 1
    fi
  fi

  echo
  yellow "============================================================"
  yellow " [Important] Trusting Self-Signed HTTPS Certificates on Your Phone/Other Computers: Importing the Root CA"
  yellow "============================================================"
  echo "Root CA Directory:$CAROOT"
  echo "Root CA Document:$CAROOT/rootCA.pem"
  echo
  echo "Import Instructions (Perform once for each device accessing your LAN HTTPS):"
  echo "  • Android: Settings → Security → Encryption & Credentials/Certificates → Install from Storage → CA Certificates → Select rootCA.pem"
  echo "  • iOS: Send rootCA.pem to your phone → Install the configuration profile → Settings → General → About → Certificate Trust Settings → Enable trust"
  echo "  • Windows: Export rootCA.pem → Rename to rootCA.crt → Double-click to install the certificate → Select Trusted Root Certification Authorities"
  echo
}

download() {
  local domain="$1"
  local enable_public="${2:-}" 
  local ans

  if [[ -z "$enable_public" ]]; then
    read -rp "Enable public directory? [y/N] (Y=Enable, N=Disable) " ans
    ans="${ans:-N}"
    if [[ "$ans" =~ ^[Yy]$ ]]; then
      enable_public=1
    else
      enable_public=0
    fi
  else
    [[ "$enable_public" == "1" ]] && enable_public=1 || enable_public=0
  fi

  local VHOST_DIR="/usr/local/nginx/vhost"
  local domain_lc conf_path
  domain_lc="$(echo "$domain" | tr '[:upper:]' '[:lower:]')"
  conf_path="$VHOST_DIR/${domain_lc}.conf"
  if [[ ! -f "$conf_path" && "$domain_lc" =~ ^www\. ]]; then
    conf_path="$VHOST_DIR/${domain_lc#www.}.conf"
  fi
  if [[ ! -f "$conf_path" ]]; then
    echo "[download][ERROR] Configuration not found:$VHOST_DIR/${domain_lc}.conf OR ${domain_lc#www.}.conf"
    return 1
  fi

  if grep -qE '^[[:space:]]*include[[:space:]]+lowphp\.conf;' "$conf_path"; then
    echo "[download] lowphp routing retained; public-directory mode is unavailable for this site."
    return 0
  fi

  insert_once() {
    local _conf="$1" _line="$2" _tmp
    grep -qE "^[[:space:]]*${_line//\//\\/}[[:space:]]*$" "$_conf" && return 0
    _tmp="$(mktemp)"
    awk -v INS="    ${_line}" '
      BEGIN { depth=0; inserted=0 }
      {
        line=$0
        if (depth==1 && inserted==0 && line ~ /^[[:space:]]*index[[:space:]]+index\.html;[[:space:]]*$/) {
          print line; print INS; inserted=1; next
        }
        if (depth==1 && inserted==0 && line ~ /^[[:space:]]*location[[:space:]]+/) {
          print INS; inserted=1; print line; next
        }
        print line
        open_cnt  = gsub(/{/,"&")
        close_cnt = gsub(/}/,"&")
        depth += open_cnt - close_cnt
      }
    ' "$_conf" > "$_tmp"

    if ! grep -qE "^[[:space:]]*${_line//\//\\/}[[:space:]]*$" "$_tmp"; then
      awk -v INS="    ${_line}" '
        BEGIN{depth=0; done=0}
        {
          line=$0; print line
          open_cnt  = gsub(/{/,"&"); close_cnt = gsub(/}/,"&")
          next_depth = depth + open_cnt - close_cnt
          if (!done && depth==1 && next_depth==0) { print INS; done=1 }
          depth = next_depth
        }
      ' "$_tmp" > "${_tmp}.2" && mv "${_tmp}.2" "$_tmp"
    fi
    mv "$_tmp" "$_conf"
  }

  ensure_download_root_map() {
    local _nginx_conf="/usr/local/nginx/nginx.conf" _tmp
    [[ -f "$_nginx_conf" ]] || {
      echo "[download][ERROR] Nginx main configuration not found: $_nginx_conf"
      return 1
    }
    grep -qE '^[[:space:]]*map[[:space:]]+\$host[[:space:]]+\$dl_site_root[[:space:]]*\{' "$_nginx_conf" && return 0

    _tmp="$(mktemp)"
    if ! awk '
      BEGIN { depth=0; inserted=0 }
      {
        line=$0
        if (!inserted && depth == 0 && line ~ /^[[:space:]]*http[[:space:]]*\{/) {
          print line
          print "    map $host $dl_site_root {"
          print "        default                 /home/wwwroot/$host;"
          print "        ~^www\\.(?<d>.+)$        /home/wwwroot/$d;"
          print "    }"
          inserted=1
          open_cnt=gsub(/{/,"&",line); close_cnt=gsub(/}/,"&",line)
          depth += open_cnt - close_cnt
          next
        }
        print line
        open_cnt=gsub(/{/,"&",line); close_cnt=gsub(/}/,"&",line)
        depth += open_cnt - close_cnt
      }
      END { if (!inserted) exit 1 }
    ' "$_nginx_conf" > "$_tmp"; then
      rm -f "$_tmp"
      echo "[download][ERROR] Nginx main configuration has no http {} block; cannot inject dl_site_root."
      return 1
    fi
    mv "$_tmp" "$_nginx_conf"
    echo "[download] Ensured nginx.conf contains the dl_site_root map."
  }

  if [[ "$enable_public" -eq 1 ]]; then
    ensure_download_root_map
    sed -i '/^[[:space:]]*include[[:space:]]\+enable-php\.conf;[[:space:]]*$/d' "$conf_path"
    echo "[download] Removed include enable-php.conf;(PHP execution prohibited)"

    insert_once "$conf_path" "include download.conf;"
    echo "[download] It has been ensured include download.conf;"
  else
    sed -i '/^[[:space:]]*include[[:space:]]\+download\.conf;[[:space:]]*$/d' "$conf_path"
    echo "[download] Removed include download.conf;"

    insert_once "$conf_path" "include enable-php.conf;"
    echo "[download] It has been ensured include enable-php.conf;"
  fi

  return 0
}



vhost_del() {
  if ! (echo $BASH_VERSION >/dev/null 2>&1); then
    echo "[vhost][ERROR] Please run this script using bash."; return 1
  fi
  set -euo pipefail

  local vhost_dir="/usr/local/nginx/vhost"
  local ssl_base="/usr/local/nginx/ssl"
  local webroot_base="/home/wwwroot"
  local backup_base="/home/wnmp_site_back"

  local domain domain_lc bare_domain conf_path conf_domain site_root configured_root
  read -rp "Please enter the domain name to delete: " domain
  domain_lc="$(printf '%s' "$domain" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
  if [[ -z "$domain_lc" || "$domain_lc" == *..* || ! "$domain_lc" =~ ^[a-z0-9._-]+$ ]]; then
    echo "[vhost][ERROR] Invalid domain name."
    return 1
  fi

  bare_domain="${domain_lc#www.}"
  conf_path=""
  local candidate
  for candidate in \
    "$vhost_dir/${domain_lc}.conf" \
    "$vhost_dir/${bare_domain}.conf" \
    "$vhost_dir/www.${bare_domain}.conf"; do
    if [[ -f "$candidate" ]]; then
      conf_path="$candidate"
      break
    fi
  done

  if [[ -n "$conf_path" ]]; then
    conf_domain="$(basename "$conf_path" .conf)"
  else
    conf_domain="$domain_lc"
  fi

  site_root="$webroot_base/$bare_domain"
  if [[ -n "$conf_path" ]]; then
    configured_root="$(wnmp_vhost_site_root_from_conf "$conf_path" || true)"
    [[ -n "$configured_root" ]] && site_root="$configured_root"
  fi

  local -a ssl_paths=()
  for candidate in \
    "$ssl_base/$conf_domain" \
    "$ssl_base/$domain_lc" \
    "$ssl_base/$bare_domain" \
    "$ssl_base/www.$bare_domain"; do
    [[ -e "$candidate" ]] || continue
    local exists=0 item
    for item in "${ssl_paths[@]}"; do
      [[ "$item" == "$candidate" ]] && exists=1
    done
    [[ "$exists" -eq 0 ]] && ssl_paths+=("$candidate")
  done

  if [[ -z "$conf_path" && ! -e "$site_root" && ${#ssl_paths[@]} -eq 0 ]]; then
    echo "[vhost][ERROR] No site data found for: $domain_lc"
    return 1
  fi

  echo "[vhost][WARN] The following site data will be deleted:"
  [[ -n "$conf_path" ]] && echo "  Nginx config: $conf_path"
  [[ -e "$site_root" ]] && echo "  Web root:     $site_root"
  for candidate in "${ssl_paths[@]}"; do
    echo "  SSL dir:      $candidate"
  done

  local ans backup_dir
  read -rp "Backup site files and configuration before deleting? [Y/n] " ans
  ans="${ans:-Y}"
  if [[ "$ans" =~ ^[Yy]$ ]]; then
    backup_dir="$backup_base/$domain_lc"
    [[ -e "$backup_dir" ]] && backup_dir="${backup_dir}-$(date +%Y%m%d%H%M%S)"
    mkdir -p "$backup_dir/vhost" "$backup_dir/ssl" "$backup_dir/wwwroot"
    [[ -n "$conf_path" ]] && cp -a "$conf_path" "$backup_dir/vhost/"
    [[ -e "$site_root" ]] && cp -a "$site_root" "$backup_dir/wwwroot/"
    for candidate in "${ssl_paths[@]}"; do
      cp -a "$candidate" "$backup_dir/ssl/"
    done
    echo "[vhost][BACKUP] Saved to: $backup_dir"
  else
    echo "[vhost][WARN] Backup skipped. Deletion will start now."
  fi

  [[ -n "$conf_path" ]] && rm -f -- "$conf_path"
  [[ -e "$site_root" ]] && rm -rf -- "$site_root"
  for candidate in "${ssl_paths[@]}"; do
    rm -rf -- "$candidate"
  done

  if /usr/local/nginx/sbin/nginx -t; then
    systemctl restart nginx 2>/dev/null || /usr/local/nginx/sbin/nginx -s reload
    echo "[vhost] Nginx restarted."
  else
    echo "[vhost][ERROR] nginx configuration check failed after deletion."
    return 1
  fi

  echo "[vhost] Deleted: $domain_lc"
}



# Shared server-level lowphp rules; each vhost supplies its own named upstream.
wnmp_ensure_lowphp_config() {
  local nginx_dir="${1:-/usr/local/nginx}"
  local conf="$nginx_dir/lowphp.conf" checksum tmp mode=644

  [[ ! -L "$conf" ]] || return 0
  if [[ -f "$conf" ]]; then
    # Upgrade only older stock routing templates.
    checksum=$(sha256sum < "$conf") || return 1
    case "${checksum%% *}" in
      53b02b0c5ef14015fd4ca114a4d39e6b68cc5dac3bf24386a38c936323bd200e|\
      d0747544e3a33f262338c2d3bfc048de43bd689ccea19df4593104b1defe0d34|\
      b647d73e63d45f42c17bc5bdcfc871c6afe6333ca222a38b127fbb7fa2a6380c|\
      84cddbda3e24d5a556b24b89da4610d41774cff02724b56a87e031a7edbd5279|\
      763870c086851359df3a71ee071cd25c1a7fad2c4cbde39c54a4aea987b7264e) ;;
      *) return 0 ;;
    esac
    mode=$(stat -c %a "$conf") || return 1
  fi

  mkdir -p "$nginx_dir" || return 1
  tmp=$(mktemp "$conf.XXXXXX") || return 1
  if ! cat <<'EOF' > "$tmp" || ! chmod "$mode" "$tmp" || ! mv -T "$tmp" "$conf"; then
# WNMP lowphp: include inside a server after its security and redirect rules.
# Route streams before static extension matching, preserving method and query.
# $server_name is the configured primary name, even for requests via an alias.
error_page 418 = @lowphp_sse;
if ($uri ~ ^/sse(?:/|$)) { return 418; }

location @lowphp_sse {
    proxy_pass http://unix:/home/lowphp/runtime/sse/$server_name.sock:;
    proxy_http_version 1.1;
    proxy_set_header Connection "";
    proxy_set_header Host $host;
    proxy_set_header Authorization $http_authorization;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $remote_addr;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_buffering off;
    proxy_cache off;
    gzip off;
    proxy_connect_timeout 5s;
    proxy_read_timeout 75s;
}

# The default fallback applies when no explicit location handles a request.
try_files $uri $uri/ @lowphp;

# Keep the requested homepage alias and dispatch to the standard LowPHP controller.
rewrite ^/home/mian/index$ /home/main/index last;

location = / {
    open_file_cache off;
    try_files /index.html /home/mian/index$is_args$args;
}

location ~* \.php(?:/|$) {
    return 403;
}

location @lowphp {
    proxy_pass http://$lowphp_upstream;
    proxy_http_version 1.1;
    proxy_set_header Connection "";
    proxy_set_header Host $host;
    proxy_set_header Authorization $http_authorization;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_connect_timeout 5s;
    proxy_send_timeout 60s;
    proxy_read_timeout 60s;
}
EOF
    rm -f "$tmp"
    return 1
  fi
}

wnmp_choose_vhost_runtime() {
  local choice
  while :; do
    echo "Select the site runtime:" >&2
    echo "  1) PHP-FPM" >&2
    echo "  2) lowphp" >&2
    read -rp "Select [1-2, default 1]: " choice || return 1
    case "$choice" in
      ""|1) printf '%s\n' php-fpm; return 0 ;;
      2) printf '%s\n' lowphp; return 0 ;;
      *) echo "[vhost][ERROR] Select 1 or 2." >&2 ;;
    esac
  done
}

# Apply to each freshly generated HTTP/HTTPS template before nginx -t/reload.
wnmp_vhost_configure_runtime() {
  local conf="$1" runtime="$2" domain="$3" tmp upstream
  [[ "$runtime" == lowphp ]] || return 0
  [[ "$domain" =~ ^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$ && "$domain" != *..* ]] || return 1
  wnmp_ensure_lowphp_config || return 1
  upstream="wnmp_lowphp_${domain}"
  tmp="$(mktemp "${conf}.lowphp.XXXXXX")" || return 1
  if ! {
    printf '# WNMP runtime: lowphp\nupstream %s {\n' "$upstream"
    printf '    server unix:/home/lowphp/runtime/socks/%s.sock;\n' "$domain"
    printf '    keepalive 32;\n}\n'
    awk -v upstream="$upstream" '
      /^[[:space:]]*include[[:space:]]+enable-php\.conf;/ { next }
      /^    index index\.html index\.php;$/ { print "    index index.html;"; next }
      /^[[:space:]]*server_name[[:space:]]/ {
        # Keep this before server_name so later redirect injection cannot precede it.
        print "    if ($uri ~* \"\\.php(?:/|$)\") {"
        print "        return 403;"
        print "    }"
        print
        printf "    set $lowphp_upstream %s;\n", upstream
        next
      }
      /^    access_log[[:space:]]+off;[[:space:]]*$/ {
        print "    # Same-origin by default. Configure CORS here for this site when needed."
        print "    proxy_hide_header Access-Control-Allow-Origin;"
        print "    proxy_hide_header Access-Control-Allow-Credentials;"
        print "    proxy_hide_header Access-Control-Allow-Methods;"
        print "    proxy_hide_header Access-Control-Allow-Headers;"
        print "    proxy_hide_header Access-Control-Max-Age;"
        print "    proxy_hide_header Access-Control-Expose-Headers;"
        print "    include lowphp.conf;"
      }
      { print }
    ' "$conf"
  } > "$tmp"; then
    rm -f "$tmp"
    return 1
  fi
  chmod --reference="$conf" "$tmp" && mv "$tmp" "$conf" || { rm -f "$tmp"; return 1; }
  echo "[vhost] lowphp socket: /home/lowphp/runtime/socks/${domain}.sock"
  echo "[vhost] LowPHP SSE /sse -> /home/lowphp/runtime/sse/${domain}.sock"
}


vhost() {
  is_lan
  if [[ "$IS_LAN" -eq 1 ]]; then
    red "[env] This is an internal network environment; certificate requests will be skipped."
    read -rp "Is certificate application mandatory? [y/N] " ans
    ans="${ans:-N}"
    if [[ "$ans" =~ [Yy]$ ]]; then
      green "[env] Forced certificate application has been selected."
      IS_LAN=0
    else
      red "[env] Keep skipping certificate requests."
    fi
  else
    green "[env] Public network environment detected; certificate application can proceed normally."
  fi
  if ! (echo $BASH_VERSION >/dev/null 2>&1); then
    echo "[vhost][ERROR] Please run this script using bash."; return 1
  fi
  set -euo pipefail

  local tmpl

 tmpl=$(cat <<'EOF'
server{
    listen 80;
    server_name example;
    client_max_body_size 32M;
    root  /home/wwwroot/default;
    index index.html index.php;
    include block.conf;
    error_page 403 =403 @e403;

    location @e403 {
        root html;
        internal;
        default_type text/html;
        try_files /403.html =403;
    }

    error_page 404 =404 @e404;

    location @e404 {
        root html;
        internal;
        default_type text/html;
        try_files /404.html =404;
    }
    tcp_nopush on;
    tcp_nodelay on;
    location ~* ^/(low|runtime)(/|$) { deny all; }

    include enable-php.conf;
    
    location ~* ^/(upload|uploads)/.*\.php$ { deny all; }
    location ~* .*\.(log|sql|db|back|conf|cli|bak|env)$ { deny all; }
    location ~ /\.                      { deny all; access_log off; log_not_found off; }
    location = /favicon.ico             { access_log off; log_not_found off; expires max; try_files /favicon.ico =204; }
    location = /robots.txt              { allow all; access_log off; log_not_found off; }

    location ~* ^.+\.(apk|css|webp|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot|pdf|txt|xml|json|mp4|webm|avi|mp3|zip|rar|tar|gz|xlsx|docx|bin|pcm)$ {
        access_log off;
        expires 1d;
        add_header Cache-Control "public, max-age=86400, immutable";
    }
    
    location ^~ /.well-known/ { allow all; }
    location ~ /\.(?!well-known) {deny all;}

    access_log off;
}
EOF
)




  local vhost_dir="/usr/local/nginx/vhost"
  local webroot_base="/home/wwwroot"
  local owner="www:www"

  local acme_home="${ACME_HOME:-$HOME/.acme.sh}"
  local acme_bin=""
  if command -v acme.sh >/dev/null 2>&1; then
    acme_bin="$(command -v acme.sh)"
  elif [[ -x "$acme_home/acme.sh" ]]; then
    acme_bin="$acme_home/acme.sh"
  fi
  echo "[vhost][INFO] acme_bin: ${acme_bin:-<not found>}"
  echo "[vhost][INFO] ACME_HOME: ${acme_home}"


  local DOMAINS=()
  read -rp "Please enter the domain names to be created (multiple entries allowed, separated by spaces): " -a DOMAINS
  [[ ${#DOMAINS[@]} -gt 0 ]] || { echo "[vhost] No domain name entered. Exiting."; return 1; }

  local _filtered=()
  local d
  for d in "${DOMAINS[@]}"; do
    d="$(echo -n "$d" | tr -d '[:space:]')"
    [[ -n "$d" ]] || continue
    if [[ ! "$d" =~ ^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$ || "$d" == *..* ]]; then
      echo "[vhost][ERROR] Invalid domain: $d" >&2
      return 1
    fi
    _filtered+=("${d,,}")
  done
  DOMAINS=("${_filtered[@]}")
  [[ ${#DOMAINS[@]} -gt 0 ]] || { echo "[vhost] No valid domain name entered. Exiting."; return 1; }

  local primary="${DOMAINS[0]}"
  local others=()
  [[ ${#DOMAINS[@]} -gt 1 ]] && others=("${DOMAINS[@]:1}")

  local bare_primary="${primary#www.}"
  local site_dir_name
  read -rp "Web root directory name under /home/wwwroot (optional; default: ${bare_primary}): " site_dir_name
  if [[ -z "$site_dir_name" ]]; then
    site_dir_name="$bare_primary"
  elif [[ ! "$site_dir_name" =~ ^[A-Za-z0-9._-]+$ || "$site_dir_name" == "." || "$site_dir_name" == ".." ]]; then
    echo "[vhost][ERROR] Invalid web root directory name. Use a single name containing only letters, numbers, dot, underscore, or hyphen."
    return 1
  fi


  local vhost_runtime
  vhost_runtime="$(wnmp_choose_vhost_runtime)" || return 1

  local issue_cert="n"
  local ans
  read -rp "Should we apply for certificates for these domains now?[Y/n] " ans
  ans="${ans:-Y}"
  [[ "$ans" == [Yy] ]] && issue_cert="y"
  if [[ "$issue_cert" == "y" && -z "$acme_bin" ]]; then
     echo "[vhost][WARN] acme.sh not detected; certificate issuance will be skipped."; issue_cert="n"
  fi
  if [[ "$IS_LAN" -eq 1 ]]; then
      echo "[env] This is an internal network environment; certificate requests will be skipped."; issue_cert="n"
  fi

  remove_old_redirects() { 
    sed -i '/# BEGIN AUTO-HTTPS-REDIRECT/,/# END AUTO-HTTPS-REDIRECT/d' "$1" || true
  }
  inject_after_server_name() { 
    awk -v SNIP="$2" 'BEGIN{inserted=0}{
      print $0
      if (inserted==0 && $0 ~ /server_name[ \t].*;/){ print SNIP; inserted=1 }
    }' "$1" > "$1.tmp" && mv "$1.tmp" "$1"
  }
  update_ssl_paths_single_dir() { 
    local conf="$1"; local dir="$2"
    local cert="${dir}/cert.pem"; local key="${dir}/key.pem";
    sed -i \
      -e "s#ssl_certificate[[:space:]]\+/usr/local/nginx/ssl/default/cert.pem;#ssl_certificate     ${cert};#g" \
      -e "s#ssl_certificate_key[[:space:]]\+/usr/local/nginx/ssl/default/key.pem;#ssl_certificate_key ${key};#g" \
      "$conf"
    if ! grep -qE "ssl_certificate[[:space:]]+${cert//\//\\/};" "$conf"; then
      local _SSL_LINES
      _SSL_LINES="$(cat <<EOF
    ssl_certificate     ${cert};
    ssl_certificate_key ${key};
EOF
)"
      inject_after_server_name "$conf" "$_SSL_LINES"
    fi
  }
  strip_ssl_lines() {
    sed -i \
      -e '/^[[:space:]]*listen[[:space:]]\+443[[:space:]]\+ssl;[[:space:]]*$/d' \
      -e '/^[[:space:]]*http2 on;[[:space:]]*$/d' \
      -e '/^[[:space:]]*add_header[[:space:]]\+Strict-Transport-Security/d' \
      -e '/^[[:space:]]*ssl_certificate[[:space:]]\+/d' \
      -e '/^[[:space:]]*ssl_certificate_key[[:space:]]\+/d' \
      -e '/^[[:space:]]*ssl_trusted_certificate[[:space:]]\+/d' \
      -e '/^[[:space:]]*ssl_session_timeout[[:space:]]\+/d' \
      -e '/^[[:space:]]*ssl_session_cache[[:space:]]\+/d' \
      -e '/^[[:space:]]*ssl_protocols[[:space:]]\+/d' \
      -e '/^[[:space:]]*ssl_ciphers[[:space:]]\+/d' \
      -e '/^[[:space:]]*ssl_prefer_server_ciphers[[:space:]]\+/d' \
      "$1"
  }

  local REDIR_WWW_SSL REDIR_PLAIN_SSL REDIR_WWW_NO_SSL
  REDIR_WWW_SSL="$(cat <<EOF
# BEGIN AUTO-HTTPS-REDIRECT
    if (\$scheme != https) {
        return 301 https://www.$bare_primary\$request_uri;
    }
    if (\$host !~* ^www\.) {
        return 301 https://www.\$host\$request_uri;
    }
# END AUTO-HTTPS-REDIRECT
EOF
)"

  REDIR_PLAIN_SSL="$(cat <<'EOF'
# BEGIN AUTO-HTTPS-REDIRECT
    if ($server_port = 80 ) {
        return 301 https://$host$request_uri;
    }
# END AUTO-HTTPS-REDIRECT
EOF
)"
  REDIR_WWW_NO_SSL="$(cat <<'EOF'
# BEGIN AUTO-HTTPS-REDIRECT
    if ($host !~* ^www\.) {
        return 301 http://www.$host$request_uri;
    }
# END AUTO-HTTPS-REDIRECT
EOF
)"


  local server_names=("$primary")
  [[ ${#others[@]} -gt 0 ]] && server_names+=("${others[@]}")
  local has_www_peer=0
  for d in "${server_names[@]}"; do
    [[ "$d" == www.* ]] && { has_www_peer=1; break; }
  done


  mkdir -p "$vhost_dir" "$webroot_base"
  local site_root="${webroot_base}/${site_dir_name}"
  local conf="${vhost_dir}/${primary}.conf"
  [[ -f "$conf" ]] && cp -f "$conf" "${conf}.$(date +%Y%m%d%H%M%S).bak"

  local server_name_line="server_name ${server_names[*]};"
  echo "$tmpl" | sed \
    -e "s/server_name[[:space:]]\+example;/${server_name_line//\//\\/}/" \
    -e "s#/home/wwwroot/default#${site_root}#g" \
    > "$conf"
  wnmp_vhost_configure_runtime "$conf" "$vhost_runtime" "$primary" || return 1

  mkdir -p "$site_root/.well-known/acme-challenge"
  chown -R "$owner" "$site_root"
  echo "[vhost] Configuration generated:$conf"


  if /usr/local/nginx/sbin/nginx -t; then
    /usr/local/nginx/sbin/nginx -s reload || systemctl reload nginx
    echo "[vhost] Nginx Reloaded."
  else
    echo "[vhost][ERROR] nginx Configuration check failed."; return 1
  fi

  local ssl_dir="/usr/local/nginx/ssl/${primary}"
  local cert_success=0
  if [[ "$issue_cert" == "y" ]]; then
    bash "$acme_home/acme.sh" --set-default-ca --server letsencrypt || true
    read -rp "Has the domain name been resolved to this machine's IP address? (Enter yes to confirm): " ans
    if [[ "${ans,,}" != "yes" ]]; then
      echo "[safe] The operation has been canceled. No changes were made."; return 0
    fi

    local dns_provider="$(dns_get_value WNMP_DNS_PROVIDER)"
    local CF_Token_val CF_Key_val CF_Email_val DP_Id_val DP_Key_val CLOUDNS_AUTH_ID_val CLOUDNS_AUTH_PASSWORD_val GD_Key_val GD_Secret_val AWS_ACCESS_KEY_ID_val AWS_SECRET_ACCESS_KEY_val Ali_Key_val Ali_Secret_val LINODE_V4_API_KEY_val FREEDSNS_User_val FREEDSNS_Password_val HE_Username_val HE_Password_val Namesilo_Key_val DO_API_KEY_val Namecom_Username_val Namecom_Token_val
    CF_Token_val="$(dns_get_value CF_Token)"
    CF_Key_val="$(dns_get_value CF_Key)"; CF_Email_val="$(dns_get_value CF_Email)"
    DP_Id_val="$(dns_get_value DP_Id)"; DP_Key_val="$(dns_get_value DP_Key)"
    CLOUDNS_AUTH_ID_val="$(dns_get_value CLOUDNS_AUTH_ID)"; CLOUDNS_AUTH_PASSWORD_val="$(dns_get_value CLOUDNS_AUTH_PASSWORD)"
    GD_Key_val="$(dns_get_value GD_Key)"; GD_Secret_val="$(dns_get_value GD_Secret)"
    AWS_ACCESS_KEY_ID_val="$(dns_get_value AWS_ACCESS_KEY_ID)"; AWS_SECRET_ACCESS_KEY_val="$(dns_get_value AWS_SECRET_ACCESS_KEY)"
    Ali_Key_val="$(dns_get_value Ali_Key)"; Ali_Secret_val="$(dns_get_value Ali_Secret)"
    LINODE_V4_API_KEY_val="$(dns_get_value LINODE_V4_API_KEY)"
    FREEDSNS_User_val="$(dns_get_value FREEDSNS_User)"; FREEDSNS_Password_val="$(dns_get_value FREEDSNS_Password)"
    HE_Username_val="$(dns_get_value HE_Username)"; HE_Password_val="$(dns_get_value HE_Password)"
    Namesilo_Key_val="$(dns_get_value Namesilo_Key)"
    DO_API_KEY_val="$(dns_get_value DO_API_KEY)"
    Namecom_Username_val="$(dns_get_value Namecom_Username)"; Namecom_Token_val="$(dns_get_value Namecom_Token)"
    if [[ -z "$dns_provider" ]]; then
      [[ -n "$CF_Token_val" || ( -n "$CF_Key_val" && -n "$CF_Email_val" ) ]] && dns_provider=cf || dns_provider=webroot
    fi
    case "$dns_provider" in
      cx) dns_provider=cloudns ;;
      linode) dns_provider=linode_v4 ;;
    esac
    local dns_script="" dns_ready=0
    case "$dns_provider" in
      cf)  dns_script="$acme_home/dnsapi/dns_cf.sh"; [[ -n "$CF_Token_val" || ( -n "$CF_Key_val" && -n "$CF_Email_val" ) ]] && dns_ready=1 ;;
      dp)  dns_script="$acme_home/dnsapi/dns_dp.sh"; [[ -n "$DP_Id_val" && -n "$DP_Key_val" ]] && dns_ready=1 ;;
      cloudns)  dns_script="$acme_home/dnsapi/dns_cloudns.sh"; [[ -n "$CLOUDNS_AUTH_ID_val" && -n "$CLOUDNS_AUTH_PASSWORD_val" ]] && dns_ready=1 ;;
      gd)  dns_script="$acme_home/dnsapi/dns_gd.sh"; [[ -n "$GD_Key_val" && -n "$GD_Secret_val" ]] && dns_ready=1 ;;
      aws) dns_script="$acme_home/dnsapi/dns_aws.sh"; [[ -n "$AWS_ACCESS_KEY_ID_val" && -n "$AWS_SECRET_ACCESS_KEY_val" ]] && dns_ready=1 ;;
      ali) dns_script="$acme_home/dnsapi/dns_ali.sh"; [[ -n "$Ali_Key_val" && -n "$Ali_Secret_val" ]] && dns_ready=1 ;;
      linode_v4) dns_script="$acme_home/dnsapi/dns_linode_v4.sh"; [[ -n "$LINODE_V4_API_KEY_val" ]] && dns_ready=1 ;;
      freedns) dns_script="$acme_home/dnsapi/dns_freedns.sh"; [[ -n "$FREEDSNS_User_val" && -n "$FREEDSNS_Password_val" ]] && dns_ready=1 ;;
      he) dns_script="$acme_home/dnsapi/dns_he.sh"; [[ -n "$HE_Username_val" && -n "$HE_Password_val" ]] && dns_ready=1 ;;
      namesilo) dns_script="$acme_home/dnsapi/dns_namesilo.sh"; [[ -n "$Namesilo_Key_val" ]] && dns_ready=1 ;;
      dgon) dns_script="$acme_home/dnsapi/dns_dgon.sh"; [[ -n "$DO_API_KEY_val" ]] && dns_ready=1 ;;
      namecom) dns_script="$acme_home/dnsapi/dns_namecom.sh"; [[ -n "$Namecom_Username_val" && -n "$Namecom_Token_val" ]] && dns_ready=1 ;;
      *) dns_provider=webroot ;;
    esac
    [[ -x "$dns_script" || -f "$dns_script" ]] || dns_ready=0
    echo "[vhost][INFO] DNS provider: ${dns_provider} (dnsapi $( [[ $dns_ready -eq 1 ]] && echo ready || echo unavailable ))"

    mkdir -p "$ssl_dir"
    local issue_rc=0
    local -a args=(--issue --server letsencrypt -d "$primary" --keylength ec-384)
    for d in "${others[@]}"; do args+=(-d "$d"); done
    if [[ $dns_ready -eq 1 ]]; then
      echo "[vhost][ISSUE] Use dns_${dns_provider} to issue certificates for all domains in a single operation...."
      args+=(--dns "dns_${dns_provider}")
      case "$dns_provider" in
        cf)
          if [[ -n "$CF_Token_val" ]]; then
            CF_Token="$CF_Token_val" "$acme_bin" "${args[@]}"
          else
            CF_Key="$CF_Key_val" CF_Email="$CF_Email_val" "$acme_bin" "${args[@]}"
          fi
          ;;
        dp)  DP_Id="$DP_Id_val" DP_Key="$DP_Key_val" "$acme_bin" "${args[@]}" ;;
        cloudns)  CLOUDNS_AUTH_ID="$CLOUDNS_AUTH_ID_val" CLOUDNS_AUTH_PASSWORD="$CLOUDNS_AUTH_PASSWORD_val" "$acme_bin" "${args[@]}" ;;
        gd)  GD_Key="$GD_Key_val" GD_Secret="$GD_Secret_val" "$acme_bin" "${args[@]}" ;;
        aws) AWS_ACCESS_KEY_ID="$AWS_ACCESS_KEY_ID_val" AWS_SECRET_ACCESS_KEY="$AWS_SECRET_ACCESS_KEY_val" "$acme_bin" "${args[@]}" ;;
        ali) Ali_Key="$Ali_Key_val" Ali_Secret="$Ali_Secret_val" "$acme_bin" "${args[@]}" ;;
        linode_v4) LINODE_V4_API_KEY="$LINODE_V4_API_KEY_val" "$acme_bin" "${args[@]}" ;;
        freedns) FREEDSNS_User="$FREEDSNS_User_val" FREEDSNS_Password="$FREEDSNS_Password_val" "$acme_bin" "${args[@]}" ;;
        he) HE_Username="$HE_Username_val" HE_Password="$HE_Password_val" "$acme_bin" "${args[@]}" ;;
        namesilo) Namesilo_Key="$Namesilo_Key_val" "$acme_bin" "${args[@]}" ;;
        dgon) DO_API_KEY="$DO_API_KEY_val" "$acme_bin" "${args[@]}" ;;
        namecom) Namecom_Username="$Namecom_Username_val" Namecom_Token="$Namecom_Token_val" "$acme_bin" "${args[@]}" ;;
      esac || issue_rc=$?
    else
      echo "[vhost][ISSUE] Use Webroot to issue certificates for all domains in one go..."
      "$acme_bin" "${args[@]}" --webroot "$site_root" || issue_rc=$?
    fi

    # acme.sh returns 2 on a skipped issue. Reuse only a complete ECC certificate and key.
    local ecc_dir="${CERT_HOME:-${LE_CONFIG_HOME:-$acme_home}}/${primary}_ecc"
    if [[ $issue_rc -eq 0 || ( $issue_rc -eq 2 && -s "$ecc_dir/fullchain.cer" && -s "$ecc_dir/$primary.key" ) ]] &&
       "$acme_bin" --install-cert -d "$primary" --ecc \
         --key-file "$ssl_dir/key.pem" --fullchain-file "$ssl_dir/cert.pem" --reloadcmd "true" &&
       [[ -s "$ssl_dir/key.pem" && -s "$ssl_dir/cert.pem" ]]; then
      cert_success=1
      echo "[vhost][OK]：$primary -> $ssl_dir"

      tmpl=$(cat <<'EOF'
server{
    listen 80;
    listen 443 ssl;
    listen [::]:443 ssl;
    #listen 443 quic;
    #listen [::]:443 quic;
    http2 on;
    #http3 on;
    server_name example;
    client_max_body_size 32M;
    root  /home/wwwroot/default;
    index index.html index.php;
    include block.conf;
    error_page 403 =403 @e403;

    location @e403 {
        root html;
        internal;
        default_type text/html;
        try_files /403.html =403;
    }

    error_page 404  =404 @e404;

    location @e404 {
        root html;
        internal;
        default_type text/html;
        try_files /404.html =404;
    }
    tcp_nopush on;
    tcp_nodelay on;
    location ~* ^/(low|runtime)(/|$) { deny all; }

    include enable-php.conf;

    ssl_certificate     /usr/local/nginx/ssl/default/cert.pem;
    ssl_certificate_key /usr/local/nginx/ssl/default/key.pem;
  
    ssl_session_cache   shared:SSL:20m;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers 'ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305';
    ssl_prefer_server_ciphers on;
    ssl_session_timeout 10m;
    ssl_early_data off;
    #quic_retry on;
    #add_header Alt-Svc 'h3=":443"; ma=86400' always;
    #add_header QUIC-Status $http3 always;
   

    location ~* ^/(upload|uploads)/.*\.php$ { deny all; }
    location ~* .*\.(log|sql|db|back|conf|cli|bak|env)$ { deny all; }
    location ~ /\.                      { deny all; access_log off; log_not_found off; }
    location = /favicon.ico             { access_log off; log_not_found off; expires max; try_files /favicon.ico =204; }
    location = /robots.txt              { allow all; access_log off; log_not_found off; }

    location ~* ^.+\.(apk|css|webp|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot|pdf|txt|xml|json|mp4|webm|avi|mp3|zip|rar|tar|gz|xlsx|docx|bin|pcm)$ {
        access_log off;
        expires 1d;
        add_header Cache-Control "public, max-age=86400, immutable";
    }
    
    location ^~ /.well-known/ { allow all; }
    location ~ /\.(?!well-known) {deny all;}

    access_log off;
}
EOF
)
    echo "$tmpl" | sed \
    -e "s/server_name[[:space:]]\+example;/${server_name_line//\//\\/}/" \
    -e "s#/home/wwwroot/default#${site_root}#g" \
    > "$conf"
      wnmp_vhost_configure_runtime "$conf" "$vhost_runtime" "$primary" || return 1
 
      update_ssl_paths_single_dir "$conf" "$ssl_dir"
    else
      echo "[vhost][WARN] Certificate issuance or installation failed. The site remains on HTTP."
    fi
  fi

  remove_old_redirects "$conf"
  if [[ "$cert_success" -eq 1 ]]; then
    if [[ "$has_www_peer" -eq 1 ]]; then
      inject_after_server_name "$conf" "$REDIR_WWW_SSL"
      echo "[vhost][HTTPS] Injection: Forced www + single redirect (including HTTP→HTTPS)"
    else
      inject_after_server_name "$conf" "$REDIR_PLAIN_SSL"
      echo "[vhost][HTTPS] Injection: HTTP→HTTPS redirect"
    fi
  else
    if [[ "$has_www_peer" -eq 1 ]]; then
      strip_ssl_lines "$conf"
      inject_after_server_name "$conf" "$REDIR_WWW_NO_SSL"
      echo "[vhost][HTTP] Injection: www normalization under HTTP only"

    fi
    
  fi


  if /usr/local/nginx/sbin/nginx -t; then
    /usr/local/nginx/sbin/nginx -s reload || systemctl reload nginx
    echo "[vhost] Nginx Reloaded."
  else
    echo "[vhost][ERROR] nginx Configuration check failed."; return 1
  fi

  if [[ "$cert_success" -eq 1 ]]; then
    if [[ "$vhost_runtime" == php-fpm ]]; then
      download "$primary"
    fi
    webdav "$primary"
  else
    echo "[vhost][INFO] Skip WebDAV (due to certificate not enabled/not successfully issued)."
  fi


  mkdir -p /home/wwwlogs

  if grep -qE '^[[:space:]]*access_log[[:space:]]+off;[[:space:]]*$' "$conf"; then
    tac "$conf" | sed "0,/^[[:space:]]*access_log[[:space:]]\\+off;[[:space:]]*$/s//    access_log \/home\/wwwlogs\/${primary}.log main if=\$log_ok;/" | tac > "$conf.tmp" \
      && mv "$conf.tmp" "$conf"
  fi




  
  if /usr/local/nginx/sbin/nginx -t; then
    /usr/local/nginx/sbin/nginx -s reload || systemctl reload nginx
    echo "[vhost] Nginx Reloaded."
  else
    echo "[vhost][ERROR] nginx Configuration check failed."; return 1
  fi
  echo "[vhost] Done."
}



reverse_proxy_list() {
  local vhost_dir="/usr/local/nginx/vhost"
  local conf domain upstream found=0

  printf "\n%-32s %s\n" "PUBLIC DOMAIN" "UPSTREAM"
  printf "%-32s %s\n" "--------------------------------" "----------------------------------------"
  while IFS= read -r -d '' conf; do
    domain="$(basename "$conf" .proxy.conf)"
    upstream="$(awk '$1 == "proxy_pass" { gsub(/;$/, "", $2); print $2; exit }' "$conf")"
    printf "%-32s %s\n" "$domain" "${upstream:-unknown}"
    found=1
  done < <(find "$vhost_dir" -maxdepth 1 -type f -name '*.proxy.conf' -print0 2>/dev/null)

  [[ "$found" -eq 1 ]] || echo "[proxy] No reverse proxy configurations found."
  echo
}

reverse_proxy_edit() {
  local domain="${1:-}" domain_lc conf current_upstream upstream
  local vhost_dir="/usr/local/nginx/vhost"

  if [[ -z "$domain" ]]; then
    reverse_proxy_list
    read -rp "Enter the public domain to modify: " domain || true
  fi
  domain_lc="$(printf '%s' "$domain" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
  if [[ -z "$domain_lc" || "$domain_lc" == *..* || ! "$domain_lc" =~ ^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$ ]]; then
    echo "[proxy][ERROR] Invalid public domain name."
    return 1
  fi

  conf="$vhost_dir/${domain_lc}.proxy.conf"
  if [[ ! -f "$conf" ]]; then
    echo "[proxy][ERROR] Reverse proxy configuration not found: $conf"
    return 1
  fi
  current_upstream="$(awk '$1 == "proxy_pass" { gsub(/;$/, "", $2); print $2; exit }' "$conf")"
  if [[ -z "$current_upstream" ]]; then
    echo "[proxy][ERROR] Cannot read proxy_pass from: $conf"
    return 1
  fi

  read -rp "New upstream domain or URL [${current_upstream}]: " upstream || true
  upstream="${upstream:-$current_upstream}"
  reverse_proxy "$domain_lc" "$upstream" --force
}

reverse_proxy_menu() {
  while true; do
    echo
    green "============================================================"
    green " Nginx Reverse Proxy Management"
    green "============================================================"
    cat <<'PROXY_MENU'
  1) Create reverse proxy
  2) Modify reverse proxy
  3) Delete reverse proxy
  4) List reverse proxies
  5) Issue/configure SSL for reverse proxy
  0) Back
PROXY_MENU
    local choice=""
    if [[ -r /dev/tty ]]; then
      read -rp "Please select [0-5]: " choice </dev/tty || true
    else
      read -rp "Please select [0-5]: " choice || true
    fi
    case "$choice" in
      1) reverse_proxy ;;
      2) reverse_proxy_edit ;;
      3) reverse_proxy_del ;;
      4) reverse_proxy_list ;;
      5) reverse_proxy_ssl ;;
      0) return 0 ;;
      *) echo "[proxy] Invalid selection: $choice" ;;
    esac
  done
}

reverse_proxy_del() {
  local vhost_dir="/usr/local/nginx/vhost"
  local domain="${1:-}" domain_lc conf backup

  if [[ -z "$domain" ]]; then
    read -rp "Please enter the reverse proxy domain to delete: " domain || true
  fi
  domain_lc="$(printf '%s' "$domain" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
  if [[ -z "$domain_lc" || "$domain_lc" == *..* || ! "$domain_lc" =~ ^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$ ]]; then
    echo "[proxy][ERROR] Invalid domain name."
    return 1
  fi

  conf="$vhost_dir/${domain_lc}.proxy.conf"
  if [[ ! -f "$conf" ]]; then
    echo "[proxy][ERROR] Reverse proxy configuration not found: $conf"
    return 1
  fi

  echo "[proxy][WARN] The following reverse proxy configuration will be deleted:"
  echo "  $conf"
  backup="${conf}.bak-deleted-$(date +%Y%m%d-%H%M%S)"
  cp -a "$conf" "$backup" || {
    echo "[proxy][ERROR] Backup failed: $backup"
    return 1
  }
  echo "[proxy][BACKUP] Saved to: $backup"

  rm -f -- "$conf"

  local nginx_bin=""
  if command -v nginx >/dev/null 2>&1; then
    nginx_bin="$(command -v nginx)"
  elif [[ -x /usr/local/nginx/sbin/nginx ]]; then
    nginx_bin="/usr/local/nginx/sbin/nginx"
  elif [[ -x /usr/sbin/nginx ]]; then
    nginx_bin="/usr/sbin/nginx"
  fi
  if [[ -z "$nginx_bin" ]]; then
    echo "[proxy][ERROR] The nginx executable file was not found."
    [[ -n "$backup" ]] && cp -a "$backup" "$conf" || true
    return 1
  fi

  if ! "$nginx_bin" -t; then
    echo "[proxy][ERROR] nginx -t failed; restoring the deleted configuration."
    [[ -n "$backup" ]] && cp -a "$backup" "$conf" || true
    return 1
  fi

  local reload_ok=0
  if command -v systemctl >/dev/null 2>&1 && systemctl reload nginx 2>/dev/null; then
    reload_ok=1
  elif "$nginx_bin" -s reload >/dev/null 2>&1; then
    reload_ok=1
  fi
  if [[ "$reload_ok" -ne 1 ]]; then
    echo "[proxy][ERROR] Nginx reload failed; restoring the deleted configuration."
    [[ -n "$backup" ]] && cp -a "$backup" "$conf" || true
    return 1
  fi

  echo "[proxy] Deleted: $domain_lc"
}


reverse_proxy() {
  local public_domain="${1:-}" upstream_url="${2:-}" force="${3:-}" ssl_mode="${4:-}"
  local vhost_dir="/usr/local/nginx/vhost"
  local scheme remainder authority target_path target_host port port_num
  local proxy_pass_url redirect_prefix redirect_regex_host redirect_regex redirect_root_regex cookie_domain_line conf backup tmp
  local site_root ssl_dir cert_file key_file ssl_choice="" existing_ssl=0

  if [[ "$public_domain" == "del" && -z "$upstream_url" ]]; then
    reverse_proxy_del
    return $?
  fi

  if [[ -z "$public_domain" ]]; then
    read -rp "Please enter the public domain for this reverse proxy: " public_domain || true
  fi
  public_domain="$(printf '%s' "$public_domain" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
  if [[ -z "$public_domain" || "$public_domain" == *..* || ! "$public_domain" =~ ^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$ ]]; then
    echo "[proxy][ERROR] Invalid public domain name."
    return 1
  fi

  if [[ -z "$upstream_url" ]]; then
    read -rp "Please enter the upstream domain or URL (for example https://origin.example.com): " upstream_url || true
  fi
  upstream_url="$(printf '%s' "$upstream_url" | tr -d '[:space:]')"
  [[ -n "$upstream_url" ]] || { echo "[proxy][ERROR] The upstream domain cannot be empty."; return 1; }

  if [[ "$upstream_url" != http://* && "$upstream_url" != https://* ]]; then
    upstream_url="http://$upstream_url"
  fi
  if [[ "$upstream_url" == *\?* || "$upstream_url" == *\#* ]]; then
    echo "[proxy][ERROR] Upstream query strings and fragments are not supported; enter a domain or base URL."
    return 1
  fi

  scheme="${upstream_url%%://*}"
  remainder="${upstream_url#*://}"
  authority="${remainder%%/*}"
  target_path=""
  [[ "$remainder" == */* ]] && target_path="/${remainder#*/}"
  if [[ -z "$authority" ]]; then
    echo "[proxy][ERROR] The upstream domain cannot be empty."
    return 1
  fi
  if [[ "$authority" =~ ^[[]([0-9A-Fa-f:.]+)[]](:([0-9]{1,5}))?$ ]]; then
    target_host="${BASH_REMATCH[1]}"
    port="${BASH_REMATCH[3]:-}"
  elif [[ "$authority" =~ ^([A-Za-z0-9.-]+)(:([0-9]{1,5}))?$ ]]; then
    target_host="${BASH_REMATCH[1]}"
    port="${BASH_REMATCH[3]:-}"
    if [[ "$target_host" == *..* || "$target_host" == .* || "$target_host" == *. ]]; then
      echo "[proxy][ERROR] Invalid upstream domain name."
      return 1
    fi
  else
    echo "[proxy][ERROR] Invalid upstream domain, host, or port."
    return 1
  fi
  if [[ -n "$port" ]]; then
    port_num=$((10#$port))
    if (( port_num < 1 || port_num > 65535 )); then
      echo "[proxy][ERROR] Upstream port must be between 1 and 65535."
      return 1
    fi
  fi
  local path_pattern='^/[A-Za-z0-9._~/%:@!&()*+,=-]*$'
  if [[ -n "$target_path" && ! "$target_path" =~ $path_pattern ]]; then
    echo "[proxy][ERROR] Invalid characters in the upstream URL path."
    return 1
  fi
  if [[ -n "$target_path" && "$target_path" != */ ]]; then
    target_path="${target_path}/"
  fi
  if [[ "${public_domain#www.}" == "${target_host#www.}" ]]; then
    echo "[proxy][ERROR] The public domain and upstream domain are identical; this would create a proxy loop."
    return 1
  fi

  proxy_pass_url="${scheme}://${authority}${target_path}"
  redirect_prefix="${proxy_pass_url}"
  [[ -n "$target_path" && "$target_path" != */ ]] && redirect_prefix="${redirect_prefix}/"
  [[ -z "$target_path" ]] && redirect_prefix="${scheme}://${authority}/"
  cookie_domain_line=""
  [[ "$target_host" != *:* ]] && cookie_domain_line="        proxy_cookie_domain ${target_host} ${public_domain};"
  if [[ "$target_host" == *:* ]]; then
    redirect_regex_host="\\[${target_host}\\]"
  else
    redirect_regex_host="${target_host//./\\.}"
  fi
  redirect_root_regex="~^https?://${redirect_regex_host}(?::[0-9]+)?$"
  redirect_regex="~^https?://${redirect_regex_host}(?::[0-9]+)?(/.*)$"' $1'

  mkdir -p "$vhost_dir"
  site_root="/home/wwwroot/${public_domain#www.}"
  ssl_dir="/usr/local/nginx/ssl/${public_domain}"
  cert_file="$ssl_dir/cert.pem"
  key_file="$ssl_dir/key.pem"
  mkdir -p "$site_root/.well-known/acme-challenge"
  mkdir -p "$ssl_dir"
  chown -R www:www "$site_root" 2>/dev/null || true
  if [[ -s "$cert_file" && -s "$key_file" ]]; then
    existing_ssl=1
  fi
  conf="$vhost_dir/${public_domain}.proxy.conf"
  if [[ -f "$conf" && "$force" != "--force" ]]; then
    local answer=""
    read -rp "A reverse proxy already exists for ${public_domain}. Overwrite it? [y/N] " answer || true
    [[ "${answer:-N}" =~ ^[Yy]$ ]] || { echo "[proxy] Skipped."; return 0; }
  fi
  backup=""
  if [[ -f "$conf" ]]; then
    backup="${conf}.bak-$(date +%Y%m%d-%H%M%S)"
    cp -a "$conf" "$backup" || { echo "[proxy][ERROR] Backup failed: $backup"; return 1; }
  fi

  tmp="$(mktemp "${conf}.tmp.XXXXXX")"
  cat > "$tmp" <<EOF
# WNMP reverse proxy: ${public_domain} -> ${proxy_pass_url}
server {
    listen 80;
    server_name ${public_domain};
    root ${site_root};

    # ACME HTTP-01 challenge must stay local and must not be proxied upstream.
    location ^~ /.well-known/acme-challenge/ {
        default_type text/plain;
        try_files \$uri =404;
    }

    # One location handles every URI, including arbitrary static resources.
    client_max_body_size 32M;
    location / {
        proxy_pass ${proxy_pass_url};
        proxy_http_version 1.1;
        proxy_set_header Host "${authority}";
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Host \$host;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_set_header X-Forwarded-Port \$server_port;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection \$http_connection;
        proxy_set_header Accept-Encoding \$http_accept_encoding;
        proxy_set_header Range \$http_range;
        proxy_set_header If-Range \$http_if_range;
        proxy_ssl_server_name on;
        proxy_ssl_name "${target_host}";
        # Keep upstream redirects and cookies on the public domain.
        proxy_redirect ${redirect_root_regex} /;
        proxy_redirect ${redirect_regex};
        proxy_redirect ${redirect_prefix} /;
        proxy_redirect http://${authority}/ /;
        proxy_redirect https://${authority}/ /;
${cookie_domain_line}
        proxy_buffering on;
        proxy_read_timeout 300s;
        proxy_send_timeout 300s;
    }
}
EOF
  mv -f "$tmp" "$conf"

  local nginx_bin=""
  if command -v nginx >/dev/null 2>&1; then
    nginx_bin="$(command -v nginx)"
  elif [[ -x /usr/local/nginx/sbin/nginx ]]; then
    nginx_bin="/usr/local/nginx/sbin/nginx"
  elif [[ -x /usr/sbin/nginx ]]; then
    nginx_bin="/usr/sbin/nginx"
  fi
  if [[ -z "$nginx_bin" ]]; then
    echo "[proxy][ERROR] The nginx executable file was not found."
    if [[ -n "$backup" ]]; then cp -a "$backup" "$conf"; else rm -f -- "$conf"; fi
    return 1
  fi
  if ! "$nginx_bin" -t; then
    echo "[proxy][ERROR] nginx -t failed; restoring the previous configuration."
    if [[ -n "$backup" ]]; then cp -a "$backup" "$conf"; else rm -f -- "$conf"; fi
    return 1
  fi

  local reload_ok=0
  if command -v systemctl >/dev/null 2>&1 && systemctl reload nginx 2>/dev/null; then
    reload_ok=1
  elif "$nginx_bin" -s reload >/dev/null 2>&1; then
    reload_ok=1
  fi
  if [[ "$reload_ok" -ne 1 ]]; then
    echo "[proxy][ERROR] Nginx reload failed; restoring the previous configuration."
    if [[ -n "$backup" ]]; then cp -a "$backup" "$conf"; else rm -f -- "$conf"; fi
    return 1
  fi

  echo "[proxy][OK] Reverse proxy enabled: ${public_domain} -> ${proxy_pass_url}"
  echo "[proxy][INFO] Configuration: ${conf}"

  if [[ "$existing_ssl" -eq 1 ]]; then
    ssl_choice="y"
  elif [[ -n "${WNMP_PROXY_SSL:-}" ]]; then
    case "${WNMP_PROXY_SSL,,}" in
      1|y|yes) ssl_choice="y" ;;
      *) ssl_choice="n" ;;
    esac
  elif [[ "$ssl_mode" == "required" ]]; then
    ssl_choice="y"
  elif [[ "$force" == "--force" ]]; then
    ssl_choice="n"
  elif [[ -t 0 || -r /dev/tty ]]; then
    read -rp "Issue an SSL certificate for ${public_domain} now? [Y/n] " ssl_choice || true
    ssl_choice="${ssl_choice:-Y}"
  else
    ssl_choice="n"
  fi

  if [[ "$ssl_choice" =~ ^[Yy]$ ]]; then
    local acme_home="${ACME_HOME:-$HOME/.acme.sh}" acme_bin="" issue_ok=0 pre_ssl_conf=""
    if command -v acme.sh >/dev/null 2>&1; then
      acme_bin="$(command -v acme.sh)"
    elif [[ -x "$acme_home/acme.sh" ]]; then
      acme_bin="$acme_home/acme.sh"
    fi

    if [[ "$existing_ssl" -eq 1 ]]; then
      issue_ok=1
    elif [[ -z "$acme_bin" ]]; then
      echo "[proxy][WARN] acme.sh was not found; certificate issuance skipped."
    else
      local dns_confirm=""
      read -rp "Confirm ${public_domain} resolves to this server and port 80 is reachable (enter yes): " dns_confirm || true
      if [[ "${dns_confirm,,}" != "yes" ]]; then
        echo "[proxy][INFO] Certificate issuance canceled; HTTP proxy remains enabled."
      else
        echo "[proxy][ISSUE] Issuing certificate with webroot: $site_root"
        if "$acme_bin" --issue --server letsencrypt -d "$public_domain" \
            --webroot "$site_root" --keylength ec-384; then
          issue_ok=1
        else
          echo "[proxy][ERROR] Certificate issuance failed for ${public_domain}."
        fi
      fi
    fi

    if [[ "$issue_ok" -eq 1 ]]; then
      if [[ "$existing_ssl" -ne 1 ]]; then
        if ! "$acme_bin" --install-cert -d "$public_domain" --ecc \
            --key-file "$key_file" --fullchain-file "$cert_file" --reloadcmd "true"; then
          issue_ok=0
        fi
      fi
      if [[ "$issue_ok" -eq 1 && -s "$cert_file" && -s "$key_file" ]]; then
        pre_ssl_conf="$(mktemp "${conf}.http.XXXXXX")"
        cp -f "$conf" "$pre_ssl_conf"
        reverse_proxy_render_https "$conf" "$public_domain" "$site_root" "$cert_file" "$key_file"
        if ! "$nginx_bin" -t; then
          echo "[proxy][ERROR] HTTPS configuration test failed; restoring HTTP configuration."
          cp -f "$pre_ssl_conf" "$conf"
          issue_ok=0
        else
          local ssl_reload_ok=0
          if command -v systemctl >/dev/null 2>&1 && systemctl reload nginx 2>/dev/null; then
            ssl_reload_ok=1
          elif "$nginx_bin" -s reload >/dev/null 2>&1; then
            ssl_reload_ok=1
          fi
          if [[ "$ssl_reload_ok" -ne 1 ]]; then
            echo "[proxy][ERROR] HTTPS configuration reload failed; restoring HTTP configuration."
            cp -f "$pre_ssl_conf" "$conf"
            issue_ok=0
          fi
        fi
        rm -f "$pre_ssl_conf"
      else
        echo "[proxy][ERROR] Certificate files were not generated; HTTP configuration remains active."
        issue_ok=0
      fi
    fi

    if [[ "$issue_ok" -eq 1 ]]; then
      echo "[proxy][OK] HTTPS enabled: ${public_domain}"
      echo "[proxy][INFO] Certificate: ${cert_file}"
    elif [[ "$ssl_mode" == "required" ]]; then
      return 1
    fi
  else
    echo "[proxy][INFO] SSL issuance skipped. Later run: wnmp proxy ssl ${public_domain}"
  fi
}

reverse_proxy_render_https() {
  local conf="$1" domain="$2" site_root="$3" cert_file="$4" key_file="$5"
  local https_tmp final_tmp

  https_tmp="$(mktemp "${conf}.https.XXXXXX")"
  final_tmp="$(mktemp "${conf}.ssl.XXXXXX")"

  sed \
    -e 's#^[[:space:]]*listen 80;#    listen 443 ssl;#' \
    -e "/^[[:space:]]*server_name /a\\    listen [::]:443 ssl;\\n    ssl_certificate     ${cert_file};\\n    ssl_certificate_key ${key_file};\\n    ssl_session_cache   shared:SSL:20m;\\n    ssl_protocols TLSv1.2 TLSv1.3;\\n    ssl_session_timeout 10m;" \
    "$conf" > "$https_tmp"

  cat > "$final_tmp" <<EOF
server {
    listen 80;
    server_name ${domain};
    root ${site_root};

    location ^~ /.well-known/acme-challenge/ {
        default_type text/plain;
        try_files \$uri =404;
    }
    location / {
        return 301 https://\$host\$request_uri;
    }
}
EOF
  cat "$https_tmp" >> "$final_tmp"
  mv -f "$final_tmp" "$conf"
  rm -f "$https_tmp"
}

reverse_proxy_ssl() {
  local domain="${1:-}" domain_lc conf upstream
  local vhost_dir="/usr/local/nginx/vhost"

  if [[ -z "$domain" ]]; then
    reverse_proxy_list
    read -rp "Enter the reverse proxy domain for SSL: " domain || true
  fi
  domain_lc="$(printf '%s' "$domain" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
  if [[ -z "$domain_lc" || "$domain_lc" == *..* || ! "$domain_lc" =~ ^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$ ]]; then
    echo "[proxy][ERROR] Invalid public domain name."
    return 1
  fi

  conf="$vhost_dir/${domain_lc}.proxy.conf"
  if [[ ! -f "$conf" ]]; then
    echo "[proxy][ERROR] Reverse proxy configuration not found: $conf"
    return 1
  fi
  upstream="$(awk '$1 == "proxy_pass" { gsub(/;$/, "", $2); print $2; exit }' "$conf")"
  if [[ -z "$upstream" ]]; then
    echo "[proxy][ERROR] Cannot read proxy_pass from: $conf"
    return 1
  fi

  reverse_proxy "$domain_lc" "$upstream" "--force" "required"
}


backup_nginx_config() {
  local nginx_dir="/usr/local/nginx"
  local conf="${nginx_dir}/nginx.conf"
  local vhost="${nginx_dir}/vhost"
  local rewrite="${nginx_dir}/rewrite"
  local ssl="${nginx_dir}/ssl"

  if [ ! -d "$nginx_dir" ] && [ ! -f "$conf" ] && [ ! -d "$vhost" ] && [ ! -d "$rewrite" ] && [ ! -d "$ssl" ]; then
    echo "[backup] No Nginx config found; skipped."
    return 0
  fi

  local ts backup_dir
  ts="$(date +%Y%m%d_%H%M%S)"
  backup_dir="/home/wnmp-backup/nginx-${ts}"
  mkdir -p "$backup_dir"

  [ -f "$conf" ] && cp -a "$conf" "$backup_dir/nginx.conf"
  [ ! -f "$nginx_dir/lowphp.conf" ] || cp -a "$nginx_dir/lowphp.conf" "$backup_dir/lowphp.conf"
  [ -d "$vhost" ] && cp -a "$vhost" "$backup_dir/vhost"
  [ -d "$rewrite" ] && cp -a "$rewrite" "$backup_dir/rewrite"
  [ -d "$ssl" ] && cp -a "$ssl" "$backup_dir/ssl"

  echo "[backup] Nginx config backup saved: ${backup_dir}"
  WNMP_LAST_NGINX_BACKUP="${backup_dir}"
}

backup_php_config() {
  local php_ini="/usr/local/php/etc/php.ini"

  if [ ! -f "$php_ini" ]; then
    echo "[backup] No php.ini found; skipped."
    return 0
  fi

  local ts backup_dir
  ts="$(date +%Y%m%d_%H%M%S)"
  backup_dir="/home/wnmp-backup/php-${ts}"
  mkdir -p "$backup_dir" || return 1
  cp -a "$php_ini" "$backup_dir/php.ini" || return 1

  echo "[backup] PHP config backup saved: ${backup_dir}/php.ini"
  WNMP_LAST_PHP_INI_BACKUP="${backup_dir}/php.ini"
}

wnmp_latest_nginx_backup() {
  [ -d /home/wnmp-backup ] || return 0
  find /home/wnmp-backup -maxdepth 1 -type d -name 'nginx-*' 2>/dev/null | sort | tail -n1
}

wnmp_latest_php_ini_backup() {
  [ -d /home/wnmp-backup ] || return 0
  find /home/wnmp-backup -maxdepth 2 -type f -path '/home/wnmp-backup/php-*/php.ini' 2>/dev/null | sort | tail -n1
}

wnmp_resolve_nginx_backup() {
  if [ -n "${WNMP_LAST_NGINX_BACKUP:-}" ] && [ -d "${WNMP_LAST_NGINX_BACKUP}" ]; then
    printf '%s\n' "${WNMP_LAST_NGINX_BACKUP}"
    return 0
  fi

  wnmp_latest_nginx_backup
}

wnmp_resolve_php_ini_backup() {
  if [ -n "${WNMP_LAST_PHP_INI_BACKUP:-}" ] && [ -f "${WNMP_LAST_PHP_INI_BACKUP}" ]; then
    printf '%s\n' "${WNMP_LAST_PHP_INI_BACKUP}"
    return 0
  fi

  wnmp_latest_php_ini_backup
}

wnmp_restore_nginx_backup() {
  local backup_dir="$1"
  local label="${2:-[restore]}"
  local backup_item

  [ -n "$backup_dir" ] && [ -d "$backup_dir" ] || return 0

  [ -f "${backup_dir}/nginx.conf" ] && cp -a "${backup_dir}/nginx.conf" /usr/local/nginx/nginx.conf
  [ ! -f "${backup_dir}/lowphp.conf" ] || cp -a "${backup_dir}/lowphp.conf" /usr/local/nginx/lowphp.conf
  for backup_item in vhost rewrite ssl; do
    if [ -d "${backup_dir}/${backup_item}" ]; then
      rm -rf "/usr/local/nginx/${backup_item}"
      cp -a "${backup_dir}/${backup_item}" "/usr/local/nginx/${backup_item}"
    fi
  done

  echo "${label} Restored previous Nginx config: ${backup_dir}"
}

wnmp_restore_php_ini_backup() {
  local php_ini_backup="$1"
  local label="${2:-[restore]}"

  [ -n "$php_ini_backup" ] || return 0
  [ -f "$php_ini_backup" ] || return 1

  cp -a "$php_ini_backup" /usr/local/php/etc/php.ini || return 1
  echo "${label} Restored previous php.ini: ${php_ini_backup}"
}

wnmp_install_pie() (
  local prefix="${1:-/usr/local/php}"
  local downloaded="" installed="" version
  [[ -x "$prefix/bin/php" ]] || return 1
  mkdir -p "$WNMPDIR" || return 1
  downloaded="$(mktemp "$WNMPDIR/pie.phar.download.XXXXXX")" || return 1
  trap 'rm -f -- "$downloaded" "${downloaded}.part"; [[ -z "$installed" ]] || rm -f -- "$installed"' EXIT

  echo "[pie] Downloading a fresh PIE package; existing cache will not be reused."
  if ! download_with_mirrors "https://github.com/php/pie/releases/latest/download/pie.phar" "$downloaded"; then
    echo "[pie][ERROR] Download failed; refusing to use an old cached package." >&2
    return 1
  fi
  # Test with the target PHP, without php.ini or an environment bypass of Box checks.
  if ! version="$(env -u BOX_REQUIREMENT_CHECKER "$prefix/bin/php" -n "$downloaded" --version 2>&1)" ||
     [[ "$version" != *"PHP Installer for Extensions"* ]]; then
    printf '[pie][ERROR] The downloaded package cannot run with the target PHP:\n%s\n' "$version" >&2
    return 1
  fi
  installed="$(mktemp "$prefix/bin/pie.install.XXXXXX")" || return 1
  install -m 755 "$downloaded" "$installed" || return 1
  mv -f -- "$downloaded" "$WNMPDIR/pie.phar" || return 1
  mv -f -- "$installed" "$prefix/bin/pie" || return 1
  printf '[pie] %s\n' "$version"
)

# Stable Redis/APCu releases do not yet build with PHP 8.6. Pin tested upstream snapshots.
wnmp_install_php86_extensions() (
  local prefix="${1:-/usr/local/php}"
  local extension repository commit checksum archive source_dir
  echo "[php8.6][WARN] Redis/APCu use pinned upstream development snapshots; their stable releases are not yet compatible."
  for extension in redis apcu; do
    case "$extension" in
      redis)
        repository="phpredis/phpredis"
        commit="5b60b125aba347159b0c9c319296fbb3c5ed9214"
        checksum="9172bcb6adc2031e99b8f57f5f44fd17c2a7bcfa8df0c303c85f90a6a2c414ef"
        ;;
      apcu)
        repository="krakjoe/apcu"
        commit="fb2c942552a3f5dab7f4dea4afb5cf0831222c57"
        checksum="7f9d03dfabaf5961021c529f48a61386b73cd697cbacd410008ec32bc2d038c6"
        ;;
    esac
    archive="$WNMPDIR/php86-${extension}-${commit}.tar.gz"
    source_dir="$WNMPDIR/php86-${extension}-${commit}"
    if [[ -f "$archive" ]] && ! printf '%s  %s\n' "$checksum" "$archive" | sha256sum -c - >/dev/null 2>&1; then
      rm -f -- "$archive" || return 1
    fi
    if [[ ! -f "$archive" ]]; then
      download_with_mirrors "https://codeload.github.com/${repository}/tar.gz/${commit}" "$archive" || return 1
    fi
    if ! printf '%s  %s\n' "$checksum" "$archive" | sha256sum -c -; then
      echo "[php8.6][ERROR] Checksum verification failed for ${extension}; refusing to build." >&2
      return 1
    fi
    rm -rf -- "$source_dir" || return 1
    mkdir -p "$source_dir" || return 1
    tar -xzf "$archive" -C "$source_dir" --strip-components=1 || return 1
    cd "$source_dir" || return 1
    "$prefix/bin/phpize" || return 1
    ./configure --with-php-config="$prefix/bin/php-config" || return 1
    make -j"${JOBS:-2}" || return 1
    make install || return 1
    "$prefix/bin/php" -n -d "extension=${extension}.so" --ri "$extension" || return 1
  done
  # Do not run PIE with a restored php.ini that still refers to modules being rebuilt.
  "$prefix/bin/php" -n "$prefix/bin/pie" install --with-php-config="$prefix/bin/php-config" \
    --with-phpize-path="$prefix/bin/phpize" --skip-enable-extension --no-interaction \
    -j"${JOBS:-2}" arnaud-lb/inotify || return 1
  "$prefix/bin/php" -n -d extension=inotify.so --ri inotify || return 1
)

wnmp_secure_php_config() {
  local php_version="$1"
  local php_ini="${2:-/usr/local/php/etc/php.ini}"
  local tmp php85=0 php86=0

  case "$php_version" in
    8.6.*) php85=1; php86=1 ;;
    8.5.*) php85=1 ;;
    8.[234].*) ;;
    *) return 1 ;;
  esac
  [ -f "$php_ini" ] || return 1
  tmp="$(mktemp "${php_ini}.tmp.XXXXXX")" || return 1

  # Apply the chosen OOM limits; preserve existing session directives and unrelated settings.
  if ! cp -p "$php_ini" "$tmp" || ! awk -v php85="$php85" -v php86="$php86" '
    function key_of(line, key) {
      sub(/^[ \t]+/, "", line)
      if (line ~ /^[;#[]/ || line !~ /=/) return ""
      key=line
      sub(/[ \t]*=.*/, "", key)
      return tolower(key)
    }
    function extension_name(line) {
      sub(/^[^=]*=[ \t]*/, "", line)
      sub(/[;#].*$/, "", line)
      gsub(/[ \t\r"\047]/, "", line)
      line=tolower(line)
      sub(/^.*[/\\]/, "", line)
      sub(/^php_/, "", line)
      sub(/\.(so|dll)$/, "", line)
      return line
    }
    function upload_limit(line, value, unit, bytes) {
      sub(/^[^=]*=[ \t]*/, "", line)
      sub(/[;#].*$/, "", line)
      gsub(/[ \t\r"\047]/, "", line)
      value=tolower(line)
      if (value !~ /^[0-9]+[kmg]?$/) return "16M"
      unit=substr(value, length(value), 1)
      bytes=value+0
      if (unit == "k") bytes*=1024
      if (unit == "m") bytes*=1024*1024
      if (unit == "g") bytes*=1024*1024*1024
      return bytes > 0 && bytes <= 16*1024*1024 ? toupper(value) : "16M"
    }
    function defaults() {
      print "memory_limit = -1"
      print "post_max_size = 32M"
      print "upload_max_filesize = " (upload == "" ? "16M" : upload)
      if (php85) print "fatal_error_backtraces = 0"
      if (!progress) print "session.upload_progress.enabled = 0"
      if (!strict) print "session.use_strict_mode = 1"
      emitted=1
    }
    pass == 1 {
      key=key_of($0)
      if (key == "session.upload_progress.enabled") progress=1
      if (key == "session.use_strict_mode") strict=1
      if (key == "upload_max_filesize") upload=upload_limit($0)
      next
    }
    {
      if (!emitted) defaults()
      key=key_of($0)
      if (key == "memory_limit" || key == "post_max_size" || key == "upload_max_filesize") next
      if (php85 && key == "fatal_error_backtraces") next
      if (php86 && (key == "extension" || key == "zend_extension") && extension_name($0) == "swoole") next
      if (php86 && key == "zend_extension" && extension_name($0) == "opcache") next
      print
    }
    END { if (!emitted) defaults() }
  ' pass=1 "$php_ini" pass=2 "$php_ini" > "$tmp"; then
    rm -f "$tmp"
    return 1
  fi
  if cmp -s "$php_ini" "$tmp"; then
    rm -f "$tmp"
  elif ! mv -f "$tmp" "$php_ini"; then
    rm -f "$tmp"
    return 1
  fi
}

purge_nginx() {

  local _errexit_was_on=0
  if set -o | grep -qE '^errexit[[:space:]]+on$'; then
    _errexit_was_on=1
    set +e
  fi

  echo "Purging NGINX (continue no matter what)..."
  backup_nginx_config || true

  systemctl stop nginx 2>/dev/null
  systemctl disable nginx 2>/dev/null
  service nginx stop 2>/dev/null


  if command -v nginx >/dev/null 2>&1; then
    nginx -s quit 2>/dev/null
    nginx -s stop 2>/dev/null
  fi

  sleep 1


  pkill -9 -x nginx 2>/dev/null
  killall -9 nginx 2>/dev/null


  for p in 80 443; do
    PIDS=$(lsof -t -i :"$p" 2>/dev/null)
    if [ -n "$PIDS" ]; then
      kill -9 $PIDS 2>/dev/null
    fi
  done

  rm -f /etc/systemd/system/nginx.service 2>/dev/null
  systemctl daemon-reload 2>/dev/null

  rm -rf /root/.acme.sh /usr/local/nginx /etc/nginx /var/log/nginx /home/wwwlogs/nginx_error.log \
         /usr/sbin/nginx /usr/bin/nginx  /usr/local/src/nginx-* 2>/dev/null


  if [ "$_errexit_was_on" = "1" ]; then
    set -e
  fi

  return 0
}


purge_php() {
  echo "Purging PHP (if any)..."
  if [ "${WNMP_SKIP_PHP_BACKUP:-0}" != "1" ]; then
    backup_php_config || true
  fi
  systemctl stop php-fpm 2>/dev/null || true
  systemctl disable php-fpm 2>/dev/null || true
  rm -f /etc/systemd/system/php-fpm.service
  systemctl daemon-reload || true

  rm -f -- "${WNMPDIR:-/root/sourcewnmp}/pie.phar"

  rm -rf /usr/local/php /etc/php* /var/log/php* /var/run/php* \
         /usr/bin/php /usr/bin/phpize /usr/bin/php-config \
         /usr/local/bin/php* \
         /usr/local/lib/php \
         /usr/lib/php \
         /usr/local/src/php-*

  apt purge -y 'php*' 2>/dev/null || true
  apt autoremove -y 2>/dev/null || true
}

purge_phpmyadmin() {
  echo "Purging phpMyAdmin (if any)..."
  rm -rf /home/wwwroot/default/phpmyadmin
  rm -f /home/passwd/.default
  systemctl reload nginx 2>/dev/null || true
  echo "phpMyAdmin cleaned up"
}

ensure_mariadb_debian_compat_config() {
  mkdir -p /etc/mysql/conf.d
  mkdir -p /etc/mysql/mariadb.conf.d

  if [ ! -f /etc/mysql/mariadb.cnf ]; then
    cat > /etc/mysql/mariadb.cnf <<'EOF'
# MariaDB Debian package compatibility file.
# WNMP uses /etc/my.cnf as the real MariaDB config.
#
# Do not delete this file, otherwise apt/dpkg may fail when configuring mariadb-common.

[client-server]

!includedir /etc/mysql/conf.d/
!includedir /etc/mysql/mariadb.conf.d/
EOF
  fi
}

purge_mariadb() {
  set -euo pipefail

  has_mariadb_service=0
  if systemctl list-unit-files | grep -qE '^(mariadb|mysql)\.service'; then
    has_mariadb_service=1
  fi

  has_mariadb_bins=0
  if command -v mysqld >/dev/null 2>&1 || command -v mariadbd >/dev/null 2>&1; then
    has_mariadb_bins=1
  fi

  has_mysql_datadir=0
  if [ -d /var/lib/mysql ] || [ -d /var/lib/mariadb ]; then
    has_mysql_datadir=1
  fi

  if [ "$has_mariadb_service" -eq 0 ] && [ "$has_mariadb_bins" -eq 0 ] && [ "$has_mysql_datadir" -eq 0 ]; then
    echo "[mariadb] No MariaDB-related components found; skipping backup and cleanup."
  else
 
    backup_done=0
    ts="$(date +%Y%m%d_%H%M%S)"
    backup_file="/home/all_databases_backup_${ts}.sql.gz"

   
    mysql_cmd_base=(mysql --connect-timeout=3 --protocol=SOCKET -uroot)
    mysqldump_cmd_base=(mysqldump --single-transaction --default-character-set=utf8mb4 --routines --events --flush-privileges --all-databases)

    if [ -f /etc/my.cnf ]; then
      mysql_cmd_base=(mysql --defaults-file=/etc/my.cnf --connect-timeout=3)
      mysqldump_cmd_base=(mysqldump --defaults-file=/etc/my.cnf --single-transaction --default-character-set=utf8mb4 --routines --events --flush-privileges --all-databases)
    fi

    if ! "${mysql_cmd_base[@]}" -e "SELECT 1;" >/dev/null 2>&1; then
      mysql_cmd_base=(mysql -h127.0.0.1 -P3306 -uroot --connect-timeout=3)
      mysqldump_cmd_base=(mysqldump -h127.0.0.1 -P3306 -uroot --single-transaction --default-character-set=utf8mb4 --routines --events --flush-privileges --all-databases)

      if [ -f /etc/my.cnf ]; then
        mysql_cmd_base=(mysql --defaults-file=/etc/my.cnf -h127.0.0.1 -P3306 --connect-timeout=3)
        mysqldump_cmd_base=(mysqldump --defaults-file=/etc/my.cnf -h127.0.0.1 -P3306 --single-transaction --default-character-set=utf8mb4 --routines --events --flush-privileges --all-databases)
      fi
    fi

    if "${mysql_cmd_base[@]}" -e "SELECT 1;" >/dev/null 2>&1; then
      echo "[backup] MariaDB detected. Initiating full database backup.：${backup_file}"
      mkdir -p /home
    
      if command -v ionice >/dev/null 2>&1; then
        ionice -c2 -n7 nice -n 19 "${mysqldump_cmd_base[@]}" | gzip -c > "${backup_file}"
      else
        nice -n 19 "${mysqldump_cmd_base[@]}" | gzip -c > "${backup_file}"
      fi
    
      if [ -s "${backup_file}" ]; then
        echo "[backup] Backup complete:${backup_file}"
        backup_done=1
      else
        echo "[backup][WARN] The backup file is empty, indicating a potential backup failure.${backup_file}"
      fi
    else
      echo "[backup][WARN] Unable to connect to MariaDB. Skipping backup (possibly no root credentials or service not ready)."
    fi

   
    echo "Purging MariaDB (if any)..."
    systemctl stop mariadb 2>/dev/null || true
    systemctl stop mysql 2>/dev/null || true
    systemctl disable mariadb 2>/dev/null || true
    systemctl disable mysql 2>/dev/null || true
    rm -f /etc/systemd/system/mariadb.service /etc/systemd/system/mysql.service
    systemctl daemon-reload || true

    rm -rf /usr/local/mariadb /usr/local/mroonga /etc/my.cnf /etc/mysql /home/mariadb \
           /var/lib/mysql /var/log/mysql \
           /usr/bin/mysql* /usr/bin/mysqld* /usr/local/src/mariadb-*

    apt purge -y 'mariadb*' 'mysql-*' 2>/dev/null || true
    apt autoremove -y 2>/dev/null || true
    ensure_mariadb_debian_compat_config

    if [ "$backup_done" -eq 1 ]; then
      echo "[done] MariaDB Cleared. Backup saved at:${backup_file}"
    else
      echo "[done] MariaDB Cleared (no backup generated or backup failed)."
    fi
  fi
}



remove(){
  purge_nginx || true
  purge_php || true
  purge_mariadb || true
  purge_phpmyadmin || true
  echo "nginx,php,mariadb,phpMyAdmin Everything has been completely cleaned up."
  exit 0

}
renginx(){
  purge_nginx || true
  echo "nginx Cleaned up"
  exit 0

}

rephp(){
  purge_php || true
  echo "php Cleaned up"
  exit 0

}

remariadb(){
  purge_mariadb || true
  echo "mariadb Cleaned up"
  exit 0

}

rephpmyadmin(){
  purge_phpmyadmin || true
  echo "phpMyAdmin Cleaned up"
  exit 0

}

sshkey_enable() {
 
  echo
  echo "====================================================================="
  echo "⚠️  IMPORTANT WARNING: Before you confirm that you have saved the private key to your own computer"
  echo "⚠️  Do NOT disconnect the current SSH session, otherwise you will not be able to log in to the server again!"
  echo "====================================================================="
  echo
  read -rp "Proceed to enable root-only key authentication? (Enter yes to confirm): " ans
  if [[ "${ans,,}" != "yes" ]]; then
    echo "[safe] Operation cancelled. No changes made."
    return 0
  fi


  local SSHD_BIN=""
  if SSHD_BIN="$(command -v sshd 2>/dev/null || true)"; [[ -z "${SSHD_BIN}" ]]; then
    [[ -x /usr/sbin/sshd ]] && SSHD_BIN="/usr/sbin/sshd"
  fi
  [[ -z "${SSHD_BIN}" && -x /sbin/sshd ]] && SSHD_BIN="/sbin/sshd"
  if [[ -z "${SSHD_BIN}" ]]; then
    echo "[safe][ERROR] sshd executable not found, please install openssh-server first."
    return 1
  fi

  local SSH_USER="root"
  local SSH_HOME="/root"
  local SSH_DIR="${SSH_HOME}/.ssh"
  local KEY_NAME="wnmp_ed25519"
  local PRIV_KEY="${SSH_DIR}/${KEY_NAME}"
  local PUB_KEY="${PRIV_KEY}.pub"
  local AUTH_KEYS="${SSH_DIR}/authorized_keys"
  local NOW="$(date +%Y%m%d-%H%M%S)"
  local HOSTN="$(hostname -f 2>/dev/null || hostname)"
  local COMMENT="${SSH_USER}@${HOSTN}-${NOW}"

  local SSHD_MAIN="/etc/ssh/sshd_config"
  local SSHD_BAK="${SSHD_MAIN}.bak-${NOW}"
  local OVR_DIR="/etc/ssh/sshd_config.d"
  local OVR_FILE="${OVR_DIR}/zzz-root-keys-only.conf"
  local OVR_BACKUP_DIR="/etc/ssh/sshd_config.d.bak-${NOW}"

  echo "[safe] Configuring root user for key-only authentication..."


  if grep -Eq '^[[:space:]]*ClientAliveInterval[[:space:]]+[0-9]+[[:space:]]+[^#]+' "$SSHD_MAIN"; then
    cp -a "$SSHD_MAIN" "${SSHD_MAIN}.prelint-${NOW}"
    sed -i -E 's/^([[:space:]]*ClientAliveInterval)[[:space:]]+[0-9]+.*/\1 120/' "$SSHD_MAIN"
    echo "[safe] Fixed invalid trailing characters: ClientAliveInterval line normalized to 'ClientAliveInterval 120'"
  fi


  mkdir -p "${SSH_DIR}"
  chmod 700 "${SSH_DIR}"
  chown -R root:root "${SSH_DIR}"


  if ! ls /etc/ssh/ssh_host_*key >/dev/null 2>&1; then
    echo "[safe] No host HostKeys found, generating (ssh-keygen -A)..."
    ssh-keygen -A
  fi


  local PASSPHRASE_OPT=""
  echo
  read -rp "Add passphrase protection to the new key (you will need to enter it when logging in)? [y/N]: " setpass
  if [[ "${setpass,,}" =~ ^(y|yes)$ ]]; then
    echo "[safe] Will set passphrase for the new key..."
    PASSPHRASE_OPT="-N"
  else
    PASSPHRASE_OPT="-N \"\""
  fi

 
  if [[ -f "${PRIV_KEY}" || -f "${PUB_KEY}" ]]; then
    echo "[safe] Existing root key pair detected, backing up..."
    [[ -f "${PRIV_KEY}" ]] && mv -f "${PRIV_KEY}" "${PRIV_KEY}.bak-${NOW}"
    [[ -f "${PUB_KEY}"  ]] && mv -f "${PUB_KEY}"  "${PUB_KEY}.bak-${NOW}"
  fi

  echo "[safe] Generating ED25519 key pair..."
  if [[ "${PASSPHRASE_OPT}" == "-N" ]]; then
    ssh-keygen -t ed25519 -a 100 -C "${COMMENT}" -f "${PRIV_KEY}"
  else
    ssh-keygen -t ed25519 -a 100 -N "" -C "${COMMENT}" -f "${PRIV_KEY}" >/dev/null
  fi

  chmod 600 "${PRIV_KEY}"
  chmod 644 "${PUB_KEY}"
  chown root:root "${PRIV_KEY}" "${PUB_KEY}"


  touch "${AUTH_KEYS}"
  chmod 600 "${AUTH_KEYS}"
  chown root:root "${AUTH_KEYS}"


local NEW_KEY_TYPE NEW_KEY_B64 NEW_KEY_LINE
NEW_KEY_TYPE=$(awk '{print $1}' "${PUB_KEY}" | tr -d '
' || true)
NEW_KEY_B64=$(awk '{print $2}' "${PUB_KEY}" | tr -d '
' || true)
NEW_KEY_LINE="${NEW_KEY_TYPE} ${NEW_KEY_B64} ${COMMENT}"

if [[ -z "${NEW_KEY_TYPE}" || -z "${NEW_KEY_B64}" ]]; then
  echo "[safe][ERROR] Failed to parse generated public key, please check ${PUB_KEY} content."
  return 1
fi

if [[ -f "${AUTH_KEYS}" ]]; then
  cp -a "${AUTH_KEYS}" "${AUTH_KEYS}.bak-${NOW}"
  echo "[safe] Backed up original authorized keys file to ${AUTH_KEYS}.bak-${NOW}"
else
  touch "${AUTH_KEYS}"
fi
chmod 600 "${AUTH_KEYS}"
chown root:root "${AUTH_KEYS}"


printf '%s
' "${NEW_KEY_LINE}" > "${AUTH_KEYS}.tmp"

chmod 600 "${AUTH_KEYS}.tmp"
chown root:root "${AUTH_KEYS}.tmp"
mv -f "${AUTH_KEYS}.tmp" "${AUTH_KEYS}"

echo "[safe] Authorized keys file updated: only the latest generated public key is retained (${AUTH_KEYS}). Old public keys have been backed up to ${AUTH_KEYS}.bak-${NOW}."

find "${SSH_DIR}" -maxdepth 1 -type f \( -name "${KEY_NAME}.bak-*" -o -name "${KEY_NAME}.pub.bak-*" -o -name "${KEY_NAME}.pub.bak-*" \) -print -exec rm -f {} \; || true

find "${SSH_DIR}" -maxdepth 1 -type f -name "${KEY_NAME}.*.bak-*" -print -exec rm -f {} \; || true

echo "[safe] Deleted historical private/public key backups in this directory (if any)."

chmod 700 "${SSH_DIR}"
chmod 600 "${PRIV_KEY}"
chmod 644 "${PUB_KEY}" 
chown root:root "${PRIV_KEY}" "${PUB_KEY}"


  cp -a "${SSHD_MAIN}" "${SSHD_BAK}"
  echo "[safe] Backed up main configuration: ${SSHD_BAK}"

  mkdir -p "${OVR_DIR}"
  if [ "$(find "${OVR_DIR}" -type f | wc -l)" -gt 0 ]; then
    mkdir -p "${OVR_BACKUP_DIR}"
    find "${OVR_DIR}" -maxdepth 1 -type f -print -exec mv -f {} "${OVR_BACKUP_DIR}/" \;
    echo "[safe] Backed up and cleared /etc/ssh/sshd_config.d -> ${OVR_BACKUP_DIR}"
  fi


  cat >"${OVR_FILE}" <<'EOF'
# --- Managed by wnmp.sh safe(): only root via public key ---
PermitRootLogin prohibit-password
PubkeyAuthentication yes
PasswordAuthentication no
AllowUsers root wnmp
EOF


  grep -Eq '^[[:space:]]*PasswordAuthentication[[:space:]]+' "$SSHD_MAIN" || echo "PasswordAuthentication no" >> "$SSHD_MAIN"
  grep -Eq '^[[:space:]]*KbdInteractiveAuthentication[[:space:]]+' "$SSHD_MAIN" || echo "KbdInteractiveAuthentication no" >> "$SSHD_MAIN"
  grep -Eq '^[[:space:]]*Include[[:space:]]+/etc/ssh/sshd_config\.d/\*\.conf' "$SSHD_MAIN" || sed -i '1i Include /etc/ssh/sshd_config.d/*.conf' "$SSHD_MAIN"


  echo "[safe] Checking sshd configuration syntax (${SSHD_BIN} -t)..."
  if ! err="$("${SSHD_BIN}" -t 2>&1)"; then
    echo "[safe][ERROR] sshd -t failed:"; echo "$err"
    echo "[safe] Rolling back changes..."
    rm -f "${OVR_FILE}" || true
    mv -f "${SSHD_BAK}" "${SSHD_MAIN}"
    if [ -d "${OVR_BACKUP_DIR}" ]; then
      find "${OVR_BACKUP_DIR}" -type f -exec mv -f {} "${OVR_DIR}/" \;
      rmdir "${OVR_BACKUP_DIR}" 2>/dev/null || true
    fi
    return 1
  fi


  if command -v systemctl >/dev/null 2>&1; then
    systemctl reload ssh 2>/dev/null || systemctl restart ssh || systemctl restart sshd
  elif command -v service >/dev/null 2>&1; then
    service ssh reload 2>/dev/null || service ssh restart 2>/dev/null || service sshd restart 2>/dev/null || true
  else
    pkill -x sshd >/dev/null 2>&1 || true
    "${SSHD_BIN}" -D >/dev/null 2>&1 &
  fi


  echo
  echo "[safe] Public key fingerprint (SHA256):"
  ssh-keygen -lf "${PUB_KEY}" -E sha256 | awk '{print " - "$0}'
  echo
  echo "====================================================================="
  echo "✅ Successfully enabled root user for KEY-ONLY authentication"
  echo
  echo "🔐 Important Note: DO NOT copy/paste the private key content."
  echo "🔐 The private key must be transferred as a FILE, otherwise it is easily corrupted and will result in login failure."
  echo
  echo "➡️  Recommended method: Download private key file using SCP:"
  echo
  echo "   scp -P <SSH port> root@<server IP>:/root/.ssh/${KEY_NAME} ~/.ssh/${KEY_NAME}"
  echo
  echo "   Set permissions after download:"
  echo "   chmod 600 ~/.ssh/${KEY_NAME}"
  echo
  echo "➡️  Or download using SFTP tools (WinSCP / FileZilla / Xshell file transfer)."
  echo
  echo "====================================================================="
  echo
 
 
  local SERVER_IP
  SERVER_IP="$(ip -o -4 addr show | awk '!/ lo / && /inet /{gsub(/\/.*/,"",$4); print $4; exit}')"
  echo "[safe] Test command: ssh -i ~/.ssh/${KEY_NAME} root@<SERVER>"
  [[ -n "${SERVER_IP:-}" ]] && echo "      Current server IP: ${SERVER_IP}"
  echo
  echo "[safe] Enabled: Only root can log in using key authentication."
  echo "[safe] To rollback: mv -f ${SSHD_BAK} ${SSHD_MAIN} && systemctl restart ssh"

  echo
  echo "⚠️  Advanced Option (not recommended)"
  echo "⚠️  Use only if you CANNOT download the private key file via SCP/SFTP"
  echo "⚠️  Copying/pasting private key content may corrupt it due to line breaks, encoding, or hidden characters"
  echo
  read -rp "Still export private key as a string? (for advanced users only) [y/N]: " export_string </dev/tty

  if [[ "${export_string,,}" =~ ^(y|yes)$ ]]; then
    echo
    cat "${PRIV_KEY}"
    echo
    echo "⚠️  Note: Do NOT use Notepad or similar editors that auto-convert line breaks/encoding to save the private key file"
  fi

}




sshkey_restore_password() {
  local sshd_bin="" answer="" error_output=""
  sshd_bin="$(command -v sshd 2>/dev/null || true)"
  if [[ -z "$sshd_bin" && -x /usr/sbin/sshd ]]; then
    sshd_bin="/usr/sbin/sshd"
  fi
  [[ -z "$sshd_bin" && -x /sbin/sshd ]] && sshd_bin="/sbin/sshd"
  if [[ -z "$sshd_bin" ]]; then
    echo "[sshkey][ERROR] sshd executable not found; install openssh-server first."
    return 1
  fi

  echo
  echo "[sshkey][WARN] This restores SSH password authentication, including root password login."
  read -rp "Restore password login now? (Enter yes to confirm): " answer || true
  if [[ "${answer,,}" != "yes" ]]; then
    echo "[sshkey] Operation cancelled."
    return 0
  fi

  local now="$(date +%Y%m%d-%H%M%S)"
  local sshd_main="/etc/ssh/sshd_config"
  local override_dir="/etc/ssh/sshd_config.d"
  local password_override="${override_dir}/00-wnmp-password-login.conf"
  local key_only_override="${override_dir}/zzz-root-keys-only.conf"
  local main_backup="${sshd_main}.bak-password-login-${now}"
  local password_backup="${password_override}.bak-${now}"
  local key_only_backup="${key_only_override}.bak-${now}"
  local had_password_override=0 had_key_only_override=0

  [[ -f "$sshd_main" ]] || { echo "[sshkey][ERROR] SSH configuration not found: $sshd_main"; return 1; }
  cp -a "$sshd_main" "$main_backup" || { echo "[sshkey][ERROR] Backup failed: $main_backup"; return 1; }
  mkdir -p "$override_dir"
  chmod 755 "$override_dir"

  if [[ -f "$password_override" ]]; then
    had_password_override=1
    cp -a "$password_override" "$password_backup" || return 1
  fi
  if [[ -f "$key_only_override" ]]; then
    had_key_only_override=1
    cp -a "$key_only_override" "$key_only_backup" || return 1
  fi

  # Ensure WNMP's override is parsed before the main configuration and other snippets.
  if ! grep -Eq '^[[:space:]]*Include[[:space:]]+/etc/ssh/sshd_config\.d/\*\.conf[[:space:]]*$' "$sshd_main"; then
    sed -i '1i Include /etc/ssh/sshd_config.d/*.conf' "$sshd_main"
  fi

  cat > "$password_override" <<'EOF'
# Managed by WNMP: restore SSH password and public-key login.
PermitRootLogin yes
PubkeyAuthentication yes
PasswordAuthentication yes
KbdInteractiveAuthentication yes
UsePAM yes
EOF
  chown root:root "$password_override"
  chmod 0644 "$password_override"

  # This file is created by sshkey_enable; retaining it would reapply key-only access.
  rm -f -- "$key_only_override"

  echo "[sshkey] Checking sshd configuration syntax (${sshd_bin} -t)..."
  if ! error_output="$("$sshd_bin" -t 2>&1)"; then
    echo "[sshkey][ERROR] sshd -t failed: $error_output"
    cp -a "$main_backup" "$sshd_main"
    if [[ "$had_password_override" -eq 1 ]]; then cp -a "$password_backup" "$password_override"; else rm -f -- "$password_override"; fi
    if [[ "$had_key_only_override" -eq 1 ]]; then cp -a "$key_only_backup" "$key_only_override"; fi
    return 1
  fi

  local effective
  effective="$("$sshd_bin" -T 2>/dev/null || true)"
  if ! grep -qx 'passwordauthentication yes' <<< "$effective" || ! grep -qx 'permitrootlogin yes' <<< "$effective"; then
    echo "[sshkey][ERROR] Password login is not effective; restoring the previous configuration."
    cp -a "$main_backup" "$sshd_main"
    if [[ "$had_password_override" -eq 1 ]]; then cp -a "$password_backup" "$password_override"; else rm -f -- "$password_override"; fi
    if [[ "$had_key_only_override" -eq 1 ]]; then cp -a "$key_only_backup" "$key_only_override"; fi
    return 1
  fi

  local reload_ok=0
  if command -v systemctl >/dev/null 2>&1; then
    if systemctl reload ssh 2>/dev/null || systemctl reload sshd 2>/dev/null; then
      reload_ok=1
    fi
  elif command -v service >/dev/null 2>&1; then
    if service ssh reload 2>/dev/null || service sshd reload 2>/dev/null; then
      reload_ok=1
    fi
  fi
  if [[ "$reload_ok" -ne 1 ]]; then
    echo "[sshkey][ERROR] SSH reload failed; restoring the previous configuration."
    cp -a "$main_backup" "$sshd_main"
    if [[ "$had_password_override" -eq 1 ]]; then cp -a "$password_backup" "$password_override"; else rm -f -- "$password_override"; fi
    if [[ "$had_key_only_override" -eq 1 ]]; then cp -a "$key_only_backup" "$key_only_override"; fi
    if command -v systemctl >/dev/null 2>&1; then
      systemctl reload ssh 2>/dev/null || systemctl reload sshd 2>/dev/null || true
    elif command -v service >/dev/null 2>&1; then
      service ssh reload 2>/dev/null || service sshd reload 2>/dev/null || true
    fi
    return 1
  fi

  echo "[sshkey][OK] Password login has been restored."
  echo "[sshkey][INFO] Backup of the prior main configuration: $main_backup"
  echo "[sshkey][INFO] Set a root password first if one has not been configured: passwd root"
}


sshkey() {
  local choice=""
  echo
  echo "================ SSH Login ================"
  echo "  1) Enable root key-only login"
  echo "  2) Restore password login"
  echo "  0) Return"
  if [[ -r /dev/tty ]]; then
    read -rp "Please select [0-2]: " choice </dev/tty || true
  else
    read -rp "Please select [0-2]: " choice || true
  fi

  case "$choice" in
    1) sshkey_enable ;;
    2) sshkey_restore_password ;;
    0) return 0 ;;
    *) echo "[sshkey][ERROR] Invalid selection."; return 1 ;;
  esac
}


MYSQL_PASS='needpasswd'
PHPMYADMIN_PASS=''

wnmp_mysql_pass_configured() {
  local pass="${MYSQL_PASS:-}"
  [ -n "$pass" ] && [ "$pass" != "needpasswd" ]
}

wnmp_phpmyadmin_installed() {
  [ -f /home/wwwroot/default/phpmyadmin/index.php ]
}

wnmp_phpmyadmin_pass_configured() {
  [ -n "${PHPMYADMIN_PASS:-}" ] && [ "${PHPMYADMIN_PASS}" != "needpasswd" ]
}

wnmp_prompt_mysql_password() {
  local pass1 pass2

  while :; do
    read -rsp "Please set the MariaDB root password: " pass1 || return 1
    echo

    if [ -z "$pass1" ]; then
      echo "[passwd][ERROR] Password cannot be empty."
      continue
    fi

    if [ "$pass1" = "needpasswd" ]; then
      echo "[passwd][ERROR] The default password 'needpasswd' is not allowed."
      continue
    fi

    if [[ "$pass1" == *"'"* ]]; then
      echo "[passwd][ERROR] Single quotes are not supported in this password."
      continue
    fi

    read -rsp "Please confirm the password: " pass2 || return 1
    echo

    if [ "$pass1" != "$pass2" ]; then
      echo "[passwd][ERROR] Passwords do not match."
      continue
    fi

    MYSQL_PASS="$pass1"
    return 0
  done
}

wnmp_prompt_phpmyadmin_password() {
  if [[ -f /home/passwd/.default ]]; then
    echo "[nginx] Reusing /home/passwd/.default."
    return 0
  fi

  local pass1 pass2

  while :; do
    read -rsp "Please set the phpMyAdmin access password: " pass1 || return 1
    echo

    if [ -z "$pass1" ]; then
      echo "[passwd][ERROR] Password cannot be empty."
      continue
    fi

    if [ "$pass1" = "needpasswd" ]; then
      echo "[passwd][ERROR] The default password 'needpasswd' is not allowed."
      continue
    fi

    if [[ "$pass1" == *"'"* ]]; then
      echo "[passwd][ERROR] Single quotes are not supported in this password."
      continue
    fi

    read -rsp "Please confirm the password: " pass2 || return 1
    echo

    if [ "$pass1" != "$pass2" ]; then
      echo "[passwd][ERROR] Passwords do not match."
      continue
    fi

    PHPMYADMIN_PASS="$pass1"
    return 0
  done
}

wnmp_ensure_nginx_auth_password() {
  if [[ -f /home/passwd/.default ]]; then
    echo "[nginx] Reusing /home/passwd/.default."
    return 0
  fi

  if ! wnmp_phpmyadmin_pass_configured; then
    echo "[nginx] No valid phpMyAdmin access password detected. Please set one before continuing."
    wnmp_prompt_phpmyadmin_password || return 1
  fi

  if ! command -v htpasswd >/dev/null 2>&1; then
    echo "[nginx][ERROR] htpasswd command not found. Please install apache2-utils first."
    return 1
  fi

  mkdir -p /home/passwd
  if ! htpasswd -bc /home/passwd/.default wnmp "$PHPMYADMIN_PASS" >/dev/null; then
    echo "[nginx][ERROR] Failed to write /home/passwd/.default."
    return 1
  fi

  chown -R www:www /home/passwd 2>/dev/null || true
  chmod 640 /home/passwd/.default 2>/dev/null || true
  echo "[nginx] Default auth password configured."
}

wnmp_install_phpmyadmin() {
  local archive_dir="/home/wwwroot/default" extracted_dir=""

  ensure_group www
  ensure_user www www
  mkdir -p "$archive_dir"

  if [ ! -f "$WNMPDIR/phpmyadmin.zip" ]; then
    download_with_mirrors "https://files.phpmyadmin.net/phpMyAdmin/5.2.3/phpMyAdmin-5.2.3-all-languages.zip" "$WNMPDIR/phpmyadmin.zip"
  fi

  apt install -y unzip apache2-utils
  cd "$archive_dir"
  rm -rf phpmyadmin phpmyadmin.zip phpMyAdmin-*
  cp "$WNMPDIR/phpmyadmin.zip" ./phpmyadmin.zip
  unzip -q phpmyadmin.zip -d ./
  extracted_dir="$(find . -mindepth 1 -maxdepth 1 -type d -iname 'phpmyadmin-*' -print -quit)"
  if [ -z "$extracted_dir" ]; then
    echo "[phpmyadmin][ERROR] Failed to extract phpMyAdmin archive."
    return 1
  fi
  mv "$extracted_dir" phpmyadmin
  rm -f phpmyadmin.zip
  chown -R www:www "$archive_dir/phpmyadmin"
  wnmp_ensure_nginx_auth_password || return 1
  if [ -f /usr/local/nginx/nginx.conf ]; then
    systemctl reload nginx 2>/dev/null || true
  fi
  echo "[phpmyadmin] phpMyAdmin installation completed."
}


CORES=$(nproc)
MAX=$(( $(grep MemTotal /proc/meminfo | awk '{print int($2/1024/1024)}') / 1 ))
JOBS=$(( CORES < MAX ? CORES : MAX ))
(( JOBS < 1 )) && JOBS=1


export CFLAGS="-O2 -pipe -fPIC -DNDEBUG -g0"
export CXXFLAGS="-O2 -pipe -fPIC -DNDEBUG -g0"
export LDFLAGS="-Wl,--as-needed -Wl,--no-keep-memory"


log() { echo "[setup] $*"; }
trap 's=$?; echo "[setup][ERROR] exit $s at line $LINENO: ${BASH_COMMAND}"; exit $s' ERR

GREEN='\e[32m'; RED='\e[31m'; NC='\e[0m'


if [ "$(id -u)" -ne 0 ]; then
  echo "Error: you must be root to run this script."
  exit 1
fi

if grep -qi "microsoft" /proc/version 2>/dev/null; then

  ssh_running=0

  if command -v systemctl >/dev/null 2>&1; then
    if systemctl is-active --quiet ssh || systemctl is-active --quiet sshd; then
      ssh_running=1
    fi
  fi


  if [[ $ssh_running -eq 0 ]]; then
    if pgrep -x sshd >/dev/null 2>&1; then
      ssh_running=1
    fi
  fi

  if [[ $ssh_running -eq 0 ]]; then
    is_lan
    detect_cn_ip || true
    wslinit
  fi

fi


wnmp_install_groonga_build_deps() {
  apt-get update -y || true
  apt-get install -y \
    build-essential cmake ninja-build pkg-config \
    liblz4-dev libzstd-dev libxxhash-dev \
    libevent-dev libpcre2-dev libonig-dev libmsgpack-dev \
    libmecab-dev mecab-ipadic-utf8 libssl-dev zlib1g-dev
}

wnmp_build_groonga() {
  local source="$1" build="$2"
  shift 2
  cmake -S "$source" -B "$build" -G Ninja --preset=release-maximum \
    -DGRN_WITH_MRUBY=OFF -DGRN_WITH_APACHE_ARROW=OFF "$@" || return 1
  cmake --build "$build" -j"$(nproc)"
}

wnmp_build_mroonga() {
  local source="$1" build="$2" mariadb_version="$3"
  shift 3
  cmake -S "$source" -B "$build" -G Ninja \
    -DMRN_DEFAULT_TOKENIZER=TokenBigramSplitSymbolAlphaDigit \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/usr/local/mroonga \
    -DMYSQL_BUILD_DIR="$WNMPDIR/mariadb-$mariadb_version/build" \
    -DMYSQL_CONFIG=/usr/local/mariadb/bin/mysql_config \
    -DMYSQL_SOURCE_DIR="$WNMPDIR/mariadb-$mariadb_version" "$@" || return 1
  cmake --build "$build" -j"$(nproc)"
}

install_mroonga() {
  
  local _err=0
  local mariadb_version PLUGINDIR SRC_SO DST_SO TMP_SO
  local GROONGA_TAR="$WNMPDIR/groonga.tar.gz"
  local MROONGA_TAR="$WNMPDIR/mroonga.tar.gz"
  local GROONGA_SRC="$WNMPDIR/groonga"
  local GROONGA_BUILD="$WNMPDIR/groonga_build"
  local MROONGA_SRC="$WNMPDIR/mroonga"
  local MROONGA_BUILD="$WNMPDIR/mroonga_build"
  local MYCNF="/etc/my.cnf"

  echo "[mroonga] WNMPDIR=$WNMPDIR"

  cd "$WNMPDIR" || { echo "[mroonga][ERROR] cd $WNMPDIR failed"; return 1; }

  if [[ "${WNMP_REUSE_GROONGA:-0}" != 1 ]]; then
  echo "[mroonga] purge old groonga packages..."
  apt remove --purge -y 'groonga*' 'libgroonga*' || true
  apt -f install -y || true
  apt autoremove -y || true
  apt clean || true
  rm -rf "$GROONGA_BUILD"
  echo "[mroonga] remove old /usr/local groonga/mroonga..."
  rm -rf /usr/local/bin/groonga \
            /usr/local/bin/groonga-* \
            /usr/local/lib/libgroonga* \
            /usr/local/lib/groonga \
            /usr/local/include/groonga \
            /usr/local/share/groonga

  rm -rf /usr/local/bin/mroonga \
            /usr/local/bin/mroonga-* \
            /usr/local/lib/libmroonga* \
            /usr/local/lib/mroonga \
            /usr/local/include/mroonga \
            /usr/local/share/mroonga

  rm -f /etc/ld.so.conf.d/groonga.conf
  rm -f /etc/ld.so.conf.d/mroonga.conf
  ldconfig || true

  echo "[mroonga] install build deps..."
  wnmp_install_groonga_build_deps || { echo "[mroonga][ERROR] build deps install failed"; return 1; }

  cd "$WNMPDIR" || return 1

  echo "[mroonga] fetch groonga source..."
  if [ ! -f "$GROONGA_TAR" ]; then
    rm -rf "$GROONGA_SRC"
    download_with_mirrors "https://packages.groonga.org/source/groonga/groonga-latest.tar.gz" "$GROONGA_TAR" || {
      echo "[mroonga][ERROR] groonga download failed"; return 1; }
    mkdir -p "$GROONGA_SRC"
  else
    mkdir -p "$GROONGA_SRC"
  fi

  echo "[mroonga] extract groonga..."
  rm -rf "$GROONGA_SRC"/*
  tar -zxvf "$GROONGA_TAR" --strip-components=1 -C "$GROONGA_SRC" || {
    echo "[mroonga][ERROR] groonga extract failed"; return 1; }

  echo "[mroonga] build & install groonga..."
  cd "$GROONGA_SRC" || return 1
  rm -rf "$GROONGA_BUILD"
  wnmp_build_groonga "$GROONGA_SRC" "$GROONGA_BUILD" || { echo "[mroonga][ERROR] groonga build failed"; return 1; }
  cmake --install "$GROONGA_BUILD" || { echo "[mroonga][ERROR] groonga install failed"; return 1; }
  ldconfig || true

  if command -v groonga >/dev/null 2>&1; then
    groonga --version || true
  else
    echo "[mroonga][WARN] groonga binary not found in PATH (maybe /usr/local/bin not in PATH)"
  fi

  cd "$WNMPDIR" || return 1

  echo "[mroonga] install groonga extra packages..."
 
  apt install -y groonga-token-filter-stem groonga-tokenizer-mecab libgroonga-dev groonga-normalizer-mysql || {
    echo "[mroonga][WARN] apt groonga extra packages install failed (continue)"; }

  fi

  echo "[mroonga] fetch mroonga source..."
  if [ ! -f "$MROONGA_TAR" ]; then
    rm -rf "$MROONGA_SRC"
    download_with_mirrors "https://packages.groonga.org/source/mroonga/mroonga-latest.tar.gz" "$MROONGA_TAR" || {
      echo "[mroonga][ERROR] mroonga download failed"; return 1; }
    mkdir -p "$MROONGA_SRC"
  else
    mkdir -p "$MROONGA_SRC"
  fi

  echo "[mroonga] extract mroonga..."
  rm -rf "$MROONGA_SRC"/*
  tar -zxvf "$MROONGA_TAR" --strip-components=1 -C "$MROONGA_SRC" || {
    echo "[mroonga][ERROR] mroonga extract failed"; return 1; }

  echo "[mroonga] build & install mroonga..."
  cd "$MROONGA_SRC" || return 1

  mariadb_version=$(/usr/local/mariadb/bin/mysql_config --version 2>/dev/null)
  if [ -z "$mariadb_version" ]; then
    echo "[mroonga][ERROR] cannot get mariadb version by /usr/local/mariadb/bin/mysql_config"
    return 1
  fi

  local GRN_LIB="/usr/lib/x86_64-linux-gnu/libgroonga.so"
  if [ ! -e "$GRN_LIB" ]; then
    GRN_LIB="/usr/local/lib/libgroonga.so"
  fi
  if [ ! -e "$GRN_LIB" ]; then
    echo "[mroonga][ERROR] libgroonga.so not found in /usr/lib or /usr/local/lib"
    return 1
  fi

  rm -rf "$MROONGA_BUILD"
  wnmp_build_mroonga "$MROONGA_SRC" "$MROONGA_BUILD" "$mariadb_version" \
    -DGRN_LIBRARIES="$GRN_LIB" || { echo "[mroonga][ERROR] mroonga build failed"; return 1; }
  cmake --install "$MROONGA_BUILD" || { echo "[mroonga][ERROR] mroonga install failed"; return 1; }

  echo "[mroonga] run install.sql..."
  wnmp_mariadb_client < /usr/local/mroonga/share/mroonga/install.sql || {
    echo "[mroonga][WARN] install.sql failed (continue to force-install plugin)"; }

  echo "[mroonga] install ha_mroonga.so into MariaDB plugin_dir (atomic)..."
  PLUGINDIR=$(/usr/local/mariadb/bin/mysql_config --plugindir 2>/dev/null) || return 1
  if [[ "$PLUGINDIR" != /usr/local/mariadb/* || ! -d "$PLUGINDIR" ]]; then
    echo "[mroonga][ERROR] Invalid MariaDB plugin directory. Installation cancelled."
    return 1
  fi
  
  SRC_SO="$MROONGA_BUILD/ha_mroonga.so"

  if [ ! -s "$SRC_SO" ]; then
    SRC_SO="$(find "$MROONGA_BUILD" -name ha_mroonga.so -type f -size +10k -print -quit 2>/dev/null)"
  fi
  if [ ! -s "${SRC_SO:-}" ]; then
    echo "[mroonga][ERROR] built ha_mroonga.so not found under $MROONGA_BUILD"
    return 1
  fi

  DST_SO="$PLUGINDIR/ha_mroonga.so"
  TMP_SO="$DST_SO.tmp.$$"
  cp -f "$SRC_SO" "$TMP_SO" || { echo "[mroonga][ERROR] copy temp ha_mroonga.so failed"; return 1; }
  sync || true
  mv -f "$TMP_SO" "$DST_SO" || { echo "[mroonga][ERROR] move ha_mroonga.so failed"; return 1; }
  chmod 644 "$DST_SO" || true

  echo "[mroonga] ensure ldconfig paths..."
  cat >/etc/ld.so.conf.d/groonga.conf <<'EOF'
/usr/lib/x86_64-linux-gnu
/usr/local/lib
EOF
  ldconfig || true
  systemctl restart mariadb || true
  cd "$WNMPDIR" || true

  echo "[mroonga] cleanup groonga/apache-arrow apt sources..."
  rm -f /etc/apt/sources.list.d/apache-arrow*.list /etc/apt/sources.list.d/apache-arrow*.sources
  rm -f /etc/apt/sources.list.d/groonga*.list /etc/apt/sources.list.d/groonga*.sources
  rm -f /usr/share/keyrings/apache-arrow-archive-keyring.gpg
  rm -f /usr/share/keyrings/groonga-archive-keyring.gpg
  rm -f /etc/apt/trusted.gpg.d/apache-arrow*.gpg /etc/apt/trusted.gpg.d/groonga*.gpg
  rm -f /etc/apt/preferences.d/groonga.pref
  apt-get update || true

  echo "[mroonga][OK] install_mroonga finished."
  return 0
}




wnmp_limits_tune() {
  local NOFILE="${1:-1048576}"
  local NPROC="${2:-65535}"
  local LIMITS_FILE="/etc/security/limits.conf"
  install -d "$(dirname "$LIMITS_FILE")" 2>/dev/null || true
  [ -f "$LIMITS_FILE" ] || : > "$LIMITS_FILE"

  sed -i -E \
    -e '/^[[:space:]]*\*[[:space:]]+(soft|hard)[[:space:]]+nofile[[:space:]]+/d' \
    -e '/^[[:space:]]*\*[[:space:]]+(soft|hard)[[:space:]]+nproc[[:space:]]+/d' \
    "$LIMITS_FILE" 2>/dev/null || true

  cat >> "$LIMITS_FILE" <<EOF

* soft nofile ${NOFILE}
* hard nofile ${NOFILE}

* soft nproc ${NPROC}
* hard nproc ${NPROC}
EOF

  echo "[limits] ${LIMITS_FILE} updated: nofile=${NOFILE}, nproc=${NPROC}"

  local SYSTEMD_CONF="/etc/systemd/system.conf"
  install -d "$(dirname "$SYSTEMD_CONF")" 2>/dev/null || true
  [ -f "$SYSTEMD_CONF" ] || : > "$SYSTEMD_CONF"

  sed -i -E \
    -e '/^[[:space:]]*DefaultLimitNOFILE[[:space:]]*=/d' \
    -e '/^[[:space:]]*DefaultLimitNPROC[[:space:]]*=/d' \
    "$SYSTEMD_CONF" 2>/dev/null || true

  cat >> "$SYSTEMD_CONF" <<EOF

DefaultLimitNOFILE=${NOFILE}
DefaultLimitNPROC=${NPROC}
EOF

  echo "[systemd] ${SYSTEMD_CONF} appended: DefaultLimitNOFILE=${NOFILE}, DefaultLimitNPROC=${NPROC}"

  local SYSTEMD_USER_CONF="/etc/systemd/user.conf"
  install -d "$(dirname "$SYSTEMD_USER_CONF")" 2>/dev/null || true
  [ -f "$SYSTEMD_USER_CONF" ] || : > "$SYSTEMD_USER_CONF"

  sed -i -E \
    -e '/^[[:space:]]*DefaultLimitNOFILE[[:space:]]*=/d' \
    -e '/^[[:space:]]*DefaultLimitNPROC[[:space:]]*=/d' \
    "$SYSTEMD_USER_CONF" 2>/dev/null || true

  cat >> "$SYSTEMD_USER_CONF" <<EOF

DefaultLimitNOFILE=${NOFILE}
DefaultLimitNPROC=${NPROC}
EOF

  echo "[systemd] ${SYSTEMD_USER_CONF} appended: DefaultLimitNOFILE=${NOFILE}, DefaultLimitNPROC=${NPROC}"
  systemctl daemon-reload >/dev/null 2>&1 || true
}


wnmp_kernel_tune() {


  local SYSCTL_FILE="${1:-/etc/sysctl.d/99-wnmp.conf}"
  local SECTION_TAG_BEGIN="# ==== wnmp TUNING BEGIN ===="
  local SECTION_TAG_END="# ==== wnmp TUNING END ===="


  install -d "$(dirname "$SYSCTL_FILE")" 2>/dev/null || true
  if [ ! -f "$SYSCTL_FILE" ]; then
    echo "[sysctl] Create ${SYSCTL_FILE}"
    printf '# created by wnmp setup\n' > "$SYSCTL_FILE"
  fi


  awk -v b="$SECTION_TAG_BEGIN" -v e="$SECTION_TAG_END" '
    BEGIN{inblk=0}
    $0==b {inblk=1; next}
    $0==e {inblk=0; next}
    !inblk {print}
  ' "$SYSCTL_FILE" > "${SYSCTL_FILE}.tmp" && mv "${SYSCTL_FILE}.tmp" "$SYSCTL_FILE"

  {
    echo ""
    echo "$SECTION_TAG_BEGIN"
    cat <<'EOF'
kernel.core_pattern = core
kernel.core_uses_pid = 1
kernel.sysrq = 0
fs.protected_hardlinks = 1
fs.protected_symlinks = 1
fs.protected_regular = 2
fs.protected_fifos = 1
vm.max_map_count = 1048576
vm.swappiness = 10
kernel.pid_max = 4194304
fs.file-max = 2000000
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
net.core.somaxconn = 65535
net.core.netdev_max_backlog = 16384
net.ipv4.tcp_max_syn_backlog = 16384
net.core.rmem_max = 16777216
net.core.wmem_max = 16777216
net.ipv4.tcp_syn_retries = 3
net.ipv4.tcp_synack_retries = 3
net.ipv4.tcp_fin_timeout = 15
net.ipv4.tcp_keepalive_time = 60
net.ipv4.tcp_keepalive_intvl = 10
net.ipv4.tcp_keepalive_probes = 6
net.ipv4.tcp_tw_reuse = 0
net.ipv4.tcp_max_tw_buckets = 200000
net.ipv4.tcp_syncookies = 1
net.ipv4.conf.default.rp_filter = 2
net.ipv4.conf.all.rp_filter = 2
net.ipv4.conf.default.accept_source_route = 0
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.default.promote_secondaries = 1
net.ipv4.conf.all.promote_secondaries = 1
net.ipv4.ping_group_range = 0 2147483647

EOF
    echo "$SECTION_TAG_END"
  } >> "$SYSCTL_FILE"

  echo "[sysctl] Optimized blocks have been written to: $SYSCTL_FILE"


  if [ -d /sys/kernel/mm/transparent_hugepage ]; then
    echo never > /sys/kernel/mm/transparent_hugepage/enabled  2>/dev/null || true
    echo never > /sys/kernel/mm/transparent_hugepage/defrag    2>/dev/null || true
    cat >/etc/systemd/system/disable-thp.service <<'UNIT'
[Unit]
Description=Disable Transparent Huge Pages
After=multi-user.target

[Service]
Type=oneshot
ExecStart=/bin/sh -c 'echo never > /sys/kernel/mm/transparent_hugepage/enabled'
ExecStart=/bin/sh -c 'echo never > /sys/kernel/mm/transparent_hugepage/defrag'

[Install]
WantedBy=multi-user.target
UNIT
    systemctl daemon-reload
    systemctl enable disable-thp.service >/dev/null 2>&1 || true
    echo "[thp] THP Disabled and set to take effect at startup"
  fi


  modprobe tcp_bbr 2>/dev/null || true


  echo "[sysctl] Reloading kernel parameters..."
  if [[ "$SYSCTL_FILE" == */sysctl.conf ]]; then
    sysctl -p || true
  else
    SYSTEMD_LOG_LEVEL=info sysctl --system || true
  fi

  wnmp_limits_tune 1048576 65535

  echo -e "\033[32mKernel/network tuning completed (including BBR/fair queueing, THP disabled, limits configuration)\033[0m"
    read -rp "A restart is required to ensure all changes take effect (WSL requires restarting your Windows 11 computer). Would you like to restart now? [Y/n] " yn
    [ -z "${yn:-}" ] && yn="y"
    if [[ "$yn" =~ ^([yY]|[yY][eE][sS])$ ]]; then
      echo "Restarting..."
      reboot
    fi
}



tool(){
  echo "[setup] kernel-only mode ON"
  
  wnmp_kernel_tune
 
  echo -e "${GREEN}Only kernel/network tuning has been completed.${NC}"
  exit 0
}



ensure_group() {
  local g="$1"
  if getent group "$g" >/dev/null 2>&1; then
    log "group '$g' already exists"
  else
    groupadd "$g"
    log "group '$g' created"
  fi
}
ensure_user() {
  local u="$1" g="$2"
  if id -u "$u" >/dev/null 2>&1; then
    log "user '$u' already exists"
  else
    useradd -s /sbin/nologin -M -g "$g" "$u"
    log "user '$u' created (group '$g')"
  fi
}

wnmp_validate_version() {
  local version="$1"
  [[ "$version" =~ ^[0-9]+(\.[0-9]+){1,3}$ ]]
}

wnmp_read_update_version() {
  local name="$1"
  local example="$2"
  local version=""

  read -rp "Please enter ${name} version [default: ${example}]: " version
  version="${version//[[:space:]]/}"
  version="${version:-$example}"
  if ! wnmp_validate_version "$version"; then
    echo "[update][ERROR] Invalid ${name} version: ${version}"
    return 1
  fi

  printf '%s\n' "$version"
}

# Return the final HTTP status for an update archive without downloading it.
# The update path uses this before touching the currently installed component.
wnmp_remote_http_status() {
  local url="$1"
  local status=""

  if command -v curl >/dev/null 2>&1; then
    if [[ "${PROXY_MODE:-}" == "DIRECT" ]]; then
      status="$({
        env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY \
          -u ALL_PROXY -u all_proxy \
          curl -A 'Mozilla/5.0' -sSIL --proxy '' --noproxy '*' \
            --connect-timeout 10 --max-time 30 -o /dev/null \
            -w '\n%{http_code}\n' "$url"
      } 2>/dev/null || true)"
      status="$(printf '%s\n' "$status" | sed '/^[[:space:]]*$/d' | tail -n1)"
    elif proxy_healthcheck 2>/dev/null; then
      status="$(curl -A 'Mozilla/5.0' -sSIL \
        --socks5-hostname 127.0.0.1:32000 \
        --connect-timeout 10 --max-time 30 -o /dev/null \
        -w '\n%{http_code}\n' "$url" 2>/dev/null || true)"
      status="$(printf '%s\n' "$status" | sed '/^[[:space:]]*$/d' | tail -n1)"
    else
      status="$({
        env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY \
          -u ALL_PROXY -u all_proxy \
          curl -A 'Mozilla/5.0' -sSIL --proxy '' --noproxy '*' \
            --connect-timeout 10 --max-time 30 -o /dev/null \
            -w '\n%{http_code}\n' "$url"
      } 2>/dev/null || true)"
      status="$(printf '%s\n' "$status" | sed '/^[[:space:]]*$/d' | tail -n1)"
    fi
  elif command -v wget >/dev/null 2>&1; then
    status="$(env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY \
      -u ALL_PROXY -u all_proxy \
      wget --spider --server-response --max-redirect=20 \
        --timeout=10 --tries=2 --no-proxy "$url" 2>&1 \
      | awk '/HTTP\/[0-9.]+[[:space:]]+[0-9]+/{code=$2} END{print code}' \
      | tr -d '\r' || true)"
  fi

  printf '%s\n' "${status:-000}"
}

# Validate and fully download an update archive before the old installation is
# removed. The downloader writes to <out>.part and only replaces <out> after a
# successful transfer.
wnmp_prepare_update_archive() {
  local name="$1"
  local version="$2"
  local url="$3"
  local out="$4"
  local status

  status="$(wnmp_remote_http_status "$url")"
  if [[ "$status" != "200" ]]; then
    if [[ "$status" =~ ^[0-9]{3}$ && "$status" != "000" ]]; then
      echo "[update][ERROR] ${name} ${version} archive was not found (HTTP ${status}); please enter a valid version."
    else
      echo "[update][ERROR] Could not verify the ${name} ${version} archive; check the network and try again. The old version was not removed."
    fi
    return 1
  fi

  if ! download_with_mirrors "$url" "$out" "${name} download"; then
    echo "[update][ERROR] Failed to download the ${name} ${version} archive. The old version was not removed."
    return 1
  fi
  if [[ ! -s "$out" ]]; then
    echo "[update][ERROR] The downloaded ${name} ${version} archive is empty. The old version was not removed."
    return 1
  fi
  if ! tar -tzf "$out" >/dev/null 2>&1; then
    echo "[update][ERROR] The downloaded ${name} ${version} archive is invalid or incomplete. The old version was not removed."
    return 1
  fi

  return 0
}

wnmp_current_nginx_version() {
  local out version

  if [ -x /usr/local/nginx/sbin/nginx ]; then
    out="$(/usr/local/nginx/sbin/nginx -v 2>&1 || true)"
  elif command -v nginx >/dev/null 2>&1; then
    out="$(nginx -v 2>&1 || true)"
  else
    out=""
  fi

  version="$(printf '%s\n' "$out" | sed -n 's/.*nginx\/\([0-9][0-9.]*\).*/\1/p' | head -n1)"
  printf '%s\n' "${version:-unknown}"
}

wnmp_current_php_version() {
  local php_bin version

  if [ -x /usr/local/php/bin/php ]; then
    php_bin="/usr/local/php/bin/php"
  elif command -v php >/dev/null 2>&1; then
    php_bin="$(command -v php)"
  else
    php_bin=""
  fi

  if [ -n "$php_bin" ]; then
    version="$("$php_bin" -r 'echo PHP_VERSION;' 2>/dev/null || true)"
    if [ -z "$version" ]; then
      version="$("$php_bin" -v 2>/dev/null | sed -n '1s/^PHP \([0-9][^ ]*\).*/\1/p')"
    fi
  fi

  printf '%s\n' "${version:-unknown}"
}

wnmp_install_build_deps() {
  apt update
  apt install -y libtool automake make gcc net-tools libc-ares-dev apache2-utils git liblzma-dev libedit-dev libncurses5-dev libnuma-dev libaio-dev libsnappy-dev libicu-dev liblz4-dev screen build-essential liburing-dev liburing2 \
    libzstd-dev wget curl m4 autoconf re2c pkg-config libxml2-dev libsodium-dev libcurl4-openssl-dev \
    libbz2-dev openssl libssl-dev libtidy-dev libxslt1-dev libsqlite3-dev zlib1g-dev \
    libpng-dev libjpeg-dev libwebp-dev libonig-dev libzip-dev libpcre2-8-0 libpcre2-dev \
    cmake ninja-build bison libncurses-dev libfreetype-dev unzip
}

# Swoole with io_uring needs a newer liburing than some distro repositories ship.
wnmp_ensure_liburing() {
  local required_version="2.8" build_version="2.9"
  local archive="$WNMPDIR/liburing-${build_version}.tar.gz"
  local source_dir="$WNMPDIR/liburing-${build_version}"

  export PKG_CONFIG_PATH="/usr/local/lib/pkgconfig:/usr/local/lib64/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
  if ! command -v pkg-config >/dev/null 2>&1; then
    echo "[liburing][ERROR] pkg-config is required to check the Swoole build dependencies."
    return 1
  fi
  if pkg-config --atleast-version="$required_version" liburing; then
    echo "[liburing] Using liburing $(pkg-config --modversion liburing)."
    return 0
  fi

  echo "[liburing] Swoole requires liburing >= ${required_version}; installing ${build_version}..."
  if [[ ! -s "$archive" ]] || ! tar -tzf "$archive" >/dev/null 2>&1; then
    if ! download_with_mirrors "https://github.com/axboe/liburing/archive/refs/tags/liburing-${build_version}.tar.gz" "$archive" "liburing download"; then
      echo "[liburing][ERROR] Failed to download liburing ${build_version}."
      return 1
    fi
  fi

  if ! (
    rm -rf "$source_dir" &&
    mkdir -p "$source_dir" &&
    tar -xzf "$archive" --strip-components=1 -C "$source_dir" &&
    cd "$source_dir" &&
    ./configure --prefix=/usr/local --libdir=/usr/local/lib --libdevdir=/usr/local/lib &&
    make -j"$(nproc)" &&
    make install
  ); then
    echo "[liburing][ERROR] Failed to build or install liburing ${build_version}."
    return 1
  fi
  if ! ldconfig; then
    echo "[liburing][ERROR] Failed to refresh the shared library cache."
    return 1
  fi
  if ! pkg-config --atleast-version="$required_version" liburing; then
    echo "[liburing][ERROR] pkg-config still cannot find liburing >= ${required_version}."
    return 1
  fi
  echo "[liburing] Using liburing $(pkg-config --modversion liburing)."
}

wnmp_update_nginx() {
  local nginx_version old_nginx_version
  old_nginx_version="$(wnmp_current_nginx_version)"
  echo "[update] Current Nginx version: ${old_nginx_version}"

  nginx_version="$(wnmp_read_update_version "Nginx" "1.31.11")" || return 1
  local nginx_tar="nginx-${nginx_version}.tar.gz"
  local nginx_dir="nginx-${nginx_version}"
  local nginx_url="https://nginx.org/download/${nginx_tar}"

  # Do not stop or remove the current Nginx until the requested archive is
  # confirmed by the server and downloaded successfully.
  if ! wnmp_prepare_update_archive "Nginx" "$nginx_version" "$nginx_url" "$WNMPDIR/$nginx_tar"; then
    return 1
  fi

  if ! wnmp_install_build_deps; then
    echo "[update][ERROR] Failed to install Nginx build dependencies. The old version was not removed."
    return 1
  fi
  if wnmp_phpmyadmin_installed; then
    wnmp_ensure_nginx_auth_password || return 1
  fi
  ensure_group www
  ensure_user www www
  echo "[update] Start updating Nginx to ${nginx_version}"
  backup_nginx_config || true

  cd "$WNMPDIR"
  rm -rf "$nginx_dir" nginx nginx-dav-ext-module tmp

  mkdir -p tmp
  if ! tar zxf "$nginx_tar" -C tmp; then
    echo "[update][ERROR] Failed to extract the Nginx source archive. The old version was not removed."
    rm -rf tmp
    return 1
  fi
  if ! mv tmp/* "$nginx_dir"; then
    echo "[update][ERROR] Failed to prepare the Nginx source directory. The old version was not removed."
    rm -rf tmp
    return 1
  fi
  rm -rf tmp
  cd "$nginx_dir"

  git --version >/dev/null || { log "git missing"; exit 1; }
  git_clone_wnmp https://github.com/arut/nginx-dav-ext-module.git
  make clean || true

  if ! ./configure \
    --prefix=/usr/local/nginx \
    --user=www \
    --group=www \
    --sbin-path=/usr/local/nginx/sbin/nginx \
    --conf-path=/usr/local/nginx/nginx.conf \
    --error-log-path=/usr/local/nginx/error.log \
    --http-log-path=/usr/local/nginx/access.log \
    --pid-path=/usr/local/nginx/nginx.pid \
    --lock-path=/usr/local/nginx/nginx.lock \
    --http-client-body-temp-path=/usr/local/nginx/client_temp \
    --http-proxy-temp-path=/usr/local/nginx/proxy_temp \
    --http-fastcgi-temp-path=/usr/local/nginx/fastcgi_temp \
    --http-uwsgi-temp-path=/usr/local/nginx/uwsgi_temp \
    --http-scgi-temp-path=/usr/local/nginx/scgi_temp \
    --with-file-aio \
    --with-threads \
    --with-http_addition_module \
    --with-http_auth_request_module \
    --with-http_dav_module \
    --with-http_gunzip_module \
    --with-http_gzip_static_module \
    --with-http_realip_module \
    --with-http_secure_link_module \
    --with-http_slice_module \
    --with-http_ssl_module \
    --with-http_stub_status_module \
    --with-http_sub_module \
    --with-http_v2_module \
    --with-http_v3_module \
    --with-stream \
    --with-stream_realip_module \
    --with-stream_ssl_module \
    --with-stream_ssl_preread_module \
    --with-pcre-jit \
    --with-http_mp4_module \
    --with-cc-opt="-O2 -pipe -fstack-protector-strong -fPIC -Wformat -Werror=format-security" \
    --with-ld-opt="-Wl,-z,relro -Wl,-z,now -Wl,--as-needed" \
    --add-module=./nginx-dav-ext-module; then
    echo "[update][ERROR] Nginx configuration failed. The old version was not removed."
    return 1
  fi

  if ! make -j${JOBS}; then
    echo "[update][ERROR] Nginx compilation failed. The old version was not removed."
    return 1
  fi
  systemctl stop nginx 2>/dev/null || true
  if ! make install; then
    echo "[update][ERROR] Nginx installation failed. The old version was not removed."
    return 1
  fi
  wnmp_restore_nginx_backup "$(wnmp_resolve_nginx_backup)" "[update]"
  wnmp_ensure_lowphp_config || return 1
  strip /usr/local/nginx/sbin/nginx || true
  systemctl daemon-reload || true
  systemctl restart nginx 2>/dev/null || /usr/local/nginx/sbin/nginx
  if ! nginx -v; then
    echo "[update][ERROR] Nginx version check failed after installation."
    return 1
  fi
  echo "[update] Nginx update completed."
}

wnmp_update_php() {
  local php_version old_php_version default_php_version
  local WNMP_LAST_PHP_INI_BACKUP=""
  old_php_version="$(wnmp_current_php_version)"
  echo "[update] Current PHP version: ${old_php_version}"

  case "$old_php_version" in
    8.6.*) default_php_version="8.6.1" ;;
    8.5.*) default_php_version="8.5.14" ;;
    8.4.*) default_php_version="8.4.29" ;;
    8.3.*) default_php_version="8.3.38" ;;
    8.2.*) default_php_version="8.2.37" ;;
    *)
      echo "[update][ERROR] Cannot select a default update for PHP ${old_php_version}; an installed PHP 8.2, 8.3, 8.4, 8.5, or 8.6 is required."
      return 1
      ;;
  esac

  php_version="$(wnmp_read_update_version "PHP" "$default_php_version")" || return 1
  if [[ "$php_version" == 8.6.* ]]; then
    echo "[update] PHP 8.6 (lowphp). Swoole is skipped. Redis/APCu use tested development snapshots. Restored Swoole loading directives will be disabled."
  fi

  local php_tar="php-${php_version}.tar.gz"
  local php_dir="php-${php_version}"
  local php_url="https://www.php.net/distributions/${php_tar}"

  # Validate and download before purge_php so a typo such as 8.5 cannot remove
  # the working PHP installation.
  if ! wnmp_prepare_update_archive "PHP" "$php_version" "$php_url" "$WNMPDIR/$php_tar"; then
    return 1
  fi

  echo "[update] Start updating PHP to ${php_version}"
  if ! backup_php_config; then
    echo "[update][ERROR] Failed to back up php.ini. The old PHP installation was not removed."
    return 1
  fi
  if ! wnmp_install_build_deps; then
    echo "[update][ERROR] Failed to install PHP build dependencies. The old version was not removed."
    return 1
  fi
  if [[ "$php_version" != 8.6.* ]] && ! wnmp_ensure_liburing; then
    echo "[update][ERROR] Failed to prepare the Swoole dependency liburing. The old PHP installation was not removed."
    return 1
  fi
  ensure_group www
  ensure_user www www

  WNMP_SKIP_PHP_BACKUP=1 purge_php || true

  cd "$WNMPDIR"
  rm -rf "$php_dir"

  if ! tar zxvf "$php_tar"; then
    echo "[update][ERROR] Failed to extract the PHP source archive; the previous configuration backup is available."
    return 1
  fi
  if ! cd "$php_dir"; then
    echo "[update][ERROR] Failed to prepare the PHP source directory; the previous configuration backup is available."
    return 1
  fi
  make distclean || true

  local PREFIX="/usr/local/php"
  local PHP_ETC="${PREFIX}/etc"
  local PHP_CONF_D="${PREFIX}/conf.d"
  local FPM_USER="www"
  local FPM_GROUP="www"
  local CONFIGURE_OPTS=(
    "--prefix=${PREFIX}"
    "--with-config-file-path=${PHP_ETC}"
    "--with-config-file-scan-dir=${PHP_CONF_D}"
    "--with-pear"
    "--enable-fileinfo"
    "--with-sodium"
    "--enable-soap"
    "--enable-phar"
    "--disable-zts"
    "--disable-rpath"
    "--enable-exif"
    "--enable-intl"
    "--enable-fpm"
    "--with-fpm-user=${FPM_USER}"
    "--with-fpm-group=${FPM_GROUP}"
    "--enable-mysqlnd"
    "--with-mysqli=mysqlnd"
    "--with-pdo-mysql=mysqlnd"
    "--with-jpeg"
    "--with-freetype"
    "--with-webp"
    "--enable-gd"
    "--with-zlib"
    "--enable-xml"
    "--enable-pcntl"
    "--enable-posix"
    "--enable-bcmath"
    "--with-curl"
    "--enable-mbregex"
    "--enable-mbstring"
    "--with-openssl"
    "--with-mhash"
    "--enable-sockets"
    "--with-zip"
  )

  if [[ "$php_version" =~ ^8\.2\. ]]; then
    CONFIGURE_OPTS+=("--enable-opcache")
  fi

  if ! ./configure "${CONFIGURE_OPTS[@]}"; then
    echo "[update][ERROR] PHP configuration failed."
    return 1
  fi
  if ! make -j${JOBS}; then
    echo "[update][ERROR] PHP compilation failed."
    return 1
  fi
  if ! make install; then
    echo "[update][ERROR] PHP installation failed."
    return 1
  fi

  find /usr/local/php -type f -name "*.so" -exec strip --strip-unneeded {} + 2>/dev/null || true
  strip /usr/local/php/bin/php 2>/dev/null || true
  strip /usr/local/php/sbin/php-fpm 2>/dev/null || true

  cat <<'EOF' > /etc/systemd/system/php-fpm.service
[Unit]
Description=The PHP FastCGI Process Manager
After=network.target

[Service]
Type=simple
PIDFile=/usr/local/php/var/run/php-fpm.pid
ExecStart=/usr/local/php/sbin/php-fpm --nodaemonize --fpm-config /usr/local/php/etc/php-fpm.conf
ExecReload=/bin/kill -USR2 $MAINPID
ExecStop=/bin/kill -s QUIT $MAINPID
PrivateTmp=false

[Install]
WantedBy=multi-user.target
EOF

  systemctl daemon-reload

  cat <<'EOF' > /usr/local/php/etc/php-fpm.conf
[global]
pid = /usr/local/php/var/run/php-fpm.pid
error_log = /usr/local/php/var/log/php-fpm.log
log_level = notice

[www]
php_admin_value[memory_limit] = -1
php_admin_value[post_max_size] = 32M
listen = /tmp/php-cgi.sock
listen.backlog = -1
listen.allowed_clients = 127.0.0.1
listen.owner = www
listen.group = www
listen.mode = 0666
user = www
group = www
pm = dynamic
pm.max_children = 5
pm.start_servers = 2
pm.min_spare_servers = 1
pm.max_spare_servers = 3
pm.max_requests = 1024
pm.process_idle_timeout = 10s
request_terminate_timeout = 0
request_slowlog_timeout = 5s
slowlog = /usr/local/php/var/log/slow.log
EOF

  if [[ "$php_version" =~ ^8\.[56]\. ]]; then
    printf '%s\n' 'php_admin_value[fatal_error_backtraces] = 0' >> /usr/local/php/etc/php-fpm.conf
  fi

  if [[ "$php_version" =~ ^8\.[56]\. ]]; then
    cat <<'EOF' > /usr/local/php/etc/php.ini
extension=swoole.so
extension=inotify.so
extension=redis.so
extension=apcu.so
[PHP]
fatal_error_backtraces = 0
engine = On
short_open_tag = Off
memory_limit = -1
max_execution_time = 300
upload_max_filesize = 16M
post_max_size = 32M
upload_tmp_dir = /data/php_upload_tmp
allow_url_fopen = Off
allow_url_include = Off
[Pdo_mysql]
pdo_mysql.default_socket=/run/mariadb/mariadb.sock
[MySQLi]
mysqli.default_socket = /run/mariadb/mariadb.sock
[Session]
session.upload_progress.enabled = 0
session.use_strict_mode = 1
[opcache]
opcache.enable=1
opcache.enable_cli=1
EOF
  else
    cat <<'EOF' > /usr/local/php/etc/php.ini
extension=swoole.so
extension=inotify.so
extension=redis.so
extension=apcu.so
zend_extension=opcache
[PHP]
engine = On
short_open_tag = Off
memory_limit = -1
max_execution_time = 300
upload_max_filesize = 16M
post_max_size = 32M
upload_tmp_dir = /data/php_upload_tmp
allow_url_fopen = Off
allow_url_include = Off
[Pdo_mysql]
pdo_mysql.default_socket=/run/mariadb/mariadb.sock
[MySQLi]
mysqli.default_socket = /run/mariadb/mariadb.sock
[Session]
session.upload_progress.enabled = 0
session.use_strict_mode = 1
[opcache]
opcache.enable=1
opcache.enable_cli=1
EOF
  fi

  if ! wnmp_restore_php_ini_backup "$WNMP_LAST_PHP_INI_BACKUP" "[update]"; then
    echo "[update][ERROR] Failed to restore php.ini from the configuration backup."
    return 1
  fi
  if ! wnmp_secure_php_config "$php_version"; then
    echo "[update][ERROR] Failed to apply PHP security settings."
    return 1
  fi

  if [[ "$php_version" != 8.6.* ]]; then
    systemctl enable php-fpm
    systemctl start php-fpm
  fi

  cd "$WNMPDIR"
  wnmp_install_pie || return 1

  if [[ "$php_version" != 8.6.* ]]; then
    rm -rf swoole-src
    if [[ "$php_version" =~ ^8\.5\. ]]; then
      if [ ! -f "$WNMPDIR/swoole.tar.gz" ]; then
        download_with_mirrors "https://github.com/swoole/swoole-src/archive/master.tar.gz" "$WNMPDIR/swoole.tar.gz"
      fi
    else
      if [ ! -f "$WNMPDIR/swoole.tar.gz" ]; then
        download_with_mirrors "https://github.com/swoole/swoole-src/archive/refs/tags/v6.1.4.tar.gz" "$WNMPDIR/swoole.tar.gz"
      fi
    fi

    tar zxvf ./swoole.tar.gz
    mv swoole-src* swoole-src
    cd swoole-src
    phpize
    ./configure --with-php-config=/usr/local/php/bin/php-config \
      --enable-openssl --enable-mysqlnd --enable-swoole-curl --enable-cares --enable-iouring --enable-zstd
    make && make install
  else
    echo "[swoole] PHP 8.6: no compatible Swoole build was found; skipping Swoole."
  fi

  if [[ "$php_version" == 8.6.* ]]; then
    wnmp_install_php86_extensions || return 1
    systemctl enable php-fpm
  else
    /usr/local/php/bin/pie install phpredis/phpredis
    /usr/local/php/bin/pie install arnaud-lb/inotify
    /usr/local/php/bin/pie install apcu/apcu
  fi
  if ! systemctl restart php-fpm || ! systemctl is-active --quiet php-fpm; then
    echo "[update][ERROR] PHP-FPM restart failed; the update is not complete."
    return 1
  fi
  if ! php -v; then
    echo "[update][ERROR] PHP version check failed after installation."
    return 1
  fi
  echo "[update] PHP update completed."
}


# Keep the install and update menus on the same supported MariaDB series.
wnmp_mariadb_default_version() {
  case "$1" in
    10.11) printf '%s\n' '10.11.20' ;;
    11.4) printf '%s\n' '11.4.14' ;;
    11.8) printf '%s\n' '11.8.10' ;;
    12.3) printf '%s\n' '12.3.4' ;;
    *) return 1 ;;
  esac
}

wnmp_validate_mariadb_version() {
  local version="$1" series
  if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "[mariadb][ERROR] Enter a complete version, for example 10.11.20." >&2
    return 1
  fi
  series="${version%.*}"
  if ! wnmp_mariadb_default_version "$series" >/dev/null; then
    echo "[mariadb][ERROR] MariaDB ${series} is outside the current Mroonga compatibility range; choose 10.11, 11.4, 11.8 or 12.3." >&2
    return 1
  fi
}

wnmp_choose_mariadb_version() {
  local mode="${1:-install}" choice series default_version
  echo 'Select a MariaDB series:'
  local index=1
  for series in 10.11 11.4 11.8 12.3; do
    default_version="$(wnmp_mariadb_default_version "$series")" || return 1
    printf '  %d) MariaDB %-5s (%s)\n' "$index" "$series" "$default_version"
    index=$((index + 1))
  done
  echo '  0) Skip / return'
  read -rp 'Choose [0-4], or enter a series: ' choice || return 1
  case "$choice" in
    0) mariadb_version=0; return 0 ;;
    1|10.11) series=10.11 ;;
    2|11.4) series=11.4 ;;
    3|11.8) series=11.8 ;;
    4|12.3) series=12.3 ;;
    *)
      echo '[mariadb][ERROR] This series is outside the current Mroonga compatibility range. Choose 10.11, 11.4, 11.8 or 12.3.'
      return 1 ;;
  esac
  if [[ "$mode" == install ]]; then
    wnmp_prompt_mysql_password || return 1
  fi
  default_version="$(wnmp_mariadb_default_version "$series")" || return 1
  read -rp "Enter the complete MariaDB version [${default_version}]: " mariadb_version || return 1
  mariadb_version="${mariadb_version:-$default_version}"
  wnmp_validate_mariadb_version "$mariadb_version" || return 1
  if [[ "${mariadb_version%.*}" != "$series" ]]; then
    echo "[mariadb][ERROR] The complete version does not match the selected series."
    return 1
  fi
}

wnmp_mariadb_client() {
  local -a socket_args=()
  if [[ -n "${WNMP_MARIADB_SOCKET:-}" ]]; then
    socket_args=(--socket="$WNMP_MARIADB_SOCKET")
  fi
  /usr/local/mariadb/bin/mariadb --user=root --protocol=SOCKET \
    --connect-timeout=5 "${socket_args[@]}" "$@"
}

wnmp_mariadb_dump() {
  local -a socket_args=()
  if [[ -n "${WNMP_MARIADB_SOCKET:-}" ]]; then
    socket_args=(--socket="$WNMP_MARIADB_SOCKET")
  fi
  /usr/local/mariadb/bin/mariadb-dump --user=root --protocol=SOCKET \
    "${socket_args[@]}" "$@"
}

wnmp_mariadb_sql() {
  wnmp_mariadb_client --batch --raw --skip-column-names -e "$1"
}

wnmp_current_mariadb_version() {
  local version
  version="$(wnmp_mariadb_sql 'SELECT VERSION()' 2>/dev/null)" || return 1
  printf '%s\n' "${version%%-*}"
}

wnmp_apply_mysql_password() {
  wnmp_mysql_pass_configured || return 1
  local escaped_password="${MYSQL_PASS//\\/\\\\}"
  wnmp_mariadb_client --skip-print-query-on-error <<SQL || return 1
SET SESSION sql_mode = '';
ALTER USER 'root'@'localhost' IDENTIFIED VIA unix_socket
  OR mysql_native_password USING PASSWORD('${escaped_password}');
SQL
}

wnmp_change_mysql_password() {
  if ! wnmp_mariadb_sql 'SELECT 1' >/dev/null; then
    echo '[mariadb][ERROR] Cannot connect using the local administrative credentials. The password was not changed.'
    return 1
  fi
  wnmp_prompt_mysql_password || return 1
  wnmp_apply_mysql_password || return 1
  echo '[mariadb] The root password was changed. Local socket authentication is retained.'
}

# Inspect the archive version as well as the chosen database series. An old
# unversioned cache must not silently select an incompatible Mroonga release.
wnmp_prepare_mroonga_archive() {
  local version="$1" archive="$WNMPDIR/mroonga.tar.gz" minimum=16.11 found='' root=''
  [[ "${version%.*}" != 12.3 ]] || minimum=16.12
  if [[ -s "$archive" ]]; then
    root="$(tar -tzf "$archive" 2>/dev/null | awk 'NR==1{root=$0} END{print root}')" || root=''
    found="${root%%/*}"; found="${found#mroonga-}"
  fi
  if [[ ! "$found" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?$ ]] || \
     [[ "$(printf '%s\n' "$minimum" "$found" | sort -V | head -n1)" != "$minimum" ]]; then
    echo "[mroonga] Fetching a source archive compatible with the selected database..."
    if ! download_with_mirrors 'https://packages.groonga.org/source/mroonga/mroonga-latest.tar.gz' "${archive}.new"; then
      return 1
    fi
    root="$(tar -tzf "${archive}.new" 2>/dev/null | awk 'NR==1{root=$0} END{print root}')" || return 1
    found="${root%%/*}"; found="${found#mroonga-}"
    if [[ ! "$found" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?$ ]] || \
       [[ "$(printf '%s\n' "$minimum" "$found" | sort -V | head -n1)" != "$minimum" ]]; then
      echo "[mroonga][ERROR] Incompatible source archive; Mroonga >= ${minimum}."
      return 1
    fi
    mv -f "${archive}.new" "$archive" || return 1
  fi
  echo "[mroonga] MariaDB ${version} / Mroonga ${found}"
}

wnmp_verify_mariadb_install() {
  local expected="$1" actual engine
  actual="$(wnmp_current_mariadb_version)" || return 1
  if [[ "$actual" != "$expected" ]]; then
    echo "[mariadb][ERROR] Version verification failed: expected ${expected}, actual ${actual}."
    return 1
  fi
  engine="$(wnmp_mariadb_sql "SELECT COUNT(*) FROM information_schema.ENGINES WHERE ENGINE='Mroonga' AND SUPPORT IN ('YES','DEFAULT')")" || return 1
  if [[ "$engine" != 1 ]]; then
    echo '[mariadb][ERROR] The Mroonga engine is not loaded.'
    return 1
  fi
}

wnmp_prepare_mariadb_archive() {
  local version="$1" root
  wnmp_validate_mariadb_version "$version" || return 1
  wnmp_prepare_update_archive MariaDB "$version" \
    "https://archive.mariadb.org/mariadb-${version}/source/mariadb-${version}.tar.gz" \
    "$WNMPDIR/mariadb-${version}.tar.gz" || return 1
  root="$(tar -tzf "$WNMPDIR/mariadb-${version}.tar.gz" | awk 'NR==1{root=$0} END{print root}')" || return 1
  if [[ "${root%%/*}" != "mariadb-${version}" ]]; then
    echo '[mariadb][ERROR] The source archive does not match the requested version.'
    return 1
  fi
  wnmp_prepare_mroonga_archive "$version"
}

# Account dumps can fail on mysql.user.is_role collations or an anonymous
# hostname entry ignored by the server. Read under the existing backup lock.
wnmp_export_mariadb_accounts_show() (
  set -o pipefail
  umask 077
  local backup="$1" kind account host_hex extra users=0 principals=0 public_group=0
  local admin="wnmp_import_${BASHPID}_${RANDOM}" raw="$1/accounts.raw.sql"
  local -a opts=(--batch --raw --skip-column-names --binary-mode --skip-force
    --skip-reconnect --skip-print-query-on-error --default-character-set=utf8mb4
    --init-command="SET SESSION sql_mode=''")

  # QUOTE() produces SQL literals. Reject control characters before using TSV.
  wnmp_mariadb_client "${opts[@]}" > "$backup/accounts.list" <<'SQL' || return 1
SELECT CASE
         WHEN User REGEXP '[[:cntrl:]]' OR Host REGEXP '[[:cntrl:]]' THEN 'invalid'
         WHEN JSON_VALUE(Priv,'$.is_role')=1 THEN 'role'
         WHEN User='' AND Host<>'' AND (@@skip_name_resolve=1 OR LOWER(Host)=LOWER(@@hostname)) THEN 'anonymous'
         ELSE 'user'
       END,
       IF(JSON_VALUE(Priv,'$.is_role')=1, QUOTE(User), CONCAT(QUOTE(User),'@',QUOTE(Host))),
       HEX(Host)
FROM mysql.global_priv ORDER BY Host, User;
SQL
  : > "$backup/users.show.sql" || return 1
  : > "$backup/grants.show.sql" || return 1
  printf "SET NAMES utf8mb4;\nSET SESSION sql_mode='NO_AUTO_CREATE_USER';\nCREATE ROLE %s;\n" "$admin" > "$raw" || return 1
  while IFS=$'\t' read -r kind account host_hex extra; do
    [[ -n "$account" && -z "$extra" ]] || return 1
    case "$kind" in
      role)
        # A temporary admin avoids granting every restored role to root.
        if [[ "$account" == "'PUBLIC'" ]]; then
          # PUBLIC can still exist after its last grant has been revoked.
          public_group=$((principals + 1))
        else
          printf 'CREATE ROLE %s WITH ADMIN %s;\n' "$account" "$admin" >> "$raw" || return 1
        fi ;;
      user|anonymous)
        if [[ "$kind" == anonymous ]]; then
          if ! wnmp_mariadb_client "${opts[@]}" -e "SHOW CREATE USER $account" \
              > /dev/null 2> "$backup/anonymous.err"; then
            grep -q '^ERROR 1133 ' "$backup/anonymous.err" || { cat "$backup/anonymous.err" >&2; return 1; }
            [[ "$host_hex" =~ ^[0-9A-F]+$ ]] || return 1
            wnmp_mariadb_client "${opts[@]}" \
              -e "SELECT User,Host,Priv FROM mysql.global_priv WHERE User='' AND HEX(Host)='$host_hex'" \
              >> "$backup/orphan-anonymous-accounts.tsv" || return 1
            [[ -s "$backup/orphan-anonymous-accounts.tsv" ]] || return 1
            echo "[backup][WARN] Anonymous account ${account} is unavailable (1133). Saved to ${backup}/orphan-anonymous-accounts.tsv and excluded from automatic restore. Source row retained." >&2
            continue
          fi
        fi
        printf 'SHOW CREATE USER %s;\n' "$account" >> "$backup/users.show.sql" || return 1
        users=$((users + 1)) ;;
      *) return 1 ;;
    esac
    printf "SHOW GRANTS FOR %s;\nSELECT 'WNMP_GRANTS_END';\n" "$account" >> "$backup/grants.show.sql" || return 1
    principals=$((principals + 1))
  done < "$backup/accounts.list" || return 1
  (( users > 0 )) || return 1
  printf 'GRANT %s TO CURRENT_USER();\nSET ROLE %s;\n' "$admin" "$admin" >> "$raw" || return 1

  # Create every principal before replaying memberships and default roles.
  wnmp_mariadb_client "${opts[@]}" < "$backup/users.show.sql" |
    awk -v expected="$users" '!/^CREATE USER / || /\r/ {exit 1} {print $0 ";"} END {if (NR != expected) exit 1}' >> "$raw" || {
      echo '[backup][ERROR] SHOW CREATE USER failed or returned inconsistent account definitions.' >&2
      return 1
    }
  wnmp_mariadb_client "${opts[@]}" < "$backup/grants.show.sql" |
    awk -v expected="$principals" -v public_group="$public_group" '
      /^WNMP_GRANTS_END$/ {
        groups++
        if (!grants && groups != public_group) {
          printf "[backup][ERROR] SHOW GRANTS returned no grants for entry %d.\n", groups > "/dev/stderr"
          exit 1
        }
        grants=0
        next
      }
      /\r/ || !/^(GRANT |SET DEFAULT ROLE )/ {exit 1}
      /^GRANT / {grants++}
      {print $0 ";"}
      END {if (groups != expected) exit 1}
    ' >> "$raw" || {
      echo '[backup][ERROR] SHOW GRANTS failed or returned incomplete results.' >&2
      return 1
    }
  printf 'SET ROLE NONE;\nDROP ROLE %s;\n' "$admin" >> "$raw" || return 1
)

# Restore portable statements, never overwrite the new server's system tables.
wnmp_export_mariadb_accounts() (
  umask 077
  local backup="$1" err="$1/accounts.dump.err"
  if ! wnmp_mariadb_dump --system=users --skip-lock-tables --skip-force \
      > "$backup/accounts.raw.sql" 2> "$err"; then
    local reason
    if grep -Eq 'is_role.*\(1267\)' "$err"; then
      reason=1267
    elif grep -Eq "SHOW CREATE USER ''@.*\(1133\)" "$err"; then
      reason=1133
    else
      cat "$err" >&2
      return 1
    fi
    echo "[backup] Account export hit error $reason. Retrying with SHOW CREATE USER and SHOW GRANTS." >&2
    wnmp_export_mariadb_accounts_show "$backup" || return 1
  elif [[ -s "$err" ]]; then
    cat "$err" >&2
  fi
  grep -q '^CREATE USER ' "$backup/accounts.raw.sql" || return 1
  sed 's/^CREATE USER /CREATE USER IF NOT EXISTS /' "$backup/accounts.raw.sql" \
    > "$backup/accounts.sql" || return 1
  # Keep bootstrap root privileges until portable grants have been restored.
  sed -n 's/^CREATE USER /ALTER USER /p' "$backup/accounts.raw.sql" \
    >> "$backup/accounts.sql" || return 1
  [[ -s "$backup/accounts.sql" ]]
)

wnmp_dump_mroonga_tables() (
  local tables schema table
  tables="$(wnmp_mariadb_sql "
    SELECT HEX(TABLE_SCHEMA), HEX(TABLE_NAME)
    FROM information_schema.TABLES
    WHERE ENGINE = 'Mroonga'
      AND TABLE_SCHEMA NOT IN ('mysql', 'information_schema', 'performance_schema', 'sys')
    ORDER BY TABLE_SCHEMA, TABLE_NAME")" || return 1

  # Hex encoding keeps tabs, newlines and other identifier characters intact.
  printf 'SET NAMES utf8mb4;\n' || return 1
  while IFS=$'\t' read -r schema table; do
    [[ -n "$schema" ]] || continue
    printf -v schema '%b' "$(sed 's/../\\x&/g' <<< "$schema")"
    printf -v table '%b' "$(sed 's/../\\x&/g' <<< "$table")"
    printf 'USE `%s`;\n' "${schema//\`/\`\`}" || return 1
    wnmp_mariadb_dump --skip-lock-tables --skip-triggers --hex-blob \
      --default-character-set=utf8mb4 -- "$schema" "$table" || return 1
  done <<< "$tables"
)

wnmp_update_mroonga() (
  local update_lock_fd stage backup='' stopped=0 deploying=0 committed=0
  local mariadb_version plugin_dir basedir component url expected_mroonga expected_groonga loaded
  local lock_pid='' lock_in='' lock_out='' ready current path
  local groonga_pc

  set -o pipefail
  exec {update_lock_fd}>/run/lock/wnmp-mariadb-update.lock || return 1
  if ! flock -n "$update_lock_fd"; then
    echo '[mroonga][ERROR] Another MariaDB or Mroonga update is running.' >&2
    return 1
  fi
  mariadb_version="$(wnmp_current_mariadb_version)" || {
    echo '[mroonga][ERROR] Cannot connect to MariaDB with the local administrative credentials.' >&2
    return 1
  }
  wnmp_verify_mariadb_install "$mariadb_version" || return 1
  basedir="$(wnmp_mariadb_sql 'SELECT @@basedir')" || return 1
  plugin_dir="$(wnmp_mariadb_sql 'SELECT @@plugin_dir')" || return 1
  plugin_dir="${plugin_dir%/}"
  if [[ "${basedir%/}" != /usr/local/mariadb || "$plugin_dir" != /usr/local/mariadb/* ||
        ! -f "$plugin_dir/ha_mroonga.so" || ! -d "$WNMPDIR/mariadb-$mariadb_version/build" ||
        -e /run/systemd/system/mariadb.service.d/wnmp-update.conf ]]; then
    echo '[mroonga][ERROR] Cannot upgrade without the WNMP plugin, its MariaDB build files and a normal service configuration.' >&2
    return 1
  fi

  stage="$(mktemp -d "$WNMPDIR/.mroonga-update.XXXXXX")" || return 1
  _wnmp_mroonga_unlock() {
    if [[ -n "$lock_in" ]]; then exec {lock_in}>&-; lock_in=''; fi
    if [[ -n "$lock_out" ]]; then exec {lock_out}<&-; lock_out=''; fi
    if [[ -n "$lock_pid" ]]; then kill "$lock_pid" 2>/dev/null || true; wait "$lock_pid" 2>/dev/null || true; lock_pid=''; fi
  }
  _wnmp_mroonga_cleanup() {
    local status="$1" recovered=1
    _wnmp_mroonga_unlock
    if (( stopped && ! committed )); then
      if (( deploying )); then
        echo '[mroonga] Restoring the previous engine files.' >&2
        systemctl stop mariadb &&
          (cd / && xargs -0 -r rm -f -- < "$stage/new-files") &&
          tar --unlink-first -xf "$stage/previous-files.tar" -C / && ldconfig || recovered=0
      fi
      if (( ! recovered )) || ! systemctl start mariadb || ! wnmp_wait_mariadb ||
         ! wnmp_verify_mariadb_install "$mariadb_version"; then
        echo "[mroonga][ERROR] Automatic recovery failed. Engine files: $stage. SQL backup: $backup." >&2
        return "$status"
      fi
    fi
    if [[ -n "$backup" ]]; then rm -f -- "$backup/tables.sql.gz.part"; fi
    rm -rf -- "$stage"
    return "$status"
  }
  trap '_wnmp_mroonga_cleanup $?' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM

  for component in groonga mroonga; do
    url="https://packages.groonga.org/source/$component/$component-latest.tar.gz"
    mkdir "$stage/$component" || return 1
    if ! download_with_mirrors "$url" "$stage/$component.tar.gz" "$component" ||
       ! tar -xzf "$stage/$component.tar.gz" --strip-components=1 -C "$stage/$component"; then
      echo "[mroonga][ERROR] Cannot prepare the latest $component source archive." >&2
      return 1
    fi
  done
  wnmp_install_groonga_build_deps || return 1
  wnmp_build_groonga "$stage/groonga" "$stage/groonga-build" \
    -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_INSTALL_RPATH=/usr/local/lib || return 1
  DESTDIR="$stage/files" cmake --install "$stage/groonga-build" || return 1
  groonga_pc="$stage/files/usr/local/lib/pkgconfig"
  expected_groonga="$(PKG_CONFIG_PATH="$groonga_pc" pkg-config --modversion groonga)" || return 1
  expected_mroonga="$(< "$stage/mroonga/version_full")" || return 1

  # Compile against the staged Groonga headers and library. Resolve the same
  # library in /usr/local/lib after installation, even with distro packages present.
  PKG_CONFIG_PATH="$groonga_pc${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}" \
    PKG_CONFIG_SYSROOT_DIR="$stage/files" \
    wnmp_build_mroonga "$stage/mroonga" "$stage/mroonga-build" "$mariadb_version" \
      "-DMYSQL_PLUGIN_DIR=$plugin_dir" -DCMAKE_INSTALL_RPATH=/usr/local/lib || return 1
  DESTDIR="$stage/files" cmake --install "$stage/mroonga-build" || return 1
  [[ -s "$stage/files$plugin_dir/ha_mroonga.so" ]] || return 1

  # Keep temporary copies of replaced files for rollback. Persist only the
  # Mroonga table dump beneath /home/wnmp-backups.
  (cd "$stage/files" && find usr/local \( -type f -o -type l \) -print0) > "$stage/files-list" || return 1
  while IFS= read -r -d '' path; do
    if [[ -d "/$path" && ! -L "/$path" ]]; then
      echo "[mroonga][ERROR] Cannot replace a directory with an engine file: /$path" >&2
      return 1
    fi
    if [[ -e "/$path" || -L "/$path" ]]; then
      printf '%s\0' "$path" >> "$stage/old-files" || return 1
    else
      printf '%s\0' "$path" >> "$stage/new-files" || return 1
    fi
  done < "$stage/files-list"
  touch "$stage/old-files" "$stage/new-files" || return 1
  tar -cf "$stage/previous-files.tar" -C / --null -T "$stage/old-files" || return 1
  (umask 077; mkdir -p /home/wnmp-backups/mroonga) || return 1
  backup="$(mktemp -d "/home/wnmp-backups/mroonga/$(date +%Y%m%d_%H%M%S).XXXXXX")" || return 1

  coproc WNMP_MROONGA_LOCK {
    exec /usr/local/mariadb/bin/mariadb --user=root --protocol=SOCKET --connect-timeout=5 \
      --batch --skip-column-names --unbuffered --skip-reconnect
  }
  lock_pid="$WNMP_MROONGA_LOCK_PID"
  exec {lock_in}>&"${WNMP_MROONGA_LOCK[1]}" || return 1
  exec {lock_out}<&"${WNMP_MROONGA_LOCK[0]}" || return 1
  printf "FLUSH TABLES WITH READ LOCK;\nSELECT CONCAT('WNMP_LOCKED:', CONNECTION_ID());\n" >&"$lock_in" || return 1
  if ! read -r -t 60 ready <&"$lock_out" || [[ "$ready" != WNMP_LOCKED:* ]]; then
    echo '[mroonga][ERROR] Cannot lock the tables for backup.' >&2
    return 1
  fi
  if ! wnmp_dump_mroonga_tables | gzip -c > "$backup/tables.sql.gz.part" ||
     ! gzip -t "$backup/tables.sql.gz.part"; then
    echo '[mroonga][ERROR] The Mroonga table backup failed.' >&2
    return 1
  fi
  printf "SELECT CONCAT('WNMP_LOCKED:', CONNECTION_ID());\n" >&"$lock_in" || return 1
  if ! read -r -t 10 current <&"$lock_out" || [[ "$current" != "$ready" ]]; then
    echo '[mroonga][ERROR] The backup lock connection was lost.' >&2
    return 1
  fi
  mv -- "$backup/tables.sql.gz.part" "$backup/tables.sql.gz" || return 1

  stopped=1
  systemctl stop mariadb || return 1
  _wnmp_mroonga_unlock
  deploying=1
  # Install Groonga first, then the plugin and its SQL files.
  for component in groonga mroonga; do
    DESTDIR='' cmake --install "$stage/$component-build" || return 1
  done
  ldconfig || return 1
  systemctl start mariadb || return 1
  wnmp_wait_mariadb || return 1
  wnmp_verify_mariadb_install "$mariadb_version" || return 1
  loaded="$(wnmp_mariadb_sql "SHOW GLOBAL VARIABLES WHERE Variable_name IN ('mroonga_libgroonga_version','mroonga_version')")" || return 1
  if ! grep -Fxq $'mroonga_libgroonga_version\t'"$expected_groonga" <<< "$loaded" ||
     ! grep -Fxq $'mroonga_version\t'"$expected_mroonga" <<< "$loaded"; then
    echo "[mroonga][ERROR] MariaDB did not load Groonga $expected_groonga and Mroonga $expected_mroonga." >&2
    return 1
  fi
  wnmp_mariadb_client < /usr/local/mroonga/share/mroonga/update.sql || return 1
  committed=1
  echo "[mroonga] Upgrade complete. Groonga $expected_groonga, Mroonga $expected_mroonga."
  echo "[mroonga] Table backup: $backup/tables.sql.gz"
)

wnmp_update_mariadb() (
  set -o pipefail
  local mariadb_version="${1:-}" old_version backup='' probe='' stage='' switched=0 committed=0 stopped=0
  local lock_pid='' lock_in='' lock_out='' datadir basedir actual
  local WNMP_MARIADB_SOCKET='' WNMP_MARIADB_PRESERVE_CONFIG=1 WNMP_MARIADB_RESTORE_ACCOUNTS=1
  local update_lock_fd
  local -a config_paths=()

  exec {update_lock_fd}>/run/lock/wnmp-mariadb-update.lock || return 1
  if ! flock -n "$update_lock_fd"; then
    echo '[update][ERROR] Another MariaDB update is running. '
    return 1
  fi
  if [[ -e /run/systemd/system/mariadb.service.d/wnmp-update.conf ]]; then
    echo '[update][ERROR] A previous update left a service override. Check the database and backups first. '
    return 1
  fi
  if ! old_version="$(wnmp_current_mariadb_version)"; then
    echo '[update][ERROR] Cannot connect to the installed MariaDB using local administrative credentials. No update was made.'
    return 1
  fi
  echo "[update] Current MariaDB version: ${old_version}"
  if [[ -z "$mariadb_version" ]]; then
    wnmp_choose_mariadb_version update || return 1
    [[ "$mariadb_version" != 0 ]] || return 0
  fi
  wnmp_validate_mariadb_version "$mariadb_version" || return 1
  datadir="$(wnmp_mariadb_sql 'SELECT @@datadir')" || return 1
  basedir="$(wnmp_mariadb_sql 'SELECT @@basedir')" || return 1
  if [[ "${datadir%/}" != /home/mariadb || "${basedir%/}" != /usr/local/mariadb || \
        -L /home/mariadb || -L /usr/local/mariadb || -L /usr/local/mroonga ]]; then
    echo '[update][ERROR] This update requires the standard WNMP program and data directories. The database is unchanged.'
    return 1
  fi
  if [[ ! -f /etc/my.cnf ]] || ! pkg-config --exists 'groonga >= 11.0.0'; then
    echo '[update][ERROR] WNMP configuration or the Groonga dependency is missing. The database is unchanged.'
    return 1
  fi

  _wnmp_mariadb_unlock() {
    if [[ -n "$lock_in" ]]; then exec {lock_in}>&-; lock_in=''; fi
    if [[ -n "$lock_out" ]]; then exec {lock_out}<&-; lock_out=''; fi
    if [[ -n "$lock_pid" ]]; then kill "$lock_pid" 2>/dev/null || true; wait "$lock_pid" 2>/dev/null || true; lock_pid=''; fi
  }
  # Read the entire gzip stream to check its CRC and reject empty SQL.
  _wnmp_mariadb_verify_dump() {
    local bytes
    if ! bytes="$(gzip -dc "$1" | wc -c)" || [[ ! "$bytes" =~ ^[1-9][0-9]*$ ]]; then
      echo "[backup][ERROR] Empty or corrupt SQL backup in $1" >&2
      return 1
    fi
  }
  # Keep the connection open across all dumps, including nontransactional
  # Mroonga tables. The caller releases it before building or after shutdown.
  _wnmp_mariadb_snapshot() {
    local dest="$1" ready actual
    local -a databases=()
    coproc WNMP_MARIADB_LOCK { exec /usr/local/mariadb/bin/mariadb --user=root --protocol=SOCKET --connect-timeout=5 --batch --skip-column-names --unbuffered --skip-reconnect; }
    lock_pid="${WNMP_MARIADB_LOCK_PID:-}"
    [[ -n "$lock_pid" ]] || return 1
    exec {lock_in}>&"${WNMP_MARIADB_LOCK[1]}" || return 1
    exec {lock_out}<&"${WNMP_MARIADB_LOCK[0]}" || return 1
    printf "FLUSH TABLES WITH READ LOCK;\nSELECT CONCAT('WNMP_BACKUP_LOCKED:', CONNECTION_ID());\n" >&"$lock_in" || return 1
    if ! read -r -t 60 ready <&"$lock_out" || [[ "$ready" != WNMP_BACKUP_LOCKED:* ]]; then
      echo '[backup][ERROR] Cannot lock the database. The update was cancelled.'
      return 1
    fi
    echo "[backup] Backing up all databases, accounts, grants, routines and events: ${dest}/all-databases.sql.gz"
    if ! wnmp_mariadb_dump \
      --skip-force --all-databases --routines --events --triggers --hex-blob --skip-lock-tables \
      --default-character-set=utf8mb4 | gzip -c > "$dest/all-databases.sql.gz"; then
      echo '[backup][ERROR] The full database backup failed. The update was cancelled.'
      return 1
    fi
    _wnmp_mariadb_verify_dump "$dest/all-databases.sql.gz" || return 1
    echo '[backup] Full SQL dump passed gzip verification. Exporting accounts, roles and grants separately.'
    if ! wnmp_export_mariadb_accounts "$dest"; then
      echo '[backup][ERROR] Account, role or grant export failed. Update cancelled before stopping MariaDB.' >&2
      return 1
    fi
    wnmp_mariadb_sql "SELECT SCHEMA_NAME FROM information_schema.SCHEMATA WHERE SCHEMA_NAME NOT IN ('mysql','information_schema','performance_schema','sys') ORDER BY SCHEMA_NAME" > "$dest/databases.txt" || return 1
    mapfile -t databases < "$dest/databases.txt" || return 1
    if (( ${#databases[@]} )); then
      wnmp_mariadb_dump \
        --skip-force --databases "${databases[@]}" --routines --events --triggers --hex-blob \
        --skip-lock-tables --default-character-set=utf8mb4 | gzip -c > "$dest/databases.sql.gz" || return 1
      _wnmp_mariadb_verify_dump "$dest/databases.sql.gz" || return 1
    fi
    printf "SELECT CONCAT('WNMP_BACKUP_LOCKED:', CONNECTION_ID());\n" >&"$lock_in" || return 1
    if ! read -r -t 10 actual <&"$lock_out" || [[ "$actual" != "$ready" ]]; then
      echo '[backup][ERROR] The backup lock connection was lost. The update was cancelled.'
      return 1
    fi
  }
  _wnmp_mariadb_cleanup() {
    local status="$1"
    _wnmp_mariadb_unlock
    [[ -z "$probe" ]] || rm -rf -- "$probe"
    if [[ "$switched" == 1 && "$committed" != 1 ]]; then
      echo "[update][ERROR] Update failed; restoring the previous version. Backup: ${backup}"
      if systemctl stop mariadb; then
        rm -rf /usr/local/mariadb /home/mariadb /usr/local/mroonga
        cp -a "$backup/program" /usr/local/mariadb && \
          cp -a "$backup/data" /home/mariadb && \
          { [[ ! -d "$backup/mroonga" ]] || cp -a "$backup/mroonga" /usr/local/mroonga; } && \
          tar -xzf "$backup/config.tar.gz" -C / && \
          rm -f /run/systemd/system/mariadb.service.d/wnmp-update.conf && \
          systemctl daemon-reload && systemctl start mariadb || \
          echo "[update][ERROR] Automatic recovery failed. Restore manually from: ${backup}"
      else
        echo "[update][ERROR] Cannot stop the database. Data and backups are retained; restore manually from: ${backup}"
      fi
    elif [[ "$stopped" == 1 && "$committed" != 1 ]]; then
      rm -f /run/systemd/system/mariadb.service.d/wnmp-update.conf
      systemctl daemon-reload || true
      systemctl start mariadb || true
    fi
    [[ -z "$stage" ]] || rm -rf -- "$stage"
    return "$status"
  }
  trap '_wnmp_mariadb_cleanup $?' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM

  mkdir -p /home/wnmp-backups/mariadb || return 1
  # Exercise the same lock and export path before any download or build.
  probe="$(mktemp -d /home/wnmp-backups/mariadb/.preflight.XXXXXX)" || return 1
  echo '[backup] Running a temporary backup to check full, account and application exports.'
  if ! _wnmp_mariadb_snapshot "$probe"; then
    echo '[backup][ERROR] Trial backup failed. Update cancelled before download, compilation and shutdown.' >&2
    return 1
  fi
  _wnmp_mariadb_unlock
  rm -rf -- "$probe" || return 1
  probe=''
  echo '[backup] Trial backup verified. Read lock released and temporary files removed.'

  wnmp_prepare_mariadb_archive "$mariadb_version" || return 1
  wnmp_install_build_deps || return 1
  stage="$(mktemp -d "$WNMPDIR/.mariadb-stage.XXXXXX")" || return 1
  wnmp_build_mariadb "$mariadb_version" "$stage" || return 1

  backup="$(mktemp -d "/home/wnmp-backups/mariadb/$(date +%Y%m%d_%H%M%S).XXXXXX")" || return 1
  chmod 700 "$backup" || return 1
  printf 'old_version=%s\ntarget_version=%s\n' "$old_version" "$mariadb_version" > "$backup/versions.txt" || return 1
  for actual in etc/my.cnf etc/mysql root/.my.cnf etc/systemd/system/mariadb.service etc/init.d/mariadb; do
    [[ ! -e "/$actual" ]] || config_paths+=("$actual")
  done
  tar -czf "$backup/config.tar.gz" -C / "${config_paths[@]}" || return 1
  cp -a /usr/local/mariadb "$backup/program" || return 1
  if [[ -d /usr/local/mroonga ]]; then cp -a /usr/local/mroonga "$backup/mroonga" || return 1; fi

  # Refresh the snapshot after compilation. Restore only from this final copy.
  echo '[backup] Compilation complete. Taking the final backup for restoration, including changes made during the build.'
  if ! _wnmp_mariadb_snapshot "$backup"; then
    echo '[backup][ERROR] Final backup failed. Update cancelled before stopping MariaDB.' >&2
    return 1
  fi
  stopped=1
  systemctl stop mariadb || return 1
  _wnmp_mariadb_unlock
  cp -a /home/mariadb "$backup/data" || return 1
  printf '%s\n' 'backup_complete' > "$backup/backup-complete" || return 1
  echo "[backup] Database and program backups completed: ${backup}"

  # Keep the new server inaccessible to applications throughout restoration.
  mkdir -p /run/systemd/system/mariadb.service.d || return 1
  cat > /run/systemd/system/mariadb.service.d/wnmp-update.conf <<'UNIT' || return 1
[Service]
RuntimeDirectory=wnmp-mariadb-update
RuntimeDirectoryMode=0700
ExecStart=
ExecStart=/usr/local/mariadb/bin/mariadbd --defaults-file=/etc/my.cnf --skip-networking --event-scheduler=OFF --socket=/run/wnmp-mariadb-update/mariadb.sock
UNIT
  WNMP_MARIADB_SOCKET=/run/wnmp-mariadb-update/mariadb.sock
  switched=1
  rm -rf /usr/local/mariadb /home/mariadb /usr/local/mroonga || return 1
  mv "$stage/usr/local/mariadb" /usr/local/mariadb || return 1
  wnmp_initialize_mariadb || return 1
  WNMP_REUSE_GROONGA=1 install_mroonga || return 1
  wnmp_wait_mariadb || return 1
  wnmp_mariadb_sql "DROP USER IF EXISTS ''@'localhost'; DROP DATABASE IF EXISTS test;" >/dev/null || return 1
  wnmp_verify_mariadb_install "$mariadb_version" || return 1
  if [[ -s "$backup/databases.sql.gz" ]]; then
    gzip -dc "$backup/databases.sql.gz" | wnmp_mariadb_client || return 1
  fi
  wnmp_mariadb_client --skip-force --skip-print-query-on-error < "$backup/accounts.sql" || return 1
  wnmp_verify_mariadb_install "$mariadb_version" || return 1
  /usr/local/mariadb/bin/mariadb-check --user=root --protocol=SOCKET \
    --socket="$WNMP_MARIADB_SOCKET" --all-databases --check-upgrade || return 1
  rm -f /run/systemd/system/mariadb.service.d/wnmp-update.conf || return 1
  systemctl daemon-reload || return 1
  systemctl restart mariadb || return 1
  WNMP_MARIADB_SOCKET=''
  wnmp_wait_mariadb || return 1
  wnmp_verify_mariadb_install "$mariadb_version" || return 1
  committed=1
  printf '%s\n' 'restore_complete' > "$backup/restore-complete" || return 1
  echo "[update] MariaDB ${old_version} -> ${mariadb_version} completed. Data, accounts and grants were restored automatically."
  echo "[backup] Full backups retained at: ${backup}"
)

wnmp_wait_mariadb() {
  local attempt
  for attempt in {1..120}; do
    if wnmp_mariadb_sql 'SELECT 1' >/dev/null 2>&1; then return 0; fi
    sleep 0.5
  done
  echo '[mariadb][ERROR] Database startup verification failed.'
  journalctl -u mariadb --no-pager -n 40 || true
  return 1
}

wnmp_install_mariadb() (
  local mariadb_version="$1" stage
  set -o pipefail
  if [[ -x /usr/local/mariadb/bin/mariadbd ]]; then
    wnmp_update_mariadb "$mariadb_version" || return 1
    wnmp_apply_mysql_password || return 1
    return 0
  fi
  wnmp_prepare_mariadb_archive "$mariadb_version" || return 1
  stage="$(mktemp -d "$WNMPDIR/.mariadb-stage.XXXXXX")" || return 1
  trap 'rm -rf -- "$stage"' EXIT
  wnmp_build_mariadb "$mariadb_version" "$stage" || return 1
  purge_mariadb || return 1
  mv "$stage/usr/local/mariadb" /usr/local/mariadb || return 1
  wnmp_initialize_mariadb || return 1
  install_mroonga || return 1
  wnmp_wait_mariadb || return 1
  wnmp_verify_mariadb_install "$mariadb_version" || return 1
  echo "[mariadb] MariaDB ${mariadb_version} and Mroonga installation and version verification completed."
)

wnmp_build_mariadb() {
  local version="$1" stage="$2" source="$WNMPDIR/mariadb-$1" actual
  rm -rf -- "$source" || return 1
  tar -zxf "$WNMPDIR/mariadb-${version}.tar.gz" -C "$WNMPDIR" || return 1
  mkdir -p "$source/build" || return 1
  cd "$source/build" || return 1
  cmake .. \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/usr/local/mariadb \
    -DMYSQL_DATADIR=/home/mariadb \
    -DMYSQL_UNIX_ADDR=/run/mariadb/mariadb.sock \
    -DWITH_INNOBASE_STORAGE_ENGINE=1 \
    -DWITH_ARCHIVE_STORAGE_ENGINE=0 \
    -DWITH_BLACKHOLE_STORAGE_ENGINE=0 \
    -DWITH_READLINE=1 \
    -DWITH_SSL=system \
    -DWITH_ZLIB=system \
    -DWITH_LIBWRAP=0 \
    -DDEFAULT_CHARSET=utf8mb4 \
    -DDEFAULT_COLLATION=utf8mb4_general_ci \
    -DPLUGIN_CONNECT=NO \
    -DPLUGIN_ROCKSDB=NO \
    -DPLUGIN_SPIDER=NO \
    -DPLUGIN_COLUMNSTORE=NO \
    -DWITH_GROONGA=OFF \
    -DWITHOUT_GROONGA=ON \
    -DWITH_MROONGA=OFF \
    -DPLUGIN_MROONGA=NO || return 1
  cmake --build . --parallel "${JOBS}" || return 1
  DESTDIR="$stage" cmake --install . || return 1
  actual="$("$stage/usr/local/mariadb/bin/mariadbd" --no-defaults --version)" || return 1
  actual="$(printf '%s\n' "$actual" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -n1)"
  if [[ "$actual" != "$version" ]]; then
    echo "[mariadb][ERROR] The built version does not match: ${actual} / ${version}"
    return 1
  fi
}

wnmp_initialize_mariadb() {
  ensure_mariadb_debian_compat_config || return 1
  ensure_group mariadb || return 1
  ensure_user mariadb mariadb || return 1
  mkdir -p /home/mariadb/binlog || return 1
  chown -R mariadb:mariadb /home/mariadb || return 1
  cp /usr/local/mariadb/support-files/mysql.server /etc/init.d/mariadb || return 1
  chmod 755 /etc/init.d/mariadb || return 1

if [[ "${WNMP_MARIADB_PRESERVE_CONFIG:-0}" != 1 ]]; then
cat > /etc/my.cnf <<'EOF' || return 1
[client]
port   = 3306
socket = /run/mariadb/mariadb.sock
default-character-set = utf8mb4
[mysql]
no-auto-rehash
default-character-set = utf8mb4
[mysqld]
user      = mariadb
basedir   = /usr/local/mariadb
datadir   = /home/mariadb
pid-file  = /run/mariadb/mariadb.pid
socket    = /run/mariadb/mariadb.sock
port      = 3306
skip-name-resolve
log_error = /home/mariadb/mariadb.err
server-id = 1
log-bin   = /home/mariadb/binlog/mysql-bin
binlog_format = row
expire_logs_days = 3
sync_binlog = 1
character-set-server = utf8mb4
collation-server     = utf8mb4_unicode_ci
skip-character-set-client-handshake
init_connect='SET NAMES utf8mb4'
sql-mode = NO_ENGINE_SUBSTITUTION
performance_schema = OFF
event_scheduler    = OFF
max_connections    = 300
max_connect_errors = 1000
back_log           = 1024
thread_cache_size  = 256
wait_timeout        = 3600
interactive_timeout = 3600
default_storage_engine = InnoDB
innodb_file_per_table  = 1
innodb_buffer_pool_size      = 256M
innodb_flush_log_at_trx_commit = 2
innodb_log_file_size   = 256M
innodb_log_buffer_size = 16M
innodb_lock_wait_timeout = 60
innodb_flush_method    = O_DIRECT
innodb_io_capacity     = 1000
innodb_io_capacity_max = 2000
innodb_read_io_threads  = 8
innodb_write_io_threads = 8
table_open_cache  = 10000
open_files_limit  = 200000
tmp_table_size      = 64M
max_heap_table_size = 64M
slow_query_log = 1
slow_query_log_file = /home/mariadb/slow.log
long_query_time = 1.0
log_queries_not_using_indexes = 0
[mysqldump]
quick
max_allowed_packet = 16M
[myisamchk]
key_buffer_size = 128M
sort_buffer_size = 2M
read_buffer  = 2M
write_buffer = 2M
[mysqlhotcopy]
interactive-timeout
EOF
fi

if [[ "${WNMP_MARIADB_PRESERVE_CONFIG:-0}" != 1 ]]; then
cat > /root/.my.cnf <<'EOF' || return 1
[client]
socket=/run/mariadb/mariadb.sock
port=3306
default-character-set=utf8mb4
EOF

chmod 600 /root/.my.cnf || return 1
fi

if [[ "${WNMP_MARIADB_PRESERVE_CONFIG:-0}" != 1 || ! -f /etc/systemd/system/mariadb.service ]]; then
cat > /etc/systemd/system/mariadb.service <<'EOF' || return 1
[Unit]
Description=MariaDB Server (WNMP)
After=network.target
Wants=network.target
[Service]
Type=simple
User=mariadb
Group=mariadb
RuntimeDirectory=mariadb
RuntimeDirectoryMode=0755
ExecStart=/usr/local/mariadb/bin/mariadbd --defaults-file=/etc/my.cnf --bind-address=127.0.0.1
KillMode=process
KillSignal=SIGTERM
TimeoutStopSec=120
Restart=on-failure
RestartSec=2
LimitNOFILE=200000
PrivateTmp=false
[Install]
WantedBy=multi-user.target
EOF
fi

/usr/local/mariadb/scripts/mariadb-install-db --defaults-file=/etc/my.cnf --basedir=/usr/local/mariadb --datadir=/home/mariadb --user=mariadb --skip-test-db || return 1

  systemctl daemon-reload || return 1
  systemctl enable mariadb >/dev/null 2>&1 || true
  systemctl start mariadb || return 1


  wnmp_wait_mariadb || return 1

  if [[ "${WNMP_MARIADB_RESTORE_ACCOUNTS:-0}" != 1 ]]; then
  local escaped_password="${MYSQL_PASS//\\/\\\\}"
  wnmp_mariadb_client --skip-print-query-on-error <<SQL || return 1
SET SESSION sql_mode = '';

ALTER USER 'root'@'localhost'
  IDENTIFIED VIA unix_socket
  OR mysql_native_password USING PASSWORD('${escaped_password}');

DROP USER IF EXISTS ''@'localhost';
DROP USER IF EXISTS ''@'%';

DROP USER IF EXISTS 'root'@'%';
DROP USER IF EXISTS 'root'@'127.0.0.1';
DROP USER IF EXISTS 'root'@'::1';

DROP DATABASE IF EXISTS test;

FLUSH PRIVILEGES;
SQL


  echo '[mariadb] MariaDB initialization completed.'
  fi
}

wnmp_update_prepare_proxy() {
  echo "[update] Select proxy tunnel before update..."
  enable_proxy

  if [[ "${PROXY_MODE:-}" != "DIRECT" ]]; then
    if ! proxy_healthcheck; then
      echo "[update][ERROR] Proxy tunnel health check failed."
      return 1
    fi
  fi
}

wnmp_update_cleanup_proxy() {
  echo "[update] Clean up proxy tunnel..."
  disable_proxy
}

wnmp_json_field() {
  local json="$1" key="$2"
  printf '%s' "$json" | tr -d '\r' | tr '\n' ' ' \
    | sed -n "s/.*\"${key}\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" \
    | head -n1
}

wnmp_local_version() {
  local ver="" src=""
  for src in "${SCRIPT_PATH:-}" "${TARGET_PATH:-/usr/local/bin/wnmp}"; do
    [[ -n "$src" && -f "$src" ]] || continue
    ver="$(sed -n 's/^# Version:[[:space:]]*//p' "$src" 2>/dev/null | head -n1 | tr -d '\r')"
    [[ -n "$ver" ]] && { printf '%s\n' "$ver"; return 0; }
  done
  printf '%s\n' "0"
}

wnmp_version_ge() {
  # true if $1 >= $2 (version sort)
  local a="$1" b="$2"
  [[ -n "$a" && -n "$b" ]] || return 1
  [[ "$(printf '%s\n%s\n' "$a" "$b" | sort -V | tail -n1)" == "$a" ]]
}

wnmp_http_get() {
  local url="$1" out="${2:-}"
  if command -v curl >/dev/null 2>&1; then
    if [[ -n "$out" ]]; then
      curl -fsSL --connect-timeout 10 --max-time 120 -o "$out" "$url"
    else
      curl -fsSL --connect-timeout 10 --max-time 60 "$url"
    fi
  elif command -v wget >/dev/null 2>&1; then
    if [[ -n "$out" ]]; then
      wget -q -O "$out" --timeout=120 "$url"
    else
      wget -q -O - --timeout=60 "$url"
    fi
  else
    return 127
  fi
}

wnmp_self_update() {
  local force=0
  case "${1:-}" in
    force|--force|-f) force=1 ;;
    ""|self|script|wnmp) ;;
    *) echo "Usage: wnmp update [nginx|php|mariadb|force]"; return 1 ;;
  esac

  echo "[update] Checking WNMP script updates..."

  local local_ver remote_ver json="" url="" mirror="" notes="" tmp=""
  local lang="${WNMP_LANG:-en}"
  local ver_url candidate
  local -a ver_urls=(
    "https://www.wnmp.org/version.json"
    "https://wnmp.org/version.json"
  )

  local_ver="$(wnmp_local_version)"
  echo "[update] Local version: ${local_ver}"

  for ver_url in "${ver_urls[@]}"; do
    json="$(wnmp_http_get "$ver_url" 2>/dev/null || true)"
    [[ -n "$json" ]] && break
  done
  if [[ -z "$json" ]]; then
    echo "[update][ERROR] Failed to fetch version.json"
    return 1
  fi

  remote_ver="$(wnmp_json_field "$json" version)"
  if [[ "$lang" == "zh" ]]; then
    notes="$(wnmp_json_field "$json" notes_zh)"
    [[ -z "$notes" ]] && notes="$(wnmp_json_field "$json" notes)"
  else
    notes="$(wnmp_json_field "$json" notes_en)"
    [[ -z "$notes" ]] && notes="$(wnmp_json_field "$json" notes)"
  fi
  if [[ -z "$remote_ver" ]]; then
    echo "[update][ERROR] Invalid version.json (missing version)"
    return 1
  fi
  echo "[update] Remote version: ${remote_ver}"
  if [[ -n "$notes" ]]; then
    echo "[update] Notes: ${notes}"
  fi

  if [[ "$force" -ne 1 ]] && wnmp_version_ge "$local_ver" "$remote_ver"; then
    echo "[update] Already up to date. (${local_ver})"
    echo "[update] Re-run with: wnmp update force"
    return 0
  fi

  if [[ "$lang" == "zh" ]]; then
    url="$(wnmp_json_field "$json" url_zh)"
    mirror="$(wnmp_json_field "$json" mirror_zh)"
  else
    url="$(wnmp_json_field "$json" url_en)"
    mirror="$(wnmp_json_field "$json" mirror_en)"
  fi
  [[ -z "$url" ]] && url="$(wnmp_json_field "$json" url)"
  [[ -z "$mirror" ]] && mirror="$(wnmp_json_field "$json" mirror)"

  tmp="$(mktemp /tmp/wnmp-update.XXXXXX)"

  echo "[update] Downloading WNMP script..."
  local ok=0
  for candidate in "$url" "$mirror"; do
    [[ -n "$candidate" ]] || continue
    echo "[update] URL: $candidate"
    if wnmp_http_get "$candidate" "$tmp"; then
      ok=1
      break
    fi
  done
  if [[ "$ok" -ne 1 ]]; then
    echo "[update][ERROR] Failed to download WNMP script"
    rm -f "$tmp"
    return 1
  fi

  # Some mirrors/web servers return CRLF, which breaks the Linux shebang as bash\r.
  sed -i 's/\r$//' "$tmp" || true

  if ! head -n 1 "$tmp" | grep -Eq 'bash|sh'; then
    echo "[update][ERROR] Downloaded file is not a valid WNMP script"
    rm -f "$tmp"
    return 1
  fi
  if ! grep -qE '^# Version:|^# WNMP|wnmp\.org' "$tmp"; then
    echo "[update][ERROR] Downloaded file is not a valid WNMP script"
    rm -f "$tmp"
    return 1
  fi

  chmod +x "$tmp"
  install -d -m 0755 /usr/local/bin
  install -m 0755 "$tmp" "${TARGET_PATH:-/usr/local/bin/wnmp}"
  echo "[update] Installed to: ${TARGET_PATH:-/usr/local/bin/wnmp}"

  if [[ -n "${SCRIPT_PATH:-}" && "${SCRIPT_PATH}" != "${TARGET_PATH:-/usr/local/bin/wnmp}" && -e "${SCRIPT_PATH}" ]]; then
    if cp -f "$tmp" "$SCRIPT_PATH" 2>/dev/null; then
      chmod +x "$SCRIPT_PATH" || true
      echo "[update] Installed to: ${SCRIPT_PATH}"
    fi
  fi

  local new_ver
  new_ver="$(sed -n 's/^# Version:[[:space:]]*//p' "${TARGET_PATH:-/usr/local/bin/wnmp}" 2>/dev/null | head -n1 | tr -d '\r')"
  echo "[update] WNMP script update completed: ${new_ver:-$remote_ver}"
  rm -f "$tmp"
  return 0
}

wnmp_update() {
  local target="${1:-}"
  case "$target" in
    ""|self|script|wnmp|force|--force|-f)
      wnmp_self_update "$target"
      return $?
      ;;
    nginx|php|mariadb|mroonga) ;;
    *) echo "Usage: wnmp update [nginx|php|mariadb|mroonga|force]"; return 1 ;;
  esac

  trap 'wnmp_update_cleanup_proxy' EXIT
  wnmp_update_prepare_proxy || return 1

  case "$target" in
    nginx) wnmp_update_nginx ;;
    php) wnmp_update_php ;;
    mariadb) wnmp_update_mariadb ;;
    mroonga) wnmp_update_mroonga ;;
  esac
}
cf() {
  set -e

  local OUT="/usr/local/nginx/cloudflare-ips.conf"
  local BIN="/usr/local/bin/wnmp_cf"
  local CRON_MARK="# wnmp:cloudflare-realip"
  local CRON_LINE="17 0 * * * /usr/local/bin/wnmp_cf >/dev/null 2>&1 ${CRON_MARK}"

  echo "[wnmp_cf] Installing/updating ${BIN} ..."

  install -d -m 755 /usr/local/bin /usr/local/nginx
  cat > "${BIN}" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

OUT="/usr/local/nginx/cloudflare-ips.conf"
LOCK="/var/lock/wnmp_cf.lock"

exec 9>"$LOCK"
flock -n 9 || exit 0

TMP="$(mktemp)"
cleanup(){ rm -f "$TMP"; }
trap cleanup EXIT

{
  echo "# Cloudflare IP ranges - auto generated"
  curl -fsSL https://www.cloudflare.com/ips-v4 | sed 's/^/set_real_ip_from /; s/$/;/'
  curl -fsSL https://www.cloudflare.com/ips-v6 | sed 's/^/set_real_ip_from /; s/$/;/'
} > "$TMP"

if ! cmp -s "$TMP" "$OUT"; then
  install -m 644 "$TMP" "$OUT"
  systemctl reload nginx
fi
EOF
  chmod +x "${BIN}"
  echo "[wnmp_cf] Ensuring crontab entry (daily 00:17) ..."
  local tmpcron
  tmpcron="$(mktemp)"

  ( crontab -l 2>/dev/null || true ) \
    | grep -vF "${CRON_MARK}" \
    > "$tmpcron"
  echo "${CRON_LINE}" >> "$tmpcron"
  crontab "$tmpcron"
  rm -f "$tmpcron"

}

wnmp_sslcheck() {
    local ACME_HOME="/root/.acme.sh"
    local SSL_CHECK="$ACME_HOME/sslcheck"
    local CRON_LINE="17 3 * * * $SSL_CHECK >/var/log/sslcheck.log 2>&1"
    local tmp

    echo "[WNMP] sslcheck: begin"

    mkdir -p "$ACME_HOME" || { echo "[WNMP] sslcheck: mkdir failed"; return 1; }


    echo "[WNMP] sslcheck: write $SSL_CHECK"
    {
      printf '#!/bin/bash\n'
      declare -f wnmp_is_ipv4 wnmp_is_public_ipv4 wnmp_cert_covers_ip wnmp_enable_default_ip_https \
        wnmp_install_ip_certificate wnmp_issue_ip_certificate wnmp_cleanup_invalid_acme_records
    } > "$SSL_CHECK" || return 1
    cat >> "$SSL_CHECK" <<'EOF'
set -u

wnmp_cleanup_invalid_acme_records || exit 1

dir_path="/root/.acme.sh"
acme_bin="/root/.acme.sh/acme.sh"

THRESH_IP_DAYS=1
THRESH_DOMAIN_DAYS=2

SSL_BASE="/usr/local/nginx/ssl"
IP_SSL_DIR="$SSL_BASE/default"
FORCE_DOMAIN="${WNMP_SSL_FORCE_DOMAIN:-}"


PREFER_LOCAL_CERT=1


FLAG="/tmp/acme_renew_need_restart_nginx.flag"
rm -f "$FLAG"
force_found=0
renew_failed=0
ACTIVE_IP="$(cat "$dir_path/wnmp-ip" 2>/dev/null || true)"
if ! wnmp_is_public_ipv4 "$ACTIVE_IP"; then
  ACTIVE_IP="$(openssl x509 -in "$IP_SSL_DIR/cert.pem" -noout -ext subjectAltName 2>/dev/null | sed -n 's/.*IP Address:\([0-9.]*\).*/\1/p' | head -n1)"
fi

log() { echo -e "[$(date '+%F %T')] $*"; }

is_ip() { wnmp_is_ipv4 "$1"; }
is_force_target() { [ -n "$FORCE_DOMAIN" ] && [ "$1" = "$FORCE_DOMAIN" ]; }

get_end_time_from_file() {
  local cert_file="$1"
  [ -s "$cert_file" ] || return 1
  openssl x509 -in "$cert_file" -noout -enddate 2>/dev/null | awk -F= '{print $2}'
}


get_end_time_remote() {
  local host="$1"
  local connect_host="$host"
  
  if [ "${PREFER_LOCAL_CERT:-0}" -eq 1 ]; then
    :
  fi

  if is_ip "$host"; then
    timeout 5 bash -c "echo | openssl s_client -connect '$connect_host:443' 2>/dev/null \
      | openssl x509 -noout -enddate 2>/dev/null" | awk -F= '{print $2}'
  else
    timeout 5 bash -c "echo | openssl s_client -servername '$host' -connect '$connect_host:443' 2>/dev/null \
      | openssl x509 -noout -enddate 2>/dev/null" | awk -F= '{print $2}'
  fi
}

days_left_from_endtime() {
  local end_time="$1"
  local end_ts now_ts
  end_ts=$(date -d "$end_time" +%s 2>/dev/null || true)
  [ -z "${end_ts:-}" ] && return 1
  now_ts=$(date -u +%s)
  echo $(( (end_ts - now_ts) / 86400 ))
}

install_cert_to_dir() {
  local domain="$1"
  local ssl_dir="$2"

  mkdir -p "$ssl_dir"

  log "📥 Installing cert to: $ssl_dir"
  if ! "$acme_bin" --install-cert -d "$domain" --ecc \
      --key-file "$ssl_dir/key.pem" --fullchain-file "$ssl_dir/cert.pem" --reloadcmd "true"; then
    log "❌ Install failed: $domain"
    return 1
  fi

  if [ -s "$ssl_dir/key.pem" ] && [ -s "$ssl_dir/cert.pem" ]; then
    touch "$FLAG"
    log "✅ Installed OK: $domain"
    return 0
  fi

  log "❌ Install failed (files missing): $domain"
  return 1
}

log "🔎 Scanning acme.sh ECC dirs under: $dir_path"
found_any=0

while IFS= read -r -d '' full; do
  found_any=1
  dir="$(basename "$full")"
  primary="${dir%_ecc}"
  if [ "$primary" = unknown ]; then
    log "[warn] Ignoring invalid legacy record: $dir (use wnmp ssl force-ip)"
    continue
  fi
  if is_ip "$primary" && wnmp_is_public_ipv4 "$ACTIVE_IP" && [ "$primary" != "$ACTIVE_IP" ]; then
    log "[info] Skipping inactive IP record: $primary (active: $ACTIVE_IP)"
    continue
  fi

  log ""
  log "=============================="
  log "📌 Target: $primary"

  end_time=""

  if [ "${PREFER_LOCAL_CERT:-0}" -eq 1 ]; then

    if is_ip "$primary"; then
      end_time="$(get_end_time_from_file "$IP_SSL_DIR/cert.pem" || true)"
      [ -n "$end_time" ] || log "⚠️ Local cert not found: $IP_SSL_DIR/cert.pem"
    else
      
      end_time="$(get_end_time_from_file "$SSL_BASE/$primary/cert.pem" || true)"
      [ -n "$end_time" ] || log "⚠️ Local cert not found: $SSL_BASE/$primary/cert.pem"
    fi
  fi


  if [ -z "${end_time:-}" ]; then
    end_time="$(get_end_time_remote "$primary" || true)"
    [ -n "$end_time" ] || log "⚠️ Remote probe failed for $primary"
  fi

  if is_ip "$primary" && ! wnmp_cert_covers_ip "$IP_SSL_DIR/cert.pem" "$primary"; then
    end_time=""
  fi

  if [ -z "${end_time:-}" ] && ! is_ip "$primary"; then
    log "⏭️ Skip: cannot get end date for $primary"
    continue
  fi

  left_days="$(days_left_from_endtime "$end_time" || true)"
  if is_ip "$primary" && [ -z "$end_time" ]; then left_days=0; fi
  if [ -z "${left_days:-}" ]; then
    log "⏭️ Skip: cannot parse end date: $end_time"
    continue
  fi

  log "  📅 Expiration Date: $end_time"
  log "  ⏳ Days remaining: $left_days"

  if is_ip "$primary"; then
    if [ "$left_days" -lt "$THRESH_IP_DAYS" ] || is_force_target "$primary"; then
      if is_force_target "$primary"; then
        force_found=1
        log "Force reissue requested: $primary"
      else
        log "🔁 IP cert needs renew (threshold=$THRESH_IP_DAYS)"
      fi
      if ! wnmp_issue_ip_certificate "$primary" 1 1; then
        log "[error] IP certificate reissue/install failed: $primary"
        renew_failed=1
      fi
    fi
  else
    if [ "$left_days" -lt "$THRESH_DOMAIN_DAYS" ] || is_force_target "$primary"; then
      if is_force_target "$primary"; then
        force_found=1
        log "Force reissue requested: $primary"
      else
        log "🔁 Domain cert needs renew (threshold=$THRESH_DOMAIN_DAYS): $primary"
      fi
      # Renew with the saved challenge settings. Recent acme.sh versions migrate unpinned P-256 keys to P-384.
      if "$acme_bin" --renew -d "$primary" --ecc --force; then
        ssl_dir="$SSL_BASE/$primary"
        install_cert_to_dir "$primary" "$ssl_dir" || renew_failed=1
      else
        renew_failed=1
        log "❌ Renew failed: $primary"
      fi
    fi
  fi

done < <(find "$dir_path" -maxdepth 1 -type d -name "*_ecc" -print0)

# Certificates installed by older WNMP versions may not have an acme.sh
# directory. Scan Nginx's deployed certificate directories so they are still
# reported and can be brought back under acme.sh management before expiry.
is_domain_name() {
  local value="$1"
  [[ "$value" =~ ^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$ ]] && \
    [[ "$value" == *.* ]] && [[ "$value" != *..* ]]
}

vhost_metadata_for_domain() {
  local domain="$1"
  local conf result

  [ -d /usr/local/nginx/vhost ] || return 1

  for conf in /usr/local/nginx/vhost/*.conf; do
    [ -f "$conf" ] || continue
    result="$(awk -v wanted="$domain" '
      function reset_block() {
        in_server=1
        depth=0
        root=""
        names=""
      }
      /^[[:space:]]*server[[:space:]]*\{/ { reset_block() }
      in_server {
        if ($1 == "server_name") {
          for (i = 2; i <= NF; i++) {
            name=$i
            gsub(/;/, "", name)
            names=names " " name
          }
        }
        if ($1 == "root" && root == "") {
          root=$2
          sub(/;.*/, "", root)
        }
        opens=gsub(/\{/, "{", $0)
        closes=gsub(/\}/, "}", $0)
        depth += opens - closes
        if (depth <= 0) {
          count=split(names, items, " ")
          found=0
          for (i = 1; i <= count; i++) {
            if (items[i] == wanted) found=1
          }
          if (found && root != "") {
            print root "\t" names
            exit
          }
          in_server=0
        }
      }
    ' "$conf")"
    [ -n "$result" ] && { printf '%s\n' "$result"; return 0; }
  done

  return 1
}

issue_unmanaged_domain() {
  local domain="$1"
  local ssl_dir="$2"
  local force="${3:-0}"
  local metadata webroot server_names name requested
  local -a issue_args

  metadata="$(vhost_metadata_for_domain "$domain" || true)"
  if [ -z "$metadata" ]; then
    log "[error] Cannot issue $domain: no matching vhost with a root directive"
    return 1
  fi

  webroot="${metadata%%$'\t'*}"
  server_names="${metadata#*$'\t'}"
  if [ ! -d "$webroot" ]; then
    log "[error] Cannot issue $domain: webroot does not exist: $webroot"
    return 1
  fi

  issue_args=(--issue --server letsencrypt -d "$domain")
  [ "$force" = "1" ] && issue_args+=(--force)
  requested=" $domain "
  for name in $server_names; do
    if is_domain_name "$name"; then
      case "$requested" in
        *" $name "*) ;;
        *) issue_args+=(-d "$name"); requested+="$name " ;;
      esac
    fi
  done

  log "[issue] Using webroot $webroot: $domain"
  if "$acme_bin" "${issue_args[@]}" --webroot "$webroot" --keylength ec-384; then
    install_cert_to_dir "$domain" "$ssl_dir"
  else
    log "[error] Issue failed: $domain"
    return 1
  fi
}

process_installed_certificate() {
  local cert_file="$1"
  local ssl_dir domain end_time left_days

  ssl_dir="$(dirname "$cert_file")"
  domain="$(basename "$ssl_dir")"

  # The IP/default certificate is handled by the existing acme.sh record.
  [ "$domain" = "default" ] && return 0
  [ -d "$dir_path/${domain}_ecc" ] && return 0

  log ""
  log "=============================="
  log "Installed Nginx cert: $domain"

  end_time="$(get_end_time_from_file "$cert_file" || true)"
  if [ -z "$end_time" ]; then
    log "[warn] Skip: cannot read certificate: $cert_file"
    return 1
  fi

  left_days="$(days_left_from_endtime "$end_time" || true)"
  if [ -z "$left_days" ]; then
    log "[warn] Skip: cannot parse end date: $end_time"
    return 1
  fi

  log "  Expiration Date: $end_time"
  log "  Days remaining: $left_days"

  if [ "$left_days" -lt "$THRESH_DOMAIN_DAYS" ] || is_force_target "$domain"; then
    if is_force_target "$domain"; then
      force_found=1
      log "Force reissue requested: $domain"
      issue_unmanaged_domain "$domain" "$ssl_dir" 1
    else
      log "Unmanaged domain cert needs issue (threshold=$THRESH_DOMAIN_DAYS): $domain"
      issue_unmanaged_domain "$domain" "$ssl_dir"
    fi
  fi
}

log "Scanning deployed Nginx certs under: $SSL_BASE"
while IFS= read -r -d '' cert_file; do
  process_installed_certificate "$cert_file" || renew_failed=1
done < <(find "$SSL_BASE" -mindepth 2 -maxdepth 2 -type f -name cert.pem -print0 2>/dev/null)

if [ -n "$FORCE_DOMAIN" ] && [ "$force_found" -eq 0 ]; then
  log "[warn] Force target not found in managed or deployed certificates: $FORCE_DOMAIN"
fi

if [ "$found_any" -eq 0 ]; then
  log "⚠️ No *_ecc directories found under $dir_path"
fi

if [ -f "$FLAG" ]; then
  log "♻️ Restart nginx due to cert updates..."
  if systemctl restart nginx; then
    log "✅ nginx restarted."
  else
    renew_failed=1
    log "❌ nginx restart failed."
  fi
  rm -f "$FLAG"
else
  log "ℹ️ No cert installed. nginx restart not needed."
fi


exit "$renew_failed"
EOF
    chmod +x "$SSL_CHECK" || { echo "[WNMP] sslcheck: chmod failed"; return 1; }


    echo "[WNMP] sslcheck: read crontab"
    tmp="$(mktemp)" || { echo "[WNMP] sslcheck: mktemp failed"; return 1; }

    if crontab -l >"$tmp" 2>/dev/null; then
        echo "[WNMP] sslcheck: crontab loaded"
    else
        echo "[WNMP] sslcheck: no existing crontab (ok)"
        : > "$tmp"
    fi


    echo "[WNMP] sslcheck: remove acme.sh cron lines"
    {
 
        awk '!($0 ~ /acme\.sh/ && $0 ~ /--cron/)' "$tmp" > "${tmp}.new"
        mv -f "${tmp}.new" "$tmp"
    } || {
        echo "[WNMP] sslcheck: filter cron failed"
        rm -f "$tmp" "${tmp}.new"
        return 1
    }

 
    echo "[WNMP] sslcheck: ensure sslcheck cron line"
    if ! grep -Fq "$SSL_CHECK" "$tmp" 2>/dev/null; then
        echo "$CRON_LINE" >> "$tmp"
        echo "[WNMP] sslcheck: cron line added"
    else
        echo "[WNMP] sslcheck: cron line already exists"
    fi


    echo "[WNMP] sslcheck: install crontab"
    if crontab "$tmp"; then
        echo "[WNMP] sslcheck: crontab installed"
    else
        echo "[WNMP] sslcheck: crontab install failed"
        rm -f "$tmp"
        return 1
    fi

    rm -f "$tmp"

    echo "[WNMP] sslcheck Enabled: Runs once daily"
    return 0
}

wnmp_ssl_force_issue() {
  local domain="${1:-}"
  local SSL_BASE="/usr/local/nginx/ssl"

  [ -d "$SSL_BASE" ] || { echo "[ssl] Nginx SSL directory not found: $SSL_BASE"; return 1; }

  if [ -z "$domain" ]; then
    echo "[ssl] Available deployed domain certificates:"
    while IFS= read -r -d '' cert_file; do
      local cert_dir cert_domain
      cert_dir="$(dirname "$cert_file")"
      cert_domain="$(basename "$cert_dir")"
      [ "$cert_domain" = "default" ] || printf '  %s\n' "$cert_domain"
    done < <(find "$SSL_BASE" -mindepth 2 -maxdepth 2 -type f -name cert.pem -print0 2>/dev/null)

    if [[ -r /dev/tty ]]; then
      read -rp "Domain to force reissue: " domain </dev/tty || true
    else
      read -rp "Domain to force reissue: " domain || true
    fi
  fi

  domain="${domain,,}"
  if ! [[ "$domain" =~ ^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$ && "$domain" == *.* ]]; then
    echo "[ssl] Invalid domain: $domain"
    return 1
  fi
  if [ ! -s "$SSL_BASE/$domain/cert.pem" ]; then
    echo "[ssl] No deployed certificate found for: $domain"
    return 1
  fi

  wnmp_sslcheck || return 1
  WNMP_SSL_FORCE_DOMAIN="$domain" /root/.acme.sh/sslcheck
}

wnmp_ssltest() {
  local dir_path="/root/.acme.sh"
  local SSL_BASE="/usr/local/nginx/ssl"
  local IP_SSL_DIR="$SSL_BASE/default"


  local PREFER_LOCAL_CERT=1

  is_ip() { wnmp_is_ipv4 "$1"; }


  get_end_time_from_file() {
    local cert_file="$1"
    [ -s "$cert_file" ] || return 1
    openssl x509 -in "$cert_file" -noout -enddate 2>/dev/null | awk -F= '{print $2}'
  }


  get_cert_end_time_remote() {
    local host="$1"
    if is_ip "$host"; then
      echo | timeout 5 openssl s_client -connect "$host:443" 2>/dev/null \
        | openssl x509 -noout -enddate 2>/dev/null | awk -F= '{print $2}'
    else
      echo | timeout 5 openssl s_client -servername "$host" -connect "$host:443" 2>/dev/null \
        | openssl x509 -noout -enddate 2>/dev/null | awk -F= '{print $2}'
    fi
  }

  days_left_from_endtime() {
    local end_time="$1"
    local end_ts now_ts
    end_ts=$(date -d "$end_time" +%s 2>/dev/null || true)
    [ -z "${end_ts:-}" ] && return 1
    now_ts=$(date -u +%s)
    echo $(( (end_ts - now_ts) / 86400 ))
  }

  printf "\n%-30s %-10s %-8s %-12s %-24s\n" "DOMAIN / IP" "TYPE" "SRC" "LEFT(days)" "EXPIRE AT"
  printf "%-30s %-10s %-8s %-12s %-24s\n" "------------------------------" "----------" "--------" "------------" "------------------------"

  wnmp_cleanup_invalid_acme_records || return 1
  local ip_record_found=0 active_ip
  active_ip="$(cat "$dir_path/wnmp-ip" 2>/dev/null || true)"
  while IFS= read -r -d '' full; do
    local dir primary end_time left_days type src cert_file
    dir="$(basename "$full")"
    primary="${dir%_ecc}"


    if is_ip "$primary"; then
      if wnmp_is_public_ipv4 "$active_ip" && [ "$primary" != "$active_ip" ]; then continue; fi
      ip_record_found=1
      type="IP(short)"
      cert_file="$IP_SSL_DIR/cert.pem"
    else
      type="ECC"
      cert_file="$SSL_BASE/$primary/cert.pem"
    fi

    end_time=""
    src=""

   
    if [ "$PREFER_LOCAL_CERT" -eq 1 ]; then
      if ! is_ip "$primary" || wnmp_cert_covers_ip "$cert_file" "$primary"; then
        end_time="$(get_end_time_from_file "$cert_file" || true)"
      fi
      if [ -n "${end_time:-}" ]; then
        src="LOCAL"
      fi
    fi

 
    if [ -z "${end_time:-}" ]; then
      end_time="$(get_cert_end_time_remote "$primary" || true)"
      if [ -n "${end_time:-}" ]; then
        src="REMOTE"
      fi
    fi

    if [ -z "${end_time:-}" ]; then
   
      if is_ip "$primary" && [ -s "$cert_file" ] && ! wnmp_cert_covers_ip "$cert_file" "$primary"; then
        printf "%-30s %-10s %-8s %-12s %-24s\n" "$primary" "$type" ERR ERR "local cert IP mismatch"
      elif [ -s "$cert_file" ]; then
        printf "%-30s %-10s %-8s %-12s %-24s\n" "$primary" "$type" "ERR" "ERR" "remote unreachable"
      else
        printf "%-30s %-10s %-8s %-12s %-24s\n" "$primary" "$type" "ERR" "ERR" "no local cert + unreachable"
      fi
      continue
    fi

    left_days="$(days_left_from_endtime "$end_time" || true)"
    if [ -z "${left_days:-}" ]; then
      printf "%-30s %-10s %-8s %-12s %-24s\n" "$primary" "$type" "$src" "ERR" "bad date"
      continue
    fi

    printf "%-30s %-10s %-8s %-12s %-24s\n" "$primary" "$type" "$src" "$left_days" "$end_time"

  done < <(find "$dir_path" -maxdepth 1 -type d -name "*_ecc" -print0)

  # Older installations can have deployed certificates without a matching
  # acme.sh record. Include them in the report exactly once.
  while IFS= read -r -d '' cert_file; do
    local ssl_dir domain end_time left_days
    ssl_dir="$(dirname "$cert_file")"
    domain="$(basename "$ssl_dir")"

    if [ "$domain" = default ]; then
      [ "$ip_record_found" = 0 ] || continue
      domain="$(openssl x509 -in "$cert_file" -noout -ext subjectAltName 2>/dev/null | sed -n 's/.*IP Address:\([0-9.]*\).*/\1/p' | head -n1 || true)"
      domain="${domain:-default(IP)}"
    fi
    [ -d "$dir_path/${domain}_ecc" ] && continue

    end_time="$(get_end_time_from_file "$cert_file" || true)"
    if [ -z "$end_time" ]; then
      printf "%-30s %-10s %-8s %-12s %-24s\n" "$domain" "Nginx" "ERR" "ERR" "bad local cert"
      continue
    fi

    left_days="$(days_left_from_endtime "$end_time" || true)"
    if [ -z "$left_days" ]; then
      printf "%-30s %-10s %-8s %-12s %-24s\n" "$domain" "Nginx" "LOCAL" "ERR" "bad date"
      continue
    fi

    printf "%-30s %-10s %-8s %-12s %-24s\n" "$domain" "Nginx" "LOCAL" "$left_days" "$end_time"
  done < <(find "$SSL_BASE" -mindepth 2 -maxdepth 2 -type f -name cert.pem -print0 2>/dev/null)

  echo
}


if [[ $# -eq 0 ]]; then
  main_menu
fi

for arg in "$@"; do
   case "${arg}" in
     install)
       shift
       if [[ "$#" -gt 1 ]]; then
         echo "[setup] install accepts at most one component: nginx, php, mariadb, or phpmyadmin."
         usage
         exit 1
       fi
       case "${1:-}" in
         ""|all) WNMP_INSTALL_COMPONENT="all" ;;
         nginx|php|mariadb|phpmyadmin) WNMP_INSTALL_COMPONENT="${1}" ;;
         *)
           echo "[setup] Unknown install component: ${1}"
           usage
           exit 1
           ;;
       esac
       break
       ;;
     tool) tool; exit 0 ;;
     vhost) shift; if [[ "${1:-}" == "del" ]]; then vhost_del; else vhost; fi; exit 0 ;;
     -h|--help|help) usage; exit 0 ;;
     restart) restart; exit 0 ;;
     status) status; exit 0 ;;
     mysqlpass) wnmp_change_mysql_password; exit $? ;;
     update) shift; if wnmp_update "${1:-}"; then exit 0; else exit 1; fi ;;
     webdav) shift; if webdav "${1:-}"; then exit 0; else exit 1; fi ;;
     proxy|reverse-proxy)
       shift
       case "${1:-}" in
         "") reverse_proxy_menu; exit 0 ;;
         del|delete) shift; if reverse_proxy_del "${1:-}"; then exit 0; else exit 1; fi ;;
        edit|modify) shift; if reverse_proxy_edit "${1:-}"; then exit 0; else exit 1; fi ;;
        ssl|https|certificate) shift; if reverse_proxy_ssl "${1:-}"; then exit 0; else exit 1; fi ;;
        list|ls) reverse_proxy_list; exit 0 ;;
         add|create) shift; if reverse_proxy "$@"; then exit 0; else exit 1; fi ;;
         *) if reverse_proxy "$@"; then exit 0; else exit 1; fi ;;
       esac
       ;;
     sshkey)
       shift
       case "${1:-}" in
         enable|key) sshkey_enable ;;
         restore|password|password-login) sshkey_restore_password ;;
         *) sshkey ;;
       esac
       exit 0 ;;
     ssl|sslcert|sslmanage)
       shift
       ssl_certificate_command "$@"
       exit $? ;;
     dns|dnsapi)
       shift
       dns_provider_command "${1:-}"
       exit $? ;;
     remove) remove; exit 0 ;;
     renginx) renginx; exit 0 ;;
     rephp) rephp; exit 0 ;;
     remariadb) remariadb; exit 0 ;;
     rephpmyadmin) rephpmyadmin; exit 0 ;;
     fixsshd) fixsshd; exit 0 ;;
     devssl) devssl; exit 0 ;;
     sslcheck) wnmp_sslcheck; exit 0 ;;
     ssltest) wnmp_ssltest; exit 0 ;;
     cf) cf; exit 0 ;;
     fail2ban) configure_fail2ban; exit 0 ;;
     time|timectl)
       shift
       case "${1:-}" in
         "") time_management_menu; exit 0 ;;
         sync) time_sync; exit 0 ;;
         timezone|zone) shift; set_timezone "${1:-}"; exit 0 ;;
         *) echo "[setup] Unknown time command: ${1}"; usage; exit 1 ;;
       esac
       ;;
     "") ;;
     *) echo "[setup] Unknown parameter: ${arg}"; usage; exit 1 ;;
   esac
 done



is_lan
detect_cn_ip || true
aptinit

trap 'disable_proxy' EXIT
enable_proxy

if [[ "${PROXY_MODE:-}" != "DIRECT" ]]; then
  if ! proxy_healthcheck; then
    disable_proxy
  fi
fi







# Keep the PATH helper portable across minimal images where /dev/stdin is not
# a regular file source for `install`, or /etc/profile.d is absent.
mkdir -p /etc/profile.d
cat > /etc/profile.d/wnmp-path.sh <<'EOF'
# WNMP: global PATH for login/interactive shells
export PATH="/usr/local/php/bin:/usr/local/mariadb/bin:${PATH}"
EOF
chmod 0644 /etc/profile.d/wnmp-path.sh

if ! grep -q 'wnmp-path.sh' /etc/bash.bashrc 2>/dev/null; then
  printf '\n# WNMP PATH for interactive shells\n[ -f /etc/profile.d/wnmp-path.sh ] && . /etc/profile.d/wnmp-path.sh\n' >> /etc/bash.bashrc
fi

export PATH="/usr/local/php/bin:/usr/local/mariadb/bin:${PATH}"
hash -r

echo -e "${GREEN}PATH Written /etc/profile.d/wnmp-path.sh，and inject /etc/bash.bashrc；The current session is now active.${NC}"
echo -e "${GREEN}php Path:$(command -v php || echo 'Not found')${NC}"

PHP="/usr/local/php/bin/php"
PHPIZE="/usr/local/php/bin/phpize"
PHPCONFIG="/usr/local/php/bin/php-config"

if [[ "$WNMP_INSTALL_COMPONENT" == "phpmyadmin" ]]; then
  wnmp_prompt_phpmyadmin_password || exit 1
  wnmp_install_phpmyadmin || exit 1
  exit 0
fi


if [ -f /root/.pearrc ] || [ -f /usr/local/php/etc/pear.conf ]; then
  echo -e "${RED}Detected old PEAR configuration files; automatically deleted to avoid conflicts. PEAR/PECL Report an error...${NC}"
  rm -f /root/.pearrc /usr/local/php/etc/pear.conf
fi




if swapon --noheadings --show=NAME | grep -q .; then
  log "Existing swap detected. Disabling all..."
  swapoff -a || true
  if [ -f /swapfile ]; then
    rm -f /swapfile
    log "Old /swapfile removed."
  fi
fi
log "Creating /swapfile (1G)..."
if command -v fallocate >/dev/null 2>&1; then
  fallocate -l 1G /swapfile || {
    log "fallocate failed, fallback to dd..."
    dd if=/dev/zero of=/swapfile bs=1M count=1024 status=progress
  }
else
  dd if=/dev/zero of=/swapfile bs=1M count=1024 status=progress
fi
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
log "Swap activated."
sed -i '/\/swapfile[[:space:]]\+none[[:space:]]\+swap/d' /etc/fstab
echo '/swapfile none swap sw 0 0' >> /etc/fstab
echo 'vm.swappiness=60' > /etc/sysctl.d/99-swap.conf
sysctl -p /etc/sysctl.d/99-swap.conf || true
log "Current swap status:"; swapon --show || true; free -h || true


php_version='0'
mariadbselcect=''
mariadb_version='0'
phpmyadmin_install='n'

# Component mode is selected by the interactive submenu or `wnmp install <component>`.
if [[ "$WNMP_INSTALL_COMPONENT" == "all" || "$WNMP_INSTALL_COMPONENT" == "php" ]]; then
  echo "Please select a PHP version.:"
  select phpselcect in "Do not install PHP" "php8.2" "php8.3" "php8.4" "php8.5" "php8.6 (lowphp)" ; do
    case $phpselcect in
      "Do not install PHP") php_version='0'; break ;;
      "php8.2") php_version='8.2.37'; break ;;
      "php8.3") php_version='8.3.38'; break ;;
      "php8.4") php_version='8.4.29'; break ;;
      "php8.5") php_version='8.5.14'; break ;;
      "php8.6 (lowphp)") php_version='8.6.1'; break ;;
      *) echo "Invalid option $REPLY";;
    esac
  done
fi

if [[ "$WNMP_INSTALL_COMPONENT" == "all" || "$WNMP_INSTALL_COMPONENT" == "mariadb" ]]; then
  wnmp_choose_mariadb_version install || exit 1
fi

if [[ "$WNMP_INSTALL_COMPONENT" == "all" ]]; then
  read -rp "Install phpMyAdmin? (y/n): " phpmyadmin_install
elif [[ "$WNMP_INSTALL_COMPONENT" == "phpmyadmin" ]]; then
  phpmyadmin_install='y'
fi
if [[ "$phpmyadmin_install" =~ ^([Yy]|[Yy][Ee][Ss])$ ]]; then
  wnmp_prompt_phpmyadmin_password || exit 1
fi

choosenginx='n'
if [[ "$WNMP_INSTALL_COMPONENT" == "all" ]]; then
  read -rp "Is NGINX installed?(y/n): " choosenginx
elif [[ "$WNMP_INSTALL_COMPONENT" == "nginx" ]]; then
  choosenginx='y'
fi


IP_CERT_REQUESTED=0
IP_CERT_ISSUED=0
if [[ "$choosenginx" =~ ^([Yy]|[Yy][Ee][Ss])$ ]]; then
  if wnmp_select_public_ipv4; then
    IP_CERT_REQUESTED=1
  fi
fi

apt --fix-broken install -y
apt autoremove -y
apt update
apt install -y libtool automake make gcc net-tools libc-ares-dev apache2-utils git liblzma-dev libedit-dev libncurses5-dev libnuma-dev libaio-dev libsnappy-dev libicu-dev liblz4-dev screen build-essential liburing-dev liburing2 \
  libzstd-dev wget curl m4 autoconf re2c pkg-config libxml2-dev libsodium-dev libcurl4-openssl-dev \
  libbz2-dev openssl libssl-dev libtidy-dev libxslt1-dev libsqlite3-dev zlib1g-dev \
  libpng-dev libjpeg-dev libwebp-dev libonig-dev libzip-dev libpcre2-8-0 libpcre2-dev \
  cmake ninja-build bison libncurses-dev libfreetype-dev unzip
  
git config --global http.version HTTP/1.1 || true
export CURL_HTTP_VERSION=1.1
export CURL_RETRY=20
export CURL_RETRY_DELAY=2

ensure_group www
ensure_user  www www

if [ "$php_version" != "0" ]; then
  if [[ "$php_version" != 8.6.* ]]; then
    wnmp_ensure_liburing || exit 1
  fi
  cd "$WNMPDIR"
  purge_php || true
  php_tar="php-${php_version}.tar.gz"
  php_dir="php-$php_version"
  
  if [ ! -f "$php_tar" ]; then
    rm -rf "$php_dir"
    php_url="https://www.php.net/distributions/$php_tar"
    download_with_mirrors "$php_url" "$WNMPDIR/$php_tar"
    
  fi
  tar zxvf "$php_tar"
  cd "$php_dir"
  make distclean || true

PREFIX="/usr/local/php"
PHP_ETC="${PREFIX}/etc"
PHP_CONF_D="${PREFIX}/conf.d"
FPM_USER="www"
FPM_GROUP="www"
CONFIGURE_OPTS=(
  "--prefix=${PREFIX}"
  "--with-config-file-path=${PHP_ETC}"
  "--with-config-file-scan-dir=${PHP_CONF_D}"
  "--with-pear"
  "--enable-fileinfo"
  "--with-sodium"
  "--enable-soap"
  "--enable-phar"
  "--disable-zts" 
  "--disable-rpath"
  "--enable-exif"
  "--enable-intl"
  "--enable-fpm"
  "--with-fpm-user=${FPM_USER}"
  "--with-fpm-group=${FPM_GROUP}"
  "--enable-mysqlnd"
  "--with-mysqli=mysqlnd"
  "--with-pdo-mysql=mysqlnd"
  "--with-jpeg"
  "--with-freetype"
  "--with-webp"
  "--enable-gd"
  "--with-zlib"
  "--enable-xml"
  "--enable-pcntl"
  "--enable-posix"
  "--enable-bcmath"
  "--with-curl"
  "--enable-mbregex"
  "--enable-mbstring"
  "--with-openssl"
  "--with-mhash"
  "--enable-sockets"
  "--with-zip"
)

if [[  "$php_version" =~ ^8\.2\. ]]; then
 CONFIGURE_OPTS+=("--enable-opcache")
fi
./configure "${CONFIGURE_OPTS[@]}"

  make -j${JOBS}
  make install

  find /usr/local/php -type f -name "*.so" -exec strip --strip-unneeded {} + 2>/dev/null || true
  strip /usr/local/php/bin/php 2>/dev/null || true
  strip /usr/local/php/sbin/php-fpm 2>/dev/null || true

  cat <<'EOF' > /etc/systemd/system/php-fpm.service
[Unit]
Description=The PHP FastCGI Process Manager
After=network.target

[Service]
Type=simple
PIDFile=/usr/local/php/var/run/php-fpm.pid
ExecStart=/usr/local/php/sbin/php-fpm --nodaemonize --fpm-config /usr/local/php/etc/php-fpm.conf
ExecReload=/bin/kill -USR2 $MAINPID
ExecStop=/bin/kill -s QUIT $MAINPID
PrivateTmp=false

[Install]
WantedBy=multi-user.target
EOF

  systemctl daemon-reload

  cat <<'EOF' > /usr/local/php/etc/php-fpm.conf
[global]
pid = /usr/local/php/var/run/php-fpm.pid
error_log = /usr/local/php/var/log/php-fpm.log
log_level = notice

[www]
php_admin_value[memory_limit] = -1
php_admin_value[post_max_size] = 32M
listen = /tmp/php-cgi.sock
listen.backlog = -1
listen.allowed_clients = 127.0.0.1
listen.owner = www
listen.group = www
listen.mode = 0666
user = www
group = www
pm = dynamic
pm.max_children = 5
pm.start_servers = 2
pm.min_spare_servers = 1
pm.max_spare_servers = 3
pm.max_requests = 1024
pm.process_idle_timeout = 10s
request_terminate_timeout = 0
request_slowlog_timeout = 5s
slowlog = /usr/local/php/var/log/slow.log
EOF

  if [[ "$php_version" =~ ^8\.[56]\. ]]; then
    printf '%s\n' 'php_admin_value[fatal_error_backtraces] = 0' >> /usr/local/php/etc/php-fpm.conf
  fi

php_version="${php_version:-$("$PHP" -r 'echo PHP_VERSION;')}"

if [[  "$php_version" =~ ^8\.[56]\. ]]; then
  cat <<'EOF' > /usr/local/php/etc/php.ini
extension=swoole.so
extension=inotify.so
extension=redis.so
extension=apcu.so
[PHP]
fatal_error_backtraces = 0
engine = On
short_open_tag = Off
precision = 14
output_buffering = 4096
zlib.output_compression = Off
implicit_flush = Off
serialize_precision = -1
zend.enable_gc = On
zend.exception_ignore_args = On
zend.exception_string_param_max_len = 0
expose_php = On
max_execution_time = 300
memory_limit = -1
error_reporting = E_ALL & ~E_DEPRECATED
display_errors = Off
display_startup_errors = Off
log_errors = On
variables_order = "GPCS"
request_order = "GP"
file_uploads = On
upload_max_filesize = 16M
post_max_size = 32M
max_file_uploads = 100
max_input_time = 0
upload_tmp_dir = /data/php_upload_tmp
allow_url_fopen = Off
allow_url_include = Off
default_socket_timeout = 60


[Pdo_mysql]
pdo_mysql.default_socket=/run/mariadb/mariadb.sock

[MySQLi]
mysqli.default_socket = /run/mariadb/mariadb.sock

[Session]
session.save_handler = files
session.save_path = "/tmp"
session.use_strict_mode = 1
session.upload_progress.enabled = 0
session.use_only_cookies = 1
session.cookie_httponly = 1
session.cookie_secure = 1
session.cookie_samesite = Lax
session.gc_maxlifetime = 1440

[opcache]
opcache.enable=1
opcache.enable_cli=1
opcache.memory_consumption=256
opcache.interned_strings_buffer=16
opcache.max_accelerated_files=100000

opcache.validate_timestamps=1
opcache.revalidate_freq=0

opcache.save_comments=1
opcache.enable_file_override=0

opcache.jit=off
opcache.jit_buffer_size=0


[apcu]
apc.enabled=1
apc.shm_size=128M
apc.entries_hint=262144
apc.ttl=0
apc.gc_ttl=3600
apc.enable_cli=1
EOF

else
    cat <<'EOF' > /usr/local/php/etc/php.ini
extension=swoole.so
extension=inotify.so
extension=redis.so
extension=apcu.so
zend_extension=opcache
[PHP]
engine = On
short_open_tag = Off
precision = 14
output_buffering = 4096
zlib.output_compression = Off
implicit_flush = Off
serialize_precision = -1
zend.enable_gc = On
zend.exception_ignore_args = On
zend.exception_string_param_max_len = 0
expose_php = On
max_execution_time = 300
memory_limit = -1
error_reporting = E_ALL & ~E_DEPRECATED
display_errors = Off
display_startup_errors = Off
log_errors = On
variables_order = "GPCS"
request_order = "GP"
file_uploads = On
upload_max_filesize = 16M
post_max_size = 32M
max_file_uploads = 100
max_input_time = 0
upload_tmp_dir = /data/php_upload_tmp
allow_url_fopen = Off
allow_url_include = Off
default_socket_timeout = 60

[Pdo_mysql]
pdo_mysql.default_socket=/run/mariadb/mariadb.sock

[MySQLi]
mysqli.default_socket = /run/mariadb/mariadb.sock

[Session]
session.save_handler = files
session.save_path = "/tmp"
session.use_strict_mode = 1
session.upload_progress.enabled = 0
session.use_only_cookies = 1
session.cookie_httponly = 1
session.cookie_secure = 1
session.cookie_samesite = Lax
session.gc_maxlifetime = 1440

[opcache]
opcache.enable=1
opcache.enable_cli=1
opcache.memory_consumption=256
opcache.interned_strings_buffer=16
opcache.max_accelerated_files=100000

opcache.validate_timestamps=1
opcache.revalidate_freq=0

opcache.save_comments=1
opcache.enable_file_override=0

opcache.jit=off
opcache.jit_buffer_size=0


[apcu]
apc.enabled=1
apc.shm_size=128M
apc.entries_hint=262144
apc.ttl=0
apc.gc_ttl=3600
apc.enable_cli=1
EOF
fi

  wnmp_restore_php_ini_backup "$(wnmp_resolve_php_ini_backup)" "[install]" || exit 1
  if ! wnmp_secure_php_config "$php_version"; then
    echo "[install][ERROR] Failed to apply PHP security settings."
    exit 1
  fi

  if [[ "$php_version" != 8.6.* ]]; then
    systemctl enable php-fpm
    systemctl start php-fpm
  fi

  cd "$WNMPDIR"

  wnmp_install_pie || exit 1


if [[ "$php_version" != 8.6.* ]]; then
  rm -rf swoole-src
  if [[ "$php_version" =~ ^8\.5\. ]]; then
    if [ ! -f ""$WNMPDIR"/swoole.tar.gz" ]; then

       download_with_mirrors "https://github.com/swoole/swoole-src/archive/master.tar.gz" "$WNMPDIR/swoole.tar.gz"
    fi
  else
    if [ ! -f ""$WNMPDIR"/swoole.tar.gz" ]; then
      download_with_mirrors "https://github.com/swoole/swoole-src/archive/refs/tags/v6.1.4.tar.gz" "$WNMPDIR/swoole.tar.gz"

    fi

  fi

    tar zxvf ./swoole.tar.gz && \
    mv swoole-src* swoole-src && \
    cd swoole-src && \
    phpize && \
    ./configure --with-php-config=/usr/local/php/bin/php-config \
    --enable-openssl  --enable-mysqlnd --enable-swoole-curl --enable-cares --enable-iouring --enable-zstd && \
    make && make install
else
  echo "[swoole] PHP 8.6: no compatible Swoole build was found; skipping Swoole."
fi

  if [[ "$php_version" == 8.6.* ]]; then
    wnmp_install_php86_extensions || exit 1
    systemctl enable php-fpm
    if ! systemctl restart php-fpm || ! systemctl is-active --quiet php-fpm; then
      echo "[install][ERROR] PHP-FPM restart failed after installing PHP 8.6 extensions."
      exit 1
    fi
  else
    /usr/local/php/bin/pie install phpredis/phpredis
    /usr/local/php/bin/pie install arnaud-lb/inotify
    /usr/local/php/bin/pie install apcu/apcu
  fi

else
  echo 'Do not install PHP'
fi


case "$choosenginx" in
  y|Y|yes|YES|Yes)
    if [[ "$phpmyadmin_install" =~ ^([Yy]|[Yy][Ee][Ss])$ ]] || wnmp_phpmyadmin_installed; then
      wnmp_ensure_nginx_auth_password || exit 1
    else
      mkdir -p /home/passwd
      touch /home/passwd/.default
      chown www:www /home/passwd/.default 2>/dev/null || true
      chmod 640 /home/passwd/.default
    fi
    purge_nginx || true
    cd "$WNMPDIR"
    apt-get install -y cron curl socat tar
    systemctl enable --now cron
    download_with_mirrors "https://get.acme.sh" "$WNMPDIR/acme.sh.install"   
    sh acme.sh.install email=1@gmail.com    
    ln -sf /root/.acme.sh/acme.sh /usr/local/bin/acme.sh   

    bash /root/.acme.sh/acme.sh --set-default-ca --server letsencrypt
    if [ ! -s /root/.acme.sh/ca/acme-v02.api.letsencrypt.org/account.key ]; then
      /root/.acme.sh/acme.sh --register-account -m 1@gmail.com --server letsencrypt --accountkeylength ec-384
    fi


    # Issuance success, not the local interface address, selects the HTTPS template.
    IS_LAN=1
    if [ "$IP_CERT_REQUESTED" = 1 ]; then
      if wnmp_issue_ip_certificate "$PUBLIC_IP"; then
        IP_CERT_ISSUED=1
      fi
    fi

    mkdir -p /home/wwwroot/default
    wnmp_prepare_auth_log || exit 1
    mkdir -p /home/wwwlogs
    chown -R www:www /home/wwwroot
    chown -R www:www /home/wwwlogs

    

    nginx_version="1.31.11"
    nginx_tar="nginx-${nginx_version}.tar.gz"
    if [ ! -f "$WNMPDIR/$nginx_tar" ]; then
      rm -rf nginx
      download_with_mirrors "https://nginx.org/download/$nginx_tar" "$WNMPDIR/$nginx_tar"
      mkdir -p tmp && tar zxf "$nginx_tar" -C tmp && mv tmp/* nginx && rm -rf tmp
      
      cd nginx
      git --version >/dev/null || { log "git missing"; exit 1; }
      git_clone_wnmp https://github.com/arut/nginx-dav-ext-module.git
     
      
    else
      rm -rf nginx
      mkdir -p tmp && tar zxf "$nginx_tar" -C tmp && mv tmp/* nginx && rm -rf tmp
      cd nginx
      git --version >/dev/null || { log "git missing"; exit 1; }
      rm -rf nginx-dav-ext-module
      git_clone_wnmp https://github.com/arut/nginx-dav-ext-module.git
    fi
    make clean || true
   
    ./configure \
      --prefix=/usr/local/nginx \
      --user=www \
      --group=www \
      --sbin-path=/usr/local/nginx/sbin/nginx \
      --conf-path=/usr/local/nginx/nginx.conf \
      --error-log-path=/usr/local/nginx/error.log \
      --http-log-path=/usr/local/nginx/access.log \
      --pid-path=/usr/local/nginx/nginx.pid \
      --lock-path=/usr/local/nginx/nginx.lock \
      --http-client-body-temp-path=/usr/local/nginx/client_temp \
      --http-proxy-temp-path=/usr/local/nginx/proxy_temp \
      --http-fastcgi-temp-path=/usr/local/nginx/fastcgi_temp \
      --http-uwsgi-temp-path=/usr/local/nginx/uwsgi_temp \
      --http-scgi-temp-path=/usr/local/nginx/scgi_temp \
      --with-file-aio \
      --with-threads \
      --with-http_addition_module \
      --with-http_auth_request_module \
      --with-http_dav_module \
      --with-http_gunzip_module \
      --with-http_gzip_static_module \
      --with-http_realip_module \
      --with-http_secure_link_module \
      --with-http_slice_module \
      --with-http_ssl_module \
      --with-http_stub_status_module \
      --with-http_sub_module \
      --with-http_v2_module \
      --with-http_v3_module \
      --with-stream \
      --with-stream_realip_module \
      --with-stream_ssl_module \
      --with-stream_ssl_preread_module \
      --with-pcre-jit \
      --with-http_mp4_module \
      --with-cc-opt="-O2 -pipe -fstack-protector-strong -fPIC -Wformat -Werror=format-security" \
      --with-ld-opt="-Wl,-z,relro -Wl,-z,now -Wl,--as-needed" \
      --add-module=./nginx-dav-ext-module

    make -j${JOBS}
    make install
    strip /usr/local/nginx/sbin/nginx || true

    cat <<'EOF' > /etc/systemd/system/nginx.service
[Unit]
Description=nginx
After=network.target

[Service]
Type=forking
ExecStart=/usr/local/nginx/sbin/nginx
ExecReload=/usr/local/nginx/sbin/nginx -s reload
ExecStop=/usr/local/nginx/sbin/nginx -s quit
PrivateTmp=false
LimitNOFILE=1000000
[Install]
WantedBy=multi-user.target
EOF

    mkdir -p /usr/local/nginx/rewrite /usr/local/nginx/ssl/default /usr/local/nginx/vhost

cat <<'EOF' >  /usr/local/nginx/cloudflare-ips.conf
# Cloudflare IP ranges - auto generated
set_real_ip_from 173.245.48.0/20;
set_real_ip_from 103.21.244.0/22;
set_real_ip_from 103.22.200.0/22;
set_real_ip_from 103.31.4.0/22;
set_real_ip_from 141.101.64.0/18;
set_real_ip_from 108.162.192.0/18;
set_real_ip_from 190.93.240.0/20;
set_real_ip_from 188.114.96.0/20;
set_real_ip_from 197.234.240.0/22;
set_real_ip_from 198.41.128.0/17;
set_real_ip_from 162.158.0.0/15;
set_real_ip_from 104.16.0.0/13;
set_real_ip_from 104.24.0.0/14;
set_real_ip_from 172.64.0.0/13;
set_real_ip_from 131.0.72.0/22;set_real_ip_from 2400:cb00::/32;
set_real_ip_from 2606:4700::/32;
set_real_ip_from 2803:f800::/32;
set_real_ip_from 2405:b500::/32;
set_real_ip_from 2405:8100::/32;
set_real_ip_from 2a06:98c0::/29;
set_real_ip_from 2c0f:f248::/32;
EOF

cat <<'EOF' >  /usr/local/nginx/block.conf
if ($request_uri ~ "^//+") { return 444; }
location ~* /(xmlrpc.php|wlwmanifest.xml)$ { access_log off; return 444; }
location ~* ^/.(git|svn|hg|bzr)(/|$) {access_log off; return 444; }
location ~* ^/.DS_Store$ {access_log off; return 444; }
location ~* ^/.(env|env..*|htaccess|htpasswd)$ {access_log off; return 444; }
location ~* ^/(composer.(json|lock)|package(-lock)?.json|yarn.lock|pnpm-lock.yaml)$ {access_log off; return 444; }
location ~* .(bak|old|orig|save|swp|swo|tmp|temp)$ {access_log off; return 444; }
location ~* .(sql|sqlite|dump)$ {access_log off; return 444; }
location ~* ^/(backup|backups|bak|dump|dumps|sql|db|database)(/|$) {access_log off; return 444; }
location ~* ^/vendor/phpunit/ {access_log off; return 444; }
location ~* ^/phpunit(.xml|.xml.dist)?$ {access_log off; return 444; }
location ~* ^/storage/ {access_log off; return 444; }
location ~* ^/public/storage/ {access_log off; return 444; }
location ~* ^/runtime/ {access_log off; return 444; }
location ~* ^/bootstrap/cache/ {access_log off; return 444; }
location ~* ^/(shell|cmd|webshell|wso|b374k|c99|r57).php$ {access_log off; return 444; }
location ~* ^/(tinyfilemanager|filemanager|elfinder)(/|$) {access_log off; return 444; }
location ~* ^/(crossdomain.xml|clientaccesspolicy.xml)$ {access_log off; return 444; }
location ~* %2e%2e%2f { access_log off; return 444; }
EOF

cat <<'EOF' >  /usr/local/nginx/download.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover" />
  <title>Download</title>
  <meta name="color-scheme" content="light dark">
  <style>
    :root{
      --bg: #0b1220;
      --card:#0f1a2e;
      --card2:#0c1527;
      --text:#e6eefc;
      --muted:#9bb0d1;
      --line: rgba(255,255,255,.08);
      --accent:#4da3ff;
      --good:#34d399;
      --warn:#fbbf24;
      --shadow: 0 12px 30px rgba(0,0,0,.35);
      --radius:18px;
    }
    @media (prefers-color-scheme: light){
      :root{
        --bg:#f6f8fc;
        --card:#ffffff;
        --card2:#f7f9ff;
        --text:#0f172a;
        --muted:#64748b;
        --line: rgba(15,23,42,.10);
        --accent:#2563eb;
        --shadow: 0 12px 30px rgba(15,23,42,.10);
      }
    }
    *{box-sizing:border-box}
    body{
      margin:0;
      font-family: ui-sans-serif,system-ui,-apple-system,Segoe UI,Roboto,Helvetica,Arial,"Apple Color Emoji","Segoe UI Emoji";
      background: radial-gradient(900px 600px at 10% 0%, rgba(77,163,255,.18), transparent 60%),
                  radial-gradient(900px 600px at 100% 20%, rgba(52,211,153,.14), transparent 55%),
                  var(--bg);
      background-repeat: no-repeat;
      color: var(--text);
    }
    a{color:inherit;text-decoration:none}
    .wrap{max-width:1100px;margin:0 auto;padding:24px 16px 44px}
    .topbar{
      display:flex;gap:12px;align-items:center;justify-content:space-between;
      padding:14px 16px;border:1px solid var(--line);
      border-radius: var(--radius);
      background: color-mix(in oklab, var(--card) 92%, transparent);
      box-shadow: var(--shadow);
      backdrop-filter: blur(10px);
    }
    .brand{display:flex;gap:10px;align-items:center;min-width:0}
    .logo{
      width:38px;height:38px;border-radius:14px;
      background: linear-gradient(135deg, rgba(77,163,255,.95), rgba(52,211,153,.85));
      box-shadow: 0 10px 22px rgba(77,163,255,.18);
      position:relative;flex:0 0 auto;
    }
    .logo:after{
      content:"";position:absolute;inset:9px;border-radius:10px;
      background: rgba(255,255,255,.18);
      border:1px solid rgba(255,255,255,.18);
    }
    .title{display:flex;flex-direction:column;min-width:0}
    .title b{font-size:14px;letter-spacing:.2px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
    .title span{font-size:12px;color:var(--muted);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
    .actions{display:flex;gap:10px;align-items:center;flex:0 0 auto}
    .btn{
      border:1px solid var(--line);
      background: color-mix(in oklab, var(--card2) 85%, transparent);
      color: var(--text);
      padding:10px 12px;border-radius:14px;
      font-size:13px;cursor:pointer;
      display:inline-flex;gap:8px;align-items:center;
      transition: transform .12s ease, border-color .12s ease;
      user-select:none;
    }
    .btn:hover{transform: translateY(-1px); border-color: color-mix(in oklab, var(--accent) 50%, var(--line))}
    .btn:active{transform: translateY(0)}
    .btn .dot{
      width:8px;height:8px;border-radius:99px;background: var(--accent);
      box-shadow: 0 0 0 5px color-mix(in oklab, var(--accent) 20%, transparent);
    }
    .grid{display:grid;grid-template-columns: 1fr;gap:14px;}
    .panel{
      border:1px solid var(--line);
      border-radius: var(--radius);
      background: color-mix(in oklab, var(--card) 92%, transparent);
      box-shadow: var(--shadow);
      overflow:hidden;
    }
    .panel-hd{
      padding:14px 16px;display:flex;gap:12px;align-items:center;justify-content:space-between;
      border-bottom:1px solid var(--line);
    }
    .crumbs{display:flex;gap:8px;align-items:center;min-width:0;flex-wrap:wrap}
    .crumb{
      display:inline-flex;gap:6px;align-items:center;
      padding:8px 10px;border-radius:12px;
      border:1px solid var(--line);
      background: color-mix(in oklab, var(--card2) 86%, transparent);
      font-size:13px;max-width:100%;
    }
    .crumb:hover{border-color: color-mix(in oklab, var(--accent) 45%, var(--line))}
    .crumb .sep{opacity:.55}
    .search{
      display:flex;align-items:center;gap:10px;
      padding:10px 12px;border-radius:14px;
      border:1px solid var(--line);
      background: color-mix(in oklab, var(--card2) 86%, transparent);
      min-width:260px;max-width:420px;width:40%;
    }
    .search input{
      width:100%;border:none;outline:none;
      background:transparent;color:var(--text);font-size:13px;
    }
    .search input::placeholder{color: color-mix(in oklab, var(--muted) 90%, transparent)}
    .table{width:100%;border-collapse:collapse}
    .table th,.table td{
      padding:12px 14px;border-bottom:1px solid var(--line);
      text-align:left;font-size:13px;
    }
    .table th{color:var(--muted);font-weight:600}
    .row{
      display:flex;align-items:center;gap:12px;min-width:0;
    }
    .icon{
      width:36px;height:36px;border-radius:14px;
      display:grid;place-items:center;
      border:1px solid var(--line);
      background: color-mix(in oklab, var(--card2) 88%, transparent);
      flex:0 0 auto;
    }
    .name{min-width:0; max-width: 70dvw}
    .name b{display:block;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
    .name span{display:block;font-size:12px;color:var(--muted);margin-top:2px}
    .op{
      padding:8px 10px;border-radius:12px;border:1px solid var(--line);
      background: color-mix(in oklab, var(--card2) 88%, transparent);
      cursor:pointer;font-size:12px;color:var(--text);
    }
    .op:hover{border-color: color-mix(in oklab, var(--accent) 45%, var(--line))}
   
    .muted{color:var(--muted)}
    .muted.last{display: flex; justify-content: space-between; align-items: center;}
    .empty{padding:22px 16px;color:var(--muted);text-align:center}
    .toast{
      position:fixed;left:50%;bottom:18px;transform:translateX(-50%);
      background: color-mix(in oklab, var(--card) 92%, transparent);
      border:1px solid var(--line);
      box-shadow: var(--shadow);
      padding:10px 12px;border-radius:14px;
      font-size:13px;display:none;gap:8px;align-items:center;
      backdrop-filter: blur(10px);
    }
    .toast.show{display:inline-flex}
    .toast .dot{width:8px;height:8px;border-radius:99px;background:var(--good)}
    .copyright{display: flex; justify-content: center; color: #555; line-height: 1.5; font-size: 12px; margin: 5px 0}
    @media (max-width:720px){
      .wrap{padding:10px 5px}
      .table th{display: none}
      .table tr{display: block; margin: 10px 0; padding: 0 10px}
      .table td{

        display: flex;
        padding:5px 0;
        line-height: 1.5;
        justify-content: space-between;
        align-items: center;
      }
      .table td:first-child:before{display: block; content: 'Name'}
      .table td:nth-child(2):before{display: block; content: 'Size'}
      .table td:last-child:before{display: block; content: 'Modified on'}
      .search{min-width:0;width:100%;max-width:none}
      .panel-hd{flex-direction:column;align-items:stretch}
      .actions{display:none}
      
    }
  </style>
</head>
<body>
  <div class="wrap">
    <div class="topbar">
      <div class="brand">
        <div class="logo" aria-hidden="true"></div>
        <div class="title">
          <b id="pageTitle">Downloads</b>
          <span id="pageSub">/</span>
        </div>
      </div>
      <div class="actions">
        <button class="btn" id="btnReload"><span class="dot"></span>Refresh</button>
        <button class="btn" id="btnCopyPath">Copy the current path</button>
      </div>
    </div>
    <div class="copyright"><small>This server is operated by <a href="https://wnmp.org" target="_blank" rel="noopener">wnmp.org</a> One-Click Package Build </small></div>
    <div class="grid">
      <div class="panel">
        <div class="panel-hd">
          <div class="crumbs" id="crumbs"></div>
          <div class="search">
            <span class="muted">🔎</span>
            <input id="q" placeholder="Search for filenames… (Supports fuzzy matching)" />
          </div>
        </div>

        <table class="table">
          <thead>
            <tr>
              <th style="width:58%">Name</th>
              <th>Size</th>
              <th>Modified on</th>
              
            </tr>
          </thead>
          <tbody id="tbody">
            <tr><td colspan="3" class="empty">Loading...</td></tr>
          </tbody>
        </table>
      </div>
    </div>
  </div>

  <div class="toast" id="toast"><span class="dot"></span><span id="toastText">Copied</span></div>

<script>
(() => {
  const $ = (s) => document.querySelector(s);

  const tbody = $("#tbody");
  const crumbs = $("#crumbs");
  const q = $("#q");
  const pageSub = $("#pageSub");
  const pageTitle = $("#pageTitle");
  const toast = $("#toast");
  const toastText = $("#toastText");

  function showToast(msg){
    toastText.textContent = msg;
    toast.classList.add("show");
    clearTimeout(showToast._t);
    showToast._t = setTimeout(() => toast.classList.remove("show"), 1400);
  }

  function fmtSize(n){
    if (n == null || n === "") return "-";
    const x = Number(n);
    if (!isFinite(x)) return "-";
    const u = ["B","KB","MB","GB","TB"];
    let i=0, v=x;
    while (v>=1024 && i<u.length-1){ v/=1024; i++; }
    return (i===0 ? v.toFixed(0) : v.toFixed(2).replace(/\.00$/,"")) + " " + u[i];
  }

  function esc(s){
    return String(s).replace(/[&<>"']/g, m => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[m]));
  }

  function currentDirPath(){

    let p = decodeURIComponent(location.pathname || "/");
    if (!p.endsWith("/")) {

      p = p.substring(0, p.lastIndexOf("/") + 1) || "/";
    }
    return p;
  }

  function buildCrumbs(p){
    crumbs.innerHTML = "";
    const parts = p.split("/").filter(Boolean);
    const items = [{name:"root", path:"/"}];
    let acc = "/";
    for (const seg of parts){
      acc += seg + "/";
      items.push({name: seg, path: acc});
    }
    items.forEach((it, idx) => {
      const a = document.createElement("a");
      a.className = "crumb";
      a.href = it.path;
      a.innerHTML = idx===0 ? "🏠 <span class='muted'>/</span>" : `${esc(it.name)} <span class="sep">/</span>`;
      crumbs.appendChild(a);
    });
  }

  async function load(){
    const dir = currentDirPath();
    pageSub.textContent = dir;
    pageTitle.textContent = "Downloads";
    buildCrumbs(dir);

 
    const api = "/api/list" + dir;

    tbody.innerHTML = `<tr><td colspan="4" class="empty">Loading...</td></tr>`;
    let data;
    try{
      const res = await fetch(api, {cache:"no-store"});
      if (!res.ok) throw new Error("HTTP " + res.status);
      data = await res.json();
    }catch(e){
      tbody.innerHTML = `<tr><td colspan="4" class="empty">Failed to load:${esc(e.message || e)}<br><span class="muted">Please verify that Nginx has enabled the autoindex_format json for /api/list/.</span></td></tr>`;
      return;
    }

   
    let list = Array.isArray(data) ? data.slice() : [];

   
    list.sort((a,b) => {
      const ad = (a.type === "directory") ? 0 : 1;
      const bd = (b.type === "directory") ? 0 : 1;
      if (ad !== bd) return ad - bd;
      return String(a.name).localeCompare(String(b.name));
    });

    render(list, q.value.trim());
  }

  function render(list, keyword){
    const dir = currentDirPath();
    let filtered = list;

    if (keyword){
      const k = keyword.toLowerCase();
      filtered = list.filter(x => String(x.name || "").toLowerCase().includes(k));
    }

    if (!filtered.length){
      tbody.innerHTML = `<tr><td colspan="4" class="empty">Empty directory / No matching items</td></tr>`;
      return;
    }

    const rows = filtered.map(it => {
      const name = it.name || "";
      const isDir = it.type === "directory";
      const href = isDir ? (dir + name.replace(/\/?$/,"/")) : (dir + name);
      const size = isDir ? "-" : fmtSize(it.size);
      const mtime = it.mtime ? new Date(it.mtime).toLocaleString() : "-";
      const icon = isDir ? "📁" : "📄";
      return `
        <tr>
          <td>
            <a href="${esc(href)}">
              <div class="row">
                <div class="icon" aria-hidden="true">${icon}</div>
                <div class="name">
                  <b title="${esc(name)}">${esc(name)}</b>
                  
                </div>
              </div>
            </a>
          </td>
          <td class="muted">${esc(size)}</td>
          <td class="muted last">${esc(mtime)}<button class="op" data-copy="${esc(location.origin + href)}">Copy</button></td>
          
        </tr>
      `;
    }).join("");

    tbody.innerHTML = rows;

    tbody.querySelectorAll("[data-copy]").forEach(btn => {
      btn.addEventListener("click", async (e) => {
        const text = e.currentTarget.getAttribute("data-copy");
        const ta = document.createElement("textarea");
          ta.value = text; 
          document.body.appendChild(ta);
          ta.select(); document.execCommand("copy");
          ta.remove();
          showToast("Link copied");
      });
    });
  }

  $("#btnReload")?.addEventListener("click", load);
  $("#btnCopyPath")?.addEventListener("click", async () => {
    const dir = location.origin + currentDirPath();
    try{
      await navigator.clipboard.writeText(dir);
      showToast("Current path copied");
    }catch{
      showToast("Copy failed (permission restriction)");
    }
  });

  q.addEventListener("input", async () => {
    const dir = currentDirPath();
    const api = "/api/list" + dir;
    try{
      const res = await fetch(api, {cache:"no-store"});
      const data = await res.json();
      const list = Array.isArray(data) ? data.slice() : [];
      list.sort((a,b) => ((a.type==="directory")?0:1)-((b.type==="directory")?0:1) || String(a.name).localeCompare(String(b.name)));
      render(list, q.value.trim());
    }catch{
      
    }
  });

  load();
})();
</script>
</body>
</html>


EOF

cat <<'EOF' >  /usr/local/nginx/download.conf
types { }
default_type application/octet-stream;

charset utf-8;
sendfile on;
aio on;
directio 4m;
output_buffers 1 512k;

location = / {
    default_type text/html;
    add_header Content-Type "text/html; charset=utf-8" always;
    root /usr/local/nginx;
    try_files /download.html =404;
}


location ~ ^/.*/$ {
    default_type text/html;
    add_header Content-Type "text/html; charset=utf-8" always;
    root /usr/local/nginx;
    try_files /download.html =404;
}

location ^~ /api/list/ {
    root $dl_site_root;

    autoindex on;
    autoindex_format json;
    autoindex_exact_size off;
    autoindex_localtime on;

    default_type application/json;
    add_header Cache-Control "no-store" always;

    rewrite ^/api/list/(.*)$ /$1 break;
}

location ~* \.html?$ {
    default_type application/octet-stream;
    add_header Content-Disposition "attachment" always;
    add_header X-Content-Type-Options "nosniff" always;
    try_files $uri 404;
}

location ~* \.php?$ {
    default_type application/octet-stream;
    add_header Content-Disposition "attachment" always;
    add_header X-Content-Type-Options "nosniff" always;
    try_files /404.html =404;
}
EOF

cat <<'EOF' >  /usr/local/nginx/html/403.html
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, user-scalable=no, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0, viewport-fit=cover">
<title>403 Forbidden</title>
<style>
  :root {
    color-scheme: light dark;
    --bg: #f7f7f7;
    --text: #222;
    --accent: #e74c3c;
    --shadow: rgba(0,0,0,0.1);
  }
  @media (prefers-color-scheme: dark) {
    :root {
      --bg: #111;
      --text: #eee;
      --shadow: rgba(255,255,255,0.05);
    }
  }
  body {
    margin: 0;
    font-family: system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
    background: var(--bg);
    color: var(--text);
    display: flex;
    align-items: center;
    justify-content: center;
    height: 100vh;
    padding: 0 15px;
  }
  .box {
    text-align: center;
    padding: 3rem 2rem;
    border-radius: 1rem;
    box-shadow: 0 0 20px var(--shadow);
    animation: fadeIn 0.6s ease;
  }
  h1 {
    font-size: 3rem;
    margin: 0.5rem 0;
    color: var(--accent);
  }
  p {
    font-size: 1.1rem;
    color: var(--text);
  }
  @keyframes fadeIn {
    from { opacity: 0; transform: translateY(10px); }
    to { opacity: 1; transform: translateY(0); }
  }
</style>
</head>
<body>
  <div class="box">
    <h1>403</h1>
    <p>Sorry, you do not have permission to access this page.</p>
    <p style="font-size:0.9rem;opacity:0.7;">nginx</p>
    <p style="font-size:0.9rem;opacity:0.7;">This server was set up using the one-click installer from <a style="color:#555" href="https://www.wnmp.org" target="_blank">wnmp.org</a>.</p>
  </div>
</body>
</html>

EOF

cat <<'EOF' >  /usr/local/nginx/html/404.html
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, user-scalable=no, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0, viewport-fit=cover">
<title>404 Not Found</title>
<style>
  :root {
    color-scheme: light dark;
    --bg: #f7f7f7;
    --text: #222;
    --accent: #e74c3c;
    --shadow: rgba(0,0,0,0.1);
  }
  @media (prefers-color-scheme: dark) {
    :root {
      --bg: #111;
      --text: #eee;
      --shadow: rgba(255,255,255,0.05);
    }
  }
  body {
    margin: 0;
    font-family: system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
    background: var(--bg);
    color: var(--text);
    display: flex;
    align-items: center;
    justify-content: center;
    height: 100vh;
    padding: 0 15px;
  }
  .box {
    text-align: center;
    padding: 3rem 2rem;
    border-radius: 1rem;
    box-shadow: 0 0 20px var(--shadow);
    animation: fadeIn 0.6s ease;
  }
  h1 {
    font-size: 3rem;
    margin: 0.5rem 0;
    color: var(--accent);
  }
  p {
    font-size: 1.1rem;
    color: var(--text);
  }
  @keyframes fadeIn {
    from { opacity: 0; transform: translateY(10px); }
    to { opacity: 1; transform: translateY(0); }
  }
</style>
</head>
<body>
  <div class="box">
    <h1>404</h1>
    <p>The requested resource cannot be found on this server.</p>
    <p style="font-size:0.9rem;opacity:0.7;">nginx</p>
    <p style="font-size:0.9rem;opacity:0.7;">This server was set up using the one-click installer from <a style="color:#555" href="https://www.wnmp.org" target="_blank">wnmp.org</a>.</p>
  </div>
</body>
</html>
EOF


    cat <<'EOF' >  /usr/local/nginx/enable-php.conf
location ~ [^/]\.php(/|$)
{
    try_files $uri =404;
    fastcgi_pass  unix:/tmp/php-cgi.sock;
    fastcgi_index index.php;
    include fastcgi.conf;
}
EOF

    cat <<'EOF' >  /usr/local/nginx/fastcgi.conf
fastcgi_param  SCRIPT_FILENAME    $document_root$fastcgi_script_name;
fastcgi_param  QUERY_STRING       $query_string;
fastcgi_param  REQUEST_METHOD     $request_method;
fastcgi_param  CONTENT_TYPE       $content_type;
fastcgi_param  CONTENT_LENGTH     $content_length;

fastcgi_param  SCRIPT_NAME        $fastcgi_script_name;
fastcgi_param  REQUEST_URI        $request_uri;
fastcgi_param  DOCUMENT_URI       $document_uri;
fastcgi_param  DOCUMENT_ROOT      $document_root;
fastcgi_param  SERVER_PROTOCOL    $server_protocol;
fastcgi_param  REQUEST_SCHEME     $scheme;
fastcgi_param  HTTPS              $https if_not_empty;

fastcgi_param  GATEWAY_INTERFACE  CGI/1.1;
fastcgi_param  SERVER_SOFTWARE    nginx/$nginx_version;

fastcgi_param  REMOTE_ADDR        $remote_addr;
fastcgi_param  REMOTE_PORT        $remote_port;
fastcgi_param  SERVER_ADDR        $server_addr;
fastcgi_param  SERVER_PORT        $server_port;
fastcgi_param  SERVER_NAME        $server_name;

fastcgi_param  REDIRECT_STATUS    200;
fastcgi_param PHP_ADMIN_VALUE "open_basedir=$document_root/:/tmp/:/proc/";
EOF

cp /usr/local/nginx/fastcgi.conf /usr/local/nginx/fastcgi_params

if [ "$IP_CERT_ISSUED" = 1 ]; then
  if wnmp_install_ip_certificate "$PUBLIC_IP"; then
    printf '%s\n' "$PUBLIC_IP" > /root/.acme.sh/wnmp-ip
    IS_LAN=0
  else
    IS_LAN=1
    echo "[ssl] IP certificate installation failed; using HTTP. Retry with: wnmp ssl force-ip"
  fi
fi

if [[ "$IS_LAN" -eq 1 ]]; then
cat <<'EOF' >  /usr/local/nginx/nginx.conf
user  www www;
worker_processes auto;
worker_cpu_affinity auto;
worker_rlimit_nofile 1000000; 
pid        /usr/local/nginx/nginx.pid;

error_log  /home/wwwlogs/nginx_error.log crit;

events {
    worker_connections 65535;
    use epoll;   
}

http {
    map $host $dl_site_root {
        default                 /home/wwwroot/$host;
        ~^www\.(?<d>.+)$        /home/wwwroot/$d;
    }
    include       mime.types;
    default_type  application/octet-stream;
    dav_ext_lock_zone zone=webdav_locks:10m;
    aio threads;
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout   30s;
    keepalive_requests  100000;

    proxy_request_buffering on;
    
    client_body_temp_path /usr/local/nginx/client_body_temp 1 2;
    client_max_body_size 32M;
    client_body_buffer_size 512k;
    client_header_timeout 300s;
    client_body_timeout   1800s;
    send_timeout          1800s;

    include cloudflare-ips.conf;
    real_ip_header CF-Connecting-IP;
    real_ip_recursive on;

    gzip on;
    gzip_min_length 10240;
    gzip_proxied any;
    gzip_vary on;
    gzip_types
        text/plain text/css text/xml text/javascript application/javascript
        application/x-javascript application/xml application/xml+rss
        application/json application/ld+json application/x-font-ttf
        font/opentype application/vnd.ms-fontobject image/svg+xml;

    open_file_cache          max=200000 inactive=20s;
    open_file_cache_valid    30s;
    open_file_cache_min_uses 2;
    open_file_cache_errors   on;

    fastcgi_connect_timeout 10s;
    fastcgi_send_timeout    300s;
    fastcgi_read_timeout    1800s;
    fastcgi_request_buffering off;
    fastcgi_buffer_size     64k;
    fastcgi_buffers         4 64k;
    fastcgi_busy_buffers_size 128k;
    fastcgi_temp_file_write_size 256k;

    server_tokens off;

    log_format main '$remote_addr - $remote_user [$time_local] '
                    '"$request" $status $body_bytes_sent '
                    '"$http_referer" "$http_user_agent"';
    map $status $log_ok {
        default 1;
        301     0;
        444     0;
    }

    

    server {
        listen 80 default_server;
        server_name _;
        root  /home/wwwroot/default;
        index index.html index.php;
        include block.conf;
        error_page 403 =403 @e403;

        location @e403 {
            root html;
            internal;
            default_type text/html;
            try_files /403.html =403;
        }

        error_page 404 =404 @e404;

        location @e404 {
            root html;
            internal;
            default_type text/html;
            try_files /404.html =404;
        }

        autoindex_exact_size off;
        autoindex_localtime on;
        include enable-php.conf;

        location /nginx_status { stub_status off; access_log off; }

        location ~* \.(gif|jpg|jpeg|png|bmp|webp|ico|svg)$ {
            expires 30d;
            add_header Cache-Control "public, max-age=2592000, immutable";
            access_log off;
        }

        location ~* \.(js|css)$ {
            expires 12h;
            add_header Cache-Control "public, max-age=43200";
            access_log off;
        }
        location ^~ /.well-known/ { allow all; }
        location ~ /\.(?!well-known) {deny all;}
        
        location = /phpmyadmin {
            return 301 /phpmyadmin/;
        }
        open_file_cache off;
        if (-f /run/fail2ban/wnmp-nginx-auth/$remote_addr) { return 403; }
        location ^~ /phpmyadmin/ {
            include enable-php.conf;
            auth_basic "WebDAV Authentication";
            auth_basic_user_file /home/passwd/.default;
            auth_delay 2s;
            error_log /var/log/wnmp/nginx_auth_error.log error;
           
        }
        
        access_log off;
    }

   
    include vhost/*.conf;
}

EOF

else
cat <<'EOF' >  /usr/local/nginx/nginx.conf
user  www www;
worker_processes auto;
worker_cpu_affinity auto;
worker_rlimit_nofile 1000000; 
pid        /usr/local/nginx/nginx.pid;

error_log  /home/wwwlogs/nginx_error.log crit;

events {
    worker_connections 65535;
    use epoll;   
}

http {
    map $host $dl_site_root {
        default                 /home/wwwroot/$host;
        ~^www\.(?<d>.+)$        /home/wwwroot/$d;
    }
    include       mime.types;
    default_type  application/octet-stream;
    dav_ext_lock_zone zone=webdav_locks:10m;
    aio threads;
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout   30s;
    keepalive_requests  100000;

    proxy_request_buffering on;
    
    client_body_temp_path /usr/local/nginx/client_body_temp 1 2;
    client_max_body_size 32M;
    client_body_buffer_size 512k;
    client_header_timeout 300s;
    client_body_timeout   1800s;
    send_timeout          1800s;

    include cloudflare-ips.conf;
    real_ip_header CF-Connecting-IP;
    real_ip_recursive on;

    gzip on;
    gzip_min_length 10240;
    gzip_proxied any;
    gzip_vary on;
    gzip_types
        text/plain text/css text/xml text/javascript application/javascript
        application/x-javascript application/xml application/xml+rss
        application/json application/ld+json application/x-font-ttf
        font/opentype application/vnd.ms-fontobject image/svg+xml;

    open_file_cache          max=200000 inactive=20s;
    open_file_cache_valid    30s;
    open_file_cache_min_uses 2;
    open_file_cache_errors   on;

    fastcgi_connect_timeout 10s;
    fastcgi_send_timeout    300s;
    fastcgi_read_timeout    1800s;
    fastcgi_request_buffering off;
    fastcgi_buffer_size     64k;
    fastcgi_buffers         4 64k;
    fastcgi_busy_buffers_size 128k;
    fastcgi_temp_file_write_size 256k;

    server_tokens off;

    log_format main '$remote_addr - $remote_user [$time_local] '
                    '"$request" $status $body_bytes_sent '
                    '"$http_referer" "$http_user_agent"';
    map $status $log_ok {
        default 1;
        301     0;
        444     0;
    }

    

    server {
        listen 80 default_server;
        listen 443 ssl  default_server reuseport;
        listen [::]:443 ssl default_server reuseport;
        #listen 443 quic default_server reuseport;
        #listen [::]:443 quic default_server reuseport;
        http2 on;
        #http3 on;
        server_name _;
        if ($server_port = 80 ) {
            return 301 https://$host$request_uri;
        }
        root  /home/wwwroot/default;
        index index.html index.php;
        include block.conf;
        error_page 403 =403 @e403;

        location @e403 {
            root html;
            internal;
            default_type text/html;
            try_files /403.html =403;
        }

        error_page 404 =404 @e404;

        location @e404 {
            root html;
            internal;
            default_type text/html;
            try_files /404.html =404;
        }
        ssl_certificate     /usr/local/nginx/ssl/default/cert.pem;
        ssl_certificate_key /usr/local/nginx/ssl/default/key.pem;
        
        ssl_session_cache   shared:SSL:20m;
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers 'ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305';
        ssl_prefer_server_ciphers on;
        ssl_session_timeout 10m;
        ssl_early_data off;
        #quic_retry on;
        #add_header Alt-Svc 'h3=":443"; ma=86400' always;
        #add_header QUIC-Status $http3 always;
        
        autoindex_exact_size off;
        autoindex_localtime on;
        include enable-php.conf;
        location /nginx_status { stub_status off; access_log off; }

        location ~* \.(gif|jpg|jpeg|png|bmp|webp|ico|svg)$ {
            expires 30d;
            add_header Cache-Control "public, max-age=2592000, immutable";
            access_log off;
        }

        location ~* \.(js|css)$ {
            expires 12h;
            add_header Cache-Control "public, max-age=43200";
            access_log off;
        }
        location ^~ /.well-known/ { allow all; }
        location ~ /\.(?!well-known) {deny all;}

        location = /phpmyadmin {
            return 301 /phpmyadmin/;
        }
        open_file_cache off;
        if (-f /run/fail2ban/wnmp-nginx-auth/$remote_addr) { return 403; }
        location ^~ /phpmyadmin/ {
            include enable-php.conf;
            auth_basic "WebDAV Authentication";
            auth_basic_user_file /home/passwd/.default;
            auth_delay 2s;
            error_log /var/log/wnmp/nginx_auth_error.log error;
           
        }
        
        access_log off;
    }
 
    include vhost/*.conf;
}
EOF
fi

    wnmp_restore_nginx_backup "$(wnmp_resolve_nginx_backup)" "[install]"
    wnmp_ensure_lowphp_config || exit 1

    systemctl daemon-reload
    systemctl enable nginx
    systemctl start nginx

    if [ ! -x /usr/bin/nginx ]; then
        ln -s /usr/local/nginx/sbin/nginx /usr/bin/nginx
    fi
    
    wnmp_sslcheck
    cf
    ;;
  n|N|no|NO|No)
    echo "You selected ‘No’ to skip the nginx installation...."
    ;;
  *)
    echo "Invalid input, default exit..."
    exit 1
    ;;
esac

if [ "$mariadb_version" != "0" ]; then
  wnmp_install_mariadb "$mariadb_version" || exit 1
else
  echo "Skipping MariaDB installation"
fi


if [[ "$phpmyadmin_install" =~ ^([Yy]|[Yy][Ee][Ss])$ ]]; then
  wnmp_install_phpmyadmin || exit 1
fi

apt --fix-broken install -y
apt autoremove -y


auto_optimize_services() {
  echo "=================================================="
  echo " Automatic Optimization of WNMP (WebDAV / Nginx / PHP-FPM / MariaDB)"
  echo "=================================================="

  CPU_CORES=$(nproc)
  MEM_TOTAL=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo)

  echo "CPU: ${CPU_CORES} cores"
  echo "MEM: ${MEM_TOTAL} MB"
  echo


  PHP_FPM_CONF="/usr/local/php/etc/php-fpm.conf"
  if [ -f "$PHP_FPM_CONF" ]; then
    if [ "$MEM_TOTAL" -lt 2000 ]; then
      PM_MAX_CHILDREN=5
    elif [ "$MEM_TOTAL" -lt 8000 ]; then
      PM_MAX_CHILDREN=20
    else
      PM_MAX_CHILDREN=50
    fi
    PM_START=$((PM_MAX_CHILDREN/3)); [ "$PM_START" -lt 1 ] && PM_START=1
    PM_MIN=$((PM_START/2)); [ "$PM_MIN" -lt 1 ] && PM_MIN=1
    PM_MAX=$((PM_START*2))
    sed -i "s/pm.max_children =.*/pm.max_children = ${PM_MAX_CHILDREN}/" "$PHP_FPM_CONF"
    sed -i "s/pm.start_servers =.*/pm.start_servers = ${PM_START}/" "$PHP_FPM_CONF"
    sed -i "s/pm.min_spare_servers =.*/pm.min_spare_servers = ${PM_MIN}/" "$PHP_FPM_CONF"
    sed -i "s/pm.max_spare_servers =.*/pm.max_spare_servers = ${PM_MAX}/" "$PHP_FPM_CONF"
    echo "[PHP-FPM] max_children=${PM_MAX_CHILDREN} start=${PM_START} min=${PM_MIN} max=${PM_MAX}"
  else
    echo "[PHP-FPM] No configuration detected, skipping."
  fi


  MYSQL_CONF="/etc/my.cnf"
  if [ -f "$MYSQL_CONF" ]; then
    if [ "$MEM_TOTAL" -lt 2000 ]; then
      INNODB_BUFFER="256M"
    elif [ "$MEM_TOTAL" -lt 8000 ]; then
      INNODB_BUFFER="1G"
    else
      INNODB_BUFFER="2G"
    fi
    sed -i "s/^innodb_buffer_pool_size =.*/innodb_buffer_pool_size = ${INNODB_BUFFER}/" "$MYSQL_CONF"
   
    if grep -q "^tmp_table_size" "$MYSQL_CONF"; then
      if [ "$MEM_TOTAL" -lt 2000 ]; then TMP_SIZE="64M"
      elif [ "$MEM_TOTAL" -lt 8000 ]; then TMP_SIZE="128M"
      else TMP_SIZE="256M"; fi
      sed -i "s/^tmp_table_size =.*/tmp_table_size = ${TMP_SIZE}/" "$MYSQL_CONF"
      sed -i "s/^max_heap_table_size =.*/max_heap_table_size = ${TMP_SIZE}/" "$MYSQL_CONF" || true
    fi
    echo "[MariaDB] innodb_buffer_pool_size=${INNODB_BUFFER}"
  else
    echo "[MariaDB] No configuration detected, skipping."
  fi

  systemctl restart nginx 2>/dev/null && echo "[OK] nginx Restart successful" || echo "[WARN] nginx Restart failed or not installed"
  systemctl restart php-fpm 2>/dev/null && echo "[OK] php-fpm Restart successful" || echo "[WARN] php-fpm Restart failed or not installed"
  systemctl restart mariadb 2>/dev/null && echo "[OK] mariadb Restart successful" || echo "[WARN] mariadb Restart failed or not installed"

  echo "================= Optimization Results Report ================="
  
  [ -f "$PHP_FPM_CONF" ] && { echo "[PHP-FPM]"; grep -E "pm.max_children|pm.start_servers|pm.min_spare_servers|pm.max_spare_servers|request_slowlog_timeout" "$PHP_FPM_CONF" | sed 's/^[ \t]*//'; echo; }
  [ -f "$MYSQL_CONF" ] && { echo "[MariaDB]"; grep -E "innodb_buffer_pool_size|max_connections|tmp_table_size|max_heap_table_size" "$MYSQL_CONF" | sed 's/^[ \t]*//'; echo; }
  echo "================= Optimization Complete ================="
}

trap - EXIT
disable_proxy

auto_optimize_services
configure_fail2ban || true
wnmp_kernel_tune
