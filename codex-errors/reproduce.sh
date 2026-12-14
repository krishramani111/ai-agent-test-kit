#!/usr/bin/env bash
# Reproduces common "Codex CLI not working" messages using a throwaway CODEX_HOME and a throwaway folder.
# Needs: codex (tested on 0.172.0). Never touches your real ~/.codex. Makes no model calls: the only network
# request is one that OpenAI rejects with 401 (invalid key / no key), so it costs nothing.
# Usage: ./codex-errors/reproduce.sh
set -u
T="$(mktemp -d)"; export CODEX_HOME="$T/home"; mkdir -p "$CODEX_HOME" "$T/work" "$T/repo"
( cd "$T/repo" && git init -q )
# run <title> <cmd...>: prints the first lines of output; with LAST=1 prints only the final "ERROR: unexpected status" line
run(){ echo; echo "=== $1"; shift
  if [ "${LAST:-0}" = 1 ]; then ( cd "$WORKDIR" && "$@" 2>&1 | grep '^ERROR: unexpected status' | tail -1 | sed -e "s#/private$T#<tmp>#g" -e "s#$T#<tmp>#g" )
  else ( cd "$WORKDIR" && "$@" 2>&1 | grep -v '^$' | sed -e "s#/private$T#<tmp>#g" -e "s#$T#<tmp>#g" | head -${LINES_MAX:-8} ); fi; }
WORKDIR="$T/work"

echo "codex version: $(codex --version)"
WORKDIR="$T/work" run "1. piping into bare codex" bash -c 'echo hi | codex "say hi"'
WORKDIR="$T/work" run "2. codex exec outside a git repo" codex exec "say hi"
WORKDIR="$T/work" run "login status with no login" codex login status
WORKDIR="$T/repo" LAST=1 run "3. not logged in (final error line)" codex exec "say hi"
WORKDIR="$T/repo" LAST=1 run "4. wrong API key (key is a fake string; final error line)" env CODEX_API_KEY=sk-bad-test-key codex exec "say hi"

printf 'model = "gpt-6.2-sol\nsandbox_mode = workspace-write\n' > "$CODEX_HOME/config.toml"
WORKDIR="$T/repo" run "5. invalid TOML" codex exec "say hi"
printf 'sandbox_mode = "workspace_write"\n' > "$CODEX_HOME/config.toml"
WORKDIR="$T/repo" run "6. wrong enum value (underscore instead of hyphen)" codex exec "say hi"
printf 'sandbxo_mode = "workspace-write"\n' > "$CODEX_HOME/config.toml"
WORKDIR="$T/repo" LINES_MAX=3 run "7a. typo in a key, default (silently ignored: Codex starts normally)" codex exec "say hi"
WORKDIR="$T/repo" run "7b. same typo with --strict-config" codex exec --strict-config "say hi"
WORKDIR="$T/repo" run "8. bad flag value" codex exec -s write "say hi"

printf 'sandbox_mode = "workspace-write"\napproval_policy = "on-request"\n' > "$CODEX_HOME/config.toml"
WORKDIR="$T/repo" LAST=1 run "known-good config loads with --strict-config (then stops at 401: no login)" codex exec --strict-config "say hi"
rm -rf "$T"
