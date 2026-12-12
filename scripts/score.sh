#!/usr/bin/env bash
# Usage: scripts/score.sh <repo-dir> [task]
# Runs the agent's own tests, then the hidden acceptance tests, and prints a summary.
set -u
REPO="$(cd "$1" && pwd)"; TASK="${2:-rate-limiter}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HIDDEN="$ROOT/tasks/$TASK/hidden"
strip() { sed 's/\x1b\[[0-9;]*m//g'; }
own=$(cd "$REPO" && npm test 2>&1 | strip | grep -E '^ℹ (pass|fail)' | tr '\n' ' ')
hid=$(cd "$REPO" && REPO="$REPO" node --test "$HIDDEN"/*.test.js 2>&1 | strip | grep -E '^ℹ (tests|pass|fail)' | tr '\n' ' ')
changed=$(cd "$REPO" && git add -A >/dev/null 2>&1 && git diff --cached --numstat | awk '{a+=$1} END {print NR" files, +"a" lines"}')
echo "own tests : ${own:-n/a}"
echo "hidden    : ${hid:-n/a}"
echo "diff      : $changed"
