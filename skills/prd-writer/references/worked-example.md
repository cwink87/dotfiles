# Worked example: a task that cannot run

A condensed PRD, annotated at the end. The problem is small on purpose: the
shape is what matters.

---

# PRD 0007: Make the Test Target Runnable

| Field | Value |
| --- | --- |
| Status | Draft |
| Created | 2026-01-14 |
| Owner | Developer experience |
| Stakeholders | Contributors, maintainers |
| Depends on | `0006-toolchain-pins.md` (sibling PRD) |
| Blocks | Nothing |

## Step 1: Crystallize the problem

### Description

The repository's test command combines the race detector with an environment
that disables cgo, so it fails before the first test starts.

### Problem

**A contributor who runs the documented test command gets a toolchain error
instead of test results, because the command contradicts the environment the
repository itself sets.**

Explicitly not solving here:

- Which tool manager provisions the toolchain. That is 0006.
- Test coverage or flakiness. Only runnability changes.

### Why: evidence this is a real problem

**1. The task file disables cgo for every command.**

`Taskfile.yaml:11-13` sets `CGO_ENABLED: 0`. `Taskfile.yaml:83-86` runs
`go test -race -failfast ./...`.

**2. The race detector requires cgo.**

```console
$ CGO_ENABLED=0 go test -race ./internal/version/
go: -race requires cgo; enable cgo by setting CGO_ENABLED=1
```

**3. The same failure happens through the documented entry point.**

`task test` runs that exact command with that exact variable and exits 2
before any test executes. CI does not use the target, which is why nobody
noticed: `.github/workflows/build.yml:49` runs `go test -race` directly, with
the runner's default `CGO_ENABLED=1`.

Playing devil's advocate:

- *"It works on my machine."* Only when `CGO_ENABLED=1` is exported, which
  overrides the task file. With the variable unset, the file's `0` applies.

### Success: how we know the problem is solved

| # | Metric | Target | How measured |
| --- | --- | --- | --- |
| M1 | Test commands that fail before running a test | 0 | The suite passes with `CGO_ENABLED=0` and no C compiler |
| M2 | Race coverage in CI | Unchanged | `go test -race` still runs on all three platforms |
| M3 | Local race option | Available | `task test:race` documented and runnable |

### Audience

- **Contributors**, who need one test command that works on any machine.
- **Maintainers**, who need CI to keep running the race detector.

### What: what this looks like

`task test` becomes portable. `task test:race` keeps the race detector and
declares its cgo requirement. CI does not change.

## Step 2: Align on the problem

### Open questions

| # | Question | Decision | Rationale |
| --- | --- | --- | --- |
| Q1 | Drop `-race` from `test`, or require cgo for every test run? | Drop it | Requiring a C compiler on Windows would trade one broken command for another. CI keeps race coverage. |
| Q2 | Set `CGO_ENABLED=1` in a task-level `env`? | No | The task runner lets an exported variable win, so the setting is ignored exactly when it is needed. Use an inline assignment. |

### Alignment log

| Date | Change | Source |
| --- | --- | --- |
| 2026-01-14 | Initial draft | Reproduced on Linux; CI audit |
| 2026-01-15 | Owner confirmed Q1 and Q2 | Clarifying review |

## Step 3: Keep coming back to the problem

The failure mode is a command that is documented, plausible, and impossible to
run. Checkpoints: any target that passes `-race` must set cgo inline; the test
suite asserts this so it cannot regress.

## Specification

```yaml
  test:
    desc: Run tests (portable; no cgo required)
    cmds:
      - go test -failfast ./... {{.CLI_ARGS}}

  test:race:
    desc: Run tests with the race detector (needs cgo and a C compiler)
    cmds:
      - CGO_ENABLED=1 go test -race -failfast ./... {{.CLI_ARGS}}
```

## Acceptance criteria

- [ ] `task test` passes with `CGO_ENABLED=0` and no compiler installed.
- [ ] `task test:race` fails with the compiler's error, not the cgo error,
      when no compiler is installed.
- [ ] `go test -race` still runs on all three CI platforms.

## Risks and edge cases

| Risk | Likelihood | Mitigation |
| --- | --- | --- |
| Local race coverage is reduced | Medium | CI still runs race on every PR; `test:race` is one command away |
| Windows cannot use the inline form | High | Document the PowerShell equivalent; CI covers Windows |

## Verification

```bash
task test        # passes with CGO_ENABLED=0
task test:race   # fails at the compiler when none is installed
```

## References

All line references are against commit `1a2b3c4`.

- `Taskfile.yaml:11-13,83-86`: the conflicting environment and command.
- `.github/workflows/build.yml:49`: the race run that never used the target.

---

## Why this example works

- The problem names the contradiction, not the fix. "Test target cannot run"
  survives a change of implementation; "drop -race" does not.
- Every claim is reproducible: a line range, a command, an exact error.
- The devil's advocate objection is answered with the precedence rule, which
  was verified rather than assumed.
- Success has a machine-checked metric and a metric that protects the thing
  being traded away (race coverage in CI).
- Q2 records a rejected approach and why, so a future reader does not
  re-propose it.
- Acceptance criteria are observable from outside and would fail if the fix
  were wrong.
