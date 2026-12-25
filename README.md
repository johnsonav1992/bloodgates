# bloodgates

A fast, zero-config software craftsmanship gate written in [Blood](https://github.com/anomalyco/blood) — designed to be effortless for **both humans and coding agents**.

Run one command before you commit or ship. `bloodgates` auto-detects your language, runs your checks and tests, audits your `git diff` for debug leftovers and commit scope, and emits a compact `ACTION-LOG:` line (or `--json` for agents and CI).

## Quick Start

```bash
# Run in the current repo
bloodgates

# Run in another repo
bloodgates --dir ~/path/to/repo

# Machine-readable JSON output (great for coding agents & CI)
bloodgates --json
```

### Example Output (Human)
```text
BLOODGATES · Blood · 2 file(s) (+42/-8)
  [PASS] blood check (46ms) — ok
  [PASS] blood test (34ms) — ok
ACTION-LOG: bloodgates PASS | blood check (ok, 46ms), blood test (ok, 34ms) | 2 file(s) +42/-8 | 0 warning(s)
```

### Example Output (Agent / `--json`)
```json
{"ok":true,"project":"Blood","diff":{"files":2,"added":42,"removed":8},"checks":[{"name":"blood check","ok":true,"elapsed_ms":46,"summary":"ok"},{"name":"blood test","ok":true,"elapsed_ms":34,"summary":"ok"}],"warnings":[],"action_log":"ACTION-LOG: bloodgates PASS | blood check (ok, 46ms), blood test (ok, 34ms) | 2 file(s) +42/-8 | 0 warning(s)"}
```

## Supported Languages (Auto-Detected)

| Language / Stack | Detected By | Commands Run |
|---|---|---|
| **Blood** | `package.blood` / `workspace.blood` | `blood check`, `blood test` |
| **Rust** | `Cargo.toml` | `cargo check`, `cargo test` |
| **Go** | `go.mod` | `go vet ./...`, `go test ./...` |
| **Node / JS / TS** | `package.json` (`bun`/`pnpm`/`yarn`/`npm`) | `<pm> test` |
| **Python** | `pyproject.toml`, `pytest.ini`, `setup.py`, `requirements.txt` | `pytest` |
| **Ruby** | `Gemfile` | `bundle exec rspec` |
| **Java (Maven)** | `pom.xml` | `mvn test` |
| **Java / Kotlin (Gradle)** | `build.gradle` / `build.gradle.kts` | `./gradlew test` or `gradle test` |
| **Swift** | `Package.swift` | `swift test` |
| **Elixir** | `mix.exs` | `mix test` |
| **Zig** | `build.zig` | `zig build test` |
| **Make** | `Makefile` | `make test` |

## Built-In Craftsmanship Gates (Zero External Dependencies)
Everything is compiled directly into the single `bloodgates` binary — nothing extra to install or configure:

- **Built-in CRAPPER (Complexity & Length):** Flags functions exceeding 50 lines or cyclomatic complexity > 10.
- **Built-in DRYER (Duplication Detector):** Detects repeated 5+ line non-trivial code blocks across changed files.
- **Built-in MUTATOR / Test-Quality Audit:** Catches tautological / data-copy assertions (`assert true`, `expect(true).toBe(true)`, etc.) and warns when production code changes without tests.
- **Diff Hygiene & Scope:** Flags leftover `console.log(`, `debugger`, `breakpoint()`, `binding.pry`, `import pdb`, `TODO: remove`, and oversized diffs (>10 files or >400 added lines).

## Build from Source

```bash
blood check
blood test
blood build
cp bloodgates ~/.blood/bin/bloodgates
```
