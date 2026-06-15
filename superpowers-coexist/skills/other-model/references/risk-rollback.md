# Risk & Rollback (L5) — read before finalizing a Tier 3 / high-risk change

A solution is not complete until you can explain how it may fail, who is affected, how
failure is detected, how to roll back, and what needs human confirmation.

## Use for
prod-sensitive logic · auth/authorization · DB schema or data migration · payment/billing ·
workflow or browser automation · deploy/CI-CD scripts · large refactor · multi-agent merge ·
any change with incomplete validation.

## Model
1. **Failure points** — input validation, network, DB access, concurrency, permissions, DOM
   changes, environment differences, dependency versions, config mismatch, legacy behavior.
2. **Blast radius** — one file → module → API → page → user flow → table → service → system.
3. **Detection** — test/build failure, log error, API error code, UI behavior, DB state,
   monitoring alert, user report.
4. **Rollback** — git revert · remove config · rollback migration · restore branch ·
   disable feature flag · revert dependency · stop the automation.
5. **Human decision points** — ambiguous requirement, production risk, external-system
   behavior, irreversible data change, security trade-off, large architectural call.

## Severity
- **Critical**: data loss, security issue, outage, or irreversible behavior.
- **High**: breaks an important user flow / API / integration.
- **Medium**: edge-case failure or maintainability issue.
- **Low**: minor style / clarity / local behavior risk.

## Output
Risk Summary · Failure Scenarios (each: Scenario / Severity / Trigger / Impact / Detection /
Mitigation / Rollback) · Blast Radius · Rollback Plan · Safe Deployment Strategy
(local-only / feature flag / gray release / staged rollout / manual-first) · Human
Confirmation Needed · Final recommendation: **Go · Go-with-caution · No-go-until-fixed ·
Human-decision-required**.
