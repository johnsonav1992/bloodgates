# ubgate

A one-shot quality gate CLI built in [Blood](https://github.com/anomalyco/blood) for coding agents.

## Usage

```bash
ubgate
ubgate --dir /path/to/repo
```

Auto-detects **Blood**, **Rust**, **Node**, and **Python** projects, runs typecheck + tests, audits `git diff` for leftover debug statements (`console.log(`, `debugger`, `TODO: remove`), warns if code files changed with zero test files touched, and prints a compact `PASS` / `FAIL` verdict.
