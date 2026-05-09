# Copilot Multi-Agent Kit

Questo repository contiene il contenuto da copiare dentro `%USERPROFILE%\\.copilot` per avere disponibile il tuo sistema di agent personalizzati in Windows.

## Struttura

- `agents/`: definizioni dei custom agent `.agent.md`
- `seed_plan.md`: specifica funzionale di riferimento del sistema

## Agenti visibili nel picker

- `plan-maker`
- `implementation-orchestrator`
- `test-orchestrator`
- `pr-reviewer`

Gli altri agent sono subagent nascosti per ridurre rumore nel picker e mantenere l'orchestrazione coerente con la specifica.

## Installazione

1. Copia il contenuto della cartella corrente dentro `%USERPROFILE%\\.copilot`.
2. Verifica che i file `.agent.md` finiscano in `%USERPROFILE%\\.copilot\\agents`.
3. Ricarica la finestra di VS Code o riapri la chat di Copilot.

## Note operative

- Il sistema e costruito in modo agent-centrico: le policy principali sono incorporate nei singoli agent.
- I quattro agent responsabili coordinano planner, developer, reviewer e devil's advocate secondo la specifica in `seed_plan.md`.
- I bug, gli stack trace, le compile failure e i problemi riproducibili passano dal canale dedicato `bugfix-plan-maker`, nascosto nel picker e orchestrato dal `plan-maker`.
- Nessun agente esegue `git commit` o `git push`; possono solo suggerire messaggi di commit o branch.
- I tool avanzati dell'IDE sono descritti in modo condizionale: si usano solo se il runtime li espone davvero e l'ambiente lo consente, altrimenti si fa fallback ai tool standard del workspace.

## Albero sintetico

```text
agents/
  architectural-delivery-plan-maker.agent.md
  bugfix-plan-maker.agent.md
  coding-standards-reviewer.agent.md
  complex-delivery-plan-maker.agent.md
  developer-domain-expert.agent.md
  development-devils-advocate.agent.md
  dotnet-csharp-backend-developer.agent.md
  exploration-plan-maker.agent.md
  implementation-orchestrator.agent.md
  infrastructure-orchestrator.agent.md
  logical-implementation-reviewer.agent.md
  plan-maker.agent.md
  planning-devils-advocate.agent.md
  pr-reviewer.agent.md
  product-manager.agent.md
  react-typescript-frontend-developer.agent.md
  rest-developer.agent.md
  review-devils-advocate.agent.md
  simple-delivery-plan-maker.agent.md
  tech-lead.agent.md
  technical-proof-of-concept-plan-maker.agent.md
  test-devils-advocate.agent.md
  test-orchestrator.agent.md
```