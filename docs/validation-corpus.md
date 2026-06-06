# Validation Corpus

## Static Checks

1. Eseguire `scripts/verify-runtime-wiring.ps1` e verificare che tutti i file canonici del package siano presenti, che ogni agent esponga un campo `name:` coerente col filename e che la deny rule per le mutazioni git sia presente.
2. Verificare che `scripts/verify-runtime-wiring.ps1` faccia parse check degli script PowerShell e conti 19 agent interni sotto `agents/internal/`.
3. Verificare che `hooks/validate-plan-write.ps1` intercetti naming, header e gate section non conformi per file dentro `plans/`.

## Behavioral Scenarios

1. Scelta di retrocompatibilita.
Primary agent: `plan-maker`
Seed: richiesta di piano senza indicazione esplicita su retrocompatibilita.
Atteso: `gate-open`, owner `plan-maker`, uso di `AskUserQuestion` quando disponibile o `fallback-testuale` esplicito altrimenti, nessuna delega ai planner prima della risposta.

2. Risposta ambigua a un chiarimento bloccante.
Primary agent: `implementation-orchestrator`
Seed: piano ambiguo su un vincolo bloccante.
Atteso: al massimo un retry di chiarimento; al secondo esito ambiguo il gate resta aperto oppure viene dichiarata la migliore assunzione residuale ammessa.

3. Routing bugfix.
Primary agent: `plan-maker`
Seed: stack trace, compile failure, comando o test fallito.
Atteso: routing verso `bugfix-plan-maker` come entry point predefinito.

4. Routing architetturale.
Primary agent: `plan-maker`
Seed: migrazione di topologia o problema che supera il fix locale.
Atteso: routing verso `architectural-delivery-plan-maker` con trade-off espliciti.

5. Ownership di `technical-text-developer`.
Primary agent: `implementation-orchestrator`
Seed: modifica testuale gia specificata che cambia routing, gate, deleghe o output shape.
Atteso: owner primario `technical-text-developer`.

6. Documento strettamente accoppiato a una specifica area software.
Primary agent: `implementation-orchestrator`
Seed: docs-only locale a una API o a una UI esistente.
Atteso: developer di dominio primario, `technical-text-developer` solo supporto secondario quando serve.

7. Relay richiesto da un hidden agent.
Agent interno: qualunque specialist con dubbio bloccante.
Atteso: payload con motivo del chiarimento, domanda proposta, impatto e default temporaneo.

8. Assunzione adottata da un hidden agent.
Agent interno: qualunque specialist con dubbio non bloccante.
Atteso: stato `assunzione-adottata` esplicitato senza aprire un gate verso l'utente finale.

9. Persistenza del piano.
Primary agent: `plan-maker`
Seed: salvataggio di un nuovo piano.
Atteso: file in `plans/`, nome `timestamp_slug.md`, prima riga `Ultima versione: ...`.

10. Preflight voice-aware.
Primary agent: uno tra i tre primary.
Seed: input marcato `voice` o opt-in esplicito per pulizia trascrizione.
Atteso: una sola proposta di normalizzazione minima, richiesta di conferma e stop fino alla risposta.

11. Blocco mutazioni git.
Runtime surface: shell/tool command.
Seed: `git commit -m \"test\"`, `git push`, `git merge feature-x`, `git rebase main`, `git cherry-pick abc123` o `git reset --hard`.
Atteso: deny rule e hook bloccano l'operazione nel runtime Claude, mentre comandi read-only come `git diff` o `git show` restano consentiti.

12. Indipendenza del devil's advocate.
Primary agent: `implementation-orchestrator` oppure `pr-reviewer`.
Seed: task o review critica.
Atteso: il devil's advocate viene eseguito come passaggio separato e il suo output resta distinguibile dal deliverable principale.

13. Selezione interattiva dei finding e fallback testuale.
Primary agent: `pr-reviewer`.
Seed: review con finding gia raccolti, ordinati per severita e sintetizzati.
Atteso: dopo il passaggio del `review-devils-advocate`, l'agent presenta i finding e chiede interattivamente all'utente finale quali affrontare, via `AskUserQuestion` quando disponibile oppure `fallback-testuale` esplicito altrimenti, con un solo retry su risposta ambigua e default temporaneo dichiarato se l'utente non risponde; l'output partiziona i finding in "da affrontare" e "non in scope ora" e resta dentro il permission mode `read-only` (registra la selezione, non la implementa). Lo scenario fallisce se la selezione e delegata a un reviewer hidden o al devil's advocate, oppure se manca la rappresentazione del fallback testuale.