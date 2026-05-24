Ultima versione: 24 maggio 2026 21:52

### Contesto e obiettivo
L'obiettivo e aggiornare il piano Ask Question in modo che chiuda davvero tutti i finding emersi dalla verifica statica, non solo quelli del gruppo planning. La policy deve diventare coerente tra fonte canonica, prompt dei tre primary agent, tutti i planner nascosti, tutti i developer hidden, tutti i reviewer specialisti, i due devil's advocate non-planning e la documentazione utente, eliminando i mismatch tra contratto promesso e prompt realmente allineati.

La richiesta resta in approccio puro: il nuovo comportamento non deve preservare le vecchie aree grigie in cui i subagent potevano lasciare domande implicite, output ambigui o copertura documentale non supportata dai prompt. La policy deve rimanere onesta rispetto al runtime: Ask Question puo essere disponibile, non disponibile o disabilitato a seconda di agent e sessione, ma questa variabilita non deve mai cambiare la proprieta della domanda verso l'utente finale.

### Retrocompatibilita
Non richiesta.

Breaking change attesi:
- Tutti i subagent hidden coperti dal piano diventano esplicitamente `relay-only` verso il coordinatore per i chiarimenti bloccanti.
- I tre agent principali devono rappresentare anche il path bloccato o `gate-open`, non solo il path di successo.
- Gli output specialistici che oggi possono degenerare in domande implicite, come sezioni di tipo `Domande aperte`, devono essere sostituiti da categorie non ambigue come assunzioni adottate oppure rilanci bloccanti al coordinatore.
- `README.md` non potra piu descrivere un perimetro di copertura piu ampio o piu stretto di quello realmente implementato nei prompt.
- La rappresentazione repository-wide di Ask Question non potra essere affidata a inferenze sui tool esposti nei frontmatter, ma dovra passare da contratto canonico, ruoli statici e marker coerenti nei prompt.

### Strategia generale
La strategia corretta e separare nettamente due contratti, mantenendo una sola fonte canonica in `seed_plan.md`.

- Contratto completo dei primary agent: solo `plan-maker`, `implementation-orchestrator` e `pr-reviewer` possono interrogare l'utente finale; se Ask Question e disponibile lo usano, altrimenti dichiarano fallback testuale esplicito e si fermano sul gate bloccante.
- Sottocontratto minimo dei subagent hidden: nessuna domanda diretta all'utente finale, rilancio strutturato obbligatorio per i dubbi bloccanti, assunzione esplicita per i dubbi non bloccanti.
- Rappresentazione auditable su due livelli: statica nei documenti e nei prompt tramite matrice di ruolo e marker uniformi; runtime negli output dei primary agent quando esistono relay, fallback o blocchi aperti.
- `README.md` deve diventare una sintesi descrittiva del perimetro davvero coperto e rimandare a `seed_plan.md` per gli aspetti normativi dettagliati, senza trasformarsi in una seconda fonte regolatoria.
- I criteri di accettazione devono bocciare non solo l'assenza di Ask Question nei primary, ma anche i casi piu insidiosi: relay non producibile dai subordinati, mismatch documentale, stato bloccato non rappresentato, sezioni specialistiche che funzionano come domande implicite.

### Routing e prerequisiti
- Planner selezionato: `complex-delivery-plan-maker`.
- Motivo: il cambiamento attraversa l'intero kit multi-agent ma resta dentro l'architettura attuale; richiede un riallineamento multi-file e multi-ruolo, non una migrazione strutturale del modello.
- Prerequisiti minimi: sufficienti per pianificare. I finding sono noti, l'approccio puro e gia definito nel piano corrente e il perimetro da riallineare e identificabile senza ulteriori chiarimenti bloccanti.
- Nota operativa: la revisione deve distinguere sempre tra rappresentazione statica della policy e disponibilita runtime della capability. I tool nel frontmatter non sono fonte di verita per decidere la proprieta della domanda.
- Sequenza vincolante: prima contratto canonico in `seed_plan.md`, poi prompt dei primary agent, poi planner, developer e reviewer specialisti, poi `README.md`, infine checklist e scenari di verifica.

### Step numerati
1. Obiettivo: ridefinire in `seed_plan.md` il contratto canonico Ask Question e la matrice repository-wide dei ruoli.
File o aree coinvolte: `seed_plan.md`.
Definition of Done: esiste una matrice esplicita che classifica almeno `primary-direct` e `hidden-relay-only`; copre primary agent, planner, developer hidden, reviewer specialisti e i due devil's advocate non-planning; vieta che la capability runtime ridefinisca la proprieta della domanda; formalizza payload minimo di relay, ordine `coordinatore -> altro subagent -> utente finale`, vocabolario minimo di stato del gate e distinzione tra rappresentazione statica e runtime.

2. Obiettivo: fissare una strategia auditable e uniforme sulla rappresentazione repository-wide di Ask Question.
File o aree coinvolte: `seed_plan.md`, frontmatter e sezioni operative di `agents/plan-maker.agent.md`, `agents/implementation-orchestrator.agent.md`, `agents/pr-reviewer.agent.md`, piu marker coerenti nei prompt hidden.
Definition of Done: il piano decide in modo netto che i tool arrays non sono usati come proxy della disponibilita di Ask Question; la rappresentazione statica del repository passa da ruoli canonici e marker di prompt coerenti; i primary agent dichiarano che la disponibilita va verificata a runtime, mentre tutti gli hidden agent dichiarano che restano `relay-only` anche se una capability teorica fosse esposta.

3. Obiettivo: allineare i tre primary agent al contratto completo e rendere esplicito il path bloccato nell'output.
File o aree coinvolte: `agents/plan-maker.agent.md`, `agents/implementation-orchestrator.agent.md`, `agents/pr-reviewer.agent.md`.
Definition of Done: nelle sezioni `Voice-Aware Preflight`, `Mandatory Rules`, `Process` e `Output Format` dei tre primary agent sono esplicitati Ask Question quando disponibile, fallback dichiarato quando non disponibile o disabilitato, massimo un retry su risposta ambigua, blocco su mancata risposta e una rappresentazione uniforme di `gate-open`, motivo del blocco, owner della domanda, canale usato, motivo del fallback e condizione di sblocco.

4. Obiettivo: completare il perimetro dei planner hidden mantenendo coerente il relay al coordinatore e rendendo visibile il path `relay-required`.
File o aree coinvolte: `agents/bugfix-plan-maker.agent.md`, `agents/simple-delivery-plan-maker.agent.md`, `agents/complex-delivery-plan-maker.agent.md`, `agents/architectural-delivery-plan-maker.agent.md`, `agents/exploration-plan-maker.agent.md`, `agents/technical-proof-of-concept-plan-maker.agent.md`, `agents/planning-devils-advocate.agent.md`.
Definition of Done: ogni planner dichiara in modo esplicito il divieto di domanda diretta all'utente finale, include un payload strutturato con motivo del chiarimento, domanda proposta, impatto e default temporaneo, e rappresenta nel proprio output la distinzione tra esito normale, assunzione non bloccante e `relay-required`, invece di lasciare il comportamento solo nel testo descrittivo.

5. Obiettivo: estendere il sottocontratto `hidden-relay-only` a tutti i developer hidden, cosi che `implementation-orchestrator` richieda un contratto che i subordinati possono davvero produrre.
File o aree coinvolte: `agents/react-typescript-frontend-developer.agent.md`, `agents/dotnet-csharp-backend-developer.agent.md`, `agents/infrastructure-orchestrator.agent.md`, `agents/rest-developer.agent.md`, `agents/development-devils-advocate.agent.md`.
Definition of Done: ogni developer hidden e il `development-devils-advocate` dichiarano in `Constraints` e `Output Format` che non interrogano direttamente l'utente finale, che usano assunzioni esplicite per i dubbi non bloccanti e che per i dubbi bloccanti producono il relay minimo al coordinatore; nessun file del gruppo implementazione resta fuori dal perimetro Ask Question aggiornato.

6. Obiettivo: estendere lo stesso sottocontratto ai reviewer specialisti e rimuovere gli output che possono funzionare come domande implicite.
File o aree coinvolte: `agents/product-manager.agent.md`, `agents/tech-lead.agent.md`, `agents/developer-domain-expert.agent.md`, `agents/coding-standards-reviewer.agent.md`, `agents/logical-implementation-reviewer.agent.md`, `agents/review-devils-advocate.agent.md`, piu i corrispondenti blocchi canonici in `seed_plan.md`.
Definition of Done: ogni reviewer specialista e il `review-devils-advocate` dichiarano il divieto di domanda diretta all'utente, il relay strutturato obbligatorio per i dubbi bloccanti e l'uso di assunzioni per i dubbi non bloccanti; le sezioni di output ambigue come `Domande aperte` vengono sostituite con categorie verificabili come assunzioni adottate, rilanci al coordinatore o gap di evidenza.

7. Obiettivo: riallineare `README.md` al perimetro realmente coperto e togliere ogni falsa impressione di copertura totale o di seconda fonte normativa.
File o aree coinvolte: `README.md`, con rimandi coerenti a `seed_plan.md`.
Definition of Done: `README.md` descrive esattamente il perimetro aggiornato, includendo planner, developer hidden, reviewer specialisti e i due devil's advocate non-planning come `hidden relay-only`; non promette piu coperture non implementate nei prompt; sintetizza ownership, fallback e principi generali ma rimanda a `seed_plan.md` per stati, retry, blocchi e dettaglio normativo.

8. Obiettivo: rafforzare acceptance criteria e scenari di verifica in modo che tutti i finding attuali emergano come failure esplicite.
File o aree coinvolte: `seed_plan.md`, `README.md` e tutti i prompt toccati dal piano.
Definition of Done: esiste una checklist che fallisce se manca anche uno dei seguenti elementi: relay strutturato in un developer hidden, relay strutturato in un reviewer specialista, coerenza tra `README.md` e prompt sul perimetro coperto, decisione esplicita sulla rappresentazione repository-wide di Ask Question, stato `gate-open` nei primary agent, sostituzione di sezioni specialistiche che fungono da domande implicite; gli scenari minimi includono anche fallback auditabile con motivo dichiarato, hidden agent con capability teorica ma ownership invariata e inventario finale di tutti i file classificati come `primary-direct` oppure `hidden-relay-only`.

### Rischi e dipendenze
- `seed_plan.md` resta la dipendenza a monte: se il contratto canonico non viene aggiornato prima dei prompt, il drift si ripresenta tra gruppi di agent.
- C'e rischio di overcorrezione se si copia l'intera policy dei primary dentro tutti gli hidden agent. Il piano deve estendere solo il sottocontratto minimo `relay-only`, non detection runtime, fallback utente o logica di retry pensata per i coordinatori.
- C'e rischio di falso enforcement se la disponibilita di Ask Question viene inferita dai tool dichiarati nei frontmatter anziche dal runtime. Il piano deve trattare questa inferenza come esplicitamente vietata.
- C'e rischio di regressione documentale se `README.md` viene aggiornato prima che il perimetro prompt sia davvero completato.
- C'e rischio di audit fragile se `gate-open`, `relay-required`, `assunzione` e `fallback` non vengono espressi con lessico coerente tra primary, planner, developer e reviewer.
- C'e rischio di copertura incompleta se il perimetro viene descritto per categorie e non per inventario file esplicito, soprattutto sul gruppo implementazione e sui due devil's advocate non-planning.

### Note del devil's advocate
- Il piano corretto non e estendere indiscriminatamente l'intera policy dei primary a tutti i subagent, ma introdurre un sottocontratto hidden minimo, chiaro e uniforme.
- Gli output contract sono parte del problema: se restano sezioni come `Domande aperte` o formati che non distinguono chiaramente assunzioni e blocchi, i finding restano sostanzialmente aperti anche con regole migliori.
- La rappresentazione auditable va separata in due livelli: statica nei prompt e nella documentazione, runtime negli output dei primary agent quando esistono relay, fallback o blocchi aperti.
- `README.md` deve restare descrittivo. Ogni dettaglio normativo su stati, retry, fallback e ownership deve avere come fonte primaria `seed_plan.md`.
- La verifica finale deve includere sia scenari end-to-end sia controlli testuali mirati sui pattern vietati e richiesti, altrimenti le regressioni torneranno come discrepanze interpretative.