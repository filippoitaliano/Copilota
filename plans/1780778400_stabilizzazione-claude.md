Ultima versione: 6 giugno 2026 15:00

## Stato Ask Question e gate

- gate-closed
- Owner della domanda verso l'utente finale: plan-maker
- Canale usato: Ask Question
- Stato di degradazione: non-applicabile
- Motivo del fallback: non-applicabile
- Condizione di sblocco del gate: non-applicabile
- Eventuale relay ricevuto da un planner hidden: non-applicabile

## File piano salvato

- plans/1780778400_stabilizzazione-claude.md

## Contesto e obiettivo

Il package Claude Code in `.claude/` è il primo risultato della migrazione dal sistema multi-agent Copilot (piano `1780600936_claude-port.md`). Una revisione comparativa tra le due versioni ha identificato problemi strutturali che causano falsa sicurezza sull'enforcement runtime e ambiguità nei contratti scritti.

Quattro categorie di problemi:

1. `settings.json` contiene strutture non-standard che implicano enforcement inesistente: `permissions.default`, `permissions.primaryAgents`, deny rules in formato oggetto non riconosciuto, tre env vars non referenziate da nessun hook o agent file.
2. `CLAUDE.md` ha due sezioni in lingue diverse (inglese righe 1–79, italiano righe 81–157) che definiscono gli stessi contratti con phrasing diverso e hanno già cominciato a divergere.
3. Il contratto voice-aware porta stati FSM non rilevabili nel runtime Claude Code CLI; il comportamento reale è più semplice e va dichiarato come tale.
4. `preservation-matrix.md` ha tre contraddizioni verificabili con altri file del package.

Obiettivo: stabilizzare il package rimuovendo false promesse di enforcement, consolidando il contratto scritto in una sola forma canonica italiana, e allineando la preservation matrix alla realtà runtime.

## Retrocompatibilità

- Non richiesta rispetto alla versione Copilot (già breaking change nel piano precedente)
- Richiesta rispetto alla versione Claude corrente: i contratti comportamentali principali (gate vocabulary, relay contract, plan persistence, AskUserQuestion ownership) restano invariati

## Strategia generale

Quattro interventi chirurgici indipendenti sui file esistenti, senza introdurre nuove entità o redesign architetturale:

1. `settings.json`: rimuovere le strutture non-standard, portare le deny rules al formato stringa Claude Code nativo, eliminare le env vars morte
2. `CLAUDE.md`: consolidare in italiano unico, integrare il contenuto esclusivo della sezione inglese, aggiungere le due definizioni mancanti (solo tentativo ulteriore, già specificato)
3. Contratto voice-aware: semplificare a detect-by-keyword + propose + confirm, rimuovere la complessità non rilevabile
4. `preservation-matrix.md`: correggere le tre contraddizioni identificate

## Routing e prerequisiti

- Planner selezionato: simple-delivery-plan-maker
- Motivo: tutti e quattro gli interventi sono chirurgici su file esistenti, scope ben delimitato, nessun cambio architetturale

Owner implementativi:
- `infrastructure-orchestrator`: step 1 (settings.json)
- `technical-text-developer`: step 2, 3, 4 (CLAUDE.md, voice contract, preservation-matrix)

## Assunzioni adottate

- `permissionMode` per agente non è un campo frontmatter standard di Claude Code; resta prompt-contract nel body dell'agente sotto "Runtime Policy" — nessuna modifica ai file agente in questo piano
- La deny rule in formato oggetto in settings.json non ha effetto runtime; il gate reale contro le mutazioni git è già il hook `block-git-mutation.ps1`
- La contraddizione git.exe si risolve a favore di "DEGRADED" nella preservation matrix: il hook intercetta invocazioni standard via Shell ma non path assoluti o varianti
- Gli stati FSM voice-aware non rilevabili vengono rimossi; il contratto semplificato è self-sufficient e corretto per il runtime attuale

## Step numerati

1. Obiettivo: correggere `settings.json` rimuovendo strutture non-standard e dead config.
   File o aree coinvolte: `.claude/settings.json`.
   Definition of Done: rimossi `permissions.default` e `permissions.primaryAgents`; deny rules riscritte come array di stringhe nel formato `"Bash(pattern)"` che coprono almeno commit, push, reset, rebase, merge destructivo; rimossi i tre env vars non usati da hook; campi rimanenti hanno tutti effetto runtime documentabile; il file è JSON valido.

2. Obiettivo: consolidare `CLAUDE.md` in italiano unico eliminando la sezione inglese e aggiungendo le due definizioni mancanti.
   File o aree coinvolte: `.claude/CLAUDE.md`.
   Definition of Done: rimossa la sezione inglese; integrato contenuto mancante (non-proliferazione domande non bloccanti, topologia sistema con devil's advocate, contratto di validazione, scenari di validazione, disciplina degli output); aggiunti "già specificato" e "solo un tentativo ulteriore"; `testuale-esplicito` e `fallback-testuale` distinti nel vocabolario; nessun duplicato di concetto.

3. Obiettivo: semplificare il contratto voice-aware in `CLAUDE.md`.
   File o aree coinvolte: `.claude/CLAUDE.md`.
   Definition of Done: la sezione voice-aware descrive solo rilevamento per keyword + proposta + conferma + pass-through conservativo; il comportamento dichiarato è interamente verificabile nell'interazione.

4. Obiettivo: correggere le tre contraddizioni nella preservation matrix.
   File o aree coinvolte: `.claude/docs/preservation-matrix.md`.
   Definition of Done: riga git.exe con evidence reference aggiornata; riga validazione piani con titolo allineato a Write-only; riga AskUserQuestion availability con status `preserved` al posto di `go/no-go`.

## Rischi e dipendenze

- Durante il consolidamento CLAUDE.md è possibile perdere contenuto presente solo in una delle due sezioni; lo step 2 deve fare un confronto esplicito prima di sovrascrivere
- Le deny rules in formato stringa usano glob e non regex: la copertura è meno precisa del pattern regex nel hook, ma la combinazione hook + deny string è più robusta dell'attuale deny object non-funzionante
- Step 2 e step 3 toccano entrambi CLAUDE.md; vanno eseguiti nella stessa sessione per evitare conflitti

## Note del devil's advocate

- Non trattare la rimozione di `permissions.primaryAgents` come una riduzione di sicurezza: quella struttura non aveva mai avuto effetto runtime; l'enforcement reale è il hook e le deny rules nel formato corretto
- Non aggiungere nuovi contratti o regole al di là di quanto richiesto: questo è un piano di stabilizzazione, non di espansione
- Non semplificare il voice preflight al punto da perdere la garanzia di conferma: la singola invariante funzionale è "procedi solo dopo che l'utente ha confermato il testo normalizzato"
- Verificare che le deny rules in formato stringa coprano gli stessi comandi del hook prima di dichiarare lo step 1 done
