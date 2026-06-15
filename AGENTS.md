# Agent Rules — Other-Model discipline (keep this file minimal on purpose)

For coding tasks, apply the Other-Model skills by tier (the `other-model` skill classifies):

- Tier 1 (trivial): `other-model` → `other-model-verify`.
- Tier 2 (feature/bugfix): `other-model` (+ planning) → `other-model-review` → `other-model-verify`.
- Tier 3 (refactor / multi-agent / prod / auth / DB / payment): full discipline + risk-rollback.

Always:
- Do not trust implementation self-evaluation; require evidence.
- Declare file scope before editing; do not touch unrelated files.
- Prefer the smallest reversible change.
- Never claim success without verification; list unverified items explicitly.
