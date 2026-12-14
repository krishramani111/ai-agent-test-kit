# Codex CLI errors: reproduce them safely

`reproduce.sh` triggers eight common "Codex CLI not working" messages and prints what Codex says, so you can match your own error to a fix.

- Uses a throwaway `CODEX_HOME` and folder. Your real `~/.codex` is never touched.
- Makes no model calls. The only network requests are ones OpenAI rejects with 401 (no login, fake key), so it costs nothing.
- Tested on Codex CLI 0.172.0 (macOS). `example-output.txt` is my real output (request ids trimmed).

```bash
./codex-errors/reproduce.sh
```

| # | Message | Fix |
|---|---|---|
| 1 | `Error: stdin is not a terminal` | Use `codex exec`, not bare `codex`, when piping |
| 2 | `Not inside a trusted directory` | Use a git repo, or `--skip-git-repo-check` |
| 3 | `401 ... Missing bearer or basic authentication` | `codex login`, or `CODEX_API_KEY` |
| 4 | `401 ... Incorrect API key provided` | Replace the key |
| 5 | `Error loading config.toml: invalid basic string` | Fix the TOML at the printed line:column |
| 6 | ``unknown variant `workspace_write` `` | Values use hyphens: `workspace-write` |
| 7 | `unknown configuration field` | Typos are silent unless you pass `--strict-config` |
| 8 | `invalid value 'write' for '--sandbox'` | Use one of the listed values |

Known-good minimal config (loads under `--strict-config`):

```toml
sandbox_mode = "workspace-write"
approval_policy = "on-request"
```
