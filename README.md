# bloodgates

```text
     .      ___  _    ___   ___  ___   ___   _ _____ ___ ___
    / \    | _ )| |  / _ \ / _ \|   \ / __| /_\_   _| __/ __|
   / ' \   | _ \| |_| (_) | (_) | |) | (_ |/ _ \| | | _|\__ \
  |     |  |___/|____\___/ \___/|___/ \___/_/ \_\_| |___|___/
   \___/   Written in Blood  |  tests | crap | dry | diff
```

A fast, zero-config software craftsmanship gate **written in [Blood](https://github.com/anomalyco/blood)** — inspired by Uncle Bob's Clean Code principles and [`unclebob/ub-mode`](https://github.com/unclebob/ub-mode), designed to be effortless for **both humans and coding agents**.

Run one command before you commit or ship. `bloodgates` auto-detects your language, runs your checks and tests (with `CI=true` watch-mode protection and configurable timeouts), runs built-in **CRAP**, **DRY**, **Test-Quality/Mutation**, and **Git Diff** gates, and emits a compact `ACTION-LOG:` line (or `--json` for agents and CI).

## Quick Start

```bash
# Run in the current repo (streams live test output)
bloodgates

# Run in another repo
bloodgates --dir ~/path/to/repo

# Machine-readable JSON output (ideal for coding agents & CI)
bloodgates --json

# Fail with exit code 1 if any craftsmanship warnings exist
bloodgates --strict

# Custom per-step timeout (default: 120s) or disable ANSI colors
bloodgates --timeout 60 --no-color
```

### Example Output (Human)
```text
     .      ___  _    ___   ___  ___   ___   _ _____ ___ ___
    / \    | _ )| |  / _ \ / _ \|   \ / __| /_\_   _| __/ __|
   / ' \   | _ \| |_| (_) | (_) | |) | (_ |/ _ \| | | _|\__ \
  |     |  |___/|____\___/ \___/|___/ \___/_/ \_\_| |___|___/
   \___/   Written in Blood  |  tests | crap | dry | diff

[RUN] blood check
[RUN] blood test
[AUDIT] git diff, CRAP complexity, DRY blocks, test quality

BLOODGATES PASSED [Blood | 2 file(s) +42/-8]
  [PASS] blood check (5ms) - ok
  [PASS] blood test (34ms) - ok
  [PASS] crapper (0ms) - ok
  [PASS] dryer (0ms) - ok
  [PASS] mutator (0ms) - ok
ACTION-LOG: bloodgates PASS | blood check (ok, 5ms), blood test (ok, 34ms), crapper (ok, 0ms), dryer (ok, 0ms), mutator (ok, 0ms) | 2 file(s) +42/-8 | 0 warning(s)
```

### Example Output (Agent / `--json`)
```json
{"ok":true,"project":"Blood","diff":{"files":2,"added":42,"removed":8},"checks":[{"name":"blood check","ok":true,"elapsed_ms":5,"summary":"ok"},{"name":"blood test","ok":true,"elapsed_ms":34,"summary":"ok"},{"name":"crapper","ok":true,"elapsed_ms":0,"summary":"ok"},{"name":"dryer","ok":true,"elapsed_ms":0,"summary":"ok"},{"name":"mutator","ok":true,"elapsed_ms":0,"summary":"ok"}],"warnings":[],"action_log":"ACTION-LOG: bloodgates PASS | blood check (ok, 5ms), blood test (ok, 34ms), crapper (ok, 0ms), dryer (ok, 0ms), mutator (ok, 0ms) | 2 file(s) +42/-8 | 0 warning(s)"}
```

## Supported Languages (12 Auto-Detected Stacks)

| Language / Stack | Detected By | Commands Run |
|---|---|---|
| **Blood** | `package.blood` / `workspace.blood` | `blood check`, `blood test` |
| **Rust** | `Cargo.toml` | `cargo check`, `cargo test` |
| **Go** | `go.mod` | `go vet ./...`, `go test ./...` |
| **Node / JS / TS** | `package.json` (`bun`/`pnpm`/`yarn`/`npm`) | `CI=true <pm> run typecheck` (if present), `CI=true <pm> test` |
| **Python** | `pyproject.toml`, `pytest.ini`, `setup.py`, `requirements.txt` | `pytest` (or `python3 -m pytest`) |
| **Ruby** | `Gemfile` | `bundle exec rspec` (or `bundle exec rake test`) |
| **Java (Maven)** | `pom.xml` | `mvn test` |
| **Java / Kotlin (Gradle)** | `build.gradle` / `build.gradle.kts` | `./gradlew test` or `gradle test` |
| **Swift** | `Package.swift` | `swift test` |
| **Elixir** | `mix.exs` | `mix test` |
| **Zig** | `build.zig` | `zig build test` |
| **Make** | `Makefile` | `make test` |

## Built-In Craftsmanship Gates (Zero External Dependencies)
Everything is compiled directly into the single `bloodgates` binary — nothing extra to install or configure:

- **CRAPPER (`gates/crap.blood`):** Flags functions exceeding 50 lines or cyclomatic complexity > 10 across Blood, Rust, Go, JS/TS, Python, Ruby, Elixir, Kotlin, Java, C#, and Swift (ignores comments and `test` blocks).
- **DRYER (`gates/dry.blood`):** Detects non-overlapping repeated 5+ line code blocks across changed files.
- **MUTATOR (`gates/mutator.blood`):** Flags tautological / data-copy assertions (`assert true`, `expect(true).toBe(true)`, etc.) and warns when production code changes without test files.
- **Diff Hygiene & Scope (`gates/diff.blood`):** Audits staged, unstaged, and untracked changes for leftover debug statements (`console.log(`, `debugger`, `breakpoint()`, `binding.pry`, `import pdb`, `TODO: remove`) and oversized diffs (>10 files or >400 added lines).

## Project Layout

```text
bloodgates/
├── main.blood             # Thin entry point
├── cli/
│   ├── args.blood         # CLI flag parsing & help
│   └── render.blood       # ASCII banner, human & JSON reports, ACTION-LOG
├── detect/
│   └── project.blood      # 12-stack project & package-manager detection
├── runner/
│   ├── exec.blood         # Subprocess runner, CI=true guard, timeouts, failure extraction
│   └── languages.blood    # Per-language check & test runners
└── gates/
    ├── diff.blood         # Git diff, hygiene, scope & test-coverage checks
    ├── crap.blood         # Built-in CRAPPER complexity & length analyzer
    ├── dry.blood          # Built-in DRYER duplicate block detector
    └── mutator.blood      # Built-in MUTATOR / test-quality audit
```

## Build from Source

```bash
blood check
blood test
blood build
cp bloodgates ~/.blood/bin/bloodgates
```
