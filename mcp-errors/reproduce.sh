#!/usr/bin/env bash
# Reproduces seven common "Claude Code MCP server not connecting" messages in an isolated config.
# Needs: claude (Claude Code), node, python3. Does not touch your real Claude config (uses a temp CLAUDE_CONFIG_DIR).
# Usage: ./mcp-errors/reproduce.sh
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; T="$(mktemp -d)"; export CLAUDE_CONFIG_DIR="$T/cfg"; mkdir -p "$CLAUDE_CONFIG_DIR"
python3 "$HERE/auth401.py" >/dev/null 2>&1 & AUTH_PID=$!; sleep 1
proj(){ mkdir -p "$T/$1"; cp "$HERE/server.js" "$T/$1/server.js"; }
list(){ echo; echo "=== $1"; ( cd "$T/$2" && ${3:-} timeout 120 claude mcp list 2>&1 | grep -v '^$' | grep -v 'Checking MCP' ); }
proj ok;       ( cd "$T/ok"       && claude mcp add demo -- node server.js >/dev/null 2>&1 )
proj enoent;   ( cd "$T/enoent"   && claude mcp add demo -- nodee server.js >/dev/null 2>&1 )
proj closed;   ( cd "$T/closed"   && claude mcp add demo -- node ./servr.js >/dev/null 2>&1 )
proj auth;     ( cd "$T/auth"     && claude mcp add --transport http demo http://127.0.0.1:8931/mcp >/dev/null 2>&1 )
proj slow;     ( cd "$T/slow"     && claude mcp add demo -e START_DELAY=12000 -- node server.js >/dev/null 2>&1 )
proj pending;  printf '{"mcpServers":{"demo":{"command":"node","args":["server.js"]}}}' > "$T/pending/.mcp.json"
proj badjson;  printf '{"mcpServers":{"demo":{"command":"node","args":["server.js"],}}}' > "$T/badjson/.mcp.json"
proj envvar;   printf '{"mcpServers":{"demo":{"command":"node","args":["server.js"],"env":{"API_KEY":"${DEMO_API_KEY}"}}}}' > "$T/envvar/.mcp.json"
list "baseline (works)" ok
list "1. command not found" enoent
list "2. server starts then exits" closed
list "3. HTTP server needs auth" auth
list "4. slow startup, default timeout" slow
list "4b. slow startup, MCP_TIMEOUT=3000 (too short)" slow "env MCP_TIMEOUT=3000"
list "4c. slow startup, MCP_TIMEOUT=30000 (fixed)" slow "env MCP_TIMEOUT=30000"
list "5. project .mcp.json not approved yet" pending
list "6. invalid JSON in .mcp.json" badjson
list "7. missing environment variable" envvar
kill "$AUTH_PID" 2>/dev/null; echo; echo "Temp files left in $T (safe to delete)"
