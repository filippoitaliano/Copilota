# Copilot Multi-Agent Kit

Questo repository contiene il contenuto da copiare dentro `%USERPROFILE%\\.copilot` per avere disponibile il tuo sistema di agent personalizzati in Windows.

## Struttura

- `agents/`: definizioni dei custom agent `.agent.md`
- `.claude/`: package Claude Code nativo con agent, rules, hooks, launcher e corpus di validazione
- `seed_plan.md`: specifica funzionale di riferimento del sistema

## Agenti visibili nel picker

- `plan-maker`
- `implementation-orchestrator`
- `pr-reviewer`

Gli altri agent sono subagent nascosti `hidden-relay-only` per ridurre rumore nel picker e mantenere l'orchestrazione coerente con la specifica.

Nel package Claude sotto `.claude/`, lo stesso grafo viene mantenuto tramite tre entry surface canoniche e launcher scoped; hiddenness forte e sole tre surface realmente visibili restano invece dipendenze del runtime e sono dichiarate nella preservation matrix del package.

## Mappa degli agent

Il diagramma seguente mostra i tre agent visibili nel picker e i subagent che ciascuno coordina.

```mermaid
flowchart TD
  subgraph Picker["Agenti visibili nel picker"]
    plan["plan-maker"]
    impl["implementation-orchestrator"]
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
      tech_text["technical-text-developer"]
      dev_critic["development-devils-advocate"]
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
  impl --> tech_text
  impl --> dev_critic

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

- `README.md` e una sintesi descrittiva del kit; stati, retry, fallback, blocchi e dettaglio normativo restano definiti in `seed_plan.md`.
- `.claude/` porta il contratto runtime Claude del sistema, con entry surface dedicate, mapping table, preservation matrix e validation corpus coerenti con gli stessi invarianti repository-wide.
- `plan-maker`, `implementation-orchestrator` e `pr-reviewer` sono i soli agent `primary-direct`: hanno la proprieta della domanda verso l'utente finale e verificano Ask Question a runtime.
- Tutti gli altri prompt sono `hidden-relay-only`, inclusi planner, developer specialisti, reviewer specialisti, `development-devils-advocate` e `review-devils-advocate`.
- Un hidden agent non interroga direttamente l'utente finale anche se una capability teorica fosse esposta nel runtime: espone `normal-path` quando non ci sono dubbi da rilanciare, usa `assunzione-adottata` per i dubbi non bloccanti oppure `relay-required` verso il coordinatore per quelli bloccanti.
- I marker di ruolo nei prompt e `seed_plan.md` descrivono la rappresentazione statica repository-wide; i tool arrays del frontmatter non sono il proxy della disponibilita di Ask Question.
- I primary agent rappresentano a runtime `gate-open` o `gate-closed`, motivo del blocco quando il gate e aperto, owner della domanda, canale usato, eventuale stato `fallback-testuale`, motivo del fallback e condizione di sblocco quando pertinente.
- I bug, gli stack trace, le compile failure e i problemi riproducibili passano dal canale dedicato `bugfix-plan-maker`, nascosto nel picker e orchestrato dal `plan-maker`.
- Nessun agente esegue `git commit` o `git push`; possono solo suggerire messaggi di commit o branch.
- I tool avanzati dell'IDE sono descritti in modo condizionale: si usano solo se il runtime li espone davvero e l'ambiente lo consente, altrimenti si fa fallback ai tool standard del workspace.

## Preflight voice-aware

- I tre agent visibili nel picker condividono lo stesso preflight di ingresso per messaggi vocali o assimilabili a trascrizioni.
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
  technical-text-developer.agent.md
  technical-proof-of-concept-plan-maker.agent.md
```

Per il comportamento normativo completo, inclusi tie-breaker, ownership implementativa e regole di evidenza, la fonte primaria resta `seed_plan.md`.