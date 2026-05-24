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

## Mappa degli agent

Il diagramma seguente mostra i quattro agent visibili nel picker e i subagent che ciascuno coordina.

```mermaid
flowchart TD
  subgraph Picker["Agenti visibili nel picker"]
    plan["plan-maker"]
    impl["implementation-orchestrator"]
    test["test-orchestrator"]
    review["pr-reviewer"]
  end

  subgraph Hidden["Subagent nascosti"]
    subgraph PlanGroup["Pianificazione"]
      bugfix["bugfix-plan-maker"]
      simple["simple-delivery-plan-maker"]
      complex["complex-delivery-plan-maker"]
      arch["architectural-delivery-plan-maker"]
      explore["exploration-plan-maker"]
      poc["technical-proof-of-concept-plan-maker"]
      plan_critic["planning-devils-advocate"]
    end

    subgraph ImplGroup["Implementazione"]
      frontend["react-typescript-frontend-developer"]
      backend["dotnet-csharp-backend-developer"]
      rest["rest-developer"]
      infra["infrastructure-orchestrator"]
      dev_critic["development-devils-advocate"]
    end

    subgraph TestGroup["Testing"]
      test_critic["test-devils-advocate"]
    end

    subgraph ReviewGroup["Review"]
      pm["product-manager"]
      tech["tech-lead"]
      domain["developer-domain-expert"]
      standards["coding-standards-reviewer"]
      logic["logical-implementation-reviewer"]
      review_critic["review-devils-advocate"]
    end
  end

  plan --> bugfix
  plan --> simple
  plan --> complex
  plan --> arch
  plan --> explore
  plan --> poc
  plan --> plan_critic

  impl --> frontend
  impl --> backend
  impl --> rest
  impl --> infra
  impl --> dev_critic

  test --> test_critic

  review --> pm
  review --> tech
  review --> domain
  review --> standards
  review --> logic
  review --> review_critic
```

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

## Preflight voice-aware

- I quattro agent visibili nel picker condividono lo stesso preflight di ingresso per messaggi vocali o assimilabili a trascrizioni.
- Il preflight vale solo per `user -> primary agent` e non si applica agli handoff interni tra subagent.
- Gli stati sorgente previsti sono `voice`, `text` e `unknown`.
- `voice`: l'agent puo proporre una pulizia minima del testo, chiede conferma una sola volta e si ferma.
- `text`: il flusso resta invariato e non introduce conferme aggiuntive.
- `unknown`: fallback conservativo, nessuna riscrittura automatica e nessuna conferma aggiuntiva.
- Il comportamento `voice` richiede metadata runtime affidabili oppure un opt-in esplicito dell'utente per la pulizia trascrizione.
- Se l'utente modifica il testo proposto, la versione editata diventa l'unica sorgente autorevole inoltrata all'agent.
- Il runtime potrebbe non esporre metadata affidabili voice/text: in questo caso il sistema degrada in modo conservativo per non introdurre attrito regressivo sui prompt testuali normali.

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