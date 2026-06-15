---
name: other-model
description: Entry skill for the Other-Model engineering discipline (他者模型约束). Use at the START of any coding task — writing, modifying, refactoring, debugging, or reviewing code — to classify the change into a risk tier and route to the right depth of checks. Core rule, never trust an agent's self-evaluation; require evidence about how the change looks to users, maintainers, reviewers, the runtime, and failure modes. 触发词，他者模型 / om / 开发前评估 / 改代码 / 重构 / 并行 agent。Stays cheap, for trivial changes it only runs verification, and escalates depth only when risk warrants.
---

# Other-Model (他者模型) — Core

## Principle
Do not trust the implementing agent's self-evaluation. Quality is revealed by how well a
change models the *others* it must survive: the user, the future maintainer, a strict
reviewer, the runtime, and the ways it can fail. Replace "I checked / should work" with
evidence.

## Step 1 — Classify the change first (one line)
Pick the **lowest** tier that fits, state it, and say why in one sentence. When unsure, go one tier up.

- **Tier 1 — Trivial**: ≤1–2 files, no behavior change, not touching prod / auth / payment /
  DB / concurrency / CI. → Skip planning. Run **other-model-verify** quick checks, then report.
- **Tier 2 — Feature / Bugfix**: a normal change across a few files that affects behavior.
  → Brief plan (read `references/planning.md`) → smallest change → **other-model-review** →
  **other-model-verify**.
- **Tier 3 — High-risk**: refactor, multi-agent / parallel work, prod-sensitive, auth,
  payment, DB migration, concurrency, CI/CD, or large diff. → Full discipline:
  `references/planning.md` → `references/parallel-agents.md` (only if multiple agents) →
  smallest change → **other-model-review** (Level 3) → **other-model-verify** →
  `references/risk-rollback.md`.

## Step 2 — Load only the phase you are in
Read a reference file **only** when its phase applies, and apply the checklist — do not paste
it into your output.

| Phase | Load |
|---|---|
| Plan before editing | `references/planning.md` |
| Split work across agents / worktrees | `references/parallel-agents.md` |
| Review the diff | skill: `other-model-review` |
| Prove it works | skill: `other-model-verify` |
| High-risk go / no-go | `references/risk-rollback.md` |

## Hard rules (all tiers)
- Declare the file scope you will touch **before** editing; do not touch unrelated files.
- Prefer the smallest reversible change. No speculative rewrites or new dependencies "just in case".
- Never claim success without verification evidence; list unverified items explicitly.
- "should work" / "looks correct" / "no obvious issue" are not evidence.

## Minimum report (scale to tier)
- **Tier 1**: changed files + verification result.
- **Tier 2 / 3**: User intent · Scope (changed / deliberately untouched) · Key changes ·
  Other-Model review summary (user / maintainer / reviewer / runtime / failure) ·
  Verification (commands + results) · Unverified items · Rollback · Remaining risks.
