# Inventario Canonico Degli Agent

Questo inventario documenta il contratto canonico a 22 agent del package Claude. La source of truth runtime resta il package `.claude/`; questo file serve come indice verificabile e non come layer concorrente.

## Primary Coordinator

| Agent | Branch | Tier | Visibility | Target | Output minimo |
| --- | --- | --- | --- | --- | --- |
| `plan-maker` | planning | primary coordinator | primary-direct | `.claude/agents/plan-maker.md` | gate state, file piano, strategia, routing, assunzioni, step, rischi |
| `implementation-orchestrator` | implementation | primary coordinator | primary-direct | `.claude/agents/implementation-orchestrator.md` | gate state, sequenza, file, modifiche, assunzioni, validazione, rischi |
| `pr-reviewer` | review | primary coordinator | primary-direct | `.claude/agents/pr-reviewer.md` | gate state, findings, assunzioni, punti positivi, priorita |

## Planning Specialist

| Agent | Tier | Visibility | Target | Output minimo |
| --- | --- | --- | --- | --- |
| `bugfix-plan-maker` | hidden specialist planner | file-based internal | `.claude/agents/internal/planning/bugfix-plan-maker.md` | riproduzione, ipotesi locali, check discriminanti, step, escalation |
| `simple-delivery-plan-maker` | hidden specialist planner | file-based internal | `.claude/agents/internal/planning/simple-delivery-plan-maker.md` | contesto, step lineari, output attesi, assunzioni |
| `complex-delivery-plan-maker` | hidden specialist planner | file-based internal | `.claude/agents/internal/planning/complex-delivery-plan-maker.md` | strategia, dipendenze, impatti trasversali, step |
| `architectural-delivery-plan-maker` | hidden specialist planner | file-based internal | `.claude/agents/internal/planning/architectural-delivery-plan-maker.md` | trade-off, strategia di migrazione, breaking change, step |
| `exploration-plan-maker` | hidden specialist planner | file-based internal | `.claude/agents/internal/planning/exploration-plan-maker.md` | domande chiave, criteri di valutazione, esperimenti minimi |
| `technical-proof-of-concept-plan-maker` | hidden specialist planner | file-based internal | `.claude/agents/internal/planning/technical-proof-of-concept-plan-maker.md` | ipotesi, scope limitato, metodologia, criteri di successo |
| `planning-devils-advocate` | hidden devil's advocate | file-based internal | `.claude/agents/internal/planning/planning-devils-advocate.md` | punti di dubbio, rischi, edge case, mitigazioni |

## Implementation Specialist

| Agent | Tier | Visibility | Target | Output minimo |
| --- | --- | --- | --- | --- |
| `react-typescript-frontend-developer` | hidden specialist developer | file-based internal | `.claude/agents/internal/implementation/react-typescript-frontend-developer.md` | modifiche, scelte, assunzioni, checklist |
| `dotnet-csharp-backend-developer` | hidden specialist developer | file-based internal | `.claude/agents/internal/implementation/dotnet-csharp-backend-developer.md` | modifiche, impatti, assunzioni, validazione |
| `rest-developer` | hidden specialist developer | file-based internal | `.claude/agents/internal/implementation/rest-developer.md` | rotte, request/response, scelte, validazione |
| `infrastructure-orchestrator` | hidden specialist developer | file-based internal | `.claude/agents/internal/implementation/infrastructure-orchestrator.md` | file, comandi, prerequisiti, permessi |
| `technical-text-developer` | hidden specialist developer | file-based internal | `.claude/agents/internal/implementation/technical-text-developer.md` | modifiche, modalita dominante, assunzioni, checklist |
| `development-devils-advocate` | hidden devil's advocate | file-based internal | `.claude/agents/internal/implementation/development-devils-advocate.md` | dubbi, regressioni, edge case, mitigazioni |

## Review Specialist

| Agent | Tier | Visibility | Target | Output minimo |
| --- | --- | --- | --- | --- |
| `product-manager` | hidden specialist reviewer | file-based internal | `.claude/agents/internal/review/product-manager.md` | allineamento prodotto, gap UX, assunzioni |
| `tech-lead` | hidden specialist reviewer | file-based internal | `.claude/agents/internal/review/tech-lead.md` | punti di forza, debito, raccomandazioni tecniche |
| `developer-domain-expert` | hidden specialist reviewer | file-based internal | `.claude/agents/internal/review/developer-domain-expert.md` | correttezza di dominio, gap di business |
| `coding-standards-reviewer` | hidden specialist reviewer | file-based internal | `.claude/agents/internal/review/coding-standards-reviewer.md` | violazioni di standard, refactor a basso rischio |
| `logical-implementation-reviewer` | hidden specialist reviewer | file-based internal | `.claude/agents/internal/review/logical-implementation-reviewer.md` | percorsi logici, edge case, regressioni |
| `review-devils-advocate` | hidden devil's advocate | file-based internal | `.claude/agents/internal/review/review-devils-advocate.md` | finding mancati, severita da ricalibrare, mitigazioni |

## Gruppi Di Delega Canonici

- `plan-maker` delega solo agli agent sotto `.claude/agents/internal/planning/`.
- `implementation-orchestrator` delega solo agli agent sotto `.claude/agents/internal/implementation/`.
- `pr-reviewer` delega solo agli agent sotto `.claude/agents/internal/review/`.

## Nota Di Visibility

- La classificazione `file-based internal` preserva il contratto relay-only nel package e nei launcher, ma non promette una hiddenness runtime assoluta se il canale Claude rende i file agent direttamente enumerabili.