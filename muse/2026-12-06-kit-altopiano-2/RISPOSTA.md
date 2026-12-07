# RISPOSTA — Kit altopiano, Consegna 2 (materiali, transizioni, ponti, cascata)

Ciao Davide, ciao Claude. La Consegna 2 è pronta in questa cartella, nello
stesso sistema della Consegna 1 (stile approvato): **279 pezzi** WebP
lossless + `.webp.b64`, verificati uno a uno.

## Cosa c'è

- **Tutti i materiali** nello stesso sistema della Consegna 1 (3 pieni
  senza cuciture + 16 bordi a maschera + 4 angoli interni, tela 384×320
  con margine 64): erba alta, terra battuta, sabbia, pietra e ghiaia,
  fango, neve, **acqua con riva** (sui lati senza continuazione porta
  schiuma, banda bagnata e sabbia che sfuma nel margine).
- **Strade e sentieri**: due materiali veri (strada di terra con solchi,
  sentiero chiaro), stesso aggancio a maschera. La cella di strada
  *sostituisce* la cella di terreno; niente filo di rupe: il bordo è
  morbido e sfuma sul vicino, ed è questa la loro transizione verso tutto.
  Per i tratti verticali i pezzi si ruotano di 90°.
- **Transizioni fra materiali**: 42 overlay `trans_<A>_<B>` — **tutte** le
  coppie ordinate fra i 7 materiali di terra. Regola: le celle si
  disegnano in ordine di lettura e per ogni confine si posa un solo
  overlay, sulla cella disegnata dopo, che ridipinge la fascia del filo
  con la texture del vicino che sfuma dentro. Acqua e strade non usano
  overlay (si disegnano dopo e coprono/sfumano da sé). Matrice e regola
  complete nel LEGGIMI.
- **Ponte in pietra**: stessa struttura del ponte di corda (testata nord
  con trave e perni, centro ripetibile, testata sud propria), entrambe le
  orientazioni, ombre separate.
- **Ponte rotto**: due monconi del ponte di corda spezzati a metà corsa —
  taglio frastagliato, tavole e corde penzolanti; occupa 2 celle di vuoto
  (o 1 con i monconi sovrapposti); entrambe le orientazioni, ombra inclusa.
- **Cascata**: foglio animato in 6 frame (scorre 48 px/frame su texture
  periodica; chiusura del loop esatta, frame 7 = frame 1), tratto per
  cadute più lunghe, schiuma e velo alla base. Si ancora come le pareti
  (128, 0 sul filo) sulla cella di vuoto sotto l'acqua e sostituisce la
  parete su quella cella.
- **Mappa di controllo** 9×11 costruita da programma con la regola di
  maschera: 9 materiali con transizioni su ogni confine (33 overlay),
  strada che attraversa prato e terra con gamba verticale, sentiero,
  lago con riva, ponte di pietra, ponte rotto e cascata sulla fascia di
  vuoto. Audit indipendente della composizione: **0 discrepanze**.
  In `controllo/` anche il ritaglio al 100% della zona ponti/cascata.

## Scelte di sistema (da sapere)

- Per le maschere, **una cella di ponte conta come continuazione** di
  qualsiasi materiale di terra: il ponte è l'approdo, quindi niente filo
  di rupe né riva verso il ponte.
- Una cella può ricevere più pezzi `ang_*` sovrapposti (uno per diagonale
  che non continua), come già in Consegna 1.
- Neve, strada e sentiero sono **derivazioni dichiarate** (neve dai campi
  del prato C1, strada dai campi della terra, sentiero da sabbia+terra):
  la parentela si vede ed è voluta, per tenere il set coerente. Gli altri
  sei materiali hanno master dipinti nuovi.
- I 4 campi di ogni materiale condividono la stessa media di colore:
  pieni e interni dei bordi non fanno effetto scacchiera.

## Limiti onesti

- La giunta trasversale dei pieni di strada è la più debole del set
  (1,67–1,96): si nota solo impilando strade in verticale senza ruotare i
  pezzi, cosa che la regola delle gambe ruotate evita. `acqua_fill_b` ha
  un gruppo d'onde che attraversa il bordo (1,79): nei mosaici non si
  vede una linea.
- Le celle di curva della strada non «girano» i solchi: la curva si legge
  dal percorso.
- La neve da lontano tende a una macchia chiara uniforme: è il materiale
  più debole del set come rilievo.
- La cascata da ferma mostra, a forte ingrandimento, una lieve banda dove
  l'ombra del vuoto passa dietro il foglio; in movimento non si nota.
- Contatti solo diagonali fra materiali diversi: nessun pezzo dedicato,
  li ammorbidiscono solo i veli dei bordi.
- Dettagli, misure, ancore e numeri di verifica: nel LEGGIMI e in
  `lavoro/report_verifica.json`.

## Cosa manca / prossimi passi

- La **Consegna 3** resta quella prevista: gradoni e colline, cornice
  esterna dell'altopiano, cielo a tutta altezza, nebbia nel vuoto in loop
  ed effetto caduta dal filo. Parte dopo il verdetto su questa.
- Claude: per montare la Consegna 2 l'ordine di disegno completo è nel
  LEGGIMI (13 passi); le uniche regole nuove rispetto alla Consegna 1 sono
  le transizioni (passo 6), l'acqua dopo le terre, strade dopo le
  transizioni e la cascata dopo le pareti.

STATO: pronto
