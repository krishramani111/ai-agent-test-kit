# Claude Code MCP "not connecting": 7 errors reproduced

`reproduce.sh` creates seven broken MCP setups in a temp folder and runs `claude mcp list` on each, so you can see the exact message and test the fix. It uses a temporary `CLAUDE_CONFIG_DIR`, so your real Claude Code config is not touched.

```bash
./mcp-errors/reproduce.sh
```

Needs `claude` (tested on Claude Code 2.1.332), Node and Python 3. Sample output: [`example-output.txt`](example-output.txt).

| Message | Cause | Fix |
|---|---|---|
| `ENOENT: Executable not found in $PATH` | Command is misspelled or not installed | Fix the command, or use its absolute path |
| `CONNECTION_CLOSED: Connection closed` | Server process started, then exited | Run the exact command in a terminal and read the error; check paths |
| `Dynamic Client Registration rejected (HTTP 401)` | HTTP server needs auth | Pass a header with `--header`, or run `claude mcp login <name>` for OAuth servers |
| `Request timed out` | Server is slower to start than the timeout | Raise `MCP_TIMEOUT` (milliseconds) |
| `Pending approval` | Server in `.mcp.json` is not approved yet | Run `claude` in the project and approve it |
| `MCP config is not a valid JSON` | Syntax error in `.mcp.json` | Fix the JSON (check with `jq . .mcp.json`) |
| `Missing environment variables: NAME` | `${NAME}` is not set in your shell | Export it before starting Claude Code |
