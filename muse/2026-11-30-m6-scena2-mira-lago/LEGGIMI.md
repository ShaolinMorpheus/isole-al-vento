# Mondo 6, scena 2 rifatta — «Mira sul lago» (versione corretta)

Questa consegna **sostituisce la scena 2 del Mondo 6** (la vecchia
`m6_s2`, «Il Pattinatore»): stessi nomi di file, stessa misura e stesso
ordine di disegno delle altre scene del mondo, sostituzione uno a uno.
Sostituisce anche la versione di gruppo preparata in
`muse/2026-11-30-m6-scena2-traversata/` (mai caricata): questa è una
madre nuova, dipinta per la versione corretta della richiesta.

## La scena

Al centro c'è **solo Mira, da sola** — nessun altro personaggio in
nessun punto del quadro. Mira attraversa il lago ghiacciato da sola,
in tre quarti verso chi guarda: il peso resta sullo stivale indietro e
l'altro piede è avanzato in un passo di prova cauto sul ghiaccio che si
incrina, sguardo in basso sul piede che tasta. La corda di sicurezza
legata in vita le corre dietro sul ghiaccio a serpentina verso la riva
di sinistra e la sua estremità lontana scivola sotto una lastra di neve
a (102, 652): non è attaccata a nessuno e nessuno la tiene. Intorno e
davanti al piede di prova le crepe si allargano e si intravede l'acqua
scura; lastre incrinate e acqua scura riempiono la metà bassa.
Tormenta leggera nella metà centrale e bassa; montagne innevate e
abeti sulle due rive come nella scena attuale del mondo.
Niente pattinatrice, niente pattini, **niente sciarpe rosse, niente
bandiere**, niente testo.

Mira è riconoscibile come nelle altre scene: cappello a punta blu,
mantello blu, lunga treccia castana sulla spalla; la **bussola rotta**
le pende dalla cintura, ben visibile sul davanti.

## Contenuto

5 livelli 840×1200, ciascuno PNG con relativo `.b64` a riga singola
(round-trip verificato byte per byte):

- `m6_s2_1_cielo.png` — cielo a texture dalla madre (deroga standard
  del Mondo 6, vedi Metodo), opaco (alfa 255 ovunque).
- `m6_s2_2_nuvole.png` — neve dipinta e veli di tormenta, esclusa sopra
  lontano e vicino e azzerata nella fascia alta libera.
- `m6_s2_3_terreno.png` — superficie del lago: lastre, crepe e acqua
  scura, tagliata dalla stessa madre (allineamento al pixel coi piedi
  di Mira in vicino; il ghiaccio sotto gli stivali è ricostruito per
  inpainting).
- `m6_s2_4_lontano.png` — banda piena crinale→orizzonte: montagne,
  foresta lontana, rive e abeti laterali.
- `m6_s2_5_vicino.png` — Mira e la corda (tratti bassi e diagonale fino
  alla vita; per il tratto alto vedi Limiti).

Controllo in `controllo/`: `ricomposta_m6_s2.png` (madre e
ricomposizione affiancate), con `.b64`. Script in `lavoro/`
(`prepara_m6_s2.py`, `processa_m6_s2.py`).

**Ordine di disegno (Mondo 6): `1_cielo` → `4_lontano` → `3_terreno` →
`2_nuvole` → `5_vicino`**; il loop `m6_neve` va sopra tutto, come nelle
altre scene del mondo.

## Metodo

Una madre dipinta nuova 840×1200 (generata con riferimenti la vecchia
S2 per ambiente e palette e la S4 per l'aspetto di Mira), poi i 5
livelli derivati per taglio e ricostruzione, come il resto della
serie. Il cielo è ricostruito a texture dalla madre stessa (deroga
standard del Mondo 6: con cieli strutturati il gradiente lasciava toppe
piatte). I pixel del tutto trasparenti hanno l'RGB riempito coi colori
vicini sfocati; i semitrasparenti conservano l'RGB della madre. Niente
correzione "carta": gli angoli della madre sono colori di scena.

**Fascia alta libera**: prima della derivazione, i fiocchi dipinti
nella fascia di cielo sopra il crinale sono stati rimossi per
inpainting (88 px) e la fascia `2_nuvole` è azzerata nelle prime
**84 righe**: la prima texture sostenuta (crinale misurato in
automatico) compare a **y = 78**; nei primi 78 px su tutta la larghezza
ci sono solo gradiente e nubi morbide — niente soggetti, niente sole,
niente uccelli, niente neve disegnata. È la fascia dove il gioco
sovrappone il suo loop neve.

## Verifiche (misurate, non a occhio)

- Ricomposizione dai livelli salvati contro la madre, differenza
  assoluta media (scala 0–255): **0,061** (serie Mondo 6: 0,02–0,08).
  Nel foglio di controllo madre e ricomposizione sono indistinguibili.
- **Centroide di Mira (399,9 · 716,5)**: scostamento dall'asse centrale
  **−20,1 px** (entro i ±25 richiesti); sagoma x 229–552, y 540–890.
  Testa e bussola stanno sull'asse (bussola a x ≈415).
- Taglie esatte 840×1200 per tutti i livelli; `1_cielo` opaco
  (alfa min 255); alfa della neve nelle prime 84 righe: 0 ovunque.
- Round-trip `.b64` verificato byte per byte su tutti e 6 i PNG.

## Limiti dichiarati

- **Divisione della corda tra i livelli**: il tratto alto — dalla
  lastra di neve a (102, 652) alla piega di ritorno fino a ~(60, 738) —
  resta nel **terreno**, non nel vicino. È sottile 3–4 px e di un
  colore quasi identico al ghiaccio: ogni cancello provato o lo
  perdeva o trascinava nel vicino strisce di ghiaccio chiaro (due
  tentativi scartati e documentati in `processa_m6_s2.py`). Nel
  terreno è tagliato dalla stessa madre, allineato al pixel con tutto
  il resto, e la ricomposizione è esatta; se i livelli vengono spostati
  in parallasse, quel tratto si muove col ghiaccio invece che con Mira.
  Tutto il resto della corda (serpentina bassa e diagonale fino alla
  vita) è nel vicino con lei.
- L'estremità lontana della corda **non esce dal bordo del quadro**:
  scivola sotto la lastra di neve a (102, 652), verso la riva da cui
  Mira è partita. Si legge come linea di sicurezza che si perde dietro
  di lei, senza nessuno all'altro capo.
- La punta del cappello e il lembo destro del mantello sono inclusi nel
  vicino con poligoni pieni dedicati (i cancelli colore li perdevano
  nel lavaggio chiaro); sul bordo possono restare 1–2 px di fondo, come
  nelle altre scene della serie.
- Piccoli frammenti di ghiaccio sollevato restano nel vicino sotto gli
  stivali di Mira (schizzi del passo di prova): sono il suo contatto
  col ghiaccio, come le ombre di contatto delle altre scene.
- La neve dipinta nella madre resta nei livelli dove è stata tagliata
  (metà centrale e bassa); il loop `m6_neve` è lo strato animato da
  aggiungere sopra.

STATO: pronto
