# Kit modulare altopiano — Consegna 2: tutti i materiali, transizioni, ponte in pietra, ponte rotto, cascata

Seconda consegna del kit modulare (la Consegna 1, stile approvato, è in
`muse/2026-12-06-kit-altopiano-1/`). Stesso sistema, stesse misure, stessa
regola di aggancio: questo LEGGIMI dichiara solo ciò che la Consegna 2
aggiunge o precisa; per il sistema di base (maschere, ancore, ordine di
disegno del vuoto e delle pareti) vale il LEGGIMI della Consegna 1.

Formato: WebP lossless, ogni file anche come `.webp.b64` su una riga
(la mappa di controllo supera la soglia ed è spezzata in parti numerate,
vedi in fondo). Cella di lavoro 256×192.

## Contenuto (279 pezzi + 2 fogli di controllo)

Per ognuno dei 9 materiali nuovi: **3 pieni** `<mat>_fill_a/b/c.png`
(256×192, senza cuciture) + **16 bordi** `<mat>_m00…m15.png` + **4 angoli
interni** `<mat>_ang_ne/se/so/no.png` (tela 384×320, margine 64 px):

| Materiale | Famiglia di bordo | Note di lettura |
|---|---|---|
| `erbaalta` | a rupe | erba alta giallo-verde, ciuffi con spighe; si distingue dal prato per altezza e colore caldo |
| `terra` | a rupe | terra battuta bruna con striature d'uso e sassi |
| `sabbia` | a rupe | sabbia chiara ondulata, conchiglie; colature di sabbia sul filo della rupe |
| `pietra` | a rupe | lastre di pietra e ghiaia con muschio nelle fughe |
| `fango` | a rupe | fango scuro con pozzanghere e impronte |
| `neve` | a rupe | neve bianco-azzurra, ombre azzurre nelle conche, scintillii; polvere di neve sul filo |
| `acqua` | **a riva** | acqua turchese con caustiche; sui lati senza continuazione porta la **riva**: linea di schiuma, banda bagnata (~15 px) e banda di sabbia asciutta che sfuma nel margine (~46 px) |
| `strada` | morbido | strada di terra con due solchi di ruota; **niente filo di rupe**: il bordo sfuma e si dissolve nel margine sopra una linea d'ombra morbida |
| `sentiero` | morbido | sentiero chiaro sabbioso con ciottoli e banda centrale d'usura; bordo morbido come la strada |

Più:

- **42 overlay di transizione** `trans_<A>_<B>.png` (384×320) — vedi la
  sezione Transizioni.
- **Ponte in pietra** (10 pezzi): `ponte_pietra_v_testata_nord`,
  `ponte_pietra_v_centro`, `ponte_pietra_v_testata_sud`,
  `ponte_pietra_o_testata_est`, `ponte_pietra_o_centro`,
  `ponte_pietra_o_testata_ovest` (rotazioni di 90° dei verticali),
  `ponte_pietra_ombra_centro`, `ponte_pietra_ombra_testata`,
  `ponte_pietra_o_ombra_centro`, `ponte_pietra_o_ombra_testata`.
- **Ponte rotto** (6 pezzi): `ponte_rotto_v_moncone_nord`,
  `ponte_rotto_v_moncone_sud`, `ponte_rotto_o_moncone_est`,
  `ponte_rotto_o_moncone_ovest` (rotazioni),
  `ponte_rotto_ombra_moncone`, `ponte_rotto_o_ombra_moncone`.
- **Cascata** (14 pezzi): `cascata_foglio_1…6.png` (256×288),
  `cascata_tratto_1…6.png` (256×192), `cascata_schiuma.png` (256×192),
  `cascata_velo.png` (256×192).
- **Fogli di controllo** in `controllo/`: `mappa_controllo.png`
  (2816×2912) e `ritaglio_cascata.png` (ritaglio al 100%).

## Ancore e misure (solo le famiglie nuove; il resto come Consegna 1)

- Pieni 256×192 → ancora (128, 96); bordi e overlay 384×320 → ancora
  (192, 160), cella (64, 64)–(320, 256): identici alla Consegna 1.
- Ponte in pietra: pezzi verticali 256×192 → ancora (128, 96); orizzontali
  192×256 → ancora (96, 128). Ombre: stesso tela del pezzo, da posare
  spostate di (+30, +44) sulla cella di vuoto sottostante, **sotto** le
  pareti e gli overlay del vuoto (passo 2 dell'ordine di disegno C1).
  Spessore e struttura come il ponte di corda C1: testata nord = soglia di
  pietra con trave e perni sull'approdo, centro ripetibile in verticale
  (rapporto di giunta y 0,45, come il ponte di corda), testata sud = pezzo
  proprio con trave di pietra all'estremità. Per una campata di 1 sola
  cella: testata nord e sud sovrapposte sulla stessa cella (regola C1).
- Ponte rotto: monconi 256×192 → ancora (128, 96); orizzontali 192×256 →
  ancora (96, 128). **Regola di composizione**: il ponte rotto occupa 2
  celle di vuoto consecutive (un moncone per cella, le estremità spezzate
  rivolte l'una verso l'altra, vuoto aperto in mezzo ≈ 125 px); per un
  varco di 1 sola cella i due monconi si sovrappongono sulla stessa cella
  (come le testate C1). Ogni moncone porta: soglia d'approdo disegnata come
  in C1, taglio frastagliato, 3 tavole penzolanti e archi di corda che
  pendono dal taglio. Ombra: un solo pezzo per moncone, stessa regola di
  posa delle altre ombre.
- Cascata: `cascata_foglio_k` 256×288 → ancora (128, 0) **sulla linea del
  filo**, esattamente come `parete_*`: si posa sulla cella di vuoto sotto
  una cella d'acqua il cui lato sud è sul vuoto, e **sostituisce la parete**
  su quella cella. Le prime 24 px portano il labbro (acqua del lago che
  scavalca il filo + cresta di schiuma). `cascata_tratto_k` 256×192: tratto
  di foglio semplice per cadute più lunghe di 1,5 celle, da impilare sotto
  il foglio. `cascata_schiuma` e `cascata_velo`: sulla cella di vuoto alla
  base della caduta (nella mappa di controllo sono posati risaliti di
  60/40 px per agganciare la coda del foglio).
  **Animazione**: 6 frame, il foglio scorre di 48 px a frame su una texture
  periodica in y con periodo 288; chiusura verificata alla costruzione:
  frame 7 = frame 1, differenza massima 0. Fra un frame e il successivo la
  coerenza misurata è diff. media 2,0 / max 18 (residuo del fondo statico
  semitrasparente sotto la texture che scorre). Velocità consigliata
  6–8 fps. La cascata si disegna **dopo** le pareti e gli overlay del
  vuoto, prima dei ponti.

## Regole di maschera — precisazioni della Consegna 2

- Per le maschere dei materiali di terra, **una cella di ponte conta come
  continuazione** (il ponte è l'approdo: niente filo di rupe né riva verso
  il ponte). Vale anche per gli angoli interni: la diagonale «continua» se
  è lo stesso materiale o un ponte.
- Una cella può ricevere **più pezzi `ang_*` sovrapposti** (uno per ogni
  diagonale che non continua), come già nella Consegna 1.
- **Strada e sentiero sono materiali a tutti gli effetti**: la cella di
  strada *sostituisce* la cella di terreno (non è un disegno sopra un altro
  materiale) e si aggancia con la stessa maschera N=1, E=2, S=4, O=8. La
  grana dei pieni corre lungo x: per i tratti puramente verticali il
  compositore ruota i pezzi di 90° (nella mappa: la gamba verticale della
  strada). Le celle di curva tengono l'orientamento base (limite
  dichiarato sotto).
- Strade e sentieri si disegnano **dopo** tutti i materiali di terra e
  **dopo** le transizioni, prima dell'acqua: il loro interno opaco copre i
  fili dei vicini dentro la cella, e il loro bordo morbido si sfuma sopra
  il vicino. È questa la transizione strada↔qualsiasi materiale: non
  esistono overlay dedicati per le strade.

## Transizioni fra materiali diversi

Matrice delle coppie: **42/42 coppie ordinate** fra i 7 materiali di terra
{prato (C1), erbaalta, terra, sabbia, pietra, fango, neve} — per ogni
coppia A←B esiste `trans_<A>_<B>`. Sono incluse tutte le adiacenze naturali
richieste: prato↔erba alta, prato↔terra, terra↔pietra, terra↔fango,
prato↔sabbia, neve↔prato, neve↔pietra, ecc.

**Regola di composizione** (quella usata nella mappa di controllo):

1. Le celle di terra si disegnano in ordine di lettura (dall'alto in basso,
   da sinistra a destra), ognuna col suo pezzo di maschera.
2. Per ogni adiacenza ortogonale fra due materiali di terra diversi si
   posa **un solo** overlay: sulla cella disegnata **dopo** (A), verso il
   vicino disegnato prima (B). L'overlay ridipinge la fascia del filo di A
   (dal margine esterno fino a ~58 px dentro la cella) con la texture di B
   che sfuma entrando, granelli sparsi nella tinta di B e un'ombra morbida
   sulla linea di giunzione: il filo netto di A sparisce e i due materiali
   si compenetrano.
3. L'overlay è consegnato in orientamento **nord**; per gli altri lati si
   ruota di 90° in 90° (l'ancora resta al centro della cella).
4. **Acqua**: nessun overlay. L'acqua si disegna dopo tutti i materiali di
   terra: il suo interno copre i fili dei vicini verso di lei e la sua riva
   (schiuma + bagnato + sabbia) si dipinge sopra gli interni dei vicini.
   Così è coperta anche la coppia sabbia↔acqua.
5. **Strade/sentieri**: nessun overlay, vedi la regola sopra.
6. Contatti solo diagonali fra materiali diversi: nessun pezzo dedicato
   (limite dichiarato); li ammorbidiscono solo i veli dei pezzi di bordo.

Nella mappa di controllo la regola produce 33 overlay; l'audit
indipendente li ha ricontati tutti (33 attesi / 33 posati).

## Ordine di disegno completo (C1 + C2)

1. pieni del vuoto per profondità → 2. ombre lunghe (pareti, ponti,
cascata esclusa) sul fondo → 3. overlay del vuoto → 4. pareti →
5. materiali di terra in ordine di lettura → 6. overlay di transizione →
7. acqua → 8. strada, poi sentiero → 9. **cascata** (foglio, poi velo e
schiuma alla base) → 10. ponti (di corda C1, di pietra, rotto) →
11. griglia sulle celle calpestabili → 12. oggetti esistenti → 13. pedine.

## Mappa di controllo

Schema 9×11 (`.`=prato `e`=erbaalta `t`=terra `s`=sabbia `p`=pietra
`f`=fango `n`=neve `a`=acqua `r`=strada `h`=sentiero `L`=vuoto `D`=ponte di
pietra `B`=ponte rotto `W`=cascata; `M F S 1 2` = prato con gli oggetti e
le basi esistenti):

```
M..2.ee.F
....ee.FF
nn...tt..
n.S.tt...
...rrrr..
.ppr.aass
.pp..aas.
LLDLBLWLL
LLDLBLLLL
.hhff....
F...1...M
```

Esercita: 9 materiali in zone con transizioni su ogni confine; la strada
che attraversa prato e terra e tocca la pietra, con gamba verticale ruotata;
il sentiero che attraversa prato→fango e approda al ponte di pietra; il
lago 2×2 con riva verso sabbia, prato e vuoto (sotto la cella d'acqua a
sud-ovest c'è una parete; dalla cella a sud-est cade la cascata); ponte di
pietra e ponte rotto sulla fascia di vuoto a due righe; la cascata sul
filo. Audit indipendente della composizione (maschere, pezzi, overlay,
pareti, ponti ricalcolati da schema): **0 discrepanze**.

Nota: nella fascia di vuoto tutte le celle sono a distanza 1 dal bordo
(profondità «chiaro»); le profondità medio/fondo compaiono solo nello
sfondo dimostrativo fuori dal blocco 9×11, che **non fa parte del kit**
(la cornice vera è la Consegna 3).

## Verifiche (report completo in `lavoro/report_verifica.json`)

- Round-trip WebP ↔ `.webp.b64` ↔ master PNG: **279/279** pezzi e 2/2
  fogli di controllo identici ai pixel (lossless, `exact=True`).
- Giunte dei pieni (salto sul bordo ÷ passo medio interno; ~1 = invisibile):
  la maggior parte fra 0,74 e 1,35. Valori più alti dichiarati:
  `acqua_fill_b` [1,79 / 1,42] (un gruppo d'onde attraversa il bordo; nei
  mosaici 2×2 non si vede una linea), `neve_fill_a` x 1,52,
  `pietra_fill_a` y 1,44, `erbaalta_fill_a` y 1,34. **Strada**: giunta y
  1,67–1,96 (i solchi chiudono sul bordo trasversale): lungo il senso di
  marcia (x) 0,98–1,57; la giunta trasversale si nota solo impilando pieni
  di strada in verticale senza rotazione, caso che la regola delle gambe
  verticali ruotate evita.
- Bordi: nucleo calpestabile (cella ristretta di 34 px) alfa 255 in tutti
  i pezzi campione dei 9 materiali; copertura del margine sui lati di filo
  0,54–0,70 per le famiglie a rupe (come il prato C1), 0,37–0,41 per
  l'acqua (la riva è più stretta del filo di rupe).
- Cascata: chiusura del loop esatta (frame 7 = frame 1, diff. max 0 alla
  costruzione); coerenza fra frame consecutivi diff. media 2,0 / max 18.
- Armonizzazione dei toni: i 4 campi di ogni materiale generato
  condividono la stessa media RGB, così pieni e interni dei bordi non
  fanno effetto scacchiera.

## Derivazioni dichiarate

- **Neve**: derivata dai campi del prato C1 (la luminanza del prato fa da
  rilievo: tinta bianco-azzurra, ombre azzurre nelle conche, scintillii
  sparsi deterministici).
- **Strada**: derivata dai campi della terra (due solchi toroidali lungo
  x, fascia centrale polverosa, granelli d'erba ai bordi).
- **Sentiero**: miscela dei campi di sabbia e terra, schiarita, con
  ciottoli e banda centrale d'usura.
- I master dipinti di erbaalta, terra, sabbia, pietra, fango e acqua sono
  nuovi, generati nello stile della Consegna 1; i campi sono resi senza
  cuciture con lo stesso metodo C1. Il ponte in pietra e la cascata
  vengono da master dipinti ritagliati su magenta (come il ponte di corda
  C1); il ponte rotto è costruito dal master del ponte di corda C1.

## Limiti dichiarati

- Gli overlay di transizione ridipingono la fascia del filo con la texture
  del vicino, ma la *fase* della texture non continua con la cella vicina:
  con la sfumatura non si nota; a forte ingrandimento la grana cambia
  registro sulla linea di giunzione.
- Le celle di curva della strada tengono l'orientamento base dei pezzi:
  i solchi non «girano» dentro la cella di curva (la curva si legge dal
  percorso delle celle, non dai solchi).
- La neve è il materiale più uniforme del set: letta da lontano tende a
  una macchia chiara; il rilievo si vede soprattutto nelle ombre azzurre
  delle conche.
- Il foglio della cascata è una texture che scorre: da fermo, a forte
  ingrandimento, si intravede una lieve banda orizzontale dove l'ombra
  dell'overlay del vuoto passa dietro il foglio semitrasparente.
- Testate orizzontali del ponte in pietra e monconi orizzontali del ponte
  rotto sono rotazioni esatte dei verticali; la testata sud del ponte in
  pietra è un pezzo proprio (taglio netto + trave disegnata), non lo
  specchio della nord.
- I contatti solo diagonali fra materiali diversi non hanno pezzi dedicati
  (vedi Transizioni, punto 6).
- Come in C1: le giunzioni con 3+ materiali su una cella ammettono più
  overlay sovrapposti; la precedenza è dell'adiacenza ortogonale.

## File

- 279 pezzi `.webp` + `.webp.b64` in questa cartella (vedi `elenco.txt`,
  564 righe con i fogli di controllo).
- `controllo/mappa_controllo.png` e `controllo/ritaglio_cascata.png`,
  anche in `.webp`; la mappa supera la soglia di caricamento ed è spezzata
  in `controllo/mappa_controllo.webp.b64.1/.2/.3`, da concatenare in
  ordine e decodificare.
- Script e master in `lavoro/` (`prep2.py`, `build_kit2.py`,
  `compose_controllo2.py`, `encode.py`, `verify_kit2.py`,
  `report_verifica.json`, `master/`, `src/`, `gen/`).

STATO: pronto
