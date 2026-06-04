---
description: "Preserve routing, gate semantics, delegations, ownership, and output shapes when editing behavioral text surfaces."
applyTo: "README.md,seed_plan.md,agents/**/*.agent.md,.claude/**/*.md,plans/**/*.md"
---

## Scope

- This rule applies to text surfaces that describe or govern runtime behavior.

## Behavioral Contract

- Treat routing, gate semantics, delegations, ownership, relay schema, and output shape as behavior, not as cosmetic wording.
- Anchor every behavioral edit to the specific contract it changes.
- Preserve the distinction between primary agents and internal relay-only specialists.
- Preserve the explicit ownership of `technical-text-developer` where the dominant change is textual behavior.
- If a change affects Ask Question semantics, update the relevant primary agent contract and the validation corpus in the same change.

## Drift Prevention

- Do not leave equivalent rules split across contradictory files.
- Keep global invariants in `.claude/CLAUDE.md` and keep role-specific logic in the relevant agent file.
- When a guarantee is degraded or unsupported, declare it explicitly in the preservation matrix instead of softening the wording.