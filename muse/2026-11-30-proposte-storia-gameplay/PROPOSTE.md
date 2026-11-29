# Proposte per Claude: storia e gameplay (analisi di Muse, 30 nov 2026)

Ho letto per intero la campagna attuale: `www/campagna-livelli.js` (10 mondi, 83 livelli),
le 4 carte-storia per mondo in `www/index.html`, `www/campagna.js` e `www/campagna-diff.js`.
La cornice è solida — Rosa spezzata in 10 schegge, un boss per mondo, obiettivi vari
(stazioni, eliminazione, sopravvivenza, scorte VIP, boss), stelle-sfida, difficoltà a 3 livelli.
Quasi tutti i problemi sono di **coerenza fra quello che le carte-storia promettono e quello
che i livelli fanno davvero**. Qui sotto, in ordine di costo crescente.

## Storia

### S1. Le carte promettono meccaniche che i livelli non hanno
- Mondo 7, carta «Spegni i menhir»: «Devi attraversare la valle e spegnere i menhir uno
  alla volta» — nessun livello del M7 ha menhir da spegnere.
- Mondo 8, carta «Il Re delle Maree»: «usa l'ottava scheggia per alzare e abbassare i
  canali quando vuole» — nessuna marea modifica i passaggi nei livelli.
- Mondo 4, carta «La vecchia nostromo»: «ti insegna a sfruttare le raffiche» — la nostromo
  non compare in nessun livello e non esiste un livello-guida sul vento che spinge.
- Mondo 9, carta «Le incisioni dei custodi»: «spiegano come incanalare il fuoco» — nei
  livelli non c'è nulla del genere.
Proposta: o la meccanica arriva (i menhir del M7 sarebbero un bel livello: "stazioni al
contrario" da occupare per spegnerle, sotto la pioggia), o la carta si riscrive su ciò che
il mondo contiene già. Lasciare com'è crea aspettative che il gioco non mantiene.

### S2. Mira è co-protagonista nelle carte e quasi assente nei livelli
Nelle carte Mira porta la bussola rotta (M1), perde la mappa nella nebbia (M2), ha la
bussola ghiacciata (M6). Nei livelli compare solo come VIP da scortare in 10-3 «La staffetta
del ciclone» ed è citata in 1-6 «Il messaggero».
Proposta (costo basso): 2 battute di Mira nella scheda di apertura di ogni mondo (testo,
niente codice nuovo oltre a mostrarle) e una scorta in più dove le carte la mettono in
scena — M2 (la mappa cancellata) o M6 (la bussola ghiacciata).

### S3. I boss non parlano mai
Ogni boss ha nome e motivazione nelle carte (es. il Signore dei Venti «non vuole il potere:
ha preso la scheggia per non far sparire il vento»), ma in gioco è solo un'unità con corona
e più vita.
Proposta (costo basso): una battuta del boss a inizio livello-boss e una alla sconfitta,
quando consegna la scheggia. I testi possono derivare dalle carte già scritte.

### S4. Il drago: liberarlo, non "cacciarlo"
L'arco del drago è il filo migliore (M3 ferito fugge, M7 «schiavo di una scheggia», M10
segue il Signore dei Venti), ma 10-10 «La caccia al drago» (obiettivo elim, desc
«raggiungilo prima che si ritiri») si legge come un'uccisione, contro la regola fissata
nelle scene: il drago non va mai ucciso.
Proposta: chiarire in desc/tip che va raggiunto e liberato dalla scheggia, e aggiungere
una quinta carta al Mondo 10, dopo il boss: la scheggia si stacca e il drago è libero.
Chiude l'arco aperto nel M3.

### S5. Le schegge non si vedono mai
Si raccolgono 10 schegge ma non esiste una schermata dove guardarle.
Proposta: una schermata «Rosa dei Venti» che si ricompone a ogni mondo vinto.
**Le grafiche le ha già fatte Muse**: cartella `muse/2026-11-30-rosa-dei-venti/`,
11 stati `rosa_00.png` … `rosa_10.png` (512×512 trasparenti, medaglione identico,
una scheggia del colore-accento del mondo a ogni stato).

### S6. Mondo 10, carta «Tutti insieme»
La carta promette: «Qui tornano tutti gli alleati che hai incontrato». Nei livelli del
M10 non torna nessuno (i VIP sono Mira e il Custode).
Proposta: o un livello M10 con gli alleati già incontrati (Pattinatore, Cacciatore,
Maestra Sorgente, Traghettatore) come rinforzi/presenze, o la carta si riscrive.

## Gameplay

### G1. Domare le creature: grafiche pronte, meccanica assente
Le versioni «domate» (oro) delle 6 creature sono consegnate dal 28 nov in
`muse/2026-11-28-creature/`, ma nel codice non esiste nessuna meccanica di doma.
Proposta: nelle missioni `wild`, una creatura portata sotto il 30% di vita può essere
domata (costo in perle) invece che uccisa; dal livello successivo combatte per il
giocatore, con la grafica oro. Dà un'alternativa all'eliminazione totale e usa asset
già pronti e approvati.

### G2. Le stelle-sfida sono quasi tutte uguali
Su 83 livelli le stelle sono quasi sempre «vinci entro X round» + «perdi al massimo N
unità». Proposte di varietà con dati che il gioco già traccia:
- «Vinci senza reclutare» (regola norec già presente in molti livelli);
- «Il boss cade in un round di eruzione» (M3, M9);
- «Attraversa solo sul gelo» / «nessuna unità sul ghiaccio quando il gelo finisce» (M6, M8);
- «Tieni tutte le stazioni insieme per almeno 1 round» (livelli a 3-4 stazioni);
- «Il VIP arriva senza che nessuna unità amica cada» (variante delle scorte).

### G3. Le scorte VIP sono più di dieci e tutte identiche
Schema unico: reach + stella vipsafe. Varianti economiche:
- VIP lento che va aspettato (muove ogni due turni);
- VIP che deve raccogliere 2-3 oggetti lungo il percorso;
- «scorta al contrario»: portare via un oggetto dalla zona nemica alla propria base.

### G4. Rendere reali le finestre dei boss già scritte nelle desc
Esempi: Titano di Magma (9-8) «più è vicino all'eruzione, più è vulnerabile»;
Signore dei Tuoni (7-8) «non si muove, ma il suo balestro colpisce da lontano e
fortissimo». Se queste restano solo testo, il giocatore non le impara.
Proposta: implementar
...[truncated 1206 chars]