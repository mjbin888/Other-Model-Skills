---
name: other-model
description: Entry skill that adds risk-tier classification and risk/rollback discipline ON TOP of Superpowers (他者模型 · 共存模式). Use at the start of any coding task to classify the change into Tier 1/2/3. For planning, parallel agents, review, and verification it DEFERS to the installed Superpowers skills, and adds only what Superpowers lacks, a self-throttling tier gate, a deep multi-perspective review pass for high-risk changes, and explicit risk / blast-radius / rollback / go-no-go analysis. 触发词，他者模型 / om / 开发前评估 / 风险评估 / 回滚 / go no-go / 这个改动有多大风险。
---

# Other-Model — Superpowers coexistence mode

This trimmed variant assumes **Superpowers is installed** and owns the main workflow:
brainstorming → using-git-worktrees → writing-plans → subagent-driven-development /
test-driven-development → requesting-code-review → verification-before-completion.
It adds only what Superpowers does **not** cover. Do not duplicate Superpowers' work.

## Step 1 — Classify the change (Superpowers does not tier; you do)
- **Tier 1 trivial** · **Tier 2 feature/bugfix** · **Tier 3 high-risk** (prod / auth / payment /
  DB migration / concurrency / CI / large refactor / multi-agent merge). State the tier in one line.
- Purpose: stop the full heavy workflow from being applied to a one-line change.

## Step 2 — Defer execution to Superpowers
| Phase | Superpowers skill to use |
|---|---|
| Understand intent / design | `brainstorming` |
| Plan the work | `writing-plans` |
| Split across agents / worktrees | `dispatching-parallel-agents`, `using-git-worktrees` |
| Implement with tests | `test-driven-development`, `subagent-driven-development` |
| Review the diff | `requesting-code-review` (+ `receiving-code-review`) |
| Verify before done | `verification-before-completion` |

## Step 3 — Add what Superpowers lacks
- **Tier 3 deep review pass**: in addition to Superpowers' spec + code-quality review, apply the
  multi-perspective checklist in `references/review-checklist.md` (user / maintainer / security /
  performance / regression / testability) for auth, payment, DB, concurrency, prod automation,
  or large refactors.
- **Risk & rollback — the main gap**: Superpowers has no dedicated risk / blast-radius /
  rollback / go-no-go skill. For any Tier 3 change, apply `references/risk-rollback.md`
  before finishing.

## Hard rules (reinforce Superpowers' "evidence over claims")
- Don't trust self-evaluation; require evidence.
- Declare file scope before editing; smallest reversible change; don't touch unrelated files.
- List unverified items explicitly.
