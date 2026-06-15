---
name: other-model-verify
description: Other-Model runtime verification (他者模型验证). Use AFTER making code, script, config, or dependency changes and BEFORE declaring a task done. Treats build, tests, lint, typecheck, logs, and git diff as the final judges, and ships a project-type detector script that prints the right verify commands for the repo. 触发词，验证 / 跑测试 / 编译检查 / 上线前检查 / 确认改动生效 / done 之前。Evidence beats confidence; list every unverified item explicitly.
---

# Other-Model Verify

The runtime is the final reviewer. Do not rely on intention or visual inspection alone.

**Acceptable evidence**: successful build · passing tests · clean typecheck/lint · successful
startup · successful API call / UI flow · clean logs · expected DB result · reviewed git diff.
**Not evidence**: "should work" · "logic looks correct" · "no obvious issue" · "not tested but
likely fine".

## Get the right commands for this repo
Run the detector (read-only, prints suggestions — it does not execute anything):
```bash
bash skills/other-model-verify/scripts/detect-stack.sh [project_dir]
```
It detects Maven / Gradle / Node / pnpm·yarn·npm / Taro / Python / Go / Rust / .NET and prints
the suggested build · test · lint · typecheck commands, plus the always-run diff checks.

## Verification order (smallest reliable path first)
1. `git diff` / `git status` — review the change.  2. format/lint.  3. typecheck/compile.
4. unit tests (smallest covering the change).  5. focused integration / smoke test.
6. startup test.  7. check logs.  8. exercise one affected user flow.
9. write down anything you could not run.

Also probe **at least one failure path** (invalid/edge input) when applicable.

If a check cannot be run, state: why · the exact command a human should run · expected result ·
remaining risk.

## Output
Verification Summary · Commands Run (each: command / result / key output) · Checks Passed ·
Checks Failed · Checks Skipped · Unverified Risk · Manual Verification Steps ·
Final confidence: **Verified · Partially verified · Not verified · Failed verification**.

See `references/verify-playbook.md` for failure-path and per-stack notes if needed.
