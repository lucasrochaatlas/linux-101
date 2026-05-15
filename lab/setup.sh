#!/bin/bash
set -euo pipefail

LAB_DIR="$HOME/linux-101-lab"

# ─── helpers ──────────────────────────────────────────────────────────────────
info()  { echo "[+] $*"; }
done_()  { echo "[✓] $*"; }

# ─── clean slate ──────────────────────────────────────────────────────────────
info "Removing existing lab directory (if any)..."
rm -rf "$LAB_DIR"

info "Creating directory structure under $LAB_DIR ..."
mkdir -p \
    "$LAB_DIR/logs" \
    "$LAB_DIR/data" \
    "$LAB_DIR/configs" \
    "$LAB_DIR/projects/webapp/src" \
    "$LAB_DIR/projects/scripts"

# ─── logs/access.log ──────────────────────────────────────────────────────────
info "Generating logs/access.log ..."
cat > "$LAB_DIR/logs/access.log" << 'EOF'
192.168.1.10 - frank [10/Oct/2024:13:55:36 -0700] "GET /index.html HTTP/1.1" 200 2326
10.0.0.5 - - [10/Oct/2024:13:55:37 -0700] "GET /images/banner.png HTTP/1.1" 200 45678
203.0.113.42 - alice [10/Oct/2024:13:55:38 -0700] "POST /api/login HTTP/1.1" 200 512
198.51.100.7 - - [10/Oct/2024:13:55:40 -0700] "GET /about.html HTTP/1.1" 200 1892
192.168.1.10 - frank [10/Oct/2024:13:55:42 -0700] "GET /dashboard HTTP/1.1" 302 0
10.0.0.22 - bob [10/Oct/2024:13:55:43 -0700] "GET /admin HTTP/1.1" 403 287
203.0.113.42 - alice [10/Oct/2024:13:55:45 -0700] "GET /api/users HTTP/1.1" 200 3401
172.16.0.3 - - [10/Oct/2024:13:55:47 -0700] "GET /favicon.ico HTTP/1.1" 404 0
10.0.0.5 - - [10/Oct/2024:13:55:50 -0700] "GET /styles/main.css HTTP/1.1" 200 8210
192.168.1.1 - - [10/Oct/2024:13:56:01 -0700] "GET /health HTTP/1.1" 200 17
198.51.100.99 - - [10/Oct/2024:13:56:02 -0700] "GET /robots.txt HTTP/1.1" 200 67
10.0.0.22 - bob [10/Oct/2024:13:56:03 -0700] "POST /api/upload HTTP/1.1" 413 0
203.0.113.15 - - [10/Oct/2024:13:56:05 -0700] "GET /login HTTP/1.1" 200 1452
192.168.1.10 - frank [10/Oct/2024:13:56:07 -0700] "GET /profile HTTP/1.1" 200 2890
10.0.0.5 - - [10/Oct/2024:13:56:09 -0700] "DELETE /api/session/42 HTTP/1.1" 204 0
172.16.0.3 - - [10/Oct/2024:13:56:10 -0700] "GET /js/app.js HTTP/1.1" 200 52300
198.51.100.7 - - [10/Oct/2024:13:56:12 -0700] "GET /contact HTTP/1.1" 200 1723
10.0.0.99 - - [10/Oct/2024:13:56:15 -0700] "GET /nonexistent-page HTTP/1.1" 404 512
203.0.113.42 - alice [10/Oct/2024:13:56:17 -0700] "PUT /api/users/7 HTTP/1.1" 200 320
192.168.1.50 - - [10/Oct/2024:13:56:20 -0700] "GET /api/health HTTP/1.1" 200 43
10.0.0.5 - - [10/Oct/2024:13:57:00 -0700] "GET /index.html HTTP/1.1" 304 0
10.0.0.22 - bob [10/Oct/2024:13:57:02 -0700] "GET /api/reports HTTP/1.1" 200 14023
203.0.113.15 - - [10/Oct/2024:13:57:04 -0700] "POST /api/login HTTP/1.1" 401 98
192.168.1.10 - frank [10/Oct/2024:13:57:06 -0700] "GET /settings HTTP/1.1" 200 3102
198.51.100.99 - - [10/Oct/2024:13:57:08 -0700] "GET /sitemap.xml HTTP/1.1" 200 4450
172.16.0.3 - - [10/Oct/2024:13:57:10 -0700] "GET /api/products HTTP/1.1" 200 28901
10.0.0.99 - - [10/Oct/2024:13:57:12 -0700] "GET /admin/users HTTP/1.1" 403 287
203.0.113.42 - alice [10/Oct/2024:13:57:14 -0700] "GET /api/orders HTTP/1.1" 200 6710
192.168.1.50 - - [10/Oct/2024:13:57:16 -0700] "GET /checkout HTTP/1.1" 200 5230
10.0.0.5 - - [10/Oct/2024:13:57:18 -0700] "GET /images/logo.svg HTTP/1.1" 200 3450
198.51.100.7 - - [10/Oct/2024:13:57:20 -0700] "GET /pricing HTTP/1.1" 200 2100
10.0.0.22 - bob [10/Oct/2024:13:57:22 -0700] "GET /api/metrics HTTP/1.1" 200 890
203.0.113.15 - - [10/Oct/2024:13:57:24 -0700] "GET /docs HTTP/1.1" 200 7800
192.168.1.10 - frank [10/Oct/2024:13:57:26 -0700] "GET /api/notifications HTTP/1.1" 200 430
172.16.0.3 - - [10/Oct/2024:13:57:28 -0700] "GET /static/vendor.js HTTP/1.1" 200 102400
10.0.0.99 - - [10/Oct/2024:13:57:30 -0700] "GET /blog HTTP/1.1" 200 9010
198.51.100.99 - - [10/Oct/2024:13:57:32 -0700] "POST /api/contact HTTP/1.1" 200 128
203.0.113.42 - alice [10/Oct/2024:13:57:34 -0700] "GET /api/invoices HTTP/1.1" 200 3450
192.168.1.50 - - [10/Oct/2024:13:57:36 -0700] "GET /cart HTTP/1.1" 200 1890
10.0.0.5 - - [10/Oct/2024:13:57:38 -0700] "GET /search?q=linux HTTP/1.1" 200 4120
10.0.0.22 - bob [10/Oct/2024:13:57:40 -0700] "GET /api/export HTTP/1.1" 200 56000
203.0.113.15 - - [10/Oct/2024:13:57:42 -0700] "GET /terms HTTP/1.1" 200 1560
192.168.1.10 - frank [10/Oct/2024:13:57:44 -0700] "GET /privacy HTTP/1.1" 200 1780
172.16.0.3 - - [10/Oct/2024:13:57:46 -0700] "GET /api/events HTTP/1.1" 500 340
198.51.100.7 - - [10/Oct/2024:13:57:48 -0700] "GET /features HTTP/1.1" 200 3200
10.0.0.99 - - [10/Oct/2024:13:57:50 -0700] "GET /api/users/999 HTTP/1.1" 404 64
203.0.113.42 - alice [10/Oct/2024:13:57:52 -0700] "PATCH /api/users/7 HTTP/1.1" 200 320
192.168.1.50 - - [10/Oct/2024:13:57:54 -0700] "GET /payment HTTP/1.1" 200 4560
10.0.0.5 - - [10/Oct/2024:13:57:56 -0700] "GET /index.html HTTP/1.1" 200 2326
10.0.0.22 - bob [10/Oct/2024:13:57:58 -0700] "GET /api/stats HTTP/1.1" 200 1023
203.0.113.15 - - [10/Oct/2024:13:58:00 -0700] "GET /login HTTP/1.1" 200 1452
192.168.1.10 - frank [10/Oct/2024:13:58:02 -0700] "POST /api/logout HTTP/1.1" 204 0
172.16.0.3 - - [10/Oct/2024:13:58:04 -0700] "GET /api/search?q=server HTTP/1.1" 200 7890
198.51.100.99 - - [10/Oct/2024:13:58:06 -0700] "GET /blog/linux-101 HTTP/1.1" 200 6700
10.0.0.99 - - [10/Oct/2024:13:58:08 -0700] "GET /api/config HTTP/1.1" 403 287
203.0.113.42 - alice [10/Oct/2024:13:58:10 -0700] "GET /api/dashboard HTTP/1.1" 200 8903
192.168.1.50 - - [10/Oct/2024:13:58:12 -0700] "GET /orders HTTP/1.1" 200 5670
10.0.0.5 - - [10/Oct/2024:13:58:14 -0700] "GET /images/hero.jpg HTTP/1.1" 200 123400
10.0.0.22 - bob [10/Oct/2024:13:58:16 -0700] "GET /reports HTTP/1.1" 200 9870
203.0.113.15 - - [10/Oct/2024:13:58:18 -0700] "GET /api/sessions HTTP/1.1" 401 98
192.168.1.10 - frank [10/Oct/2024:13:58:20 -0700] "GET /user/profile HTTP/1.1" 200 3200
172.16.0.3 - - [10/Oct/2024:13:58:22 -0700] "GET /js/charts.js HTTP/1.1" 200 43200
198.51.100.7 - - [10/Oct/2024:13:58:24 -0700] "GET /integrations HTTP/1.1" 200 4560
10.0.0.99 - - [10/Oct/2024:13:58:26 -0700] "GET /old-page.html HTTP/1.1" 301 0
203.0.113.42 - alice [10/Oct/2024:13:58:28 -0700] "POST /api/reports HTTP/1.1" 201 890
192.168.1.50 - - [10/Oct/2024:13:58:30 -0700] "GET /wishlist HTTP/1.1" 200 2130
10.0.0.5 - - [10/Oct/2024:13:58:32 -0700] "GET /api/v2/users HTTP/1.1" 200 5670
10.0.0.22 - bob [10/Oct/2024:13:58:34 -0700] "DELETE /api/reports/5 HTTP/1.1" 204 0
203.0.113.15 - - [10/Oct/2024:13:58:36 -0700] "GET /changelog HTTP/1.1" 200 3450
192.168.1.10 - frank [10/Oct/2024:13:58:38 -0700] "GET /notifications HTTP/1.1" 200 1230
172.16.0.3 - - [10/Oct/2024:13:58:40 -0700] "GET /api/backup HTTP/1.1" 500 512
198.51.100.99 - - [10/Oct/2024:13:58:42 -0700] "GET /newsletter HTTP/1.1" 200 980
10.0.0.99 - - [10/Oct/2024:13:58:44 -0700] "GET /api/v2/products HTTP/1.1" 200 12340
203.0.113.42 - alice [10/Oct/2024:13:58:46 -0700] "GET /billing HTTP/1.1" 200 6780
192.168.1.50 - - [10/Oct/2024:13:58:48 -0700] "GET /api/recommendations HTTP/1.1" 200 3210
10.0.0.5 - - [10/Oct/2024:13:58:50 -0700] "GET /help HTTP/1.1" 200 5430
10.0.0.22 - bob [10/Oct/2024:13:58:52 -0700] "GET /api/audit-log HTTP/1.1" 200 23400
203.0.113.15 - - [10/Oct/2024:13:58:54 -0700] "POST /api/reset-password HTTP/1.1" 200 128
192.168.1.10 - frank [10/Oct/2024:13:58:56 -0700] "GET /api/team HTTP/1.1" 200 4560
172.16.0.3 - - [10/Oct/2024:13:58:58 -0700] "GET /onboarding HTTP/1.1" 200 8900
198.51.100.7 - - [10/Oct/2024:13:59:00 -0700] "GET /enterprise HTTP/1.1" 200 5670
10.0.0.99 - - [10/Oct/2024:13:59:02 -0700] "GET /undefined-route HTTP/1.1" 404 64
203.0.113.42 - alice [10/Oct/2024:13:59:04 -0700] "GET /api/subscriptions HTTP/1.1" 200 3450
192.168.1.50 - - [10/Oct/2024:13:59:06 -0700] "GET /coupons HTTP/1.1" 200 1230
10.0.0.5 - - [10/Oct/2024:13:59:08 -0700] "GET /styles/dark.css HTTP/1.1" 200 6780
10.0.0.22 - bob [10/Oct/2024:13:59:10 -0700] "GET /api/webhooks HTTP/1.1" 200 890
203.0.113.15 - - [10/Oct/2024:13:59:12 -0700] "GET /status HTTP/1.1" 200 342
192.168.1.10 - frank [10/Oct/2024:13:59:14 -0700] "GET /api/integrations HTTP/1.1" 200 5670
172.16.0.3 - - [10/Oct/2024:13:59:16 -0700] "GET /api/tokens HTTP/1.1" 500 340
198.51.100.99 - - [10/Oct/2024:13:59:18 -0700] "GET /careers HTTP/1.1" 200 4560
10.0.0.99 - - [10/Oct/2024:13:59:20 -0700] "POST /api/feedback HTTP/1.1" 201 128
203.0.113.42 - alice [10/Oct/2024:13:59:22 -0700] "GET /api/analytics HTTP/1.1" 200 9870
192.168.1.50 - - [10/Oct/2024:13:59:24 -0700] "GET /gift-cards HTTP/1.1" 200 2340
10.0.0.5 - - [10/Oct/2024:13:59:26 -0700] "GET /api/v2/orders HTTP/1.1" 200 7890
10.0.0.22 - bob [10/Oct/2024:13:59:28 -0700] "GET /system/status HTTP/1.1" 200 560
203.0.113.15 - - [10/Oct/2024:13:59:30 -0700] "GET /api/v2/metrics HTTP/1.1" 200 3450
192.168.1.10 - frank [10/Oct/2024:13:59:32 -0700] "GET /logout HTTP/1.1" 302 0
EOF
done_ "logs/access.log created ($(wc -l < "$LAB_DIR/logs/access.log") lines)"

# ─── logs/app.log ─────────────────────────────────────────────────────────────
info "Generating logs/app.log ..."
cat > "$LAB_DIR/logs/app.log" << 'EOF'
2024-10-10 13:55:30 INFO  [main] Application starting up
2024-10-10 13:55:30 INFO  [main] Loading configuration from /etc/webapp/app.conf
2024-10-10 13:55:31 INFO  [db] Connecting to database at db.internal:5432
2024-10-10 13:55:31 INFO  [db] Database connection established (pool size: 10)
2024-10-10 13:55:31 INFO  [cache] Redis connection established at cache.internal:6379
2024-10-10 13:55:32 INFO  [http] HTTP server listening on 0.0.0.0:8080
2024-10-10 13:55:32 INFO  [main] Application started successfully
2024-10-10 13:55:36 INFO  [auth] User 'frank' authenticated successfully (IP: 192.168.1.10)
2024-10-10 13:55:38 INFO  [auth] User 'alice' authenticated successfully (IP: 203.0.113.42)
2024-10-10 13:55:43 WARN  [auth] Failed login attempt for user 'bob' (IP: 10.0.0.22)
2024-10-10 13:55:45 INFO  [api] GET /api/users - 200 OK (34ms)
2024-10-10 13:55:47 WARN  [http] 404 Not Found: /favicon.ico
2024-10-10 13:55:55 INFO  [worker] Background job 'send_emails' started
2024-10-10 13:56:00 INFO  [worker] Background job 'send_emails' completed (12 emails sent)
2024-10-10 13:56:01 INFO  [health] Health check passed
2024-10-10 13:56:03 ERROR [api] POST /api/upload - 413 Request Entity Too Large (IP: 10.0.0.22)
2024-10-10 13:56:05 INFO  [auth] User 'carol' authenticated successfully (IP: 203.0.113.15)
2024-10-10 13:56:10 INFO  [api] GET /api/products - 200 OK (89ms)
2024-10-10 13:56:15 WARN  [db] Query slow: SELECT * FROM orders WHERE status='pending' (2341ms)
2024-10-10 13:56:17 INFO  [api] GET /api/orders - 200 OK (2341ms)
2024-10-10 13:56:22 INFO  [api] GET /api/reports - 200 OK (456ms)
2024-10-10 13:56:24 WARN  [auth] Invalid credentials for user 'carol' (IP: 203.0.113.15)
2024-10-10 13:56:30 INFO  [cache] Cache miss for key 'user:frank:preferences'
2024-10-10 13:56:30 INFO  [db] User preferences loaded from database
2024-10-10 13:56:30 INFO  [cache] Cache updated for key 'user:frank:preferences' (TTL: 300s)
2024-10-10 13:56:45 INFO  [worker] Background job 'cleanup_sessions' started
2024-10-10 13:56:45 INFO  [worker] Removed 47 expired sessions
2024-10-10 13:56:45 INFO  [worker] Background job 'cleanup_sessions' completed
2024-10-10 13:57:00 INFO  [health] Health check passed
2024-10-10 13:57:02 INFO  [api] GET /api/reports - 200 OK (321ms)
2024-10-10 13:57:04 WARN  [auth] Account 'carol' locked after 3 failed attempts (IP: 203.0.113.15)
2024-10-10 13:57:10 INFO  [api] GET /api/products - 200 OK (102ms)
2024-10-10 13:57:14 INFO  [api] GET /api/orders - 200 OK (234ms)
2024-10-10 13:57:22 INFO  [api] GET /api/metrics - 200 OK (67ms)
2024-10-10 13:57:30 WARN  [disk] Disk usage at 78% on /var/data
2024-10-10 13:57:34 INFO  [api] GET /api/search - 200 OK (123ms)
2024-10-10 13:57:40 INFO  [api] GET /api/export - 200 OK (1234ms)
2024-10-10 13:57:46 ERROR [api] GET /api/events - 500 Internal Server Error: database timeout
2024-10-10 13:57:46 ERROR [db] Connection timeout after 5000ms (query: SELECT * FROM events)
2024-10-10 13:57:46 WARN  [db] Retrying failed query (attempt 1/3)
2024-10-10 13:57:47 INFO  [db] Query succeeded on retry
2024-10-10 13:57:52 INFO  [api] PATCH /api/users/7 - 200 OK (45ms)
2024-10-10 13:58:00 INFO  [health] Health check passed
2024-10-10 13:58:01 INFO  [worker] Background job 'generate_invoices' started
2024-10-10 13:58:02 INFO  [worker] Generated 8 invoices
2024-10-10 13:58:02 INFO  [worker] Background job 'generate_invoices' completed
2024-10-10 13:58:10 INFO  [api] GET /api/dashboard - 200 OK (234ms)
2024-10-10 13:58:14 INFO  [api] GET /images/hero.jpg - 200 OK (12ms)
2024-10-10 13:58:18 WARN  [auth] Unauthorized access attempt to /api/sessions (IP: 203.0.113.15)
2024-10-10 13:58:28 INFO  [api] POST /api/reports - 201 Created (345ms)
2024-10-10 13:58:34 INFO  [api] DELETE /api/reports/5 - 204 No Content (56ms)
2024-10-10 13:58:40 ERROR [api] GET /api/backup - 500 Internal Server Error: backup service unavailable
2024-10-10 13:58:40 ERROR [backup] Backup service connection refused at backup.internal:9000
2024-10-10 13:58:44 INFO  [api] GET /api/v2/products - 200 OK (178ms)
2024-10-10 13:58:50 INFO  [api] GET /api/recommendations - 200 OK (567ms)
2024-10-10 13:58:54 INFO  [auth] Password reset email sent to carol@example.com
2024-10-10 13:59:00 INFO  [health] Health check passed
2024-10-10 13:59:02 INFO  [api] GET /api/subscriptions - 200 OK (89ms)
2024-10-10 13:59:10 INFO  [api] GET /api/webhooks - 200 OK (34ms)
2024-10-10 13:59:12 INFO  [api] GET /status - 200 OK (5ms)
2024-10-10 13:59:14 INFO  [api] GET /api/integrations - 200 OK (234ms)
2024-10-10 13:59:16 ERROR [api] GET /api/tokens - 500 Internal Server Error: token service timeout
2024-10-10 13:59:16 ERROR [tokens] Token service at auth.internal:8443 did not respond within 3000ms
2024-10-10 13:59:20 INFO  [api] POST /api/feedback - 201 Created (45ms)
2024-10-10 13:59:22 INFO  [api] GET /api/analytics - 200 OK (890ms)
2024-10-10 13:59:28 INFO  [api] GET /system/status - 200 OK (12ms)
2024-10-10 13:59:30 WARN  [memory] Heap usage at 82% (heap: 1.64 GB / 2 GB)
2024-10-10 13:59:32 INFO  [auth] User 'frank' logged out (session duration: 3m 56s)
2024-10-10 13:59:45 INFO  [worker] Background job 'cache_warmup' started
2024-10-10 13:59:46 INFO  [worker] Pre-warmed 234 cache keys
2024-10-10 13:59:46 INFO  [worker] Background job 'cache_warmup' completed
2024-10-10 14:00:00 INFO  [health] Health check passed
2024-10-10 14:00:00 INFO  [worker] Scheduled maintenance window check
2024-10-10 14:00:01 INFO  [main] No maintenance window active
2024-10-10 14:00:30 INFO  [worker] Background job 'metrics_flush' started
2024-10-10 14:00:30 INFO  [worker] Flushed 1024 metric data points to metrics.internal
2024-10-10 14:00:30 INFO  [worker] Background job 'metrics_flush' completed
2024-10-10 14:01:00 INFO  [health] Health check passed
2024-10-10 14:01:15 WARN  [db] Connection pool at 90% capacity (9/10 connections in use)
2024-10-10 14:01:15 INFO  [db] Waiting for a free connection...
2024-10-10 14:01:16 INFO  [db] Connection acquired after 987ms
EOF
done_ "logs/app.log created ($(wc -l < "$LAB_DIR/logs/app.log") lines)"

# ─── logs/error.log ───────────────────────────────────────────────────────────
info "Generating logs/error.log ..."
cat > "$LAB_DIR/logs/error.log" << 'EOF'
[Thu Oct 10 13:56:03 2024] [error] [client 10.0.0.22] Request Entity Too Large: /api/upload, referer: http://app.internal/upload
[Thu Oct 10 13:57:46 2024] [crit]  [api] Unhandled exception in EventController.list: psycopg2.OperationalError: SSL connection has been closed unexpectedly
[Thu Oct 10 13:57:46 2024] [error] [db] Query execution failed after 5000ms: SELECT id, type, payload FROM events WHERE user_id=$1 ORDER BY created_at DESC LIMIT 100
[Thu Oct 10 13:58:40 2024] [error] [backup] Connection refused: backup.internal:9000 — is the backup service running?
[Thu Oct 10 13:58:40 2024] [crit]  [api] BackupService.create raised: ConnectionRefusedError: [Errno 111] Connection refused
[Thu Oct 10 13:59:16 2024] [error] [tokens] TokenService RPC timeout after 3000ms (host: auth.internal:8443)
[Thu Oct 10 13:59:16 2024] [crit]  [api] TokenController.list raised: ServiceUnavailableError: downstream token service timed out
[Thu Oct 10 14:01:16 2024] [warn]  [db] Connection pool saturation: waited 987ms for an available connection
[Thu Oct 10 14:05:22 2024] [error] [worker] send_notifications job failed: SMTPConnectError(421, b'Too many connections')
[Thu Oct 10 14:05:22 2024] [warn]  [worker] Job send_notifications will retry in 60s (attempt 1/3)
[Thu Oct 10 14:06:22 2024] [error] [worker] send_notifications retry 1 failed: SMTPConnectError(421, b'Too many connections')
[Thu Oct 10 14:07:22 2024] [error] [worker] send_notifications retry 2 failed: SMTPConnectError(421, b'Too many connections')
[Thu Oct 10 14:07:22 2024] [crit]  [worker] Job send_notifications permanently failed after 3 attempts
[Thu Oct 10 14:10:05 2024] [error] [static] File not found: /var/webapp/static/fonts/roboto-v2.woff2
[Thu Oct 10 14:15:33 2024] [error] [api] ValidationError on POST /api/users: email field is required
[Thu Oct 10 14:15:33 2024] [warn]  [api] Client 198.51.100.7 sent malformed request body to /api/users
[Thu Oct 10 14:20:11 2024] [error] [cache] Redis SETEX failed: OOM command not allowed when used memory > 'maxmemory'
[Thu Oct 10 14:20:11 2024] [warn]  [cache] Falling back to database for key 'product:catalog:page:1'
[Thu Oct 10 14:25:44 2024] [crit]  [disk] Inotify watch limit reached: inotify_add_watch: No space left on device
[Thu Oct 10 14:25:44 2024] [error] [filewatcher] Cannot watch /var/uploads — increase fs.inotify.max_user_watches
[Thu Oct 10 14:30:00 2024] [error] [cron] Job rotate_logs failed: PermissionError: [Errno 13] Permission denied: '/var/log/webapp/app.log'
[Thu Oct 10 14:35:17 2024] [error] [auth] JWT decode failed: Signature verification failed (IP: 172.16.0.3)
[Thu Oct 10 14:40:02 2024] [warn]  [http] Upstream response time exceeded threshold: 3450ms for GET /api/analytics
[Thu Oct 10 14:45:55 2024] [error] [db] Deadlock detected between transactions 8821 and 8845; rolling back transaction 8845
[Thu Oct 10 14:50:09 2024] [error] [storage] Failed to write temp file: No space left on device (/var/tmp/upload-abc123)
[Thu Oct 10 14:55:33 2024] [crit]  [main] Out of memory: kill process 18345 (webapp) score 890 or sacrifice child
[Thu Oct 10 14:55:34 2024] [error] [main] Process terminated by OOM killer
[Thu Oct 10 14:55:40 2024] [warn]  [watchdog] Restarting webapp process after unexpected exit
[Thu Oct 10 14:55:45 2024] [info]  [main] Application restarted successfully
[Thu Oct 10 15:00:00 2024] [error] [cron] Job send_weekly_digest failed: recipient list is empty
[Thu Oct 10 15:10:22 2024] [warn]  [ssl] TLS certificate for app.internal expires in 14 days — please renew
EOF
done_ "logs/error.log created ($(wc -l < "$LAB_DIR/logs/error.log") lines)"

# ─── logs/auth.log ────────────────────────────────────────────────────────────
info "Generating logs/auth.log ..."
cat > "$LAB_DIR/logs/auth.log" << 'EOF'
Oct 10 13:50:01 webserver sshd[1823]: Accepted publickey for deploy from 10.0.0.100 port 52341 ssh2: RSA SHA256:AbCdEfGh1234567890
Oct 10 13:50:01 webserver sshd[1823]: pam_unix(sshd:session): session opened for user deploy by (uid=0)
Oct 10 13:51:12 webserver sudo: frank : TTY=pts/0 ; PWD=/home/frank ; USER=root ; COMMAND=/usr/bin/systemctl status nginx
Oct 10 13:52:00 webserver sshd[2001]: Invalid user admin from 198.51.100.200 port 43210
Oct 10 13:52:00 webserver sshd[2001]: Connection closed by invalid user admin 198.51.100.200 port 43210 [preauth]
Oct 10 13:52:01 webserver sshd[2002]: Invalid user admin from 198.51.100.200 port 43211
Oct 10 13:52:01 webserver sshd[2002]: Connection closed by invalid user admin 198.51.100.200 port 43211 [preauth]
Oct 10 13:52:02 webserver sshd[2003]: Invalid user root from 198.51.100.200 port 43212
Oct 10 13:52:02 webserver sshd[2003]: Connection closed by invalid user root 198.51.100.200 port 43212 [preauth]
Oct 10 13:52:03 webserver sshd[2004]: Invalid user ubuntu from 198.51.100.200 port 43213
Oct 10 13:52:04 webserver sshd[2004]: Connection closed by invalid user ubuntu 198.51.100.200 port 43213 [preauth]
Oct 10 13:52:10 webserver sshd[2010]: error: maximum authentication attempts exceeded for root from 198.51.100.200 port 43220 ssh2
Oct 10 13:52:10 webserver sshd[2010]: Disconnecting authenticating user root 198.51.100.200 port 43220: Too many authentication failures [preauth]
Oct 10 13:55:00 webserver sshd[2100]: Accepted publickey for frank from 192.168.1.10 port 54321 ssh2: ED25519 SHA256:XyZaBcDe9876543210
Oct 10 13:55:00 webserver sshd[2100]: pam_unix(sshd:session): session opened for user frank by (uid=0)
Oct 10 13:55:00 webserver systemd-logind[456]: New session 14 of user frank.
Oct 10 13:56:30 webserver sudo: frank : TTY=pts/1 ; PWD=/var/log ; USER=root ; COMMAND=/bin/cat /var/log/auth.log
Oct 10 13:58:00 webserver sudo: frank : TTY=pts/1 ; PWD=/etc/nginx ; USER=root ; COMMAND=/usr/sbin/nginx -t
Oct 10 13:58:05 webserver sudo: frank : TTY=pts/1 ; PWD=/etc/nginx ; USER=root ; COMMAND=/usr/bin/systemctl reload nginx
Oct 10 14:00:00 webserver sshd[2200]: Accepted publickey for alice from 203.0.113.42 port 61234 ssh2: ED25519 SHA256:MnOpQrSt5432109876
Oct 10 14:00:00 webserver sshd[2200]: pam_unix(sshd:session): session opened for user alice by (uid=0)
Oct 10 14:02:15 webserver sudo: alice : TTY=pts/2 ; PWD=/home/alice ; USER=root ; COMMAND=/usr/bin/apt-get update
Oct 10 14:03:00 webserver sudo: alice : TTY=pts/2 ; PWD=/home/alice ; USER=root ; COMMAND=/usr/bin/apt-get upgrade -y
Oct 10 14:10:00 webserver sshd[2300]: Failed password for bob from 10.0.0.22 port 55000 ssh2
Oct 10 14:10:01 webserver sshd[2301]: Failed password for bob from 10.0.0.22 port 55001 ssh2
Oct 10 14:10:02 webserver sshd[2302]: Failed password for bob from 10.0.0.22 port 55002 ssh2
Oct 10 14:10:02 webserver pam_unix(sshd:auth): authentication failure; logname= uid=0 euid=0 tty=ssh ruser= rhost=10.0.0.22 user=bob
Oct 10 14:10:03 webserver sshd[2302]: error: maximum authentication attempts exceeded for bob from 10.0.0.22 port 55002 ssh2
Oct 10 14:15:00 webserver sudo: frank : TTY=pts/1 ; PWD=/tmp ; USER=root ; COMMAND=/usr/bin/journalctl -u webapp -n 100
Oct 10 14:20:00 webserver sshd[2100]: pam_unix(sshd:session): session closed for user frank
Oct 10 14:20:00 webserver systemd-logind[456]: Session 14 logged out. Waiting for processes to exit.
Oct 10 14:25:00 webserver useradd[2400]: new user: name=deploy2, UID=1003, GID=1003, home=/home/deploy2, shell=/bin/bash
Oct 10 14:25:01 webserver passwd[2401]: pam_unix(passwd:chauthtok): password changed for deploy2
Oct 10 14:30:00 webserver sshd[2500]: Accepted publickey for deploy from 10.0.0.100 port 52399 ssh2: RSA SHA256:AbCdEfGh1234567890
Oct 10 14:30:00 webserver sshd[2500]: pam_unix(sshd:session): session opened for user deploy by (uid=0)
Oct 10 14:35:00 webserver sudo: deploy : TTY=pts/3 ; PWD=/opt/webapp ; USER=root ; COMMAND=/usr/bin/systemctl restart webapp
Oct 10 14:35:05 webserver sudo: deploy : TTY=pts/3 ; PWD=/opt/webapp ; USER=root ; COMMAND=/usr/bin/systemctl status webapp
Oct 10 14:45:00 webserver sshd[2200]: pam_unix(sshd:session): session closed for user alice
Oct 10 15:00:00 webserver sshd[2500]: pam_unix(sshd:session): session closed for user deploy
EOF
done_ "logs/auth.log created ($(wc -l < "$LAB_DIR/logs/auth.log") lines)"

# ─── data/users.csv ───────────────────────────────────────────────────────────
info "Generating data/users.csv ..."
cat > "$LAB_DIR/data/users.csv" << 'EOF'
id,name,email,role,department
1,Alice Johnson,alice.johnson@example.com,admin,Engineering
2,Bob Smith,bob.smith@example.com,developer,Engineering
3,Carol Williams,carol.williams@example.com,developer,Engineering
4,David Brown,david.brown@example.com,devops,Operations
5,Eve Davis,eve.davis@example.com,devops,Operations
6,Frank Miller,frank.miller@example.com,manager,Engineering
7,Grace Wilson,grace.wilson@example.com,developer,Engineering
8,Henry Moore,henry.moore@example.com,developer,Engineering
9,Iris Taylor,iris.taylor@example.com,analyst,Data
10,James Anderson,james.anderson@example.com,analyst,Data
11,Karen Thomas,karen.thomas@example.com,designer,Product
12,Liam Jackson,liam.jackson@example.com,developer,Engineering
13,Mia White,mia.white@example.com,product_manager,Product
14,Noah Harris,noah.harris@example.com,devops,Operations
15,Olivia Martin,olivia.martin@example.com,developer,Engineering
16,Peter Garcia,peter.garcia@example.com,security,Security
17,Quinn Martinez,quinn.martinez@example.com,developer,Engineering
18,Rachel Robinson,rachel.robinson@example.com,manager,Operations
19,Sam Clark,sam.clark@example.com,sre,Operations
20,Tina Lewis,tina.lewis@example.com,developer,Engineering
EOF
done_ "data/users.csv created ($(wc -l < "$LAB_DIR/data/users.csv") lines)"

# ─── data/servers.csv ─────────────────────────────────────────────────────────
info "Generating data/servers.csv ..."
cat > "$LAB_DIR/data/servers.csv" << 'EOF'
hostname,ip,os,env,status
web-prod-01,10.0.1.10,Ubuntu 22.04,production,running
web-prod-02,10.0.1.11,Ubuntu 22.04,production,running
web-prod-03,10.0.1.12,Ubuntu 22.04,production,stopped
api-prod-01,10.0.2.10,Debian 12,production,running
api-prod-02,10.0.2.11,Debian 12,production,running
db-prod-01,10.0.3.10,Rocky Linux 9,production,running
db-prod-02,10.0.3.11,Rocky Linux 9,production,running
cache-prod-01,10.0.4.10,Ubuntu 22.04,production,running
web-staging-01,10.1.1.10,Ubuntu 22.04,staging,running
api-staging-01,10.1.2.10,Debian 12,staging,running
db-staging-01,10.1.3.10,Rocky Linux 9,staging,running
web-dev-01,10.2.1.10,Ubuntu 22.04,development,running
api-dev-01,10.2.2.10,Debian 12,development,running
db-dev-01,10.2.3.10,Rocky Linux 9,development,stopped
monitor-01,10.0.5.10,Ubuntu 22.04,production,running
EOF
done_ "data/servers.csv created ($(wc -l < "$LAB_DIR/data/servers.csv") lines)"

# ─── data/metrics.json ────────────────────────────────────────────────────────
info "Generating data/metrics.json ..."
cat > "$LAB_DIR/data/metrics.json" << 'EOF'
[
  {
    "hostname": "web-prod-01",
    "timestamp": "2024-10-10T14:00:00Z",
    "cpu_percent": 42.3,
    "memory_used_mb": 3421,
    "memory_total_mb": 8192,
    "disk_used_gb": 28.4,
    "disk_total_gb": 100,
    "load_avg_1m": 1.23,
    "network_rx_mb": 234.5,
    "network_tx_mb": 89.3
  },
  {
    "hostname": "web-prod-02",
    "timestamp": "2024-10-10T14:00:00Z",
    "cpu_percent": 38.7,
    "memory_used_mb": 3102,
    "memory_total_mb": 8192,
    "disk_used_gb": 27.1,
    "disk_total_gb": 100,
    "load_avg_1m": 1.05,
    "network_rx_mb": 198.2,
    "network_tx_mb": 76.4
  },
  {
    "hostname": "api-prod-01",
    "timestamp": "2024-10-10T14:00:00Z",
    "cpu_percent": 71.2,
    "memory_used_mb": 6890,
    "memory_total_mb": 16384,
    "disk_used_gb": 45.6,
    "disk_total_gb": 200,
    "load_avg_1m": 3.41,
    "network_rx_mb": 567.8,
    "network_tx_mb": 432.1
  },
  {
    "hostname": "api-prod-02",
    "timestamp": "2024-10-10T14:00:00Z",
    "cpu_percent": 68.9,
    "memory_used_mb": 7012,
    "memory_total_mb": 16384,
    "disk_used_gb": 44.3,
    "disk_total_gb": 200,
    "load_avg_1m": 3.22,
    "network_rx_mb": 543.2,
    "network_tx_mb": 421.7
  },
  {
    "hostname": "db-prod-01",
    "timestamp": "2024-10-10T14:00:00Z",
    "cpu_percent": 55.4,
    "memory_used_mb": 28340,
    "memory_total_mb": 32768,
    "disk_used_gb": 412.3,
    "disk_total_gb": 1000,
    "load_avg_1m": 2.87,
    "network_rx_mb": 890.4,
    "network_tx_mb": 1234.5
  },
  {
    "hostname": "db-prod-02",
    "timestamp": "2024-10-10T14:00:00Z",
    "cpu_percent": 23.1,
    "memory_used_mb": 26780,
    "memory_total_mb": 32768,
    "disk_used_gb": 398.7,
    "disk_total_gb": 1000,
    "load_avg_1m": 1.12,
    "network_rx_mb": 345.6,
    "network_tx_mb": 890.2
  },
  {
    "hostname": "cache-prod-01",
    "timestamp": "2024-10-10T14:00:00Z",
    "cpu_percent": 12.8,
    "memory_used_mb": 14560,
    "memory_total_mb": 16384,
    "disk_used_gb": 5.2,
    "disk_total_gb": 50,
    "load_avg_1m": 0.43,
    "network_rx_mb": 1234.5,
    "network_tx_mb": 987.6
  },
  {
    "hostname": "web-staging-01",
    "timestamp": "2024-10-10T14:00:00Z",
    "cpu_percent": 8.2,
    "memory_used_mb": 1234,
    "memory_total_mb": 4096,
    "disk_used_gb": 12.3,
    "disk_total_gb": 50,
    "load_avg_1m": 0.21,
    "network_rx_mb": 23.4,
    "network_tx_mb": 12.1
  },
  {
    "hostname": "api-staging-01",
    "timestamp": "2024-10-10T14:00:00Z",
    "cpu_percent": 15.3,
    "memory_used_mb": 2340,
    "memory_total_mb": 8192,
    "disk_used_gb": 18.9,
    "disk_total_gb": 100,
    "load_avg_1m": 0.56,
    "network_rx_mb": 45.6,
    "network_tx_mb": 34.2
  },
  {
    "hostname": "monitor-01",
    "timestamp": "2024-10-10T14:00:00Z",
    "cpu_percent": 31.5,
    "memory_used_mb": 5678,
    "memory_total_mb": 8192,
    "disk_used_gb": 234.5,
    "disk_total_gb": 500,
    "load_avg_1m": 1.34,
    "network_rx_mb": 123.4,
    "network_tx_mb": 56.7
  }
]
EOF
done_ "data/metrics.json created"

# ─── configs/app.conf ─────────────────────────────────────────────────────────
info "Generating configs/app.conf ..."
cat > "$LAB_DIR/configs/app.conf" << 'EOF'
# Application Configuration File
# Generated for Linux 101 lab exercises

[server]
host = 0.0.0.0
port = 8080
workers = 4
timeout = 30
max_connections = 1000
debug = false
log_requests = true

[database]
host = db.internal
port = 5432
name = webapp_prod
user = webapp
password = CHANGE_ME_IN_PRODUCTION
pool_size = 10
pool_timeout = 30
ssl_mode = require

[cache]
backend = redis
host = cache.internal
port = 6379
db = 0
password =
max_connections = 50
ttl = 300

[logging]
level = INFO
format = json
output = /var/log/webapp/app.log
max_size_mb = 100
rotate_count = 7

[storage]
backend = local
path = /var/webapp/uploads
max_upload_size_mb = 50
allowed_extensions = jpg,jpeg,png,gif,pdf,txt,csv

[email]
smtp_host = smtp.internal
smtp_port = 587
use_tls = true
from_address = noreply@example.com
from_name = WebApp Notifications
EOF
done_ "configs/app.conf created"

# ─── configs/nginx.conf ───────────────────────────────────────────────────────
info "Generating configs/nginx.conf ..."
cat > "$LAB_DIR/configs/nginx.conf" << 'EOF'
# Nginx Configuration
# Linux 101 lab sample

user www-data;
worker_processes auto;
pid /run/nginx.pid;

events {
    worker_connections 1024;
    use epoll;
    multi_accept on;
}

http {
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 65;
    types_hash_max_size 2048;
    server_tokens off;

    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    log_format main '$remote_addr - $remote_user [$time_local] "$request" '
                    '$status $body_bytes_sent "$http_referer" '
                    '"$http_user_agent" "$http_x_forwarded_for"';

    access_log /var/log/nginx/access.log main;
    error_log  /var/log/nginx/error.log warn;

    gzip on;
    gzip_disable "msie6";
    gzip_types text/plain text/css application/json application/javascript text/xml;

    upstream backend {
        least_conn;
        server 10.0.2.10:8080 weight=3;
        server 10.0.2.11:8080 weight=3;
        keepalive 32;
    }

    server {
        listen 80;
        server_name app.example.com;
        return 301 https://$host$request_uri;
    }

    server {
        listen 443 ssl http2;
        server_name app.example.com;

        ssl_certificate     /etc/ssl/certs/app.example.com.crt;
        ssl_certificate_key /etc/ssl/private/app.example.com.key;
        ssl_protocols       TLSv1.2 TLSv1.3;
        ssl_ciphers         HIGH:!aNULL:!MD5;

        root /var/webapp/static;

        location /static/ {
            expires 30d;
            add_header Cache-Control "public, immutable";
        }

        location /api/ {
            proxy_pass         http://backend;
            proxy_set_header   Host $host;
            proxy_set_header   X-Real-IP $remote_addr;
            proxy_set_header   X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header   X-Forwarded-Proto $scheme;
            proxy_read_timeout 30s;
            proxy_connect_timeout 5s;
        }

        location / {
            try_files $uri $uri/ /index.html;
        }

        location /health {
            access_log off;
            return 200 "OK\n";
            add_header Content-Type text/plain;
        }
    }
}
EOF
done_ "configs/nginx.conf created"

# ─── configs/.env ─────────────────────────────────────────────────────────────
info "Generating configs/.env ..."
cat > "$LAB_DIR/configs/.env" << 'EOF'
# Environment Variables — Linux 101 Lab Sample
# Never commit real secrets to version control.

APP_ENV=development
APP_PORT=8080
APP_SECRET_KEY=dev-secret-key-change-in-production
APP_DEBUG=true

DATABASE_URL=postgresql://webapp:devpassword@localhost:5432/webapp_dev
DATABASE_POOL_SIZE=5

REDIS_URL=redis://localhost:6379/0
REDIS_TTL=300

SMTP_HOST=localhost
SMTP_PORT=1025
SMTP_USE_TLS=false
SMTP_USER=
SMTP_PASSWORD=

AWS_ACCESS_KEY_ID=AKIAIOSFODNN7EXAMPLE
AWS_SECRET_ACCESS_KEY=wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
AWS_DEFAULT_REGION=us-east-1
S3_BUCKET=webapp-dev-uploads

LOG_LEVEL=DEBUG
LOG_FORMAT=text

FEATURE_NEW_DASHBOARD=true
FEATURE_BETA_API=false
FEATURE_DARK_MODE=true

RATE_LIMIT_REQUESTS=100
RATE_LIMIT_WINDOW=60
EOF
done_ "configs/.env created"

# ─── project files ────────────────────────────────────────────────────────────
info "Generating projects/webapp/src/app.py ..."
cat > "$LAB_DIR/projects/webapp/src/app.py" << 'EOF'
#!/usr/bin/env python3
"""
Simple Flask web application — Linux 101 lab sample project.
"""
import os
import logging
from flask import Flask, jsonify, request

logging.basicConfig(
    level=os.getenv("LOG_LEVEL", "INFO"),
    format="%(asctime)s %(levelname)s [%(name)s] %(message)s",
)
logger = logging.getLogger(__name__)

app = Flask(__name__)


@app.route("/health")
def health():
    return jsonify({"status": "ok"}), 200


@app.route("/api/users", methods=["GET"])
def list_users():
    logger.info("GET /api/users")
    users = [
        {"id": 1, "name": "Alice Johnson", "role": "admin"},
        {"id": 2, "name": "Bob Smith", "role": "developer"},
    ]
    return jsonify(users), 200


@app.route("/api/users/<int:user_id>", methods=["GET"])
def get_user(user_id):
    logger.info("GET /api/users/%d", user_id)
    if user_id == 1:
        return jsonify({"id": 1, "name": "Alice Johnson", "role": "admin"}), 200
    return jsonify({"error": "User not found"}), 404


if __name__ == "__main__":
    port = int(os.getenv("APP_PORT", 8080))
    debug = os.getenv("APP_DEBUG", "false").lower() == "true"
    logger.info("Starting application on port %d", port)
    app.run(host="0.0.0.0", port=port, debug=debug)
EOF

info "Generating projects/webapp/requirements.txt ..."
cat > "$LAB_DIR/projects/webapp/requirements.txt" << 'EOF'
flask==3.0.3
gunicorn==22.0.0
psycopg2-binary==2.9.9
redis==5.0.7
python-dotenv==1.0.1
EOF

info "Generating projects/webapp/Dockerfile ..."
cat > "$LAB_DIR/projects/webapp/Dockerfile" << 'EOF'
FROM python:3.11-slim

WORKDIR /app

RUN addgroup --system webapp && adduser --system --ingroup webapp webapp

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY src/ ./src/

RUN chown -R webapp:webapp /app
USER webapp

EXPOSE 8080

CMD ["gunicorn", "--bind", "0.0.0.0:8080", "--workers", "4", "--timeout", "30", "src.app:app"]
EOF

info "Generating projects/scripts/deploy.sh ..."
cat > "$LAB_DIR/projects/scripts/deploy.sh" << 'EOF'
#!/bin/bash
# deploy.sh — sample deployment script for Linux 101 exercises
set -euo pipefail

APP_NAME="webapp"
DEPLOY_DIR="/opt/${APP_NAME}"
SERVICE_NAME="${APP_NAME}.service"
BACKUP_DIR="/opt/backups/${APP_NAME}"

log()  { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"; }
error() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR: $*" >&2; }

check_prerequisites() {
    log "Checking prerequisites..."
    for cmd in python3 pip3 systemctl; do
        if ! command -v "$cmd" &>/dev/null; then
            error "Required command not found: $cmd"
            exit 1
        fi
    done
    log "Prerequisites OK"
}

backup_current() {
    log "Backing up current deployment..."
    mkdir -p "$BACKUP_DIR"
    if [[ -d "$DEPLOY_DIR" ]]; then
        tar -czf "${BACKUP_DIR}/${APP_NAME}-$(date +%Y%m%d%H%M%S).tar.gz" \
            -C "$(dirname "$DEPLOY_DIR")" "$(basename "$DEPLOY_DIR")"
        log "Backup created in $BACKUP_DIR"
    else
        log "No existing deployment to back up"
    fi
}

deploy() {
    log "Deploying ${APP_NAME}..."
    mkdir -p "$DEPLOY_DIR"
    cp -r src/ "$DEPLOY_DIR/"
    cp requirements.txt "$DEPLOY_DIR/"
    pip3 install --quiet -r "$DEPLOY_DIR/requirements.txt"
    log "Files deployed to $DEPLOY_DIR"
}

restart_service() {
    log "Restarting ${SERVICE_NAME}..."
    if systemctl is-active --quiet "$SERVICE_NAME"; then
        systemctl restart "$SERVICE_NAME"
    else
        systemctl start "$SERVICE_NAME"
    fi
    log "Service ${SERVICE_NAME} is running"
}

main() {
    log "=== Starting deployment of ${APP_NAME} ==="
    check_prerequisites
    backup_current
    deploy
    restart_service
    log "=== Deployment complete ==="
}

main "$@"
EOF
chmod +x "$LAB_DIR/projects/scripts/deploy.sh"

info "Generating projects/scripts/backup.sh ..."
cat > "$LAB_DIR/projects/scripts/backup.sh" << 'EOF'
#!/bin/bash
# backup.sh — sample backup script for Linux 101 exercises
set -euo pipefail

BACKUP_ROOT="${BACKUP_ROOT:-/opt/backups}"
RETENTION_DAYS="${RETENTION_DAYS:-30}"
TIMESTAMP=$(date +%Y%m%d%H%M%S)

log()  { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"; }
error() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR: $*" >&2; }

backup_directory() {
    local src="$1"
    local name="$2"
    local dest="${BACKUP_ROOT}/${name}"

    if [[ ! -d "$src" ]]; then
        error "Source directory does not exist: $src"
        return 1
    fi

    mkdir -p "$dest"
    local archive="${dest}/${name}-${TIMESTAMP}.tar.gz"
    log "Backing up $src -> $archive"
    tar -czf "$archive" -C "$(dirname "$src")" "$(basename "$src")"
    log "Archive size: $(du -sh "$archive" | cut -f1)"
}

cleanup_old_backups() {
    local dir="$1"
    log "Removing backups older than ${RETENTION_DAYS} days in $dir..."
    find "$dir" -name "*.tar.gz" -mtime +"$RETENTION_DAYS" -delete
    log "Cleanup complete"
}

main() {
    log "=== Starting backup ==="
    backup_directory "/opt/webapp" "webapp"
    backup_directory "/etc/nginx" "nginx-config"
    cleanup_old_backups "$BACKUP_ROOT"
    log "=== Backup complete ==="
}

main "$@"
EOF
chmod +x "$LAB_DIR/projects/scripts/backup.sh"
done_ "Project files created"

# ─── large dummy files ────────────────────────────────────────────────────────
info "Creating large dummy files for disk usage exercises..."
dd if=/dev/urandom of="$LAB_DIR/data/bigfile1.dat" bs=1M count=5 status=none
dd if=/dev/urandom of="$LAB_DIR/data/bigfile2.dat" bs=1M count=3 status=none
done_ "data/bigfile1.dat (5 MB) and data/bigfile2.dat (3 MB) created"

# ─── aged files for find exercises ───────────────────────────────────────────
info "Setting file timestamps for find exercises..."
touch -d "10 days ago" "$LAB_DIR/logs/access.log"
touch -d "10 days ago" "$LAB_DIR/data/bigfile2.dat"
touch -d "30 days ago" "$LAB_DIR/logs/error.log"
touch -d "30 days ago" "$LAB_DIR/data/bigfile1.dat"
touch -d "30 days ago" "$LAB_DIR/configs/app.conf"
done_ "File timestamps adjusted"

# ─── summary ──────────────────────────────────────────────────────────────────
echo ""
echo "════════════════════════════════════════════════════════════════"
echo "  Linux 101 Lab — Setup Complete"
echo "════════════════════════════════════════════════════════════════"
echo ""
echo "  Lab directory : $LAB_DIR"
echo ""
echo "  Created:"
printf "  %-30s %s\n" "logs/access.log"       "$(wc -l < "$LAB_DIR/logs/access.log") lines"
printf "  %-30s %s\n" "logs/app.log"           "$(wc -l < "$LAB_DIR/logs/app.log") lines"
printf "  %-30s %s\n" "logs/error.log"         "$(wc -l < "$LAB_DIR/logs/error.log") lines"
printf "  %-30s %s\n" "logs/auth.log"          "$(wc -l < "$LAB_DIR/logs/auth.log") lines"
printf "  %-30s %s\n" "data/users.csv"         "$(wc -l < "$LAB_DIR/data/users.csv") rows"
printf "  %-30s %s\n" "data/servers.csv"       "$(wc -l < "$LAB_DIR/data/servers.csv") rows"
printf "  %-30s %s\n" "data/metrics.json"      "$(wc -c < "$LAB_DIR/data/metrics.json") bytes"
printf "  %-30s %s\n" "data/bigfile1.dat"      "$(du -sh "$LAB_DIR/data/bigfile1.dat" | cut -f1)"
printf "  %-30s %s\n" "data/bigfile2.dat"      "$(du -sh "$LAB_DIR/data/bigfile2.dat" | cut -f1)"
printf "  %-30s %s\n" "configs/app.conf"       "INI-style config"
printf "  %-30s %s\n" "configs/nginx.conf"     "Nginx config"
printf "  %-30s %s\n" "configs/.env"           "Environment variables"
printf "  %-30s %s\n" "projects/webapp/"       "Sample Python web app"
printf "  %-30s %s\n" "projects/scripts/"      "deploy.sh, backup.sh"
echo ""
echo "  Next steps:"
echo "    1. Run './lab/verify-setup.sh' to confirm everything is in order"
echo "    2. Open lessons/lesson-01-linux-fundamentals.md to begin"
echo ""
