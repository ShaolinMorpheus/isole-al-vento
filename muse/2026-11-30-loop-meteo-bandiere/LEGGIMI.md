# Loop meteo e bandiere — correzione del pilota animazioni

Consegna di correzione per i due difetti trovati in gioco sul pilota
`2026-11-30-animazioni-scene` (Mondi 1 e 3):

1. **Pioggia e neve**: i vecchi loop si vedevano ripartire. Rifatti da zero
   con avvolgimento esatto su entrambi gli assi e chiusura esatta.
2. **Bandiere**: il movimento era un'onda applicata a un panno fermo.
   Rifatte come animazione vera: il panno è **ri-renderizzato a ogni frame**.

Per ogni PNG c'è il gemello `.b64` a riga singola (round-trip verificato
byte per byte su tutti i 99 file, controlli inclusi). Nomi dei file nuovi
in `elenco.txt` (86 PNG). Script in `lavoro/`.

---

## Parte 1 — Pioggia e neve rifatte

Mondi che usano loop di precipitazione (inventario verificato sulle
consegne `2026-11-29-scene-mondi-2-10`): **Mondo 4** `m4_pioggia`,
**Mondo 7** `m7_pioggia`, **Mondo 6** `m6_neve`. Nessun altro mondo ha
loop pioggia/neve. Le vecchie versioni erano precipitazione pura (i lampi
sono il loop separato `m{w}_fulmine`, che non cambia): anche le nuove
sono **precipitazione pura**, nessun elemento che compare o scompare.

| loop | tile | frame | fps consigliati | tinta |
|---|---|---|---|---|
| `m4_pioggia_1..10.png` | 420×600 trasparente | 10 | 10 | strisce chiare (187,199,207), tempesta |
| `m7_pioggia_1..10.png` | 420×600 trasparente | 10 | 10 | appena violacea (194,188,210) |
| `m6_neve_1..10.png` | 420×600 trasparente | 10 | 8 | fiocchi bianco-azzurri (233,240,250) |

**Metodo (avvolgimento esatto).** Ogni elemento è disegnato con wrap
(9 copie agli offset del tile) e in un ciclo percorre un **multiplo intero
dell'altezza del tile** (600 px): ciò che esce in basso rientra in alto
nella stessa x, popolazione costante, nessun pop-in/pop-out.

- Pioggia: caduta verticale (come le tile consegnate), strisce inclinate
  di **17,4° dalla verticale** — angolo misurato sulle tile consegnate.
  3 profondità: fondo 170 gocce (60 px/frame = 600/ciclo, strisce ~13 px,
  alfa 50–85), medio 95 (120 px/frame = 1200/ciclo, ~20 px, alfa 90–135),
  fronte 44 (240 px/frame = 2400/ciclo, ~30 px, alfa 135–180).
- Neve: fiocchi morbidi a gradiente radiale. 3 profondità: fondo 100
  (r ~1,3 px, 60 px/frame, alfa 85–135), medio 60 (r ~2,2 px,
  120 px/frame, alfa 125–175), fronte 26 (r ~3,6 px, 120 px/frame,
  alfa 165–215). Oscillazione laterale sinusoidale con **esattamente
  1 periodo per ciclo** (ampiezza 3/6/9 px per profondità): deriva netta
  zero, la fase si richiude su se stessa.

**Verifiche (numeriche, `lavoro/report_verifica.json`).**

- Chiusura: frame 11 generato e confrontato col frame 1 → **diff media
  0,0** per tutti e tre i loop.
- Cuciture del mosaico (diff media assoluta 0–255 tra la colonna/riga di
  bordo e la sua vicina nel mosaico, contro la diff media tra colonne/righe
  interne): pioggia M4 verticale 4,83 contro 14,39 interna (rapporto 0,34),
  orizzontale 9,91 contro 9,19 (1,08); pioggia M7 verticale 2,24 contro
  13,96 (0,16), orizzontale 7,10 contro 9,06 (0,78). In percentile: la
  cucitura verticale della pioggia è più liscia del 97–99,8% delle coppie
  di colonne interne — nessuna linea visibile. Neve: verticale 4,62 contro
  2,63 (1,76; percentile 90,7), orizzontale 3,36 contro 2,62 (1,28) —
  vedi la nota onesta in RISPOSTA.md.
- Fogli `controllo/m4_pioggia_tile2x2.png`, `m7_pioggia_tile2x2.png`,
  `m6_neve_tile2x2.png`: frame 1 e frame 6 in mosaico 2×2 su fondo scuro.

Nessuna ancora: i tile si ripetono a copertura dello schermo (840×1200 =
2×2 esatti), sopra i livelli di scena, come le versioni precedenti.

---

## Parte 2 — Bandiere ri-animate

**Metodo.** Il panno è ri-renderizzato a ogni frame da un modello a
coordinate di tessuto (s = attaccatura→punta, t = alto→basso): onda
viaggiante ψ(s) = 2π·(onde·s) − fase, ampiezza crescente verso la punta
A(s) = Amax·s^1,3 (attaccatura quasi ferma, punta con movimento pieno),
sagoma ricalcolata a ogni frame (centro, bordi con sfasamento proprio,
accorciamento per raccoglimento del tessuto), **ombreggiatura ricalcolata
dalla pendenza dell'onda** (le facce verso la luce si schiariscono, le
pieghe in ombra si scuriscono). La grana del tessuto e l'emblema vivono
nello spazio (s,t) e si deformano col panno. 8 frame, fase 2π·f/8:
**frame 9 = frame 1, diff media 0,0 verificata per ogni loop**.

Prova che non è un panno fermo spostato: diff media tra frame consecutivi
e sovrapposizione (IoU) delle sagome tra frame 1 e frame 5 — oro M1:
diff 14,06, IoU 0,674; bandierine: diff 7,4–12,9, IoU 0,60–0,64; M4:
diff 5,74, IoU 0,703. Le sagome cambiano davvero forma a ogni frame.

### Bandiere consegnate

Stesse coordinate (x, y, w, h) e stesso ordine di disegno del pilota;
l'asta resta nella scena pulita, il loop è solo il panno. I nomi sono
quelli del pilota: i file **sostituiscono** i loop del pilota.

| loop | scena | x | y | w | h | frame | fps | note |
|---|---|---|---|---|---|---|---|---|
| `loop_m1_s1_bandiera` | M1 S1 | 378 | 689 | 160 | 160 | 8 | 8 | panno oro, isolotto in primo piano |
| `loop_m1_s3_bandiera` | M1 S3 | 140 | 786 | 160 | 160 | 8 | 8 | panno oro, isolotto |
| `loop_m1_s4_bandiera` | M1 S4 | 433 | 656 | 160 | 160 | 8 | 8 | panno oro, isolotto |
| `loop_m1_s3_bandierina1` | M1 S3 | 317 | 390 | 57 | 25 | 8 | 10 | bandierina nera a coda di rondine, nave sinistra |
| `loop_m1_s3_bandierina2` | M1 S3 | 564 | 458 | 75 | 41 | 8 | 10 | nave centrale |
| `loop_m1_s3_bandierina3` | M1 S3 | 709 | 346 | 59 | 39 | 8 | 10 | nave destra |
| `loop_m4_s4_bandiera` | M4 S4 | 356 | 994 | 84 | 64 | 8 | 8 | panno oro piccolo sull'isolotto sfocato, vedi sotto |

- **Panno oro M1**: profilo di riposo = sagoma del frame consegnato con le
  scene di Mondo 1 (detrendizzata), colore oro misurato (244,188,65).
  Nel riquadro il panno parte da x=3, lungo 145 px, come il loop originale.
- **Bandierine M1 S3**: le dipinte **hanno il teschio** — verificato sulle
  madri ingrandite: bandierina nera a coda di rondine con teschio bianco
  vicino all'attaccatura, su tutte e tre le navi. Le nuove lo ridisegnano
  nello spazio del panno (glifo semplificato: cranio, mascella, occhiaie)
  e lo deformano col tessuto. Profili parametrici tarati sulle misure dei
  frame del pilota (attaccatura, altezza, lunghezza per ciascuna).
- **Mondo 3: nessuna bandiera.** Inventario su tutte e 4 le madri: non c'è
  nessun panno oro né asta con drappo in nessuna scena del Mondo 3 (solo
  fucina, pozze di lava, Re, drago). Niente da rifare e nessuna pulita da
  aggiornare.
- **Mondo 4 S4**: nella madre l'asta dorata sull'isolotto in primo piano
  **ha già un piccolo panno dipinto** (~34×24 px, sfocato perché il primo
  piano è fuori fuoco). Misure sulla madre: asse dell'asta x≈363, pomello
  y≈996, base y≈1082. Il loop è disegnato **a quella scala** (riquadro
  84×64 a (356,994), attaccatura a x=7 del riquadro, panno lungo 38 px) con
  una sfocatura di 0,6 px dichiarata, per stare nel primo piano sfocato.
  **Attenzione**: nei livelli consegnati del Mondo 4 l'asta è quasi del
  tutto assente — nel `m4_s4_5_vicino` resta solo un piccolo resto dorato
  a (358–365, 1074–1081) — e il Mondo 4 non ha una scena pulita. Il loop
  diventa utilizzabile quando il Mondo 4 avrà la sua pulita con l'asta
  ripristinata alla posizione misurata; il foglio
  `controllo/composta_m4_s4_bandiera.png` lo mostra posato sulla madre
  (prova di posizione e scala).

Ordine di disegno M1 S3 (invariato dal pilota): vele3 → vele2 → vele1 →
bandierina1/2/3 → schiuma1/2/3 → bandiera.

### Fogli di controllo bandiere

- `controllo/striscia_m1_bandiera_oro.png` — gli 8 frame del panno oro.
- `controllo/striscia_m1_s3_bandierina1/2/3.png` — gli 8 frame ingranditi.
- `controllo/striscia_m4_s4_bandiera.png` — gli 8 frame ingranditi ×3.
- `controllo/composta_m1_s1/s3/s4_bandiera.png` — pulita del pilota +
  frame 1 pilota | pulita + frame 1 nuovo.
- `controllo/composta_m1_s3_bandierine.png` — ritaglio navi: pilota | nuove.
- `controllo/composta_m4_s4_bandiera.png` — frame 1 sulla madre di M4 S4.

---

## Parte 3 — Inventario delle altre bandiere (NON consegnate)

Bandiere trovate nelle scene dei Mondi 1–10 e **non** rifatte in questa
consegna. Coordinate del solo panno, in coordinate di scena 840×1200.

| mondo/scena | bandiera | x | y | w | h | stato |
|---|---|---|---|---|---|---|
| M4 S2 | bandierina triangolare rosa pallido/crema, nave destra, vola a sinistra | 403 | 215 | 46 | 20 | solo dipinta (in lontano) |
| M4 S2 | bandierina rosa pallido, nave sinistra, albero maestro, vola a sinistra | 163 | 314 | 44 | 17 | solo dipinta (in lontano) |
| M4 S2 | bandierina rosa pallido, nave sinistra, secondo albero, vola a sinistra | 132 | 337 | 34 | 15 | solo dipinta (in lontano) |
| M4 S3 | bandiera rettangolare blu-grigio scuro, ammiraglia, vola a sinistra | 123 | 197 | 143 | 71 | solo dipinta (in lontano) |
| M8 S4 | panno dorato su asta accanto alla Compagnia | 618 | 515 | 160 | 160 | **loop già esistente** `m8_bandiera` (metodo vecchio) |
| M10 S2 | panno dorato su asta, specchiato (vola a sinistra) | 565 | 468 | 160 | 160 | **loop già esistente** `m10_bandiera` (metodo vecchio) |

Le coordinate M4 S2/S3 sono stime da ritagli ingranditi delle madri
(±5–6 px: panni piccoli e sfocati), non misure da segmentazione.

**Nessuna bandiera** (verificato sulle madri): Mondo 2 (tutte le scene),
Mondo 3 (tutte), Mondo 5 (tutte — già dichiarato nella sua consegna),
Mondo 6 (tutte; la sciarpa rossa del pattinatore in S2 è un indumento,
non una bandiera), Mondo 7 (tutte), Mondo 8 S1–S3, Mondo 9 (tutte),
Mondo 10 S1, S3, S4 e S5, Mondo 4 S1 (le navi hanno le cime degli alberi
nude), Mondo 1 S2.

---

## Limiti dichiarati

- Il panno nuovo è renderizzato a programma (modello parametrico d'onda +
  ombreggiatura dalle pieghe + grana fissa nello spazio del tessuto): la
  superficie è più liscia e pulita del panno dipinto originale, con meno
  texture d'acquerello. Sagoma, pieghe e ombre però sono ricalcolate a
  ogni frame — non è lo stesso disegno spostato.
- Pioggia: dentro ogni strato di profondità tutte le gocce condividono la
  velocità dello strato (3 velocità in tutto); variano lunghezza e alfa.
  Anche le tile consegnate si muovevano come un unico campo.
- Pioggia: la caduta è verticale e l'inclinazione sta nel disegno delle
  strisce (17,4°), stessa scelta delle tile consegnate.
- Neve, cucitura verticale frame 1: la misura grezza (4,62) sta al
  percentile 90,7 delle diff tra colonne interne — dettaglio in
  RISPOSTA.md; l'avvolgimento è esatto per costruzione e nel mosaico 2×2
  non si vede nessuna linea.
- Il teschio delle bandierine è un glifo ridisegnato semplificato, più
  rotondo di quello dipinto; a misura di gioco (75×41) si legge come
  teschio senza ambiguità.

STATO: pronto
