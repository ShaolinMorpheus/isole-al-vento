# RISPOSTA — Boss, lotto 1 (1–4 e 12)

## Altezze consegnate

- Burrasca: 320 px (larghezza 256)
- Nebbia: 330 px
- Vulcano: 336 px
- Gigante: 400 px (il gigante: è il più alto e massiccio del lotto)
- Venti: 331 px (il boss finale è il più maestoso, ma non il più alto: il
  Gigante resta il più grande per mole)

Ancore: (128, H−24) per tutti, come le pedine. Piedi solidi misurati a
24–25 px dal bordo inferiore (Nebbia: 24 px sui pixel con alfa>10, 27 px
sui pixel solidi — i lembi di nebbia più bassi sono semi-trasparenti).

## Dubbi e decisioni prese

- **Venti, corona della Rosa dei Venti**: fa parte del personaggio, come
  da brief, non è un indicatore di gioco. Però sulle punte della rosa
  restano letterine «N» minuscole (1–2 px, oro su oro, illeggibili a
  grandezza di consegna): sono parte del disegno della bussola. Se vuoi
  zero testo assoluto anche lì, dimmelo e le tolgo.
- **Nebbia, piedi**: i «piedi» sono i lembi di nebbia che toccano terra, non
  scarpe: è voluto, è un fantasma.
- **Vulcano, lava**: il petto è molto luminoso rispetto alla pedina di
  riferimento e la roccia ha spigoli un po' più duri — è la conseguenza
  delle crepe di lava, non una ricolorazione.

## Limiti onesti

- **Trasparenza ricavata a programma** (flood-fill su fondo chiaro +
  decontaminazione): verificata pulita su fondi scuri e chiari in tutti e
  cinque, ma non è mascheratura nativa. I nastri di vento di Venti sono
  opachi invece che semi-trasparenti (non lasciano vedere la casella
  attraverso); i filamenti di fumo del Gigante e della Nebbia sono
  leggermente più sottili che nel disegno grezzo.
- **Ombra a terra chiara**: tutti e cinque hanno sotto i piedi un lavaggio
  chiaro ad acquerello. La pedina di riferimento (guerriero oro) NON ha
  ombra disegnata: qui c'è, ed è chiara — su caselle scure si legge come
  una macchia chiara, non come ombra. Se preferisci l'ombra scura o
  nessuna ombra, è una correzione veloce e uguale per tutti.
- **Stanca di Nebbia**: testa NON inchinata con deformazione (capelli
  sottili: il warp rischiava artefatti) — solo desaturazione e
  schiacciamento ~3%. Le altre quattro hanno anche l'inchino.
- **Burrasca**: la punta della sciabola scende ~6 px sotto le suole degli
  stivali: i piedi solidi sono a 24 px, le suole a 30 px.
- **Leggibilità a ~50 px**: a grandezza intera tutti e cinque si leggono;
  a 50 px restano sagoma e colori. La Nebbia è la più tenue su fondo
  scuro (pallida su scuro); sull'erba chiara del gioco si legge meglio.
  Se vuoi, la rendo più contrastata.
- **Vulcano, fessura tra le gambe**: lo spazio tra le gambe è trasparente
  (verificato sui pixel); in anteprima può sembrare una macchia bianca
  perché il visualizzatore rende la trasparenza in bianco.

## Verifiche

- 10/10 PNG: 256 px di larghezza, RGBA, piedi solidi 24–27 px,
  centrati (centro bbox 123–128), round-trip .b64 verificato.
- Foglio di controllo in `controllo/controllo.png`.

---

# RISPOSTA — Boss, lotto 2 (5–11)

## Altezze consegnate

- Fulmine: 335 px (larghezza 256)
- Druido: 335 px
- Gelo: 334 px
- Tuoni: 334 px
- Maree: 336 px
- Titano: 329 px (largo e massiccio: 249 px di larghezza solida, 2° per
  area di pixel solidi dopo il Gigante — la mole porta lui, non l'altezza)
- Bora: 332 px

Ancore: (128, H−24) per tutti, come le pedine e il lotto 1. Piedi solidi
misurati a 23–25 px dal bordo inferiore, centrati (centro bbox 127–128,5).

## Dubbi e decisioni prese

- **Titano vs Vulcano**: Titano è un colosso di magma senza corona,
  spalle gobbe, pugni di roccia fusa, molto più largo e scuro di Vulcano
  (re coronato, eretto). Non è una ricolorazione: forma, posa e
  proporzioni sono diverse.
- **Bora vs Venti**: Bora è un generale magro in argento e azzurro
  pallido, due lame, mantello gonfio — niente oro, niente corona, niente
  nastri a spirale come Venti (azzurro-oro, corona della Rosa, scettro).
- **Gelo vs Nebbia**: Gelo è armatura di cristallo solida con corona a
  punte e scettro, non un fantasma velato come Nebbia.
- **Maree vs Venti**: Maree è verde acqua/corallo con tridente e mantello
  d'onda, non azzurro-oro/vento.
- **Titano, altezza**: 329 px invece dei ~400 possibili — la posa a
  gambe larghe con i pugni fuori fa sì che sia la larghezza (256 px) il
  vincolo, non l'altezza; la presenza arriva dalla massa, non dai px.

## Correzioni rispetto al lotto 1 (applicate a tutti e sette)

- **Ombra scura**: sotto i piedi un'ellisse morbida scura (alfa ~55–85),
  mai il lavaggio chiaro del lotto 1. I file del lotto 1 restano come
  approvati (lavaggio chiaro) e NON sono stati toccati.
- **Zero testo**: controllo a zoom 200% su teste/corone/piedi di tutti e
  sette — nessuna letterina, a differenza delle «N» residue sulla corona
  di Venti (lotto 1, già segnalate).
- **Niente sotto la linea dei piedi**: i pixel solidi più bassi sono le
  suole su tutti e sette (la spada di Fulmine e il bastone di Druido
  finiscono ben sopra gli stivali/radici).

## Limiti onesti

- **Trasparenza ricavata a programma** (flood-fill su fondo chiaro +
  decontaminazione), come nel lotto 1: verificata pulita su fondi scuri
  e chiari, ma non è mascheratura nativa. I filamenti più sottili
  (fulmini di Tuoni, ciocche di Gelo) sono ~1 px e leggermente ammorbiditi
  dal feather di 2 px sul bordo.
- **Stanca di Fulmine e Druido**: testa NON inchinata con deformazione
  (bicorno e corna rischiavano artefatti col warp) — solo desaturazione,
  schiacciamento ~3% e riancoraggio ai piedi. Maree (5 px) e Titano
  (3 px) hanno l'inchino; Gelo e Tuoni 6 px; Bora 4 px.
- **Fulmine, spada**: a grandezza intera si vede con gli archi di
  fulmine ciano; a ~50 px la lama sottile quasi sparisce dietro la gamba
  e resta leggibile solo il fulmine. La posa ha uno stivale più basso
  dell'altro (passo di marcia): la linea dei piedi è la suola più bassa.
- **Gelo e Bora, pallore**: come Nebbia nel lotto 1, su fondo molto
  scuro si leggono soprattutto per sagoma; sull'erba chiara del gioco
  vanno meglio. Gli occhi di Gelo sono socchiusi/abbassati (regale,
  non sguardo diretto come gli altri boss).
- **Bora, sciarpa**: si legge più come parte del mantello gonfio che
  come sciarpa separata — l'effetto vento c'è, ma la sciarpa non è un
  elemento staccato.
- **Druido, foglia**: una piccola foglia staccata sta allo stesso livello
  delle punte delle radici (sulla linea dei piedi, non sotto).
- **Leggibilità a ~50 px**: tutti e sette restano sagoma + blocchi di
  colore; Titano e Tuoni i più leggibili, Fulmine e Gelo i più sottili
  (figure alte e strette).

## Verifiche

- 14/14 PNG nuovi: 256 px di larghezza, RGBA, piedi solidi 23–25 px,
  centrati (centro bbox 127–128,5), round-trip .b64 verificato.
- File del lotto 1 riverificati byte-identici (sha256, 20/20 file
  inclusi i .b64) — nessun file del lotto 1 toccato.
- Foglio di controllo esteso in `controllo/controllo.png` (2000×2170):
  righe del lotto 1 invariate + grandezza intera, riga a ~50 px e
  confronto normale/stanca (Titano, Bora) del lotto 2.

STATO: pronto
