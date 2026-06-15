# Parallel Agents (L2) — read only when splitting work across agents

Parallelism helps **only** when work is independent. Unclear boundaries create conflicts,
duplicated work, and unsafe merges.

## Core rule
One problem domain, one agent. Do not assign two agents to the same core file or the same
logical responsibility unless the orchestrator declares an explicit conflict-resolution plan.

## Roles
- **Planner** — understands intent, defines scope, splits work, declares file ownership and
  dependencies. Does not make broad code changes.
- **Implementation** — edits only within its assigned boundary, runs local validation,
  produces a diff summary and risk list.
- **Reviewer** — reviews diffs, challenges assumptions, checks regression / maintainability /
  security / performance. Does not approve on self-report.
- **Runtime** — runs build / tests / startup, checks logs, reports failed or skipped checks.
- **Orchestrator** — assigns tasks, prevents conflicts, reviews final diffs, decides merge
  order, resolves contradictions. Does **not** blindly trust subagent summaries.

## File ownership
Each agent declares: allowed files/dirs · forbidden files/dirs · expected output ·
validation command · handoff format. No agent may touch unrelated config, lock files,
generated files, shared core files, DB migrations, or CI/CD files unless explicitly assigned.

## Conflict on a shared file
1. Stop both agents from editing it.  2. Mark it as a shared conflict point.
3. Orchestrator picks the single owner.  4. Only that agent edits it.  5. Reviewer validates
the final diff.

## Prefer separate worktrees for real code changes
```bash
git worktree add ../proj-api    -b agent/api    main   # backend: services, mappers, SQL
git worktree add ../proj-web    -b agent/web    main   # frontend: pages, components, calls
git worktree add ../proj-review -b agent/review main   # tests, review, risk report
```

## Templates
**Agent start**: Role · Assigned Goal · Allowed Files · Forbidden Files · Assumptions ·
Planned Checks · Expected Handoff.
**Agent finish**: Changed Files · Key Changes · Validation Performed · Validation Skipped ·
Risks · Suggested Next Step.
**Orchestrator finish**: Agent Assignments · Completed Work · Merge Order · Conflicts Found ·
Final Diff Summary · Verification Summary · Human Decisions Required · Rollback Plan.
