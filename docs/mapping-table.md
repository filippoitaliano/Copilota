# Mapping Table Sorgente Archiviata -> Package Claude

Questo file documenta come le superfici sorgente della versione GitHub Copilot, ora archiviate sotto `.githubCopilot/`, sono compilate nel package Claude promosso alla root del repository. Non introduce un secondo layer di authority: la runtime authority resta nei file del package alla root.

## Contratti Globali

| Sorgente | Target Claude | Ruolo nel package |
| --- | --- | --- |
| `.githubCopilot/seed_plan.md` | `CLAUDE.md`, `agents/*.md`, `rules/*.md` | contratto globale, gate semantics, ownership, output shape |
| `.githubCopilot/.github/copilot-instructions.md` | `rules/descriptive-text-surfaces.md`, `rules/behavioral-text-surfaces.md` | voce editoriale e disciplina delle superfici testuali |
| `README.md` | `docs/agent-inventory.md`, `docs/mapping-table.md` | superficie descrittiva e indice del package |
| `plans/` | `rules/plans-format.md`, `hooks/validate-plan-write.ps1` | persistenza dei piani (prompt-contract), naming, header e gate section |
| `.githubCopilot/agents/*.agent.md` | `agents/**/*.md` | traduzione dei ruoli e dei contratti dei singoli agent |

## Primary Agent

| Sorgente | Target | Branch | Visibility strategy |
| --- | --- | --- | --- |
| `.githubCopilot/agents/plan-maker.agent.md` | `agents/plan-maker.md` | planning | entry surface canonica |
| `.githubCopilot/agents/implementation-orchestrator.agent.md` | `agents/implementation-orchestrator.md` | implementation | entry surface canonica |
| `.githubCopilot/agents/pr-reviewer.agent.md` | `agents/pr-reviewer.md` | review | entry surface canonica |

## Planning Specialist

| Sorgente | Target | Visibility strategy | Note |
| --- | --- | --- | --- |
| `.githubCopilot/agents/bugfix-plan-maker.agent.md` | `agents/internal/planning/bugfix-plan-maker.md` | file-based internal | relay-only per bug routing |
| `.githubCopilot/agents/simple-delivery-plan-maker.agent.md` | `agents/internal/planning/simple-delivery-plan-maker.md` | file-based internal | piano lineare |
| `.githubCopilot/agents/complex-delivery-plan-maker.agent.md` | `agents/internal/planning/complex-delivery-plan-maker.md` | file-based internal | feature ampia |
| `.githubCopilot/agents/architectural-delivery-plan-maker.agent.md` | `agents/internal/planning/architectural-delivery-plan-maker.md` | file-based internal | migrazione strutturale |
| `.githubCopilot/agents/exploration-plan-maker.agent.md` | `agents/internal/planning/exploration-plan-maker.md` | file-based internal | ricerca comparativa |
| `.githubCopilot/agents/technical-proof-of-concept-plan-maker.agent.md` | `agents/internal/planning/technical-proof-of-concept-plan-maker.md` | file-based internal | spike limitato |
| `.githubCopilot/agents/planning-devils-advocate.agent.md` | `agents/internal/planning/planning-devils-advocate.md` | file-based internal | contro-critica indipendente |

## Implementation Specialist

| Sorgente | Target | Visibility strategy | Note |
| --- | --- | --- | --- |
| `.githubCopilot/agents/react-typescript-frontend-developer.agent.md` | `agents/internal/implementation/react-typescript-frontend-developer.md` | file-based internal | frontend |
| `.githubCopilot/agents/dotnet-csharp-backend-developer.agent.md` | `agents/internal/implementation/dotnet-csharp-backend-developer.md` | file-based internal | backend |
| `.githubCopilot/agents/rest-developer.agent.md` | `agents/internal/implementation/rest-developer.md` | file-based internal | REST |
| `.githubCopilot/agents/infrastructure-orchestrator.agent.md` | `agents/internal/implementation/infrastructure-orchestrator.md` | file-based internal | config, hooks, pipeline |
| `.githubCopilot/agents/technical-text-developer.agent.md` | `agents/internal/implementation/technical-text-developer.md` | file-based internal | text-behavior e docs repository-level |
| `.githubCopilot/agents/development-devils-advocate.agent.md` | `agents/internal/implementation/development-devils-advocate.md` | file-based internal | contro-critica indipendente |

## Review Specialist

| Sorgente | Target | Visibility strategy | Note |
| --- | --- | --- | --- |
| `.githubCopilot/agents/product-manager.agent.md` | `agents/internal/review/product-manager.md` | file-based internal | prodotto e UX |
| `.githubCopilot/agents/tech-lead.agent.md` | `agents/internal/review/tech-lead.md` | file-based internal | coerenza tecnica |
| `.githubCopilot/agents/developer-domain-expert.agent.md` | `agents/internal/review/developer-domain-expert.md` | file-based internal | dominio |
| `.githubCopilot/agents/coding-standards-reviewer.agent.md` | `agents/internal/review/coding-standards-reviewer.md` | file-based internal | standard |
| `.githubCopilot/agents/logical-implementation-reviewer.agent.md` | `agents/internal/review/logical-implementation-reviewer.md` | file-based internal | logica e edge case |
| `.githubCopilot/agents/review-devils-advocate.agent.md` | `agents/internal/review/review-devils-advocate.md` | file-based internal | contro-critica indipendente |