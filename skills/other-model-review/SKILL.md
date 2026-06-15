---
name: other-model-review
description: Other-Model code review (他者模型审查). Use to review code an agent or human just wrote — before a commit or PR, or when evaluating AI-generated code. Reviews from user, maintainer, reviewer, security, performance, regression, and testability perspectives, with a severity scale and an evidence requirement. 触发词，代码审查 / review / 提交前检查 / PR 审查 / 挑错 / 审一下这段代码。Do not approve on self-report alone; the implementing agent's confidence is not evidence.
---

# Other-Model Review

The implementing agent's confidence is not evidence. Review the change as if someone else
must maintain, debug, test, and operate it.

## Pick a level
- **Level 1 (small change)**: correctness · scope · obvious regression · basic validation.
- **Level 2 (feature)**: + user intent · module boundary · test coverage · error handling ·
  compatibility · maintainability.
- **Level 3 (high-risk: auth / payment / DB migration / concurrency / prod automation /
  large refactor / multi-agent merge)**: all categories below.

For Level 2/3, read `references/review-checklist.md` for the full per-perspective question
bank. Apply it; don't paste it.

## Severity scale
- **Critical** — must fix before merge (data loss, security, outage, irreversible).
- **High** — likely bug, security risk, or regression.
- **Medium** — maintainability or edge-case issue.
- **Low** — style, clarity, minor improvement.

## Finding format
```text
Severity:
File:
Issue:
Why it matters:
Suggested fix:
Evidence:
```

## Output
Summary (one of: acceptable / acceptable with minor fixes / needs changes / unsafe to merge) ·
Findings (by severity) · Positive observations (keep these) · Required fixes · Optional
improvements · Verification needed (commands to run) · Final recommendation + remaining risk.
