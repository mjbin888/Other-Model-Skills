# Review checklist — per-perspective question bank (Level 2/3)

Apply the perspectives relevant to the change. For each finding, use the severity scale and
finding format from SKILL.md.

## 1. User
- Does this solve the actual user problem? Any user expectation missed?
- Is behavior clear and predictable? Is API/UX behavior consistent?

## 2. Maintainer
- Readable after 3 months? Naming consistent? Logic in the right module?
- Hidden coupling introduced? Will future devs know *why* this exists (comments/docs)?

## 3. Reviewer / scope
- Diff too large? Unrelated files changed? Scope creep? Over-engineered?
- Missing tests?

## 4. Runtime
- Does it compile and run? Behavior on invalid input? Under load?
- Behavior when a dependency fails?

## 5. Security
- Exposes secrets? Weakens authn/authz? Trusts user input blindly?
- Logs sensitive data? Injection risk (SQL/cmd/XSS)?

## 6. Performance
- Repeated I/O? Unnecessary loops? N+1 queries? Blocks a critical path?
- Increases memory pressure?

## 7. Regression
- What existing behavior may change? What legacy flow may be affected?
- Compatibility assumptions? Are default values safe?

## 8. Testability
- Can it be tested? Edge cases and failure paths covered?
- Tests deterministic? Manual verification documented?
