# bloodgates

A fast, one-shot software craftsmanship gate built in [Blood](https://github.com/anomalyco/blood) for coding agents.

## Usage

```bash
bloodgates
bloodgates --dir /path/to/repo
```

## What it checks in one call
1. **Project Build & Tests:** Auto-detects **Blood**, **Rust**, **Node**, and **Python** projects and runs check + test.
2. **External Craftsmanship Tools:** Automatically runs `crapper`, `dryer`, and `mutator` when installed on `PATH`.
3. **Git Diff Hygiene:** Flags leftover `console.log(`, `debugger`, and `TODO: remove` in production files.
4. **Test-First & Scope Discipline:** Warns if production code changed with 0 test files touched, or if a single diff grows too large (>10 files or >400 added lines).
5. **Action Log:** Emits a compact `ACTION-LOG:` line ready for agent reports and commit messages.
