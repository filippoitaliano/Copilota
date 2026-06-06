Ultima versione: 6 giugno 2026 12:10

## Stato Ask Question e gate

- gate-closed
- Owner della domanda verso l'utente finale: plan-maker
- Canale usato: Ask Question
- Stato di degradazione: non-applicabile
- Motivo del fallback: non-applicabile
- Condizione di sblocco del gate: non-applicabile
- Eventuale relay ricevuto da un planner hidden: non-applicabile
- Domanda posta e risolta: gestione dei launcher in `scripts/` (flag CLI inesistenti). Scelta utente: rimuoverli.

## File piano salvato

- plans/1780783800_enforcement-hardening.md

## Contesto e obiettivo

Il repository sta per diventare la cartella `~/.claude` dell'utente. Una review formale e logica ha rilevato che il contratto di prompt (`CLAUDE.md`, `rules/`, `docs/`, agent bodies) è coerente, ma il layer di enforcement runtime è formalmente rotto: gli hook non funzionano, gli agent non sono in formato subagent Claude Code valido, i launcher usano flag CLI inesistenti e alcuni artefatti documentali sovrastimano l'enforcement reale.

Obiettivo: rendere il package formalmente corretto e onesto una volta installato come `~/.claude`, senza alterare la semantica del contratto.

## Retrocompatibilità

- I contratti comportamentali principali (gate vocabulary, relay contract, plan persistence, AskUserQuestion ownership, voice preflight) restano invariati.
- Cambia solo il layer di enforcement runtime e la sua rappresentazione documentale.

## Strategia generale

Interventi chirurgici sui file esistenti, senza redesign architetturale. Tre famiglie di fix: (1) formato subagent valido, (2) hook realmente funzionanti e wiring corretto, (3) onestà documentale (rimozione launcher non eseguibili e di `plansDirectory` inesistente).

## Routing e prerequisiti

- Planner selezionato: simple-delivery-plan-maker
- Motivo: scope ben delimitato, interventi chirurgici su file esistenti, nessun cambio architetturale.

Owner implementativi:
- `infrastructure-orchestrator`: `settings.json`, hook, verifier, `.gitignore`.
- `technical-text-developer`: frontmatter agent, README e docs.

## Assunzioni adottate

- Claude Code passa l'input agli hook come JSON su stdin: i `param()` precedenti erano sempre vuoti, quindi i due hook erano no-op.
- Su PreToolUse solo `exit 2` blocca la tool call; `exit 1` è errore non bloccante.
- Per un hook a livello utente il cwd è il progetto corrente: i path relativi vanno resi assoluti via `%USERPROFILE%\.claude\hooks\...`.
- `plansDirectory` non è una setting riconosciuta da Claude Code: la persistenza in `plans/` è prompt-contract, non hook-or-settings.
- Il `file_path` del tool Write è sempre assoluto: la validazione piani può eliminare il parsing regex dei path.
- I piani storici sotto `plans/` sono antecedenti al contratto attuale e restano invariati per scelta utente.

## Step numerati

1. Obiettivo: rendere gli agent in formato subagent Claude Code valido.
   File o aree coinvolte: tutti i `.md` in `agents/` (3 primary + 19 sotto `agents/internal/`).
   Definition of Done: ogni file ha `name:` come prima chiave del frontmatter, valore uguale al filename senza estensione.

2. Obiettivo: far funzionare davvero gli hook.
   File o aree coinvolte: `hooks/block-git-mutation.ps1`, `hooks/validate-plan-write.ps1`.
   Definition of Done: entrambi leggono il payload JSON da stdin; block-git applica l'allowlist read-only a `tool_input.command` per Bash e PowerShell ed esce `2` sui mutation; validate-plan valida `tool_input.file_path` (solo `.md` dentro `plans/`) ed esce `2` sulle non conformità mantenendo i check di naming, prima riga `Ultima versione:` e gate section.

3. Obiettivo: correggere il wiring e le permission in `settings.json`.
   File o aree coinvolte: `settings.json`.
   Definition of Done: comandi hook con path assoluti `%USERPROFILE%\.claude\hooks\...`; rimossa la chiave `plansDirectory`; aggiunte le deny `PowerShell(git ...)` speculari a quelle `Bash`; JSON valido.

4. Obiettivo: rimuovere i launcher non eseguibili e i loro riferimenti.
   File o aree coinvolte: `scripts/launch-*.ps1`, `scripts/verify-runtime-wiring.ps1`, `README.md`, `docs/mapping-table.md`, `docs/preservation-matrix.md`, `docs/agent-inventory.md`, `rules/claude-package-authoring.md`.
   Definition of Done: i tre launcher sono eliminati; il verifier non li richiede più e non asserisce più `plansDirectory`; nessun file attivo del package menziona "launcher" o "plansDirectory" come meccanismo runtime.

5. Obiettivo: blindare il formato agent e ignorare gli artefatti runtime.
   File o aree coinvolte: `scripts/verify-runtime-wiring.ps1`, `.gitignore`.
   Definition of Done: il verifier controlla che ogni agent abbia `name:` coerente col filename; `.gitignore` ignora gli artefatti runtime di Claude Code (`history.jsonl`, `projects/`, `todos/`, `shell-snapshots/`, `statsig/`, `.credentials.json`, `settings.local.json`).

## Rischi e dipendenze

- Inserimento bulk del campo `name:`: rischio di alterare l'encoding dei file; mitigato scrivendo in UTF-8 senza BOM e preservando il line ending originale.
- L'espansione di `%USERPROFILE%` dipende dalla shell con cui Claude Code esegue il comando hook; va verificata su sessione reale.
- Hiddenness e visibilità di sole tre surface restano `degraded`: senza launcher l'unica garanzia residua è operator discipline, già dichiarata nella preservation matrix.
- Verifica end-to-end del blocco git e della discovery agent richiede una sessione Claude reale con questa `~/.claude`.

## Note del devil's advocate

- Non spacciare i fix documentali per enforcement: la persistenza piani resta prompt-contract, non una garanzia di settings.
- Rimuovere i launcher non riduce la sicurezza: non erano eseguibili, quindi non fornivano alcuno scoping reale.
- Verificare i path assoluti degli hook su sessione reale prima di considerare chiuso il finding sul wiring.
- Non toccare i piani storici: cambiarli per conformità sarebbe riscrittura retroattiva non richiesta.
