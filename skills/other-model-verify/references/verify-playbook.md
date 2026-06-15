# Verify playbook — beyond running the detector's commands

The detector script prints build/test/lint commands. This file covers the judgment the
script can't automate.

## Always do, regardless of stack
- `git diff` before claiming done — confirm only intended files changed and nothing leaked
  (debug prints, secrets, commented-out blocks, stray files).
- Run the **smallest** test that actually exercises your change, not just the whole suite.

## Failure-path checks (pick what applies)
- Invalid / empty / oversized input.
- Missing or malformed config / env var.
- A dependency or network call failing or timing out.
- Concurrent access / repeated calls (idempotency).
- Permission denied / unauthorized path.

## When you cannot run a check
State all four: **why** it can't run · the **exact command** for a human · the **expected
result** · the **remaining risk**. Never silently skip.

## Stack notes
- **Node/TS**: if no `typecheck` script but `tsconfig.json` exists, use `npx tsc --noEmit`.
- **Taro/mini-program**: build does not prove runtime; note that device/simulator behavior is
  unverified unless actually launched.
- **Python**: prefer `pytest -q`; if no tests, at minimum `python -c "import <module>"` to
  catch import errors, and say tests are absent.
- **Java**: `mvn -q -DskipTests compile` is a fast first gate before the full `test`.
