# Claude Native Multi-Agent Package

Questo repository è il package Claude Code del sistema multi-agent. La sua root coincide con la superficie `.claude` utente: i file del package vivono direttamente in root e vengono copiati in `%USERPROFILE%\.claude` per rendere il sistema disponibile in ogni sessione Claude Code.

## Struttura

- `CLAUDE.md`: contratto operativo globale del sistema e authority runtime.
- `settings.json`: permissions, deny rule git e wiring degli hook.
- `agents/`: i tre primary coordinator e gli specialisti interni sotto `agents/internal/`.
- `rules/`: regole sulle superfici testuali, sull'authoring del package e sul formato dei piani.
- `hooks/`: hook PowerShell per il blocco delle mutazioni git e la validazione dei piani.
- `scripts/`: verifier strutturale del wiring del package.
- `docs/`: indice descrittivo del package (inventario agent, mapping table, preservation matrix, validation corpus).
- `plans/`: artefatti canonici dei piani.
- `.githubCopilot/`: archivio della versione GitHub Copilot del sistema, conservata come riferimento.

## Entry surface canoniche

Gli unici ingressi canonici di sessione sono tre primary coordinator:

- `plan-maker`
- `implementation-orchestrator`
- `pr-reviewer`

Gli altri agent sono specialisti interni `hidden-relay-only` sotto `agents/internal/`: la loro esecuzione diretta è fuori contratto e l'instradamento verso il coordinatore del ramo competente resta operator discipline. La hiddenness forte e la visibilità di sole tre surface non sono garanzie runtime forti: il runtime Claude può comunque enumerare i file agent, perciò restano dipendenze dichiarate nella preservation matrix.

## Mappa degli agent

Il diagramma mostra i tre primary e gli specialisti interni che ciascuno coordina.

```mermaid
flowchart TD
  subgraph Primary["Entry surface canoniche"]
    plan["plan-maker"]
    impl["implementation-orchestrator"]
    review["pr-reviewer"]
  end

  subgraph Internal["Specialisti interni (relay-only)"]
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

1. Copia il contenuto della root di questo repository dentro `%USERPROFILE%\.claude`.
2. Verifica che `CLAUDE.md`, `settings.json` e le cartelle `agents`, `rules`, `hooks`, `scripts` finiscano direttamente in `%USERPROFILE%\.claude`.
3. Riapri Claude Code o ricarica la sessione perché settings e hook vengano ricaricati.
4. Esegui `scripts/verify-runtime-wiring.ps1` per controllare che il wiring del package sia strutturalmente coerente.

## Authority runtime

- L'authority del sistema vive in `CLAUDE.md`, `rules/`, `settings.json` e `agents/`, tutti alla root del repository.
- `docs/` è una superficie descrittiva e un indice verificabile, non un secondo layer di authority: inventario degli agent, mapping della sorgente archiviata, preservation matrix e validation corpus rimandano ai file canonici del package.
- Quando un invariante non è enforceable a runtime, è preservato come prompt contract e dichiarato nella preservation matrix, senza essere presentato come garanzia forte.

## Note operative

- `AskUserQuestion` è di proprietà esclusiva dei tre primary: solo loro pongono domande all'utente finale. Gli specialisti interni emettono `relay-required` verso il coordinatore per i dubbi bloccanti e `assunzione-adottata` per quelli non bloccanti.
- I primary rappresentano in output lo stato del gate: `gate-open` o `gate-closed`, motivo del blocco, owner della domanda, canale usato, eventuale `fallback-testuale` e condizione di sblocco.
- Quando `AskUserQuestion` non è disponibile o è disabilitato, il primary degrada a domanda testuale esplicita e dichiara il fallback.
- `technical-text-developer` è owner primario dei task text-behavior-only e docs repository-level già specificati; per la documentazione strettamente accoppiata a un'area software l'owner resta il developer di dominio competente.
- Nessun agent esegue `git commit`, `git push` o mutazioni equivalenti: la deny rule in `settings.json` e l'hook `block-git-mutation` coprono le invocazioni standard via Shell, mentre path assoluti e varianti executable restano dichiarati come degradati nella preservation matrix.
- I piani sono artefatti canonici dentro `plans/`; l'hook `validate-plan-write` controlla naming, header e gate section iniziale alla creazione del file.
- I tool avanzati dell'IDE si usano solo se il runtime li espone davvero; altrimenti si fa fallback ai tool standard disponibili.

## Preflight voice-aware

- Vale solo sull'ingresso `user -> primary agent` e mai sugli handoff interni tra specialisti.
- Il rilevamento `voice` avviene tramite keyword esplicita dell'utente; non esiste rilevamento automatico.
- In `voice` il primary propone una sola normalizzazione minima di leggibilità, preservando invariati tutti gli span tecnici (codice, path, stack trace, log, comandi, flag CLI, numeri, versioni, nomi di agent, nomi propri e termini tecnici), chiede conferma una sola volta e si ferma fino alla risposta.
- In assenza di keyword esplicita si applica pass-through conservativo: nessuna riscrittura, nessuna conferma aggiuntiva.

## Archivio GitHub Copilot

`.githubCopilot/` conserva la versione GitHub Copilot del sistema come riferimento:

- `.githubCopilot/agents/*.agent.md`: le definizioni dei custom agent in formato Copilot.
- `.githubCopilot/.github/copilot-instructions.md`: la voce editoriale del repository per Copilot.
- `.githubCopilot/seed_plan.md`: la specifica funzionale di riferimento da cui è compilato il package Claude.

La mappatura tra queste sorgenti archiviate e i file del package è documentata in `docs/mapping-table.md`.

## Albero sintetico

```text
CLAUDE.md
settings.json
agents/
  plan-maker.md
  implementation-orchestrator.md
  pr-reviewer.md
  internal/
    planning/
    implementation/
    review/
rules/
hooks/
scripts/
docs/
plans/
.githubCopilot/
  agents/
  .github/copilot-instructions.md
  seed_plan.md
```

Per il comportamento normativo completo, la fonte primaria è `CLAUDE.md` insieme alle regole in `rules/`; `docs/` ne fornisce l'indice verificabile.
