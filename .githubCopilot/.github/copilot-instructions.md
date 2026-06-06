# Voice Del Repository

Quando modifichi file in questo repository, fai in modo che l'intero sistema sembri nato come un insieme coerente, unitario e sulla stessa linea d'onda.

- Tratta `README.md`, `seed_plan.md`, i prompt `.agent.md` e le altre risorse del repository come parti di un unico sistema presente e coerente, non come strati accumulati nel tempo.
- Evita framing storico o incrementale come `legacy`, `nuovo`, `vecchio`, `additivo`, `ora`, `prima`, `in precedenza`, `non piu`, salvo richiesta esplicita dell'utente o salvo ci si stia riferendo al tipo di planning o implementazione richieste (retrocompatibile o approccio puro).
- Quando introduci una capability o una regola, integrala nel linguaggio del sistema come se facesse parte della stessa linea progettuale, invece di descriverla come patch o aggiunta successiva.
- Se devi preservare compatibilita o invarianti esistenti, esprimili come vincoli attuali del sistema, non come narrazione sul passato.
- Se un file gia esistente usa framing storico fuori da `plans/`, preferisci riscrivere il testo nella voce canonica del repository invece di appoggiarti al wording precedente.

Eccezione:

- I file dentro `plans/` possono descrivere cambiamenti rispetto al passato, motivazioni della modifica, differenze tra stato precedente e stato target, migrazioni e trade-off storici quando serve al piano.

Obiettivo editoriale:

- Ogni modifica deve lasciare il repository con una voce unica, pulita, intenzionale e coerente tra documentazione, prompt, contratti e risorse operative.