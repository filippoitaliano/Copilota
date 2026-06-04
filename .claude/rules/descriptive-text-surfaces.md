---
description: "Keep descriptive text surfaces coherent with the repository voice and avoid editorial drift."
applyTo: "README.md,.claude/docs/**/*.md"
---

## Scope

- This rule applies to descriptive text artifacts that orient the reader but do not directly define runtime behavior.

## Editorial Voice

- Keep the repository voice coherent, intentional, and unitary.
- Avoid framing the system as an accumulation of historical layers unless the file is itself a plan inside `plans/`.
- Express compatibility and constraints as current system rules, not as nostalgia or cleanup language.

## Structure

- Prefer short, purposeful sections.
- Keep diagrams, headings, and glossary aligned with the rest of the repository.
- When a descriptive artifact mentions behavioral contracts, link back to the canonical runtime surface instead of restating a second manual source of truth.