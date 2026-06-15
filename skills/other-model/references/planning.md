# Planning (L1) — read before a Tier 2/3 change

Goal: prevent acting on shallow understanding. The plan must be **small enough to execute
and specific enough to review**. A long plan is not the goal.

## 1. User model
- What is the user's actual goal / pain being solved?
- What constraints are implied but unstated?
- What would be technically correct but practically wrong?
- What is the smallest result that satisfies the user?

## 2. Existing-system model (read before proposing)
Inspect the current code first. Identify: relevant modules, existing patterns and naming
conventions, test structure, build system, config files, integration points. **Do not invent
architecture before reading the code.**

## 3. Scope boundary (declare explicitly)
- Files likely to change.
- Files that must **not** change.
- Data structures / APIs / config / tests affected.
- If scope is uncertain, pick the smallest safe investigation path.

## 4. Implementation steps
1. Locate existing logic.  2. Make the smallest code change.  3. Add/update tests if
appropriate.  4. Run validation.  5. Review the diff.  6. Summarize risk.

Avoid: speculative abstraction, large rewrites, hidden behavior, unrelated edits, new deps.

## 5. Reviewer challenge (answer before coding)
- Is this change necessary? Is the scope too large?
- Will it break existing behavior? Is there a smaller solution? How will it be tested?

## Output
Task Understanding · Existing-System Findings · Proposed Scope · Files To Touch ·
Files Not To Touch · Implementation Steps · Validation Plan · Rollback Strategy.
