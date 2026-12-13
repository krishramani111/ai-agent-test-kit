# AI Agent Test Kit

![Your AI agent says all tests pass. Believe it?](assets/cover.png)

AI coding agents grade their own homework: they write the code, write the tests, then report "all passing".
This kit gives you a fair judge: **hidden acceptance tests the agent never sees**, the same prompt for every agent,
and one script that runs the agent, times it, and scores the result.

Built for the series **7 Days of Claude Code vs Codex CLI**. Read the Day 1 write-up on Medium: [Your AI Coding Agent Says "All Tests Pass." Here's How to Check](https://medium.com/@krishramani111/your-ai-coding-agent-says-all-tests-pass-heres-how-to-check-free-test-kit-45b782bb6573). Day 1 results are below.

## Quick start

Needs Node 20+ and the agent CLIs you want to test ([Claude Code](https://docs.claude.com/en/docs/claude-code), [Codex CLI](https://github.com/openai/codex)), already logged in.

```bash
git clone https://github.com/krishramani111/ai-agent-test-kit
cd ai-agent-test-kit
./scripts/run.sh claude      # run Claude Code on the task, then score it
./scripts/run.sh codex       # run Codex CLI on the same task
```

Each run prints time, the agent's own test result, the hidden test result, and the diff size.
Optional: `CLAUDE_MODEL=... CODEX_MODEL=... ./scripts/run.sh codex`.

Score any project folder yourself: `./scripts/score.sh path/to/repo`.

## Compare models (cost vs result)

```bash
MODELS="claude-haiku-5-5 claude-sonnet-5-5 claude-opus-5-5" ./scripts/compare-models.sh
```

Runs the same task on each model with a clean config and prints time, Claude Code's cost estimate, and hidden-test passes. Results from our run: [`results/model-cost.json`](results/model-cost.json). Every model passed 12/12; the cost gap between cheapest and priciest was about 64x.

## Claude Code MCP errors, reproduced

[`mcp-errors/`](mcp-errors/) reproduces seven common "MCP server not connecting" messages in an isolated config and lists the fix for each: `./mcp-errors/reproduce.sh`.

## How it works

1. `tasks/<task>/base/` is a tiny project with one passing smoke test.
2. `tasks/<task>/PROMPT.txt` is the exact prompt given to every agent.
3. `tasks/<task>/hidden/` holds acceptance tests the agent never sees. They cover edge cases (window boundaries, memory cleanup, bad input), not just the happy path.
4. `scripts/run.sh` copies the base project to `work/<agent>/`, runs the agent headlessly, times it, then runs `scripts/score.sh`.

## Day 1 results (task: sliding-window rate limiter)

![Scoreboard](assets/scoreboard.png)

| | Claude Code | Codex CLI |
|---|---|---|
| Time | 40 s | 85 s |
| Cost | $0.63 | ~420k tokens (no dollar figure in exec mode) |
| Tests the agent wrote | 10 | 5 |
| Files changed | 4 | 2 |
| Hidden tests passed | 12 / 12 | 12 / 12 |

Raw numbers: [`results/day1.json`](results/day1.json). Models: Claude Opus 5.5 (Claude Code 2.1.308), gpt-6.2-sol (Codex CLI 0.172.0).

## Add your own task

Create `tasks/my-task/` with `base/` (starter project with `npm test`), `PROMPT.txt`, and `hidden/*.test.js`
(tests read the project path from the `REPO` env var, see the rate-limiter example), then run `./scripts/run.sh claude my-task`.
Tips: put the full spec in the prompt, write 8-12 edge-case tests, and keep them out of the project folder.

## Fair-test checklist

- Same prompt, same starting folder, no help while the agent works.
- Use a clean agent config. Personal settings, plugins and hooks leak into results.
- Check your default model works on your plan before a big run (a bad default fails in seconds).
- One run is an anecdote. Repeat 3 times if the answer matters.

## Limits

One task, one run each, one laptop. Codex does not print dollars in exec mode, so cost is compared in tokens only.
Both runs picked up the author's personal agent setup. Treat Day 1 as a worked example, not a benchmark.

MIT licensed.
