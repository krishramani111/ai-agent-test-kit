#!/usr/bin/env bash
# Usage: scripts/compare-models.sh [task]
# Runs the same task on several Claude models (clean config: no user hooks, plugins, skills or MCP),
# times each run, reads Claude Code's own cost estimate, and scores with the hidden tests.
#   MODELS="claude-haiku-5-5 claude-sonnet-5-5 ..."   models to compare (use ids your plan supports)
# Output: work/compare/summary.tsv
set -u
TASK="${1:-rate-limiter}"; ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MODELS="${MODELS:-claude-haiku-5-5 claude-sonnet-5-5 claude-opus-5-5}"
PROMPT="$(cat "$ROOT/tasks/$TASK/PROMPT.txt")"; OUT="$ROOT/work/compare"; mkdir -p "$OUT"
printf 'model\tseconds\tcost_usd\tturns\thidden\n' > "$OUT/summary.tsv"
for m in $MODELS; do
  W="$OUT/$m"; rm -rf "$W"; mkdir -p "$W"; cp -R "$ROOT/tasks/$TASK/base/." "$W/"
  ( cd "$W" && git init -q && git add -A && git -c user.email=k@l -c user.name=k commit -qm base )
  s=$(date +%s)
  ( cd "$W" && claude -p "$PROMPT" --model "$m" --setting-sources project --strict-mcp-config --disable-slash-commands \
      --no-session-persistence --permission-mode acceptEdits --allowedTools "Bash(npm:*)" "Bash(node:*)" \
      --output-format json > "$OUT/$m.json" 2> "$OUT/$m.err" < /dev/null )
  e=$(date +%s)
  cost=$(python3 -c "import json;d=json.load(open('$OUT/$m.json'));print(round(d.get('total_cost_usd',0),4),d.get('num_turns'))" 2>/dev/null || echo "? ?")
  hid=$("$ROOT/scripts/score.sh" "$W" "$TASK" | grep '^hidden' | sed 's/.*pass \([0-9]*\).*/\1/')
  printf '%s\t%s\t%s\t%s\t%s\n' "$m" "$((e-s))" "${cost% *}" "${cost#* }" "${hid:-?}" | tee -a "$OUT/summary.tsv"
done
