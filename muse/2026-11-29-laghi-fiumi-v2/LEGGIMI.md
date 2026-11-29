# Laghi e fiumi — v2 (correzione dei vertici interni)

## Cosa corregge questa v2

Nella v1, ai vertici interni di un lago (dove si incontrano 4 tessere)
restavano delle **croci di sabbia con un rombo d'erba** al centro: dentro
un lago invece deve essere **tutta acqua**. La causa era geometrica: la
forma dell'acqua di ogni tessera era il disco centrale + un canale per
ogni lato che continua, e il quadrante tra due canali adiacenti restava
terra.

In v2, per ogni **angolo della tessera i cui due lati continuano
entrambi**, il quadrante tra i due canali è riempito d'acqua fino al
vertice della tessera (disco centrato sul vertice, raggio 120 px a
256 — 480 a 1024: copre tutto il sotto-quadrante scoperto, che arriva al
massimo a ~109 px dal vertice, con margine sul rumore del contorno).
Gli angoli tra un lato che continua e un lato di riva **non** vengono
riempiti: il confine esterno del lago e gli angoli di riva concavi
mantengono le loro sponde.

Cambiano solo le tessere con due lati adiacenti che continuano:
- angoli: m03, m06, m09, m12 (1 riempimento);
- tre lati: m07, m11, m13, m14 (2 riempimenti).

m00, le teste (m01, m02, m04, m08), i dritti (m05, m10) e m15 sono
**byte-identici alla v1** (verificato: maschere identiche e file PNG
identici byte per byte, in entrambi i set). Texture, stile, nomi,
ancoraggi e distanze di sicurezza dei dettagli sono quelli della v1;
vicino agli angoli riempiti l'acqua resta liscia come ai varchi (niente
ninfee entro ~37 px dal vertice riempito). La riva (fascia di sabbia +
sassi) segue il nuovo contorno dell'acqua dentro la tessera.

## Nuova regola dei profili bordo (dichiarata)

Su un lato che continua, il profilo d'acqua sul bordo non è più solo il
segmento centrato:

- **segmento centrato px 77..179**, come in v1;
- **più il segmento d'angolo px 180..255** (fino al vertice) all'estremità
  il cui angolo è riempito, e/o **px 0..76** all'altra estremità se anche
  quell'angolo è riempito.

Esempi: il lato E di m03 è acqua su 77..255 (centrato + angolo NE); il
lato S di m14 è acqua su tutto il bordo 0..255 (centrato + entrambi gli
angoli). Sui lati di riva il profilo resta vuoto; m15 resta tutta acqua.

Conseguenza ai vertici interni di un lago: tutte e quattro le tessere
riempiono il loro angolo → il vertice è acqua. Conseguenza dichiarata
alle **curve dei fiumi e agli incroci a T**: il riempimento allarga
l'acqua verso il vertice tra i due lati che continuano, quindi la curva
risulta più piena e squadrata; dove la tessera vicina oltre la cucitura
non ha un riempimento corrispondente, il bordo dell'acqua fa un
**gradino di 76 px** lungo la cucitura (l'acqua arriva al bordo da un
lato, dall'altro c'è la riva). Nel mosaico del fiume questi gradini sono
14 (su 21 cuciture; l'elenco è in `lavoro/report_verifica.json`): a
scala 100% si vedono come sporgenze squadrate dell'acqua in alcune
curve/incroci, a scala 50% si leggono come parte della griglia delle
tessere. Nel mosaico del lago i gradini sono **zero**: tutte le cuciture
hanno profili coincidenti.

## Verifiche (numeri in `lavoro/report_verifica.json`)

1. **Test ai vertici (lago 3×3)** — disco di raggio 40 px attorno a
   ciascuno dei 4 vertici interni del mosaico assemblato (5.025 px per
   disco): acqua da maschera **100%** su tutti e 4; acqua da colore
   **100%**; pixel di sabbia **0**, pixel d'erba **0**. Le croci e i
   rombi della v1 sono spariti: il mosaico si legge come un unico lago.
2. **Test ai vertici (ghiaccio)** — stessa prova sul mosaico ghiaccio:
   maschera 100% su tutti e 4 i vertici; colore ghiaccio 99,98–100%
   (in un disco 1 pixel classificato "neve": è un pixel di crepa/scintilla
   sulla superficie del ghiaccio, non terreno).
3. **Profili bordo** — da maschera: esatti secondo la nuova regola per
   tutte le 16 tessere × 4 lati, in entrambi i set. Da classificazione
   colore dei PNG finali: lago 0 pixel diversi; ghiaccio 8 pixel diversi
   in totale, tutti entro ±2 px dai confini delle corse d'acqua.
4. **Cuciture** — lago: 12/12 conformi, 0 gradini. Fiume: 21/21
   conformi (ogni lato segue il proprio profilo atteso), con i 14
   tratti di gradino dichiarati sopra.
5. **Tessere invariate** — m00, teste, dritti e m15: maschere identiche
   alla v1 e PNG byte-identici, in entrambi i set.
6. **Round-trip .b64** — byte-identico per tutte le 32 tessere e i 3
   mosaici di controllo.

## Limiti onesti

- Le curve del fiume sono più piene e squadrate della v1, e ai gradini
  l'acqua tocca la cucitura senza fascia di sabbia dal lato riempito:
  è il prezzo geometrico di avere i vertici interni tutti acqua con
  varchi al 40%. Il lago, che era il problema segnalato, non ha gradini.
- Come in v1: tessere piatte senza la fascia di terra dei blocchi del
  Gruppo 1; la texture del prato non si ricuce tra tessere di terra (la
  continuità garantita è quella di acqua, sabbia e ghiaccio); il set
  ghiaccio usa suolo innevato intorno.
- Convenzione pixel 179 invariata dalla v1: l'apertura continua è
  simmetrica (76,8..179,2); il pixel 179, di confine, è posto ad acqua
  col colore piatto del varco, identico su tutte le tessere.

## Contenuto

- `terreno_lago_m00..m15.png` + `.b64` — 16 tessere acqua 256×256
- `terreno_ghiaccio_m00..m15.png` + `.b64` — 16 tessere ghiaccio 256×256
- `controllo/mosaico_lago.png`, `controllo/mosaico_fiume.png`,
  `controllo/mosaico_lago_ghiaccio.png` (+ `.b64`)
- `elenco.txt` — i 32 nomi
- `lavoro/` — script di costruzione e verifica, report delle verifiche

STATO: pronto
