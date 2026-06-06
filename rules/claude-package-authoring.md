---
description: "Keep the Claude package aligned with the canonical system contract and avoid parallel authority layers."
applyTo: "CLAUDE.md,agents/**/*.md,rules/**/*.md,docs/**/*.md,settings.json"
---

## Scope

- This rule applies to `CLAUDE.md`, `settings.json`, `agents/**`, `rules/**`, and repository-level validation artifacts created for the Claude package.

## Contract Preservation

- Keep the three primary agents as distinct runtime entry surfaces.
- Keep planning, implementation, and review as separate branches with bounded delegation.
- Preserve the shared gate vocabulary and the relay contract.
- Do not convert internal specialists into first-class peers by wording or structure.

## Authority Discipline

- Do not introduce a second manual schema layer that competes with the package files as a source of truth.
- If a mapping table or preservation matrix exists, it documents the package contract and degradation points; it does not supersede the runtime files.
- If a rule changes routing, gate semantics, delegations, ownership, or output shape, update the corresponding validation artifact in the same change.

## Enforcement Honesty

- Mark an invariant as runtime-enforced only when a native tool or hook can actually enforce it.
- Keep prompt-contract and review-only invariants explicit instead of implying they are enforced by configuration.
- If a hiddenness guarantee depends on operator discipline rather than a runtime mechanism, declare that dependency instead of wording it as a hard runtime guarantee.