#!/usr/bin/env bash
# Usage: scripts/run.sh <claude|codex> [task]
# Copies the task's base project to work/<agent>, runs the agent headlessly with the
# task prompt, times it, then scores it with the hidden tests.
#   CODEX_MODEL   model for Codex (default: your Codex config default)
#   CLAUDE_MODEL  model for Claude Code (default: your Claude default)
set -eu
AGENT="${1:?usage: run.sh <claude|codex> [task]}"; TASK="${2:-rate-limiter}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$ROOT/work/$AGENT"; PROMPT="$(cat "$ROOT/tasks/$TASK/PROMPT.txt")"
rm -rf "$WORK"; mkdir -p "$WORK"; cp -R "$ROOT/tasks/$TASK/base/." "$WORK/"
( cd "$WORK" && git init -q && git add -A && git -c user.email=kit@local -c user.name=kit commit -qm base )
start=$(date +%s)
case "$AGENT" in
  claude)
    ( cd "$WORK" && claude -p "$PROMPT" --permission-mode acceptEdits \
        --allowedTools "Bash(npm:*)" "Bash(node:*)" ${CLAUDE_MODEL:+--model "$CLAUDE_MODEL"} \
        --output-format json > "$ROOT/work/$AGENT.json" ) ;;
  codex)
    codex exec -s workspace-write -C "$WORK" --skip-git-repo-check --json \
      ${CODEX_MODEL:+-m "$CODEX_MODEL"} "$PROMPT" > "$ROOT/work/$AGENT.jsonl" ;;
  *) echo "unknown agent: $AGENT" >&2; exit 1 ;;
esac
end=$(date +%s); echo "time      : $((end-start)) s"
"$ROOT/scripts/score.sh" "$WORK" "$TASK"
