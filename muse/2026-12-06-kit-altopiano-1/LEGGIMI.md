# Kit modulare terreno «Altopiano» — Consegna 1 (prova di stile)

Pezzi separati che il gioco aggancia da solo guardando i vicini (autotile),
come le tessere dei laghi. Stile dipinto caldo stile Fire Emblem Heroes:
volumi veri, luce da alto-sinistra, nessun contorno scuro. Cella di lavoro
256×192 (logica 128×96 a 2×). Alberi, montagne, pedine e stazioni esistenti
NON cambiano: i pezzi nuovi sono armonizzati con loro e la mappa di
controllo li compone con i pezzi approvati (oggetti Gruppo 2, basi
Gruppo 11).

**Questa è la consegna di STILE**: le Consegne 2 e 3 (altri materiali,
cornice esterna, effetti) si fanno solo dopo l'approvazione di questa.

## Formato

WebP senza perdita + file `.webp.b64` su una sola riga per ogni immagine
(round-trip verificato: ogni WebP decodifica identico al master PNG, alfa
incluso, `exact=True`). La mappa di controllo è troppo grande per un solo
file: `controllo/mappa_controllo.webp.b64.1` e `.2` vanno concatenate in
ordine e decodificate. Elenco completo in `elenco.txt` (143 voci).
Master PNG e script in `lavoro/` (`prep.py`, `build_kit.py`,
`compose_controllo.py`, `encode.py`, `verify_kit.py`).

## Il sistema scelto (uno solo, coerente)

- **Il lato altopiano porta l'orlo.** I pezzi di bordo del prato contengono
  l'erba fino a una linea di orlo organica su ogni lato NON prato; oltre
  l'orlo, nel margine: il labbro (terra in ombra morbida), i ciuffi, le
  radici e le pietre che traboccano, e la **fronte della rupe** (roccia in
  ombra) che svanisce nel margine.
- **Il vuoto ha riempimenti di profondità + pezzi overlay a maschera**: gli
  overlay portano, sui lati verso l'altopiano, l'ombra di contatto sotto
  l'orlo, la **lunga ombra proiettata** del bordo (sfumata, spostata in
  basso a destra) e veli di foschia. Dove il vuoto continua (bit=1) il lato
  è pulito.
- **La parete è una famiglia separata** perché è alta 1,5 celle: pende
  dall'orlo sud dentro la cella di vuoto sotto l'orlo (vedi sotto).
- **Il ponte conta come prato** per le maschere del prato (la testata copre
  l'orlo della cella di sponda) e **come vuoto** per profondità e overlay
  del vuoto (l'impalcato si disegna sopra).

## Regola di aggancio (maschere)

Per ogni materiale: bit = vicino dello STESSO materiale —
**nord=1, est=2, sud=4, ovest=8**; il pezzo `m15` è tutto circondato.
Pezzi `ang_ne/se/so/no`: angoli interni — si usano quando i due vicini
ortogonali sono dello stesso materiale ma la diagonale no. Una cella può
ricevere più pezzi ang (uno per diagonale che ne ha bisogno); si disegnano
nell'ordine NE, SE, SO, NO e ognuno vive nel suo angolo.

**Ancore dichiarate**

| Famiglia | Tela | Ancora |
|---|---|---|
| `prato_fill_*`, `vuoto_*_fill_*` | 256×192 | (128, 96) centro cella |
| `prato_m00..15`, `prato_ang_*` | 384×320 | (192, 160) centro cella; la cella occupa (64,64)–(320,256), margine 64 px per lato |
| `vuoto_m00..15`, `vuoto_ang_*` (overlay) | 384×320 | (192, 160), stessa geometria |
| `parete_*` | 256×288 | (128, 0): l'ancora sta SULLA linea dell'orlo, cioè sul bordo superiore della cella di vuoto sotto un orlo rivolto a sud; la parete occupa quella cella e prosegue 96 px nella cella sotto |
| `parete_ombra_lunga` | 256×384 | (0, 0): si piazza a (x della cella d'orlo + 30, y dell'orlo + 288 + 26), cioè 30 px a destra e 26 px sotto la fine della parete |
| `ponte_v_*` | 256×192 | (128, 96) centro cella |
| `ponte_o_*` | 192×256 | (96, 128) centro cella |
| `ponte_*ombra*` | come il pezzo | si disegna spostata di (+30, +44) sul fondo, sotto tutto |
| `griglia_chiara`, `griglia_scura` | 256×192 | (128, 96) |

## Contenuto

### 1. Prato — 23 pezzi
- `prato_fill_a/b/c` 256×192, senza cuciture: a = prato ricco con sentiero
  consumato in diagonale; b = prato con chiazze di terra; c = prato con
  chiazze chiare/secche. Variazione chiaro/scuro, ciuffi più alti, fiori:
  niente grana uniforme.
- `prato_m00..m15` + `prato_ang_ne/se/so/no` 384×320: l'interno della cella
  è sempre prato pieno; sui lati non-prato l'orlo organico rientra di
  ~12–25 px con fronte di rupe, labbro, ciuffi/radici/pietre che
  traboccano nel margine; sui lati prato l'erba sfuma nel margine (velo di
  raccordo, alfa che scende a ~0,14–0,26 all'estremo) così le sovrapposizioni
  fra vicini non fanno gradini.

### 2. Vuoto / burrone — 6 riempimenti + 20 overlay
- Profondità per **distanza di Chebyshev** dalla cella prato/ponte più
  vicina: 1 = `chiaro` (roccia in ombra calda, prima foschia), 2 = `medio`
  (più freddo e blu, nuvole), ≥3 = `fondo` (il fondo lontano: campicelli,
  alberelli e un fiume in miniatura sotto la foschia). **2 varianti per
  profondità** (`_fill_a`, `_fill_b`), 256×192 senza cuciture.
- `vuoto_m00..m15` + `vuoto_ang_*` 384×320, overlay trasparenti: ombra di
  contatto e lunga ombra proiettata sui lati verso l'altopiano, veli di
  foschia agli angoli.

### 3. Pareti di roccia, alte 1,5 celle — 7 pezzi + ombra
Tela 256×288 (= 1,5 celle), volumi veri: massi, crepe, muschio, radici,
cengette; niente strisce orizzontali, niente effetto muro. Grado verticale:
piena luce in alto, fondo che si perde nella foschia fredda.
- `parete_continua`: tratto che continua a destra e sinistra, periodico in
  x; `parete_continua_b`: seconda variante più grigia e umida — alternarle
  cella sì cella no spezza la ripetizione sulle file lunghe.
- `parete_fine_sx` / `parete_fine_dx`: testate (la rupe si chiude con una
  silhouette ondulata, massi sporgenti, ombreggiatura progressiva).
- `parete_isolato`: cella singola (entrambe le chiusure).
- `parete_angolo_sx` / `parete_angolo_dx`: la parete gira l'angolo convesso
  del blocco di vuoto: faccia laterale più scura larga 84 px e spigolo in
  luce.
- `parete_ombra_lunga` 256×384: l'ombra della parete sul fondo, file
  separato, morbida e sfumata (piazzamento qui sopra).
- **Come pende**: la parete si ancora alla cella di vuoto SUBITO SOTTO un
  orlo rivolto a sud. La cella ancora più sotto deve essere vuoto (o il
  bordo mappa): il suo riempimento e il suo overlay si disegnano PRIMA
  della parete.

### 4. Ponte di corda e legno — 6 pezzi + 4 ombre
Largo quanto la cella, CON spessore: assi, travi laterali, pali con
capitelli, funi che pendono sotto l'impalcato.
- Verticale (256×192): `ponte_v_testata_nord` sulla prima cella di vuoto —
  i suoi primi ~40 px sono la **soglia d'appoggio sull'altopiano** (trave
  di pietra/legno, capitelli dei pali, matasse di fune) e coprono l'orlo
  della cella di sponda; `ponte_v_centro` sulle celle di vuoto centrali
  (periodico in y, per campate lunghe); `ponte_v_testata_sud` sull'ultima
  cella (fine impalcato con funi pendenti — pezzo proprio, NON lo specchio
  della nord).
- Orizzontale (192×256): `ponte_o_testata_est`, `ponte_o_centro`,
  `ponte_o_testata_ovest` — rotazioni di 90° dei verticali.
- Ombre separate: `ponte_ombra_centro`, `ponte_ombra_testata` (e le due
  orizzontali): sagoma sfumata dell'impalcato, da posare sul fondo spostata
  di (+30, +44).
- Campata di 1 sola cella: testata nord e sud sovrapposte sulla stessa
  cella (la sud sopra).

### 5. Griglia — 2 timbri
Ricetta «forte» della consegna a zone: `griglia_chiara` linee 3 px
#2E3B1E alfa 0,35; `griglia_scura` alfa 0,55 + velo nero 7% sulle celle
con (x+y) dispari. Il timbro disegna solo le linee superiore e sinistra
della cella (il motore chiude i bordi esterni della mappa). Si alternano
a scacchiera. Solo sulle celle calpestabili (prato e ponti), mai sul
vuoto né sulle pareti.

### 6. Mappa di controllo — `controllo/`
`mappa_controllo.png` 2304×2528 e `ritaglio_ponte.png` (ingrandimento al
100% su ponte + burrone). Schema 7×9 con vuoto allargato:

```
M . . 2 . . F
. . . . . F F
L . S . . . .
L L D L D L L
L L D L D L L
. . . . . S .
F . . . . . L
F F . . . . .
F . . 1 . . M
```

(D = ponte, colonne 2 e 4 sulle righe 3–4; rientranza ovest alla riga 2
che si fonde nella fascia; rientranza est isolata alla riga 6.)
La mappa è **costruita da programma** (`compose_controllo.py`): maschere,
profondità, file di pareti e testate sono calcolati dallo schema con le
regole di questo LEGGIMI — nessun pezzo piazzato a mano. Oggetti
esistenti: montagne, pino e boschetto, stazioni (Gruppo 2, ancora
(128, h−24) sul centro-basso della cella) e basi oro/blu (Gruppo 11,
mostrate come ritaglio della faccia superiore 256×192 dal blocco
256×256, come nella consegna altopiano precedente). Fuori dal blocco 7×9
la mappa mostra uno sfondo dimostrativo (riempimenti del vuoto affiancati
con profondità per distanza + una fila di pareti virtuale in basso): NON
fa parte del kit — la cornice esterna vera arriva con la Consegna 3.
Registro delle scelte calcolate: `controllo/mappa_ricostruzione.json`
(prato 47 celle, vuoto 12, pareti 13, pezzi di ponte 4).

## Ordine di disegno

1. Riempimenti del vuoto (profondità per distanza) su tutte le celle di
   vuoto.
2. Ombre lunghe delle pareti (`parete_ombra_lunga`) e ombre dei ponti,
   sul fondo.
3. Overlay del vuoto (`vuoto_m*`, `vuoto_ang_*`) ancorati alle celle di
   vuoto.
4. Pareti, ancorate alle celle di vuoto sotto gli orli sud.
5. Prato: `fill` sulle celle interne, pezzi `m*`/`ang_*` sulle celle di
   bordo (il labbro e i trabocchi coprono la sommità della parete).
6. Ponti (testate sulle celle di vuoto estreme, centro in mezzo).
7. Griglia sulle celle calpestabili.
8. Oggetti esistenti (Gruppo 2) con le loro ancore.
9. Pedine.

## Verifiche (script `lavoro/verify_kit.py`, esiti in `lavoro/report_verifica.json`)

- **Round-trip**: 71/71 file — ogni `.webp` decodifica identico al master
  PNG e ogni `.b64` (o le parti riunite) decodifica negli stessi byte del
  `.webp`.
- **Audit mappa**: maschere ricalcolate in modo indipendente dallo schema
  e confrontate col registro di costruzione: **0 discrepanze**.
- **Cuciture** (rapporto salto alla cucitura / passo medio interno; ~1 =
  invisibile): prato fill x 0,77–1,65, y 0,94–1,21; parete continua x
  **1,01**, continua_b x **1,15**; centro del ponte y **0,45**. Vuoto: i
  rapporti salgono (1,0–9,2) perché gli interni sono foschia quasi liscia;
  i salti assoluti medi alla cucitura restano 2–14 livelli su 255 (il
  peggiore: `vuoto_fondo_fill_b` in y, 14,5 — un elemento del terreno
  lontano che attraversa la cucitura).
- **Bordi prato**: il nucleo calpestabile (cella ristretta di 34 px) ha
  alfa 255 in tutti i 20 pezzi; sui lati di orlo la fronte copre ≥ 0,71
  della fascia di margine; sui lati prato il velo scende ad alfa ≤ 0,26
  all'estremo del margine.
- **Overlay vuoto**: fascia d'ombra presente su tutti i lati verso
  l'altopiano (media 0,08–0,59; il valore basso è il filo sud, voluto
  sottile) e zero dove il vuoto continua — salvo il passaggio dell'ombra
  nord che attraversa gli angoli, voluto per continuità.

## Limiti onesti

- I trabocchi (ciuffi, radici, pietre) e la fronte di rupe nei margini del
  prato sono costruiti proceduralmente con grana dipinta a partire dai
  master generati: coerenti e puliti, ma un gradino sotto la pennellata
  piena dei master (prato, parete, canyon, ponte sono dipinti generati).
- La fronte nei margini usa UNA texture di rupe trattata (schiarita in
  ombra e raffreddata) per tutti i lati: sui bordi est/ovest non è una
  pittura dedicata, è la stessa roccia — si legge bene perché la roccia è
  quasi isotropa.
- Negli angoli interni (`ang_*`) la fronte è volutamente un velo sottile e
  quasi trasparente: agli angoli la profondità la portano le ombre degli
  overlay del vuoto, non la roccia — un velo spesso formava un rombo
  incorniciato innaturale (provato e scartato).
- `parete_continua` su file molto lunghe ripete comunque il suo motivo:
  l'alternanza con `continua_b` lo spezza, non lo elimina. Le testate e
  l'isolato derivano dalla stessa texture con tagli di silhouette, non
  sono pitture separate.
- L'ombra del ponte è la sagoma sfumata dell'impalcato: è discreta —
  nella fascia di burrone gran parte cade nel buio della parete; si legge
  soprattutto sul ritaglio al 100%.
- La testata sud del ponte non è lo specchio della nord (ha le funi
  pendenti); le testate orizzontali invece sono rotazioni esatte.
- In questa mappa di prova tutte le celle di vuoto sono a distanza 1
  (profondità `chiaro`): `medio` e `fondo` si vedono solo nello sfondo
  dimostrativo intorno al blocco; in una mappa con burroni più larghi di
  2 celle entrano in gioco da soli con la regola di Chebyshev.

STATO: pronto
