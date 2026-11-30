# Mondo 10 · Scena 5 «Il drago è libero» — consegna (Muse)

Quinta scena del Mondo 10 «Occhio del Ciclone», aggiunta alle 4 della
consegna `muse/2026-11-29-scene-mondi-2-10/`: stessa tecnica (UNA madre
dipinta 840×1200, 5 livelli DERIVATI per ritaglio + ricostruzione), stessa
palette del mondo (nuvole, pietra sospesa, luce dorata, parete della
tempesta), stessi personaggi. 5 PNG 840×1200 con `.b64` a riga singola +
foglio di controllo in `controllo/`. Script e madre in `lavoro/`
(`prepara_m10_s5.py`, `processa_m10_s5.py`, `pacchetto_m10_s5.py`,
`master_m10_s5.png`, `report_m10_s5.json`).

**Ordine di disegno (come tutto il Mondo 10)**: cielo → lontano → terreno →
nuvole → vicino.

## La scena

L'isolotto sospeso nell'occhio del ciclone, DOPO la battaglia. La parete
della tempesta si ritira ai bordi e si apre in alto, dove la luce dorata
entra e il cielo si schiarisce. Il **drago rosso è libero**: ali spiegate
per intero, corpo in diagonale che sale verso la Rosa, testa alta — sano,
senza graffi, senza ali piegate, senza fili di luce che lo legano (il
contrario deliberato della S3, dove era ferito dietro al Signore). La
**scheggia più grande** si è staccata dal suo collo e vola a mezz'aria
verso la **Rosa dei Venti**, che splende nel cielo in alto a destra con la
corona di rombi colorati; dietro la scheggia resta una scia morbida di
scintille dorate. In basso, sull'isola sospesa, la **Compagnia dell'Alba
di spalle** guarda in alto: guerriero dal mantello rosso, **Mira**
(cappello e mantello blu), figura verde col bastone, guaritrice gialla.

## Livelli (840×1200)

1. `m10_s5_1_cielo.png` — OPACO. Cielo a texture dalla madre (deroga
   dichiarata, come tutte le scene del Mondo 10): parete della tempesta
   che si apre, luce dorata, i raggi della Rosa e la **scia di scintille**
   della scheggia — luce diffusa dipinta nel cielo, come i raggi in S4.
2. `m10_s5_2_nuvole.png` — veli di nube chiara che scorrono davanti:
   fascia a mezza altezza (y 610–790) e nubi sotto l'isola (y 1036–1200).
3. `m10_s5_3_terreno.png` — il MARE DI NUVOLE, base con i bagliori
   dorati; RGB ricostruito sotto le figure del vicino.
4. `m10_s5_4_lontano.png` — drago libero, scheggia (col suo bagliore
   nell'alfa), Rosa dei Venti (medaglione + corona di rombi, col suo
   bagliore nell'alfa), i tre isolotti laterali e l'isola principale.
5. `m10_s5_5_vicino.png` — la Compagnia di spalle sull'isola. Le ombre di
   contatto delle figure restano nel terreno.

## Posizioni misurate (quadro 840×1200, centro = 420)

- **Drago**: centroide (303, 290), sagoma (59, 147)–(608, 512) — in alto
  a sinistra, in salita diagonale verso la Rosa.
- **Scheggia**: centroide (528, 363), sagoma (489, 298)–(566, 429) — a
  mezz'aria tra il collo del drago e la Rosa.
- **Rosa dei Venti**: centroide maschera (586, 166), sagoma
  (490, 67)–(685, 267); medaglione centrato a (582, 167), raggio 66,
  corona di 16 rombi colorati misurati uno a uno.
- **Compagnia**: centroide (386, 861), sagoma (142, 728)–(592, 958);
  **Mira** centroide (366, 867), seconda da sinistra, leggibile per
  cappello e mantello blu.
- **Isola principale**: centroide (433, 1014), sagoma (41, 910)–(812, 1172).

## Verifiche

- Dimensioni esatte: 5 livelli 840×1200; alfa del cielo 255 ovunque
  (opaco).
- **Ricomposizione** dei 5 livelli contro la madre, diff media assoluta
  0–255, misurata sui livelli finali salvati: **0,70** (serie Mondo 10:
  0,29–0,68; nel foglio `controllo/ricomposta_m10_s5.png` madre e
  ricomposizione sono affiancate e indistinguibili a occhio).
- Round-trip `.b64`: tutti i 6 file (5 livelli + foglio di controllo)
  verificati byte per byte. Totale consegna: ~12,9 MB di `.b64`.

## Limiti dichiarati

- Cielo ricostruito come texture dalla madre (deroga, come S1–S4 del
  Mondo 10): cielo strutturato a tutta altezza — parete della tempesta
  che si apre e luce dorata —, un gradiente lo appiattirebbe.
- La scia di scintille sta nel cielo e non nel lontano: è luce diffusa,
  come i raggi della Rosa in S4. Una prima prova con la scia ritagliata
  nel lontano è stata scartata (il cancello prendeva anche le nubi
  illuminate e formava un nastro pieno e rigido). Il bagliore della
  scheggia nel lontano mantiene il legame visivo tra scheggia e scia.
- La corona dipinta della Rosa ha 16 rombi decorativi; le dieci schegge
  canoniche sono nella consegna separata della Rosa (come già in S4).
- La scheggia dipinta è un diamante tozzo e luminosissimo, più «gemma»
  del rombo alto di S1/S3: si legge come la scheggia più grande per la
  luce, la posizione tra drago e Rosa e la scia che la segue.
- Le figure stanno spalla a spalla e si toccano nella maschera del
  vicino (ritratto di gruppo di spalle, come S2/S4); un piccolo gruppo
  di scintille accanto alla coda è incluso nella maschera del drago:
  in parallasse si muove con lui, invisibile a occhio.

STATO: pronto
