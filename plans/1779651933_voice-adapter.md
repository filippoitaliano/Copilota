Ultima versione: 24 maggio 2026 19:45

### Contesto e obiettivo

Introdurre un adapter concettuale di ingresso, applicato ogni volta che l'utente invoca un primary agent, per gestire in modo retrocompatibile i messaggi provenienti da dettatura o assimilabili a una trascrizione vocale. L'adapter deve fare solo una normalizzazione minima del testo, fermarsi subito e chiedere conferma all'utente prima di inoltrare il contenuto al primary agent. Poiche il repository e agent-centrico e non espone un hook tecnico unico pre-agent, il piano deve essere realizzabile qui come contratto comune documentato in [seed_plan.md](seed_plan.md) e replicato nei quattro primary agent visibili nel picker.

### Retrocompatibilita

- `Richiesta`
- Nessun breaking change intenzionale sul flusso testuale esistente.
- La conferma aggiuntiva e ammessa solo quando la sorgente e `voice` certa oppure quando l'utente entra volontariamente in una modalita esplicita di pulizia trascrizione.
- In stato `unknown` il default deve restare conservativo per non introdurre attrito regressivo sui prompt testuali normali.

### Strategia generale

Trattare l'adapter non come nuovo subagent, ma come contratto di preflight condiviso dai primary agent. La policy canonica vive in [seed_plan.md](seed_plan.md) e in [README.md](README.md); l'enforcement vive nei quattro file agent responsabili: [agents/plan-maker.agent.md](agents/plan-maker.agent.md), [agents/implementation-orchestrator.agent.md](agents/implementation-orchestrator.agent.md), [agents/test-orchestrator.agent.md](agents/test-orchestrator.agent.md) e [agents/pr-reviewer.agent.md](agents/pr-reviewer.agent.md).

La detection deve usare tre stati, non due:

- `voice`: metadata runtime affidabili oppure opt-in esplicito dell'utente.
- `text`: sorgente certamente testuale.
- `unknown`: nessun segnale affidabile.

La normalizzazione deve essere strettamente limitata a correzioni meccaniche di leggibilita, con span protetti che non vanno riscritti: codice, path, stack trace, comandi, flag CLI, numeri, versioni, nomi di agent e termini tecnici. In assenza di segnale affidabile, il sistema non deve fingersi sicuro: il fallback primario e pass-through, non riscrittura automatica.

### Routing e prerequisiti

- Planner selezionato: `architectural-delivery-plan-maker`.
- Motivo: il cambiamento modifica il contratto di ingresso comune dei quattro primary agent, la semantica del primo turno e la dipendenza da capability del runtime; non e confinato a un singolo file o a una feature lineare.
- Prerequisito tecnico principale: verificare se il runtime espone metadata affidabili sull'origine voice/text. Il repository da solo non lo garantisce.
- Prerequisito architetturale principale: chiarire che il perimetro coperto e solo `user -> primary agent`, non i passaggi tra subagent, per evitare doppie normalizzazioni o doppie conferme.
- Soglia minima per procedere all'implementazione: definizione esplicita dei tre stati `voice/text/unknown`, del fallback in `unknown` e del contract adapter -> primary agent.

### Step numerati

1. Obiettivo
   Formalizzare il nuovo contratto di ingresso voice-aware a livello di sistema.
   File o aree coinvolte
   `seed_plan.md`, `README.md`
   Definition of Done
   La documentazione definisce in modo esplicito l'esistenza di un preflight comune ai primary agent, chiarisce che non si tratta di un nuovo subagent e delimita il perimetro al solo ingresso utente verso i quattro agent visibili.

2. Obiettivo
   Introdurre una capability policy esplicita per il riconoscimento della sorgente del messaggio.
   File o aree coinvolte
   `seed_plan.md`, `README.md`
   Definition of Done
   Il sistema dichiara i tre stati `voice`, `text`, `unknown`; specifica che il riconoscimento affidabile dipende da metadata del runtime non garantiti; documenta che in assenza di tale metadata il fallback e conservativo e non introduce conferme non necessarie.

3. Obiettivo
   Definire il contract minimo tra adapter e primary agent.
   File o aree coinvolte
   `seed_plan.md`, `agents/plan-maker.agent.md`, `agents/implementation-orchestrator.agent.md`, `agents/test-orchestrator.agent.md`, `agents/pr-reviewer.agent.md`
   Definition of Done
   Ogni primary agent riceve e rispetta gli stessi campi concettuali: testo originale, eventuale testo proposto, testo confermato finale, stato sorgente, indicazione se e stata applicata normalizzazione, stato della conferma. E vietato il reprocessing silenzioso dello stesso contenuto dopo la conferma.

4. Obiettivo
   Definire una allowlist rigorosa di normalizzazione minima e gli span intoccabili.
   File o aree coinvolte
   `seed_plan.md`, `README.md`, `agents/plan-maker.agent.md`, `agents/implementation-orchestrator.agent.md`, `agents/test-orchestrator.agent.md`, `agents/pr-reviewer.agent.md`
   Definition of Done
   La policy distingue chiaramente tra trasformazioni consentite e vietate. Sono consentiti solo fix meccanici di spaziatura, punteggiatura basilare e casing leggero. Restano invariati codice, path, log, stack trace, comandi, flag, numeri, versioni, nomi propri e termini tecnici di dominio.

5. Obiettivo
   Inserire nei quattro primary agent una fase zero obbligatoria, rapida e a basso ragionamento.
   File o aree coinvolte
   `agents/plan-maker.agent.md`, `agents/implementation-orchestrator.agent.md`, `agents/test-orchestrator.agent.md`, `agents/pr-reviewer.agent.md`
   Definition of Done
   Tutti i primary agent applicano lo stesso flusso iniziale: capability check, eventuale proposta di testo pulito, richiesta di conferma, stop. Prima della conferma non partono pianificazione, delega a subagent, review estesa o test strategy. In stato `text` certo o `unknown` non confermato esplicitamente, il flusso normale resta invariato.

6. Obiettivo
   Definire la state machine della conferma e la regola anti-doppia-conferma.
   File o aree coinvolte
   `seed_plan.md`, `agents/plan-maker.agent.md`, `agents/implementation-orchestrator.agent.md`, `agents/test-orchestrator.agent.md`, `agents/pr-reviewer.agent.md`
   Definition of Done
   Esistono stati espliciti almeno per `idle`, `proposed`, `confirmed`, `edited-by-user`, `skipped`, `expired`, `aborted`. Il repository chiarisce cosa accade se l'utente modifica il testo, non risponde, invia un nuovo prompt o cambia intento. E vietata una seconda conferma equivalente sullo stesso testo da parte del primary agent.

7. Obiettivo
   Allineare il `plan-maker` al nuovo preflight senza rompere il routing esistente.
   File o aree coinvolte
   `agents/plan-maker.agent.md`, `seed_plan.md`
   Definition of Done
   Nel `plan-maker` il ramo voice-aware precede la scelta del planner operativo. Il routing verso `bugfix`, `simple`, `complex`, `architectural`, `exploration` o `technical-proof-of-concept` avviene solo dopo conferma del testo normalizzato oppure in pass-through quando la sorgente non richiede il gate di conferma.

8. Obiettivo
   Aggiornare la documentazione d'uso con criteri di accettazione e fallback operativo.
   File o aree coinvolte
   `README.md`, `seed_plan.md`
   Definition of Done
   La documentazione rende verificabili i criteri minimi: nessuna conferma aggiuntiva su `text` certo; nessuna riscrittura automatica in `unknown`; al massimo una conferma in `voice` certo; nessun inoltro silenzioso se la conferma manca; la versione editata dall'utente diventa l'unica sorgente autorevole inoltrata.

9. Obiettivo
   Eseguire una revisione finale di coerenza contrattuale tra sistema e primary agent.
   File o aree coinvolte
   `README.md`, `seed_plan.md`, `agents/plan-maker.agent.md`, `agents/implementation-orchestrator.agent.md`, `agents/test-orchestrator.agent.md`, `agents/pr-reviewer.agent.md`
   Definition of Done
   Terminologia, trigger, fallback, limiti di normalizzazione, regole sugli span protetti e semantica della conferma sono uniformi. Non restano istruzioni che facciano partire analisi profonde sul primo turno quando e attivo il ramo voice-aware.

### Rischi e dipendenze

- Dipendenza critica: il runtime potrebbe non esporre metadata affidabili sulla sorgente voice/text. Il piano deve restare valido anche senza questa capability.
- Rischio architetturale: nel repository non esiste oggi un hook unico pre-agent, quindi la centralizzazione assoluta potrebbe non essere implementabile qui senza supporto esterno al runtime.
- Rischio di falsa retrocompatibilita: anche una sola conferma in piu modifica la UX; per questo la conferma deve scattare solo in `voice` certo o opt-in esplicito.
- Rischio di falsi positivi: prompt testuali colloquiali scambiati per dettatura e bloccati inutilmente.
- Rischio di falsi negativi: trascrizioni vocali non rilevate e inoltrate sporche al primary agent.
- Rischio di perdita di significato: una normalizzazione troppo aggressiva puo alterare negazioni, termini tecnici o segmenti semi-strutturati.
- Rischio operativo: senza uno stato esplicito della conferma, i turni successivi possono risultare ambigui o fuori ordine.
- Dipendenza di prodotto: va deciso se esporre un opt-in esplicito dell'utente per la modalita dettatura come fallback ufficiale quando il runtime non aiuta.

### Note del devil's advocate

- Non assumere come disponibile ne un segnale voice/text affidabile ne un punto unico di intercettazione globale: entrambi vanno trattati come capability da verificare, non come fatto.
- Separare nettamente ingressi utente e handoff tra agent: l'adapter non deve rieseguire conferme sui passaggi interni.
- Rendere esplicito che `unknown` non puo comportarsi come `voice` per default se si vuole mantenere la retrocompatibilita.
- Definire una lista chiusa di trasformazioni consentite e una lista chiusa di segmenti protetti; altrimenti la promessa di "normalizzazione minima" resta non testabile.
- Aggiungere una regola chiara su cosa accade se l'utente non conferma, modifica il testo o invia un nuovo messaggio prima della conferma, per evitare stati pendenti opachi.
- Inserire gia nel piano una strategia di rollback semplice: se il runtime non fornisce un segnale affidabile e l'opt-in esplicito non basta, il comportamento deve degradare a pass-through senza introdurre riscritture implicite.