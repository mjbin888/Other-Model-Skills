# Other-Model Skills

Lightweight engineering discipline for AI coding agents: classify risk first, keep scope
small, review from the perspectives that matter, and prove the change with evidence before
calling it done.

The core rule is simple: **do not trust an agent's self-evaluation**. Replace "should work"
with build, test, lint, runtime, diff, failure-path, and rollback evidence.

## Who This Is For

Use this if you regularly ask Claude Code, Codex CLI, Cursor agents, or other coding agents
to modify real repositories and you want a small process guardrail against:

- agents over-engineering one-line changes
- agents saying "done" without running checks
- large edits with unclear blast radius
- AI-generated code that has never been reviewed from maintainer, runtime, security, or
  regression perspectives
- multi-agent work where file ownership and merge responsibility can become vague

This is not a framework, not a linter, and not a replacement for tests. It is a compact set of
Agent Skills that makes the agent slow down only when the change is risky.

## What You Get

| Skill | Purpose |
|---|---|
| `other-model` | Entry gate. Classifies a task as Tier 1/2/3 and routes to the right depth of work. |
| `other-model-review` | Multi-perspective code review before commit or PR. |
| `other-model-verify` | Runtime verification discipline plus a stack detector that prints suggested commands. |

The skills use progressive disclosure: `SKILL.md` stays small, and heavier checklists live in
`references/` so the agent loads them only when needed.

## Quick Start

Preview what the installer will do:

```bash
bash install.sh --dry-run
```

Install all three skills for Claude Code:

```bash
bash install.sh
```

Project-local install:

```bash
bash install.sh --project
```

Restart your agent after installation. Then use it naturally:

```text
Use other-model for this change.
Use other-model-review to review the diff before commit.
Use other-model-verify before declaring this done.
```

## The Three Tiers

| Tier | When | Agent behavior |
|---|---|---|
| Tier 1 | Trivial, 1-2 files, no behavior change | Skip planning; do quick verification and report briefly. |
| Tier 2 | Normal feature or bugfix | Brief plan, declared file scope, focused edit, review, verification. |
| Tier 3 | Refactor, prod, auth, payment, DB, concurrency, CI/CD, large diff | Full discipline: plan, review, verification, risk, rollback, go/no-go. |

The point is throttling. A typo should not produce a ceremony-heavy report. A production DB
migration should not get the same treatment as a typo.

## Example Scenarios

See `examples/README.md` for three concrete demonstrations:

- one-line typo: Tier 1, short verification only
- remember-me login feature: Tier 2, scope + review + verification
- payment and DB migration: Tier 3, blast radius + rollback + go/no-go

## Superpowers Coexistence

If you already use Superpowers, do **not** install the full three-skill set. Superpowers already
covers brainstorming, planning, TDD, review, and verification. Use the coexistence package
instead; it keeps only the parts that complement Superpowers: risk-tier classification,
high-risk review prompts, and risk/rollback/go-no-go analysis.

Preview:

```bash
bash superpowers-coexist/install-coexist.sh --dry-run
```

Install:

```bash
bash superpowers-coexist/install-coexist.sh
```

Read `superpowers-coexist/COEXIST.md` before using coexistence mode.

## Repository Layout

```text
other-model-skills/
├── AGENTS.md
├── README.md
├── install.sh
├── examples/
│   └── README.md
├── skills/
│   ├── other-model/
│   ├── other-model-review/
│   └── other-model-verify/
└── superpowers-coexist/
    ├── COEXIST.md
    ├── install-coexist.sh
    └── skills/other-model/
```

## Verification Evals

Each skill includes `evals/evals.json` covering trigger behavior and anti-overtriggering. The
most important checks are behavioral: a one-line typo should stay Tier 1, while production
payment or DB work should become Tier 3 with rollback analysis.

Example runner shape:

```bash
python -m scripts.run_loop \
  --eval-set skills/other-model/evals/evals.json \
  --skill-path skills/other-model \
  --model <model-id> \
  --max-iterations 5 \
  --verbose
```

## Design Notes

This repository intentionally stays small:

- tiering lives in the entry skill, so the process self-throttles
- heavy checklists are loaded only by phase
- review and verification are separate skills to avoid firing everything at once
- `other-model-verify` ships a real read-only detector script instead of only saying "run tests"

The philosophical origin is "you are revealed by how you model the other": the user, future
maintainer, strict reviewer, runtime, failure mode, and rollback operator. In practice, that
means evidence beats confidence.

## License

MIT. See `LICENSE`.
