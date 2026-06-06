---
description: "Keep plan files in plans/ aligned with the canonical plan contract."
applyTo: "plans/**/*.md"
---

## Scope

- This rule applies to every persisted plan under `plans/`.

## File Contract

- The file name must match `^[0-9]{10}_[a-z0-9-]+\.md$`.
- The first line of the file must be `Ultima versione: ...` with a full date up to minutes.
- The plan must represent gate state before any other section.
- The plan must preserve a clear section for context and goal, strategy, assumptions, numbered steps, and risks.

## Behavioral Constraints

- A `gate-open` plan must state the blocking reason, the user-facing owner, the channel used, the fallback status when applicable, and the explicit unlock condition.
- A `gate-closed` plan must still represent the same fields with `non-applicabile` where no user question occurred.
- When the task is text-behavior-only or repository-level docs-only, the implementation owner must be explicit and must respect the `technical-text-developer` ownership contract.
- The devil's advocate section must remain distinct from the main strategy.

## Authoring Discipline

- Keep the wording intentional and repository-native.
- Do not drift into changelog narration unless the plan itself is analyzing migration trade-offs.