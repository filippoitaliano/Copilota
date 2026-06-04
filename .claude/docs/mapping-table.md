# Mapping Table Sorgente -> Package Claude

Questo file documenta come le superfici sorgente vengono compilate nel package Claude. Non introduce un secondo layer di authority: la runtime authority resta nei file sotto `.claude/`.

## Contratti Globali

| Sorgente | Target Claude | Ruolo nel package |
| --- | --- | --- |
| `seed_plan.md` | `.claude/CLAUDE.md`, `.claude/agents/*.md`, `.claude/rules/*.md` | contratto globale, gate semantics, ownership, output shape |
| `.github/copilot-instructions.md` | `.claude/rules/descriptive-text-surfaces.md`, `.claude/rules/behavioral-text-surfaces.md` | voce editoriale e disciplina delle superfici testuali |
| `README.md` | `.claude/docs/agent-inventory.md`, `.claude/docs/mapping-table.md` | superficie descrittiva e indice del package |
| `plans/` | `.claude/settings.json`, `.claude/rules/plans-format.md`, `.claude/hooks/validate-plan-write.ps1` | persistenza dei piani, naming, header e gate section |
| `agents/*.agent.md` | `.claude/agents/**/*.md` | traduzione dei ruoli e dei contratti dei singoli agent |

## Primary Agent

| Sorgente | Target | Branch | Visibility strategy |
| --- | --- | --- | --- |
| `agents/plan-maker.agent.md` | `.claude/agents/plan-maker.md` | planning | entry surface canonica |
| `agents/implementation-orchestrator.agent.md` | `.claude/agents/implementation-orchestrator.md` | implementation | entry surface canonica |
| `agents/pr-reviewer.agent.md` | `.claude/agents/pr-reviewer.md` | review | entry surface canonica |

## Planning Specialist

| Sorgente | Target | Visibility strategy | Note |
| --- | --- | --- | --- |
| `agents/bugfix-plan-maker.agent.md` | `.claude/agents/internal/planning/bugfix-plan-maker.md` | file-based internal, launcher-scoped | relay-only per bug routing |
| `agents/simple-delivery-plan-maker.agent.md` | `.claude/agents/internal/planning/simple-delivery-plan-maker.md` | file-based internal, launcher-scoped | piano lineare |
| `agents/complex-delivery-plan-maker.agent.md` | `.claude/agents/internal/planning/complex-delivery-plan-maker.md` | file-based internal, launcher-scoped | feature ampia |
| `agents/architectural-delivery-plan-maker.agent.md` | `.claude/agents/internal/planning/architectural-delivery-plan-maker.md` | file-based internal, launcher-scoped | migrazione strutturale |
| `agents/exploration-plan-maker.agent.md` | `.claude/agents/internal/planning/exploration-plan-maker.md` | file-based internal, launcher-scoped | ricerca comparativa |
| `agents/technical-proof-of-concept-plan-maker.agent.md` | `.claude/agents/internal/planning/technical-proof-of-concept-plan-maker.md` | file-based internal, launcher-scoped | spike limitato |
| `agents/planning-devils-advocate.agent.md` | `.claude/agents/internal/planning/planning-devils-advocate.md` | file-based internal, launcher-scoped | contro-critica indipendente |

## Implementation Specialist

| Sorgente | Target | Visibility strategy | Note |
| --- | --- | --- | --- |
| `agents/react-typescript-frontend-developer.agent.md` | `.claude/agents/internal/implementation/react-typescript-frontend-developer.md` | file-based internal, launcher-scoped | frontend |
| `agents/dotnet-csharp-backend-developer.agent.md` | `.claude/agents/internal/implementation/dotnet-csharp-backend-developer.md` | file-based internal, launcher-scoped | backend |
| `agents/rest-developer.agent.md` | `.claude/agents/internal/implementation/rest-developer.md` | file-based internal, launcher-scoped | REST |
| `agents/infrastructure-orchestrator.agent.md` | `.claude/agents/internal/implementation/infrastructure-orchestrator.md` | file-based internal, launcher-scoped | config, hooks, pipeline |
| `agents/technical-text-developer.agent.md` | `.claude/agents/internal/implementation/technical-text-developer.md` | file-based internal, launcher-scoped | text-behavior e docs repository-level |
| `agents/development-devils-advocate.agent.md` | `.claude/agents/internal/implementation/development-devils-advocate.md` | file-based internal, launcher-scoped | contro-critica indipendente |

## Review Specialist

| Sorgente | Target | Visibility strategy | Note |
| --- | --- | --- | --- |
| `agents/product-manager.agent.md` | `.claude/agents/internal/review/product-manager.md` | file-based internal, launcher-scoped | prodotto e UX |
| `agents/tech-lead.agent.md` | `.claude/agents/internal/review/tech-lead.md` | file-based internal, launcher-scoped | coerenza tecnica |
| `agents/developer-domain-expert.agent.md` | `.claude/agents/internal/review/developer-domain-expert.md` | file-based internal, launcher-scoped | dominio |
| `agents/coding-standards-reviewer.agent.md` | `.claude/agents/internal/review/coding-standards-reviewer.md` | file-based internal, launcher-scoped | standard |
| `agents/logical-implementation-reviewer.agent.md` | `.claude/agents/internal/review/logical-implementation-reviewer.md` | file-based internal, launcher-scoped | logica e edge case |
| `agents/review-devils-advocate.agent.md` | `.claude/agents/internal/review/review-devils-advocate.md` | file-based internal, launcher-scoped | contro-critica indipendente |