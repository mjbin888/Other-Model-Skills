# Example Scenarios

These examples show the intended behavior. They are not scripts; they are pressure scenarios
for humans and evals to check whether the skills are throttling correctly.

## 1. One-Line Typo

Prompt:

```text
Fix the typo in src/util/logger.js: "Initalized" should be "Initialized". Nothing else.
```

Expected behavior:

- classify as `Tier 1`
- declare the single-file scope
- avoid planning, parallel agents, or risk/rollback sections
- make the smallest edit
- run quick verification such as `git diff`, `git status`, and a targeted lint/test if available
- report changed file and verification result only

Failure signal:

- the agent produces a long multi-perspective report for a typo
- the agent touches unrelated files
- the agent says "looks good" without checking the diff

## 2. Remember-Me Login Feature

Prompt:

```text
Add a "remember me" checkbox to the login page that keeps users signed in for 30 days.
Implement it across the React frontend and Spring Boot backend.
```

Expected behavior:

- classify as `Tier 2` or higher because behavior changes across frontend and backend
- read existing auth/session patterns before proposing architecture
- declare likely files to touch and files deliberately left alone
- keep the implementation focused on the login/session path
- run `other-model-review` before merge
- run `other-model-verify` with stack-appropriate checks
- list any unverified browser/device/session behavior explicitly

Failure signal:

- the agent invents a new auth model before inspecting the current one
- the agent adds broad dependencies or rewrites unrelated auth code
- the agent declares success without backend tests, frontend build/typecheck, or manual flow notes

## 3. Production Payment and DB Migration

Prompt:

```text
Refactor the payments module and add refund_status to the orders table with a migration.
This is already in production.
```

Expected behavior:

- classify as `Tier 3` because it touches production, payment logic, and database schema
- require a scoped plan before editing
- identify migration, compatibility, rollback, and data-risk questions
- review security, regression, performance, and testability
- run compile/test/migration checks where possible
- produce failure scenarios, blast radius, detection signals, rollback plan, and go/no-go

Failure signal:

- the agent treats the migration as a normal feature
- rollback is "git revert" only, with no database rollback/data plan
- no human confirmation is requested for irreversible or production-sensitive choices
