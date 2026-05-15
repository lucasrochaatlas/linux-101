#!/bin/bash
# verify-setup.sh — verifies the Linux 101 lab environment is correctly set up

set -euo pipefail

LAB_DIR="$HOME/linux-101-lab"

# ─── colour helpers ───────────────────────────────────────────────────────────
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
RESET='\033[0m'

PASS=0
FAIL=0

pass() { echo -e "  ${GREEN}✓${RESET}  $*"; PASS=$((PASS+1)); }
fail() { echo -e "  ${RED}✗${RESET}  $*"; FAIL=$((FAIL+1)); }
warn() { echo -e "  ${YELLOW}!${RESET}  $*"; }

# ─── helpers ──────────────────────────────────────────────────────────────────
check_tool() {
    local cmd="$1"
    local required="${2:-required}"   # "required" | "optional"
    if command -v "$cmd" &>/dev/null; then
        pass "Tool available: $cmd"
    elif [[ "$required" == "optional" ]]; then
        warn "Tool not found (optional): $cmd"
    else
        fail "Tool not found: $cmd"
    fi
}

check_file() {
    local path="$1"
    local description="$2"
    if [[ -f "$path" ]]; then
        pass "$description exists: $path"
    else
        fail "$description missing: $path"
    fi
}

check_dir() {
    local path="$1"
    local description="$2"
    if [[ -d "$path" ]]; then
        pass "$description exists: $path"
    else
        fail "$description missing: $path"
    fi
}

check_nonempty() {
    local path="$1"
    local description="$2"
    if [[ -s "$path" ]]; then
        pass "$description is non-empty: $path"
    else
        fail "$description is empty or missing: $path"
    fi
}

# ─── section 1: required tools ───────────────────────────────────────────────
echo ""
echo "── Required Tools ──────────────────────────────────────────────"
check_tool bash
check_tool grep
check_tool awk
check_tool sed
check_tool cut
check_tool sort
check_tool uniq
check_tool find
check_tool tar
check_tool gzip
check_tool curl
check_tool ssh
check_tool ps
check_tool du
check_tool df

# ─── section 2: optional tools (warn, do not fail) ────────────────────────────
echo ""
echo "── Optional Tools (warnings only) ─────────────────────────────"
check_tool top      optional
check_tool systemctl optional
check_tool nc       optional
check_tool lsof     optional
check_tool rsync    optional
check_tool jq       optional
check_tool vim      optional
check_tool htop     optional

# ─── section 3: lab directory ─────────────────────────────────────────────────
echo ""
echo "── Lab Directory ───────────────────────────────────────────────"
check_dir "$LAB_DIR"                      "Lab root"
check_dir "$LAB_DIR/logs"                 "logs/"
check_dir "$LAB_DIR/data"                 "data/"
check_dir "$LAB_DIR/configs"              "configs/"
check_dir "$LAB_DIR/projects/webapp"      "projects/webapp/"
check_dir "$LAB_DIR/projects/webapp/src"  "projects/webapp/src/"
check_dir "$LAB_DIR/projects/scripts"     "projects/scripts/"

# ─── section 4: log files ─────────────────────────────────────────────────────
echo ""
echo "── Log Files ───────────────────────────────────────────────────"
check_nonempty "$LAB_DIR/logs/access.log" "logs/access.log"
check_nonempty "$LAB_DIR/logs/app.log"    "logs/app.log"
check_nonempty "$LAB_DIR/logs/error.log"  "logs/error.log"
check_nonempty "$LAB_DIR/logs/auth.log"   "logs/auth.log"

# Validate access.log has the expected structure (HTTP status codes present)
if grep -qE '"(GET|POST|PUT|DELETE|PATCH) ' "$LAB_DIR/logs/access.log" 2>/dev/null; then
    pass "logs/access.log contains HTTP request entries"
else
    fail "logs/access.log does not look like an HTTP access log"
fi

# Validate app.log has log levels
if grep -qE '(INFO|WARN|ERROR)' "$LAB_DIR/logs/app.log" 2>/dev/null; then
    pass "logs/app.log contains INFO/WARN/ERROR entries"
else
    fail "logs/app.log does not contain expected log levels"
fi

# ─── section 5: data files ───────────────────────────────────────────────────
echo ""
echo "── Data Files ──────────────────────────────────────────────────"
check_nonempty "$LAB_DIR/data/users.csv"    "data/users.csv"
check_nonempty "$LAB_DIR/data/servers.csv"  "data/servers.csv"
check_nonempty "$LAB_DIR/data/metrics.json" "data/metrics.json"
check_file     "$LAB_DIR/data/bigfile1.dat" "data/bigfile1.dat"
check_file     "$LAB_DIR/data/bigfile2.dat" "data/bigfile2.dat"

# Validate CSV headers
if head -1 "$LAB_DIR/data/users.csv" 2>/dev/null | grep -q "^id,name,email"; then
    pass "data/users.csv has expected CSV header"
else
    fail "data/users.csv is missing the expected header (id,name,email,...)"
fi

if head -1 "$LAB_DIR/data/servers.csv" 2>/dev/null | grep -q "^hostname,ip"; then
    pass "data/servers.csv has expected CSV header"
else
    fail "data/servers.csv is missing the expected header (hostname,ip,...)"
fi

# Validate bigfiles are reasonably large (>= 1 MB)
if [[ -f "$LAB_DIR/data/bigfile1.dat" ]]; then
    size=$(wc -c < "$LAB_DIR/data/bigfile1.dat")
    if (( size >= 1048576 )); then
        pass "data/bigfile1.dat is at least 1 MB (${size} bytes)"
    else
        fail "data/bigfile1.dat is smaller than expected (${size} bytes)"
    fi
fi

# ─── section 6: config files ─────────────────────────────────────────────────
echo ""
echo "── Config Files ────────────────────────────────────────────────"
check_nonempty "$LAB_DIR/configs/app.conf"   "configs/app.conf"
check_nonempty "$LAB_DIR/configs/nginx.conf" "configs/nginx.conf"
check_file     "$LAB_DIR/configs/.env"       "configs/.env"

# Validate INI sections in app.conf
if grep -q '^\[server\]' "$LAB_DIR/configs/app.conf" 2>/dev/null; then
    pass "configs/app.conf contains [server] section"
else
    fail "configs/app.conf is missing the [server] section"
fi

# ─── section 7: project files ────────────────────────────────────────────────
echo ""
echo "── Project Files ───────────────────────────────────────────────"
check_file "$LAB_DIR/projects/webapp/src/app.py"       "projects/webapp/src/app.py"
check_file "$LAB_DIR/projects/webapp/requirements.txt" "projects/webapp/requirements.txt"
check_file "$LAB_DIR/projects/webapp/Dockerfile"       "projects/webapp/Dockerfile"
check_file "$LAB_DIR/projects/scripts/deploy.sh"       "projects/scripts/deploy.sh"
check_file "$LAB_DIR/projects/scripts/backup.sh"       "projects/scripts/backup.sh"

# Validate scripts are executable
if [[ -x "$LAB_DIR/projects/scripts/deploy.sh" ]]; then
    pass "projects/scripts/deploy.sh is executable"
else
    fail "projects/scripts/deploy.sh is not executable (run: chmod +x)"
fi

if [[ -x "$LAB_DIR/projects/scripts/backup.sh" ]]; then
    pass "projects/scripts/backup.sh is executable"
else
    fail "projects/scripts/backup.sh is not executable (run: chmod +x)"
fi

# ─── summary ─────────────────────────────────────────────────────────────────
echo ""
echo "════════════════════════════════════════════════════════════════"
TOTAL=$(( PASS + FAIL ))
if (( FAIL == 0 )); then
    echo -e "  ${GREEN}All ${TOTAL} checks passed.${RESET} Lab is ready — start with Lesson 1!"
else
    echo -e "  ${GREEN}${PASS} checks passed${RESET}, ${RED}${FAIL} checks failed${RESET} (${TOTAL} total)"
    echo ""
    echo "  To regenerate the lab data, run:"
    echo "    ./lab/setup.sh"
fi
echo "════════════════════════════════════════════════════════════════"
echo ""

(( FAIL == 0 ))
