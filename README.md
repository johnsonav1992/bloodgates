[![BloodPkg](https://bloodpkg.org/badge/johnsonav1992/bloodgates.svg)](https://bloodpkg.org/pkg/johnsonav1992/bloodgates/)

![BLOODGATES — Written in Blood](assets/bloodgates-mark.svg)

A fast, zero-config software craftsmanship gate **written in [Blood](https://github.com/anomalyco/blood)** — inspired by Uncle Bob's Clean Code principles and [`unclebob/ub-mode`](https://github.com/unclebob/ub-mode), designed to be effortless for **both humans and coding agents**.

Run one command before you commit or ship. `bloodgates` auto-detects your language, runs your checks and tests (with `CI=true` watch-mode protection and configurable timeouts), runs built-in **CRAP**, **DRY**, **Test-Quality/Mutation**, and **Git Diff** gates, and emits a compact `ACTION-LOG:` line (or `--json` for agents and CI).

## Install

Prebuilt binaries don't require Blood, but running `bloodgates` needs [Git](https://git-scm.com/) and the toolchain for the language of the project being audited.

### From source with Blood 0.0.27
This version of `bloodgates` is tested with [Blood](https://blood-lang.org) **0.0.27**, which is pinned in `package.blood`. Install Blood on macOS (Apple Silicon) or Linux:

```bash
curl -fsSL https://blood-lang.org/install.sh | sh -s -- --version 0.0.27
export PATH="$HOME/.blood/bin:$PATH"
```

If Blood is already installed, update it with `blood update`. Then build and install `bloodgates`:

```bash
git clone https://github.com/johnsonav1992/bloodgates.git
cd bloodgates
blood check && blood lint && blood test && blood build
mkdir -p ~/.local/bin
cp bloodgates ~/.local/bin/bloodgates
export PATH="$HOME/.local/bin:$PATH"
```

### Prebuilt binary (macOS Apple Silicon & Linux x86_64)
If a [GitHub release](https://github.com/johnsonav1992/bloodgates/releases) is available, the installer below downloads it and verifies its SHA-256 checksum. Otherwise, build from source.

```bash
curl -fsSL https://raw.githubusercontent.com/johnsonav1992/bloodgates/main/install.sh | sh
```

## Quick Start

```bash
# Run in the current repo (audits changed files, or the full repo if clean)
bloodgates

# Force a full-repo audit even when you have uncommitted changes
bloodgates --all

# Skip live mutation testing (fast static checks only)
bloodgates --no-mutate

# Run in another repo
bloodgates --dir ~/path/to/repo

# Machine-readable JSON output (ideal for coding agents & CI)
bloodgates --json

# Also fail on advisory warnings (hygiene, test coverage, commit scope)
bloodgates --strict

# Custom per-step timeout (default: 120s) or disable ANSI colors
bloodgates --timeout 60 --no-color
```

### How Scoping Works
- **Dirty working tree (`bloodgates`):** Audits only your **staged, unstaged, and untracked** files. This keeps pre-commit runs fast and prevents legacy debt from blocking small changes.
- **Clean working tree (`bloodgates`) or `bloodgates --all`:** Automatically audits **all tracked source files** (`git ls-files`) across the repository.
- **Pass/Fail behavior:** Build/test failures and any `crapper`, `dryer`, or `mutator` violations fail the gate (exit `1`). Advisory checks (diff hygiene, commit scope, test-coverage reminder) report as warnings unless `--strict` is set.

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

## Supported Languages (13 Auto-Detected Stacks)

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
| **C# / .NET** | `*.csproj`, `*.sln`, `global.json` | `dotnet test` |
| **Swift** | `Package.swift` | `swift test` |
| **Elixir** | `mix.exs` | `mix test` |
| **Zig** | `build.zig` | `zig build test` |
| **Make** | `Makefile` | `make test` |

## Built-In Craftsmanship Gates (Zero External Dependencies)
Everything is compiled directly into the single `bloodgates` binary — nothing extra to install or configure:

- **CRAPPER (`gates/crap.blood`):** Flags functions exceeding 50 lines or cyclomatic complexity > 10 across Blood, Rust, Go, JS/TS, Python, Ruby, Elixir, Kotlin, Java, C#, and Swift (ignores comments and `test` blocks).
- **DRYER (`gates/dry.blood`):** Detects non-overlapping repeated 5+ line code blocks across changed files.
- **MUTATOR (`gates/mutator.blood`):** Runs **real live mutation testing by default** whenever baseline tests pass — mutating comparison/boolean operators (`==`, `!=`, `>=`, `<=`, `&&`, `||`), re-running tests, restoring original files immediately, and failing on surviving mutants — plus a static check for tautological assertions (`assert true`, `expect(true).toBe(true)`). Pass `--no-mutate` to skip live mutations.
- **Diff Hygiene & Scope (`gates/diff.blood`):** Audits staged, unstaged, and untracked changes for leftover debug statements (`console.log(`, `debugger`, `breakpoint()`, `binding.pry`, `import pdb`, `TODO: remove`) and oversized diffs (>10 files or >400 added lines).

Run `bloodgates --help` for all options. Exit codes: `0` passed, `1` gate or output failure, `2` invalid arguments or directory.

## Testing

```bash
blood check
blood lint
blood test
blood build
```

To run a single group of tests, use `blood test -k "json"`. [GitHub Actions](.github/workflows/ci.yml) checks, tests, and builds the project with the Blood version pinned in `package.blood`, then runs `bloodgates` on this repository.

## Contributing & Releases

Contributions are welcome — especially new language runners, sharper craftsmanship checks, and edge-case tests.

1. Fork the repo and create a branch for your change.
2. Write behavioral tests first for any new check or language detector.
3. Dogfood `bloodgates` on itself before opening a PR (CI enforces this automatically on every PR):
   ```bash
   blood check
   blood lint
   blood test
   blood build
   ./bloodgates --all --no-mutate
   ```
4. Keep commits small, focused, and easy to review.

### Cutting a Release (Maintainers)
Pushing a semantic version tag triggers `.github/workflows/release.yml`, which builds `macos-arm64` and `linux-x86_64` tarballs, generates `SHA256SUMS.txt`, and publishes a GitHub Release automatically:

```bash
git tag v0.2.1
git push origin v0.2.1
```

## License

MIT — see [LICENSE](LICENSE).
