Ultima versione: 6 giugno 2026 16:15

### Stato Ask Question e gate
- Stato gate: `gate-closed`
- Motivo del blocco: `non-applicabile` (la richiesta esprime intent univoco; il solo punto di design ambiguo, ossia se la nuova selezione interattiva sia un gate bloccante o un passo non bloccante, e stato risolto con un'assunzione esplicita e verificabile invece di aprire un gate)
- Owner della domanda verso l'utente finale: `non-applicabile`
- Canale usato: `non-applicabile`
- Stato di degradazione: `non-applicabile` (nessuna domanda bloccante e stata posta; `AskUserQuestion` ed `ExitPlanMode` non risultano esposti in questo runtime, ma non e stato necessario degradare perche nessun gate verso l'utente e stato aperto)
- Motivo del fallback: `non-applicabile`
- Condizione di sblocco del gate: `non-applicabile`
- Relay ricevuto da un planner hidden: nessuno. `simple-delivery-plan-maker` ha prodotto un piano operativo senza `relay-required`; ha emesso `assunzione-adottata` sul carattere bloccante della nuova selezione.

### File piano salvato
- `C:\Users\Supaiku\.claude\plans\1780762636_pr-reviewer-finding-selection.md`

### Contesto e obiettivo
Modificare il contratto/prompt di `pr-reviewer` (`agents/pr-reviewer.md`) affinche, dopo che tutti i finding della review sono stati raccolti, ordinati per severita e sintetizzati, l'agent chieda interattivamente all'utente finale quali finding intende effettivamente affrontare, prima di concludere la review. La selezione interattiva passa per `AskUserQuestion` quando disponibile, con fallback testuale esplicito quando il tool non e disponibile o e disabilitato.

Il task e text-behavior-only su un file agente primary e cambia la semantica Ask Question del ramo review: aggiunge una nuova interazione strutturata verso l'utente finale e una nuova classe di output (i finding selezionati). Owner implementativo: `technical-text-developer`, perche la modifica e gia specificata nel cosa e nel come e cambia gate, interazione e output shape di un agent file repository-level.

### Retrocompatibilita
Approccio puro, con retrocompatibilita minima e non distruttiva. Decisione assunta in assenza di indicazione esplicita dell'utente (assunzione dichiarata e verificabile, vedi sezione Assunzioni adottate):
- Si preserva tutto il contratto esistente di `pr-reviewer`: preflight voice-aware, presentazione dei finding prima del riepilogo, ordinamento per severita, ownership di `AskUserQuestion` ai soli primary, relay-only dei reviewer specialisti, run indipendente del `review-devils-advocate`.
- Si aggiunge una nuova fase terminale (selezione finding) senza alterare le fasi precedenti.
- Non e un breaking change degli output esistenti: le sezioni attuali restano; se ne aggiunge una nuova. I consumatori che ignorano la nuova sezione continuano a funzionare.

### Strategia generale
La modifica e localizzata in tre artefatti accoppiati, da aggiornare nello stesso cambiamento perche la semantica Ask Question cambia:
1. `agents/pr-reviewer.md`: il file agente primary, unica fonte runtime del comportamento.
2. `docs/validation-corpus.md`: nuovo scenario comportamentale che esercita la selezione interattiva dei finding e il suo fallback.
3. `docs/preservation-matrix.md`: nuova riga di invariante per la fase di selezione finding, marcata `prompt-contract`, coerente con l'ownership Ask Question esistente.

Principi vincolanti:
- La selezione finding e una interazione del primary verso l'utente finale: resta dentro l'ownership Ask Question dei soli primary, non viene delegata ai reviewer specialisti ne al devil's advocate.
- La nuova fase e posizionata dopo la raccolta/ordinamento/sintesi dei finding e dopo il passaggio del `review-devils-advocate`, cosi che l'utente selezioni su un set gia stressato e calibrato.
- La selezione e modellata come gate bloccante minimo: la review non si conclude finche l'utente non ha indicato i finding da affrontare, oppure finche non viene dichiarato un default temporaneo esplicito se l'utente non risponde.
- Onesta runtime: `AskUserQuestion` puo non essere disponibile; in tal caso si degrada a `testuale-esplicito` con `fallback-testuale` dichiarato, senza cambiare la proprieta della domanda.
- Coerenza lessicale: la fase usa il vocabolario di stato esistente (`gate-open`, `gate-closed`, `fallback-testuale`, `non-applicabile`) gia rappresentato nell'Output Contract di `pr-reviewer`.

### Routing e prerequisiti
- Planner operativo selezionato: `simple-delivery-plan-maker`.
- Motivo: modifica piccola, lineare, su una sola area (il file `pr-reviewer.md`) piu i due artefatti di validazione obbligatoriamente accoppiati per il contratto behavioral-text-surfaces. Resta interamente dentro l'architettura esistente; nessun trade-off strutturale, nessun redesign del ramo review.
- Owner implementativo: `technical-text-developer` (task text-behavior-only gia specificato, repository-level, che cambia gate/interazione/output shape).
- Prerequisiti: sufficienti per pianificare ed eseguire. Nessun chiarimento bloccante pendente.
- Sequenza vincolante: prima `agents/pr-reviewer.md` (fonte runtime), poi lo scenario in `docs/validation-corpus.md`, infine la riga in `docs/preservation-matrix.md`. I tre cambiamenti restano nello stesso changeset.

### Assunzioni adottate
- `assunzione-adottata`: la nuova selezione interattiva e un gate bloccante minimo. La review non si chiude finche l'utente non ha selezionato i finding da affrontare; in assenza di risposta si applica un default temporaneo esplicito (es. nessun finding marcato come da affrontare, oppure tutti i finding di severita critica/alta come default proposto) dichiarato nell'output. Verificabile dallo scenario di validazione.
- `assunzione-adottata`: la fase di selezione e posizionata dopo il passaggio del `review-devils-advocate`, cosi che l'utente scelga su un set gia stressato. Verificabile nella sezione `Process` aggiornata.
- `assunzione-adottata`: la selezione non muta i finding ne li implementa; produce solo un partizionamento "da affrontare" / "non in scope ora", coerente con il permission mode `read-only` di `pr-reviewer`. L'eventuale implementazione resta fuori scope e passa al ramo implementation.
- `assunzione-adottata`: retrocompatibilita non distruttiva (vedi sezione Retrocompatibilita), scelta come default sicuro in assenza di indicazione esplicita.

### Step numerati
1. Obiettivo: aggiungere a `pr-reviewer` la regola e il passo di processo per la selezione interattiva dei finding.
File o aree coinvolte: `agents/pr-reviewer.md`, sezioni `Mandatory Rules` e `Process`.
Definition of Done:
- In `Mandatory Rules` e dichiarato che, dopo aver raccolto, ordinato e sintetizzato tutti i finding e dopo il passaggio del `review-devils-advocate`, `pr-reviewer` chiede all'utente finale quali finding intende affrontare, usando `AskUserQuestion` quando disponibile e fallback testuale esplicito altrimenti, con un solo retry su risposta ambigua e default temporaneo dichiarato in assenza di risposta.
- E ribadito che la selezione resta ownership del primary e non viene delegata ai reviewer specialisti.
- In `Process` e aggiunto un passo terminale (dopo l'attuale passo 6 sul devil's advocate e prima della restituzione finale) che esegue la selezione interattiva e ne registra l'esito.

2. Obiettivo: rappresentare l'esito della selezione nell'Output Contract di `pr-reviewer`.
File o aree coinvolte: `agents/pr-reviewer.md`, sezione `Output Contract`.
Definition of Done:
- E aggiunta una sezione di output `### Finding selezionati dall'utente` che partiziona i finding in "da affrontare" e "non in scope ora", e cita il default temporaneo quando l'utente non ha risposto.
- La sezione `Stato Ask Question e gate` esistente copre anche questa interazione: se la selezione e in attesa, `gate-open` con motivo, owner, canale (`Ask Question` o `testuale-esplicito`), stato fallback e condizione di sblocco; altrimenti `gate-closed` con `non-applicabile` dove pertinente.
- Nessuna sezione esistente viene rimossa (retrocompatibilita non distruttiva).

3. Obiettivo: coprire la nuova semantica con uno scenario nel validation corpus.
File o aree coinvolte: `docs/validation-corpus.md`, sezione `Behavioral Scenarios`.
Definition of Done:
- Esiste un nuovo scenario (numerato 13) con: primary agent `pr-reviewer`; seed = review con finding raccolti e ordinati; atteso = dopo il devil's advocate, l'agent presenta i finding e chiede interattivamente quali affrontare via `AskUserQuestion` quando disponibile o `fallback-testuale` esplicito altrimenti, con un solo retry su risposta ambigua e default temporaneo dichiarato se l'utente non risponde; l'output partiziona i finding selezionati.
- Lo scenario fallisce se la selezione e delegata a un reviewer hidden o se manca la rappresentazione del fallback.

4. Obiettivo: registrare l'invariante nella preservation matrix.
File o aree coinvolte: `docs/preservation-matrix.md`.
Definition of Done:
- E aggiunta una riga: invariante "Selezione interattiva dei finding da parte di `pr-reviewer` dopo la sintesi"; stato `preserved`; enforcement `prompt-contract`; severita coerente (`alta`); evidenza prevista `agents/pr-reviewer.md`, validation corpus scenario 13; owner validazione `technical-text-developer`; nota che lega la selezione all'ownership Ask Question dei soli primary e al permission mode read-only.
- La riga e coerente con le righe Ask Question esistenti e non introduce una seconda fonte di verita concorrente con i file di package.

### Rischi e dipendenze
- Rischio di prompt proliferation: la nuova domanda non deve diventare un secondo gate che si apre a ogni review banale. Mitigazione: il passo e terminale, singolo, con un solo retry e default temporaneo dichiarato; non introduce domande intermedie.
- Rischio di ownership drift: la selezione potrebbe essere erroneamente delegata a un reviewer specialista o al devil's advocate. Mitigazione: regola esplicita che la mantiene sul primary; scenario di validazione che fallisce in caso di delega.
- Rischio di scope creep verso l'implementazione: la selezione non deve far implementare i finding a `pr-reviewer` (read-only). Mitigazione: assunzione esplicita che l'output e solo un partizionamento; l'eventuale fix passa al ramo implementation.
- Rischio di drift documentale: aggiornare solo l'agent file senza i due artefatti di validazione lascerebbe la semantica Ask Question incoerente. Mitigazione: i tre cambiamenti restano nello stesso changeset (regola behavioral-text-surfaces e claude-package-authoring).
- Dipendenza runtime: `AskUserQuestion` ed `ExitPlanMode` non risultano esposti in questo runtime di pianificazione. Per `pr-reviewer` a runtime la disponibilita va verificata; il prompt deve restare onesto e degradare a `testuale-esplicito` con fallback dichiarato, senza cambiare la proprieta della domanda.
- Onesta di enforcement: l'invariante e `prompt-contract`, non runtime-enforced. La preservation matrix deve dichiararlo come tale, senza implicare enforcement forte via settings o hook.

### Note del devil's advocate
- Il punto piu insidioso non e aggiungere la domanda, ma evitare che diventi un gate ridondante: se la review e gia ordinata per severita, la selezione deve aggiungere valore (cosa l'utente vuole davvero affrontare ora), non ripetere l'ordinamento. La regola deve posizionarla come ultima fase decisionale, non come ennesima domanda.
- Verificare che la selezione operi su un set gia passato dal `review-devils-advocate`: chiedere all'utente di scegliere prima della calibrazione di severita produrrebbe scelte su priorita non ancora stressate.
- Il carattere bloccante e un'assunzione, non un dato della richiesta: e la decisione di design piu impattante. Va resa esplicita nel prompt e verificabile nello scenario, cosi che un eventuale cambio di intent dell'utente sia un singolo edit localizzato e non una riscrittura del contratto.
- Attenzione al confine read-only: se l'output suggerisce che `pr-reviewer` "affronta" i finding selezionati, si rischia di implicare un'azione fuori dal permission mode. Il wording deve dire che l'agent registra la selezione e demanda l'esecuzione al ramo implementation.
- La nuova sezione di output non deve degenerare in una "Domande aperte" mascherata: deve esprimere una partizione verificabile (da affrontare / non in scope ora) piu il default temporaneo, coerente con la disciplina contro gli output ambigui.
