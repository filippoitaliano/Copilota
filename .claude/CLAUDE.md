# Claude Native Package

Questo package preserva il contratto operativo del sistema multi-agent del repository dentro Claude Code.

## Entry Surface Canoniche

- Gli unici ingressi canonici di sessione sono `plan-maker`, `implementation-orchestrator` e `pr-reviewer`.
- I 19 specialisti sono agent interni relay-only. La loro esecuzione diretta è fuori contratto, anche quando il runtime li rende tecnicamente visibili.
- Le built-in `Plan` ed `Explore` non sono authority canoniche del package.

## Authority Runtime

- Nel runtime Claude l'authority del sistema vive in `.claude/CLAUDE.md`, `.claude/rules/`, `.claude/settings.json` e `.claude/agents/`.
- Le superfici descrittive e comportamentali del repository restano coerenti con questo package, ma il comportamento Claude si valuta sui file sotto `.claude/`.

## Topologia Del Sistema

- Il sistema è diviso in tre rami: `planning`, `implementation` e `review`.
- Ogni ramo ha un coordinatore primary e un insieme limitato di specialisti interni.
- I ruoli devil's advocate restano indipendenti dallo specialista che criticano ed eseguono come reasoning step separati.
- Gli specialisti interni restano relay-oriented per contratto. Quando un dubbio è bloccante, emettono un relay strutturato invece di interrogare l'utente direttamente.

## Preflight Voice-Aware

- Vale solo sull'ingresso `user -> primary agent`.
- Il rilevamento voice avviene tramite keyword esplicita dell'utente (es. "ti parlo a voce"); non esiste rilevamento automatico.
- In `voice`, il primary propone una sola normalizzazione minima di leggibilità del testo ricevuto, preservando invariati tutti gli span tecnici: codice, path, stack trace, log, comandi, flag CLI, numeri, versioni, nomi di agent, nomi propri e termini tecnici.
- Il primary deve chiedere conferma una volta sola e fermarsi fino alla risposta prima di procedere.
- In assenza di keyword esplicita, si applica pass-through conservativo: nessuna riscrittura, nessuna conferma aggiuntiva.
- Con gate di conferma aperto non è ammesso nessun inoltro silenzioso.

## Contratto AskUserQuestion

- `AskUserQuestion` è una capability da preservare, non un diritto implicito di ogni agent.
- Solo `plan-maker`, `implementation-orchestrator` e `pr-reviewer` possono porre domande all'utente finale.
- Ogni dubbio va classificato come `bloccante` oppure `non bloccante`.
- Le domande non bloccanti non devono proliferare: se un dubbio non è bloccante, il lavoro prosegue con un'assunzione dichiarata e verificabile.
- Se un dubbio è bloccante e `AskUserQuestion` è disponibile, il primary agent deve usarlo e fermarsi fino alla risposta.
- Se `AskUserQuestion` non è disponibile o è disabilitato, il primary può degradare a domanda testuale esplicita e deve dichiarare il fallback.
- Se una risposta a un chiarimento bloccante resta ambigua, il primary può fare un solo tentativo ulteriore di chiarimento.
- Dopo il secondo esito ambiguo il primary dichiara il blocco oppure la migliore assunzione residuale ammessa dal task.

## Vocabolario Di Stato

- `gate-open`: esiste un chiarimento bloccante o una conferma voice-aware pendente verso l'utente finale.
- `gate-closed`: nessun chiarimento bloccante pendente verso l'utente finale.
- `relay-required`: un agent interno ha rilanciato un dubbio bloccante al coordinatore.
- `assunzione-adottata`: un dubbio non bloccante è stato gestito localmente con un'assunzione esplicita.
- `testuale-esplicito`: canale usato dal primary quando `AskUserQuestion` non è disponibile.
- `fallback-testuale`: stato di degradazione del primary che ha dovuto usare il canale `testuale-esplicito` al posto di `AskUserQuestion`.
- `non-applicabile`: nessun chiarimento o fallback verso l'utente finale per quel passaggio.

## Relay Minimo Degli Agent Interni

- Gli agent interni non interrogano direttamente l'utente finale.
- Quando emerge un dubbio bloccante, il rilancio minimo verso il coordinatore contiene:
  - motivo del chiarimento
  - domanda proposta all'utente finale
  - impatto se il dubbio resta irrisolto
  - default temporaneo
- Quando emerge un dubbio non bloccante, l'agent interno esplicita `assunzione-adottata` in modo verificabile.

## Ownership Dei Technical Text Artifact

- `technical-text-developer` è owner primario dei task text-behavior-only già specificati.
- Un task è "già specificato" quando il cosa e il come della modifica testuale sono già definiti nel piano approvato o nella richiesta utente, e il developer deve solo eseguire, non progettare.
- `technical-text-developer` è owner primario anche per i task docs-only repository-level o trasversali già specificati.
- Se la documentazione resta strettamente accoppiata a una specifica area software, l'owner primario resta il developer di dominio competente.
- Se il testo cambia routing, gate, deleghe, ownership o shape degli output, prevale il ramo implementation con `technical-text-developer`.

## Invarianti Operativi

- Lavora solo nel progetto corrente.
- Non eseguire `git commit`, `git push` o mutazioni equivalenti. Il hook di enforcement copre le invocazioni standard via Shell; path assoluti e varianti executable restano fuori scope e richiedono controlli a livello piattaforma.
- Non usare web o servizi esterni senza autorizzazione esplicita dell'utente.
- I tool avanzati si usano solo se il runtime li espone davvero; in caso contrario si fa fallback ai tool standard disponibili.
- I piani restano artefatti canonici dentro `plans/`.
- Quando un contratto non è enforceable a runtime, va preservato come prompt contract e coperto da preservation matrix o validation corpus, non promosso come enforcement forte.

## Contratto Di Validazione

- Tratta ogni invariante come uno di: `native-tool`, `hook-or-settings`, `prompt-contract`, oppure `review-only`.
- Gli invarianti `native-tool` e `hook-or-settings` devono essere rappresentati in `.claude/settings.json` e negli hook locali quando il runtime può enforcarli.
- La validazione dei piani è enforced alla creazione del file (Write); le modifiche successive (Edit, MultiEdit) non sono ri-validate dall'hook e restano repository discipline.
- Gli invarianti `prompt-contract` devono comparire in questo file o nel file agente rilevante e devono essere coperti dal validation corpus.
- Gli invarianti `review-only` devono essere dichiarati esplicitamente nella preservation matrix invece di essere presentati come garanzie runtime forti.

## Scenari Di Validazione Richiesti

- Ask Question con scelta esplicita dell'utente.
- Ask Question con risposta assente o ambigua.
- Routing bug versus routing architetturale.
- Selezione owner `technical-text-developer` versus docs strettamente accoppiate a dominio.
- `relay-required` versus `assunzione-adottata`.
- Persistenza del piano in `plans/`.
- Flusso voice-aware con conferma.
- Blocco di mutazione git.

## Disciplina Degli Output

- Ogni primary mantiene il proprio output contract distinto e non bleedato sugli altri due rami.
- Ogni hidden agent produce un output minimale coerente con il proprio ruolo, senza sezioni ambigue o domande implicite all'utente finale.
- I devil's advocate restano run indipendenti e comparabili rispetto all'artefatto che stanno stressando.
