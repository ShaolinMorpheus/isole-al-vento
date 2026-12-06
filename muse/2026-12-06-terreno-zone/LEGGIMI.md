# Terreno a zone (senza altezze) — Gruppo A

Campo tutto alla stessa quota: niente livelli di altezza. L'erba e gli alberi
che ci sono già (texture di `2026-11-29-terreno-zone-v1`, oggetti Gruppo 2)
**non cambiano**: questi pezzi sono nuovi e accordati su di loro — stessa
palette misurata (erba media RGB ≈ 105/142/41, terra ≈ 145/104/65, pietra
≈ 145/137/122, fango ≈ 107/82/54, sabbia di riva ≈ 216/194/146, acqua
≈ 44/158/186), stessa luce da alto-sinistra, stessa grana acquerello, niente
contorni scuri.

**Casella di lavoro 256×192** (logica 128×96, lavoro a 2×). Ogni pezzo è un
WebP lossless + `.webp.b64` su una riga (eccezione: `controllo/mappa_controllo.png.webp.b64` supera da solo il limite di invio ed è spezzato in 4 parti numerate `.1`–`.4` da concatenare in ordine e poi decodificare); i master PNG sono in `lavoro/master/`
(round-trip verificato: WebP e .b64 decodificano pixel-identici ai master,
54/54 pezzi e 5/5 tavole).

## Come il gioco compone il campo (ordine di disegno per cella)

1. **Texture di zona** della cella (variante e ribaltamenti scelti a hash,
   come già fa il motore: le texture sono senza cuciture anche ribaltate).
2. **Transizioni** dai vicini di materiale diverso (sotto).
3. **Strada** in terra, se la cella è di strada.
4. **Griglia** (timbro chiaro/scuro a scacchiera, sotto).
5. **Dettagli** posati sopra (massi, cespugli, fiori, tronchi).

## 1) Texture di zona — 16, senza cuciture su tutti e 4 i lati

| materiale | varianti | lettura |
|---|---|---|
| `erbaalta_a/b/c` | 3 | erba alta: lame lunghe dipinte; b più chiara/gialla, c più scura con spighe |
| `prato_a/b/c` | 3 | prato corto: lame corte e fini; b più chiara, c con chiazze di trifoglio |
| `terra_a/b` | 2 | terra battuta: sassolini, crepe, scalfitture chiare da calpestio |
| `pietra_a/b` | 2 | ghiaia e lastre viste dall'alto, grigio-bruno caldo |
| `sabbia_a/b` | 2 | sabbia chiara con increspature e granelli |
| `fango_a/b` | 2 | fango scuro e umido con **pozzanghere** specchiate |
| `acqua_a/b` | 2 | acqua turchese come quella attuale; b con schiuma rada |

Lettura della richiesta «almeno 3 varianti per l'erba»: 3 per l'erba alta
**e** 3 per il prato corto (sono due materiali distinti); 2 per tutti gli
altri. Luminosità (media V): erbe 0,49–0,60, terra 0,56–0,60, pietra
0,51–0,52, acqua 0,69–0,72; eccezioni di natura dichiarate come in v1:
fango più scuro (0,41–0,43) e sabbia più chiara (0,82–0,87, vicina alla
vecchia `terreno_sabbia`).

**Cuciture** (rapporto diff. al bordo di ricucitura / diff. interna, da
`lavoro/report_verifica.json`): 11 texture su 16 ≤ 1,10 su entrambi gli
assi; le altre 5 hanno un asse tra 1,31 e 1,72 (`terra_a/b`, `sabbia_b`,
`acqua_a`, `pietra_b`): è un dettaglio (sassolino, crepa) che attraversa il
bordo, non una linea — nei mosaici 2×2 di `controllo/foglio_varianti.png`
non si distingue nessuna cucitura.

## 2) Transizioni — sistema per materiale in ingresso (21 pezzi)

Il pezzo di transizione dipende **solo dal materiale che entra** nella
cella, non dalla coppia: il materiale di base si vede attraverso la parte
trasparente. Per ogni materiale M ci sono 3 pezzi:

- `tr_M_n.webp` — M entra dal bordo **nord**: pieno in alto, bordo
  irregolare (profilo periodico, quindi due pezzi affiancati in orizzontale
  si ricuciono), sfuma a trasparente verso il basso (invasione ≈ 46% della
  cella ± 20%).
- `tr_M_o.webp` — M entra dal bordo **ovest** (stesso sistema, in verticale).
- `tr_M_a.webp` — M occupa un **angolo** (canonico: alto-sinistra), curva
  irregolare sfumata dal bordo superiore a quello sinistro.

Gli altri versi si ottengono per ribaltamento (dichiarato per pezzo):
sud = `_n` ribaltato in verticale; est = `_o` ribaltato in orizzontale;
gli altri 3 angoli = `_a` ribaltato in orizzontale e/o verticale.
Il ribaltamento orizzontale di `_n` (e verticale di `_o`) cambia la fase
del profilo: usandolo a hash lungo un confine lungo, il bordo non si
ripete identico cella dopo cella.

**Matrice delle coppie** (21 coppie possibili tra i 7 materiali): tutte
coperte, perché ogni materiale ha i suoi 3 pezzi in ingresso — per una
coppia A|B si usa `tr_B_*` sulle celle di A e `tr_A_*` sulle celle di B.
Verifica numerica su tutti i 21 pezzi: alfa medio 255 sul lato del
materiale, 0 sul lato opposto (angoli: 255 all'angolo del materiale,
0 all'angolo opposto); il bordo irregolare resta sempre dentro il pezzo.

Regola per gli **angoli** nella composizione: se il vicino diagonale è di
materiale diverso e i due vicini ortogonali adiacenti sono del materiale
della cella, si posa il pezzo `_a` del materiale diagonale sull'angolo
condiviso. **Giunzioni con 3+ materiali**: si può posare più di un overlay
sulla stessa cella (si sommano); se il motore ne vuole uno solo, quello
del vicino ortogonale vince sull'angolo.

Caso speciale **acqua**: i pezzi `tr_acqua_*` portano disegnati il **bordo
di schiuma** sul filo dell'acqua e una **fascia bagnata** semitrasparente
scura (alfa ≤ 85, ~22 px) sul lato trasparente: posati sulla sabbia danno
il passaggio sabbia→acqua completo (sabbia bagnata + schiuma + acqua).
Su basi scure la fascia bagnata quasi non si vede (è una velatura).

## 3) Griglia — ricetta esatta (la «forte» della prova approvata)

- Linee tra le celle: **3 px** (a 2×), colore **#2E3B1E**, alfa **0,55**.
- Tinta a scacchiera: le celle con (colonna+riga) dispari sono velate di
  nero al **7%**, così le celle si distinguono anche dove la linea
  attraversa una zona uniforme.
- Timbri consegnati: `griglia_chiara.webp` (solo linee) e
  `griglia_scura.webp` (linee + velo 7%). Per non raddoppiare le linee sui
  bordi condivisi, il timbro disegna **solo la linea superiore e quella
  sinistra** della cella: il motore timbra ogni cella e chiude una volta
  sola i bordi destro e inferiore dell'intera mappa.
- Leggibilità misurata sulla mappa di controllo (differenza di luminosità
  media tra le linee e l'interno cella, in livelli 0–255; negativo = linee
  più scure): erba alta −16, prato −18, terra −16, pietra −13, sabbia −34,
  acqua −27, fango −11. La griglia si legge su **tutti** i materiali,
  fango compreso (il più debole). Resta griglia di base: selezione ed
  evidenziazione delle caselle raggiungibili le disegna il motore sopra.

## 4) Strada in terra — 7 pezzi overlay (trasparenti)

Strada larga **100 px** (50 logici), centrata: tocca i bordi della cella
esattamente al centro con la larghezza piena (verificato: alfa 255 al
centro di ogni bordo toccato, 0 agli altri). Riempimento = texture
`terra_a` schiarita, con due solchi di ruota scuri e bordi irregolari
(ondulazione periodica, quindi la strada continua uguale nelle celle
successive dello stesso verso).

| pezzo | collega | note |
|---|---|---|
| `strada_dritta_v` | nord–sud | |
| `strada_dritta_o` | ovest–est | |
| `strada_curva_ne` | nord–est | |
| `strada_curva_no` | nord–ovest | specchio di `_ne` |
| `strada_incrocio_t_o` | ovest–est + stelo a sud | ribaltata in verticale = stelo a nord |
| `strada_incrocio_t_v` | nord–sud + stelo a est | ribaltata in orizzontale = stelo a ovest |
| `strada_incrocio_x` | tutti e quattro | |

Le curve verso sud sono le `_ne/_no` ribaltate in verticale.

## 5) Dettagli da posare — 8 pezzi overlay (trasparenti, 256×192)

Ancora per tutti: **base-centro dell'oggetto a (128, 176)** nella tela del
pezzo — si posa con l'ancora sul centro-basso della cella. Ombra morbida
inclusa nel pezzo (ellisse sfumata, alfa ≈ 0,22, spostata in basso a
destra, luce da alto-sinistra) per massi, cespugli e tronchi; i fiori
sono chiazze piatte senza ombra.

- `masso_a` (gruppo di 2–3 massi), `masso_b` (masso singolo grande)
- `cespuglio_a`, `cespuglio_b` (con bacche rosse)
- `fiore_a` (bianchi e gialli), `fiore_b` (rosa e viola) — chiazze fiorite
- `tronco_a` (tronco steso con taglio ad anelli e muschio), `tronco_b`
  (tronco in diagonale + ceppo)

## Tavole di controllo (`controllo/`, PNG + `.webp.b64`)

- `mappa_controllo.png` — mappa **16 colonne × 11 righe** costruita solo
  con i pezzi consegnati e le regole sopra: metà sinistra erba alta e
  prato, centro terra/pietra/fango, destra sabbia che scende in acqua;
  strada orizzontale al centro con diramazione a T verso nord e curva a
  sud-ovest; transizioni su tutti i confini, griglia attiva, 11 dettagli
  posati. Tre zone richieste abbondantemente superate: i materiali in
  mappa sono tutti e 7.
- `foglio_varianti.png` — le 16 texture in mosaico 2×2, in ordine di
  lettura: erbaalta a/b/c, prato a/b/c, terra a/b, pietra a/b, sabbia
  a/b, fango a/b, acqua a/b.
- `foglio_sistema.png` — per ogni materiale (righe, dall'alto: erbaalta,
  prato, terra, pietra, sabbia, fango, acqua): a sinistra il pezzo `_n`,
  a destra il pezzo `_a`, posati su `prato_a` (acqua su `sabbia_a`).
  Erba su erba quasi non si vede: è giusto, sono materiali fratelli.
- `foglio_strade.png` — i 7 pezzi strada su prato, nell'ordine della
  tabella sopra. `foglio_dettagli.png` — gli 8 dettagli su erba, in
  ordine: masso a/b, cespuglio a/b, fiore a/b, tronco a/b.

## Limiti dichiarati

- La parte piena dei pezzi di transizione usa la **variante a** del
  materiale in ingresso: la fase della texture non è allineata con quella
  della cella vicina dello stesso materiale. Con bordo irregolare e
  sfumatura non si nota, ma a guardare da vicinissimo lame e sassolini
  non continuano attraverso il confine.
- Acqua con 2 sole varianti: su laghi grandi i gruppi di onde tendono a
  ripetersi (mitigato da ribaltamenti e varianti alternate a hash).
- Le transizioni tra erba alta e prato sono volutamente tenui (due verdi
  fratelli): il confine si legge dalla diversa lunghezza delle lame, non
  dal colore.
- I pezzi `_a` (angolo) non sono periodici: sono pensati per essere
  posati singoli, non affiancati in serie sullo stesso angolo.
- La mappa di controllo usa le regole dichiarate con hash
  `((x*73856093)^(y*19349663))` per varianti e ribaltamenti, come il
  motore: è una verifica del sistema, non una mappa di gioco.

Script: `lavoro/build_terreno_zone.py` (costruzione),
`lavoro/compose_controllo.py` (tavole), `lavoro/verify_terreno_zone.py`
(verifiche; esito in `lavoro/report_verifica.json`).

STATO: pronto
