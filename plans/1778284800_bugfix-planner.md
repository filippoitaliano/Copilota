Ultima versione: 9 maggio 2026 00:00

### Contesto e obiettivo

Introdurre nel sistema multi-agent del repository corrente un nuovo subagent nascosto chiamato `bugfix-plan-maker`, dedicato alla pianificazione di bug, stack trace, compile failure e problemi riproducibili. Il nuovo planner deve partire dalla riproduzione del problema quando esistono prerequisiti minimi sufficienti, fare domande mirate quando le informazioni sono incomplete e usare tool avanzati dell'IDE solo se il runtime li espone davvero e le policy lo consentono. Il piano include anche il riallineamento del `plan-maker`, dei planner vicini e della documentazione del kit.

### Retrocompatibilita

- `Non richiesta`
- Breaking change attesi:
- Il `plan-maker` non descrivera piu i bug come semplice caso di triage locale minimo, ma li instradera verso un planner dedicato.
- I planner `simple-delivery-plan-maker` e `complex-delivery-plan-maker` non saranno piu il primo entry point implicito per bug o compile failure.
- La semantica dei prompt orientati ai bug cambiera da "triage rapida" a "riproduzione se possibile, raccolta dati se mancanti, poi piano di fix".
- La documentazione del kit dovra riflettere una nuova tassonomia dei planner e una policy piu esplicita sui tool disponibili.

### Strategia generale

Separare in modo netto il planning delle feature dal planning dei bug. Prima si definisce una matrice di routing minima per evitare sovrapposizioni tra `bugfix-plan-maker` e gli altri planner; poi si aggiorna il `plan-maker` per usare quel routing; infine si introduce il nuovo subagent e si rettificano i file che oggi assorbono implicitamente i bug. La policy sui tool avanzati va formulata in modo prudente: il nuovo planner puo tentare riproduzione con debugger, browser, strumenti VS Code o equivalenti solo quando il runtime li rende disponibili e l'ambiente autorizza l'uso; altrimenti deve fare fallback esplicito a strumenti standard e raccolta dati strutturata.

### Step numerati

1. Obiettivo
   Definire i confini funzionali del nuovo `bugfix-plan-maker` e la matrice decisionale di routing.
   File o aree coinvolte
   `seed_plan.md`, `agents/plan-maker.agent.md`
   Definition of Done
   Esiste una distinzione esplicita tra bug planning, planning feature, escalation architetturale e casi ibridi; sono definiti trigger positivi, trigger negativi, fallback e precedenza rispetto agli altri planner.

2. Obiettivo
   Aggiornare il coordinatore `plan-maker` per delegare in modo deterministico i bug al nuovo planner dedicato.
   File o aree coinvolte
   `agents/plan-maker.agent.md`
   Definition of Done
   Il frontmatter include `bugfix-plan-maker`; missione, mandatory rules, planner selection e process descrivono il nuovo flusso per bug, stack trace, compile failure e problemi riproducibili senza lasciare istruzioni obsolete di triage generica.

3. Obiettivo
   Progettare il nuovo file agent nascosto `bugfix-plan-maker` con un contratto chiaro e confinato.
   File o aree coinvolte
   `agents/bugfix-plan-maker.agent.md`
   Definition of Done
   Il nuovo agent definisce missione, vincoli, approccio e output format coerenti con la modalita planner read-only e con il ruolo di planner specializzato sui bug.

4. Obiettivo
   Formalizzare il protocollo `reproduction-first` con soglia minima di ingresso.
   File o aree coinvolte
   `agents/bugfix-plan-maker.agent.md`, `seed_plan.md`
   Definition of Done
   Il planner tenta la riproduzione solo se ha input minimi sufficienti; in caso contrario passa subito a una raccolta dati strutturata. Sono elencati gli input minimi utili, ad esempio passi per riprodurre, expected vs actual, ambiente, log, stack trace, comando fallito, file o linea coinvolta, prerequisiti e criteri di successo della riproduzione.

5. Obiettivo
   Definire una policy prudente e spiegabile per i tool avanzati IDE.
   File o aree coinvolte
   `agents/bugfix-plan-maker.agent.md`, `seed_plan.md`, eventuali descrizioni frontmatter rilevanti
   Definition of Done
   Il repository documenta che debugger, browser, strumenti VS Code o equivalenti sono utilizzabili solo se supportati dal runtime e autorizzati; in assenza di supporto esiste un fallback esplicito a `read`, `search` e agli altri tool gia previsti dal contratto degli agent. Nessun file promette capacita non garantite.

6. Obiettivo
   Rettificare i planner esistenti che oggi hanno sovrapposizioni con il dominio bug.
   File o aree coinvolte
   `agents/simple-delivery-plan-maker.agent.md`, `agents/complex-delivery-plan-maker.agent.md`, `agents/architectural-delivery-plan-maker.agent.md`
   Definition of Done
   `simple` e `complex` non si presentano piu come primo handler dei bug; `architectural` chiarisce che i bug vengono presi in carico solo come escalation quando il sintomo evidenzia un problema architetturale. Le istruzioni di triage bug residue sono rimosse o riscritte come handoff dal bug planner.

7. Obiettivo
   Allineare la documentazione del kit e il catalogo agent alla nuova tassonomia.
   File o aree coinvolte
   `README.md`, `seed_plan.md`
   Definition of Done
   README e specifica seed descrivono il nuovo `bugfix-plan-maker`, il suo carattere nascosto, il ruolo aggiornato del `plan-maker` e l'esistenza di un canale dedicato per i bug.

8. Obiettivo
   Eseguire un controllo finale di coerenza contrattuale e terminologica.
   File o aree coinvolte
   Tutti i file agent e documentali toccati
   Definition of Done
   Naming, confini, policy dei tool, livello di accesso del subagent nascosto e semantica dei bug sono uniformi in frontmatter, istruzioni testuali e documentazione. Non restano riferimenti al vecchio modello ambiguo di gestione bug.

### Rischi e dipendenze

- Dipendenza critica: il routing del `plan-maker` va deciso solo dopo aver definito chiaramente trigger, esclusioni e fallback del nuovo planner.
- Rischio di doppio instradamento: alcuni input possono sembrare sia bug sia refactor o interventi architetturali; la matrice decisionale deve coprire anche richieste ibride.
- Rischio di over-promising sui tool: se il contratto cita debugger o browser senza vincoli espliciti sul runtime, il comportamento del sistema diventa incoerente.