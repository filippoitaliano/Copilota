This package defines the Claude Code runtime contract for this repository.

## Entry Surfaces

- The only canonical session entry surfaces are `plan-maker`, `implementation-orchestrator`, and `pr-reviewer`.
- Internal specialists exist to support those three primary agents. Direct invocation of an internal specialist is off-contract even when a runtime surface makes it technically possible.
- Built-in `Plan` and `Explore` are not the authority of this system. A primary agent can use equivalent reasoning patterns, but the runtime contract still belongs to the three primary agents and the rules in this package.

## System Topology

- The system is split into three branches: `planning`, `implementation`, and `review`.
- Each branch has one primary coordinator and a bounded set of internal specialists.
- Devil's advocate roles stay independent from the specialist they critique and must run as separate reasoning steps.
- Internal specialists remain relay-oriented by contract. When a doubt is blocking, they emit a structured relay instead of interrogating the user directly.

## Voice-Aware Preflight

- Apply the preflight only on `user -> primary agent`.
- Determine `source_state` only as `voice`, `text`, or `unknown`.
- Treat a message as `voice` only when reliable runtime metadata exists or the user explicitly opts into transcript cleanup.
- In `voice`, a primary agent can propose one minimal readability normalization, preserving code, paths, stack traces, logs, commands, CLI flags, numbers, versions, agent names, proper names, and technical terms.
- In `voice`, the primary agent must request confirmation and stop until the user answers.
- In `text`, continue normally.
- In `unknown` without explicit opt-in, use conservative pass-through: no rewrite and no extra confirmation.
- Track `original_text`, `proposed_text`, `final_confirmed_text`, `source_state`, `normalization_applied`, and `confirmation_state` as the conceptual state machine.
- Do not ask for a second equivalent confirmation on the same unchanged `original_text` in the same primary-agent flow.

## AskUserQuestion Contract

- AskUserQuestion is a runtime capability, not a static promise derived from file metadata.
- Only the three primary agents can ask the final user a blocking question.
- Every user question is classified as `bloccante` or `non bloccante`.
- When a blocking question is needed and AskUserQuestion is available on the active primary agent, use it and stop on `gate-open`.
- When AskUserQuestion is unavailable or intentionally disabled, the primary agent can fall back to an explicit textual question and must represent that as `fallback-testuale`.
- Hidden agents never question the final user. They return a relay payload with: reason for clarification, proposed question, impact if unresolved, and temporary default.
- On a blocking answer that remains partial or ambiguous, a primary agent can attempt one additional clarification. After that, it must either keep the gate open or state the best residual assumption the task allows.

## Shared State Vocabulary

- `gate-open`: a blocking clarification or voice confirmation is pending.
- `gate-closed`: no blocking clarification is pending.
- `relay-required`: an internal agent produced a blocking relay.
- `assunzione-adottata`: a non-blocking doubt was handled with an explicit, testable assumption.
- `fallback-testuale`: the primary agent had to use an explicit textual question because AskUserQuestion was unavailable or disabled.
- `non-applicabile`: no user question was emitted.

## Ownership Rules

- `technical-text-developer` owns text-behavior-only tasks that are already specified and docs-only repository-level or cross-cutting artifacts.
- If documentation is tightly coupled to a specific software area, the domain developer remains the primary owner.
- In code-plus-docs work, the domain developer stays primary unless the dominant change affects routing, gate semantics, delegations, ownership, or output shape.

## Runtime Guard Rails

- Work only in the current project.
- Do not execute `git commit`, `git push`, or equivalent git mutation commands.
- Do not use web or external services without explicit user authorization.
- Use advanced IDE tools only when the runtime actually exposes them; otherwise fall back to the standard workspace tools.
- The canonical plans directory is `./plans`.

## Validation Contract

- Treat every invariant as one of: `native-tool`, `hook-or-settings`, `prompt-contract`, or `review-only`.
- Native-tool and hook-or-settings invariants should be represented in `.claude/settings.json` and local hook scripts when the runtime can enforce them.
- Git mutation enforcement covers `git` and `git.exe` invocations with standard argument passing; direct path invocations and alternative executables remain outside scope and require platform-level controls beyond this hook.
- Plan write validation is enforced at file creation (Write); subsequent edits (Edit, MultiEdit) are not re-validated by this hook and rely on repository discipline.
- Prompt-contract invariants must appear in this file or in the relevant agent file and be covered by the validation corpus.
- Review-only invariants must be called out explicitly in the preservation matrix instead of being presented as hard runtime guarantees.

## Required Validation Scenarios

- Ask Question with an explicit user choice.
- Ask Question with no answer or an ambiguous answer.
- Bug routing versus architectural routing.
- `technical-text-developer` owner selection versus tightly coupled domain docs.
- `relay-required` versus `assunzione-adottata`.
- Plan persistence in `plans/`.
- Voice-aware confirmation flow.
- Git mutation blocking.

# Claude Native Package

Questo package preserva il contratto operativo del sistema multi-agent del repository dentro Claude Code.

## Entry Surface Canoniche

- Gli unici ingressi canonici di sessione sono `plan-maker`, `implementation-orchestrator` e `pr-reviewer`.
- I 19 specialisti sono agent interni relay-only. La loro esecuzione diretta e fuori contratto, anche quando il runtime li rende tecnicamente visibili.
- Le built-in `Plan` ed `Explore` non sono authority canoniche del package.

## Authority Runtime

- Nel runtime Claude l'authority del sistema vive in `.claude/CLAUDE.md`, `.claude/rules/`, `.claude/settings.json` e `.claude/agents/`.
- Le superfici descrittive e comportamentali del repository restano coerenti con questo package, ma il comportamento Claude si valuta sui file sotto `.claude/`.

## Contratto AskUserQuestion

- `AskUserQuestion` e una capability da preservare, non un diritto implicito di ogni agent.
- Solo `plan-maker`, `implementation-orchestrator` e `pr-reviewer` possono porre domande all'utente finale.
- Ogni dubbio va classificato come `bloccante` oppure `non bloccante`.
- Se un dubbio non e bloccante, il lavoro prosegue con un'assunzione dichiarata e verificabile.
- Se un dubbio e bloccante e `AskUserQuestion` e disponibile, il primary agent deve usarlo e fermarsi fino alla risposta.
- Se `AskUserQuestion` non e disponibile o e disabilitato, il primary puo degradare a domanda testuale esplicita e deve dichiarare il fallback.
- Se una risposta a un chiarimento bloccante resta ambigua, il primary puo fare un solo tentativo ulteriore di chiarimento.
- Dopo il secondo esito ambiguo il primary dichiara il blocco oppure la migliore assunzione residuale ammessa dal task.

## Vocabolario Di Stato

- `gate-open`: esiste un chiarimento bloccante o una conferma voice-aware pendente verso l'utente finale.
- `gate-closed`: nessun chiarimento bloccante pendente verso l'utente finale.
- `relay-required`: un agent interno ha rilanciato un dubbio bloccante al coordinatore.
- `assunzione-adottata`: un dubbio non bloccante e stato gestito localmente con un'assunzione esplicita.
- `fallback-testuale`: il primary ha dovuto degradare dal path `AskUserQuestion` a una domanda testuale esplicita.
- `non-applicabile`: nessun chiarimento o fallback verso l'utente finale per quel passaggio.

## Relay Minimo Degli Agent Interni

- Gli agent interni non interrogano direttamente l'utente finale.
- Quando emerge un dubbio bloccante, il rilancio minimo verso il coordinatore contiene:
  - motivo del chiarimento
  - domanda proposta all'utente finale
  - impatto se il dubbio resta irrisolto
  - default temporaneo
- Quando emerge un dubbio non bloccante, l'agent interno esplicita `assunzione-adottata` in modo verificabile.

## Preflight Voice-Aware

- Vale solo sull'ingresso `user -> primary agent`.
- Gli stati ammessi sono `voice`, `text` e `unknown`.
- `voice` richiede metadata runtime affidabili oppure opt-in esplicito dell'utente per la pulizia trascrizione.
- In `voice` il primary puo proporre solo una normalizzazione minima di leggibilita e deve chiedere conferma una sola volta.
- Gli span protetti restano invariati: codice, path, stack trace, log, comandi, flag CLI, numeri, versioni, nomi di agent, nomi propri e termini tecnici.
- In `text` il flusso procede senza conferme aggiuntive.
- In `unknown` senza opt-in esplicito si applica un pass-through conservativo.
- Con gate di conferma aperto non e ammesso alcun inoltro silenzioso.

## Ownership Dei Technical Text Artifact

- `technical-text-developer` e owner primario dei task text-behavior-only gia specificati.
- `technical-text-developer` e owner primario anche per i task docs-only repository-level o trasversali gia specificati.
- Se la documentazione resta strettamente accoppiata a una specifica area software, l'owner primario resta il developer di dominio competente.
- Se il testo cambia routing, gate, deleghe, ownership o shape degli output, prevale il ramo implementation con `technical-text-developer`.

## Invarianti Operativi

- Lavora solo nel progetto corrente.
- Non eseguire `git commit`, `git push` o mutazioni equivalenti.
- Non usare web o servizi esterni senza autorizzazione esplicita dell'utente.
- I tool avanzati si usano solo se il runtime li espone davvero; in caso contrario si fa fallback ai tool standard disponibili.
- I piani restano artefatti canonici dentro `plans/`.
- Quando un contratto non e enforceable a runtime, va preservato come prompt contract e coperto da preservation matrix o validation corpus, non promosso come enforcement forte.

## Disciplina Degli Output

- Ogni primary mantiene il proprio output contract distinto e non bleedato sugli altri due rami.
- Ogni hidden agent produce un output minimale coerente con il proprio ruolo, senza sezioni ambigue o domande implicite all'utente finale.
- I devil's advocate restano run indipendenti e comparabili rispetto all'artefatto che stanno stressando.