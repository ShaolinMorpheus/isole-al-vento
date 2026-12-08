# Stendardi — Lotti 1+2 — Isole al Vento

**Data:** 8 dicembre 2026 — **STATO: pronto** (verdetto utente pendente)

## Cosa c'è in questa cartella

Rifacimento completo del Lotto 1 + Lotto 2 (ultimi 2 stendardi). I drappi
sono dipinti ad acquerello veri, generati con lo strumento di generazione
immagini e composti dentro la maschera del drappo oro.

- 14 bandiere `bandiera_<nome>_<1|2>.png` — 256×344, 2 fotogrammi animati
- 8 icone `icona_<nome>.png` — 160×160, solo drappo senza asta
  (`icona_oro.png` ricavata dalla bandiera oro esistente, stesso metodo)
- ogni PNG ha il suo `.b64` a riga singola (round-trip verificato 23/23,
  controllo incluso)
- `elenco.txt` — lista dei 22 file consegnati
- `controllo/controllo.png` (+ `.b64`) — foglio di controllo: 7 stendardi
  interi + riga leggibilità ~50 px + 8 icone
- `lavoro/` — script e sorgenti (vedi sotto)

## I 7 stendardi

| Stendardo | Drappo | Emblema | Mediana colore drappo |
|---|---|---|---|
| onda | azzurro mare saturo | onde bianche stilizzate | RGB (41, 162, 201) |
| bosco | verde foresta saturo | grande pino al centro | RGB (45, 122, 66) |
| fuoco | rosso-arancio saturo | grande fiamma gialla centrale | RGB (244, 60, 0) |
| rosa | BLU NOTTE scuro | Rosa dei Venti, stella a 8 punte oro e azzurro chiaro | RGB (14, 31, 55) |
| corona | bianco luminoso, riflessi oro | corona alata dorata, luminosa, non minacciosa | RGB (233, 217, 178) |
| gelo | bianco-azzurro ghiaccio | grande cristallo di ghiaccio, scintille dorate al centro | RGB (206, 219, 220) |
| tempesta | blu scuro temporalesco | grande fulmine giallo + nuvola grigia in alto | RGB (144, 143, 99) * |

\* La mediana della tempesta è dominata dal fulmine giallo e dal lavaggio
chiaro in alto a sinistra; il fondo blu scuro è RGB ~ (30, 50, 95).

**Bordi:** tutti con bordo dorato tutt'intorno, tranne **gelo** che ha il
bordo argento richiesto dal brief, con un sottile filo dorato di 2 px
subito dentro l'argento (più il pomo dorato e le scintille dorate nel
cristallo): resta riconoscibile come bandiera del giocatore (vedi
RISPOSTA.md). Luce alto-sinistra, niente contorni scuri, nessun testo.
Asta, pomo, base e ombra sono pixel-identici alla bandiera oro (diff 0
fuori dalla finestra del drappo, verificato su tutti e 14 i fotogrammi).

## Metodo (lavoro/build_stendardi_v2.py + build_stendardi_lotto2.py)

- Drappo generato ad acquerello per stendardo (`lavoro/drapes_raw/`,
  uno per stendardo; la rosa è la v2 rigenerata — la v1 aveva l'interno
  blu medio invece che blu notte ed è scartata ma conservata).
- Mappatura nel bbox della maschera del drappo oro di ciascun fotogramma,
  con overscan orizzontale 1,38× e ritaglio centrale (il drappo generato
  è 3:1, il drappo oro ~1,56:1 — vedi RISPOSTA.md per il compromesso).
- Pieghe dalla luminanza del drappo oro, texture acquerello a macchie con
  stesso seme nei 2 fotogrammi, bordo dorato ~5 px sul perimetro.
- Fotogramma 2: stesso drappo con deformazione ondulatoria orizzontale
  sinusoidale (ampiezza 3 px) + maschera/pieghe dell'oro 2; l'emblema non
  cambia forma tra i fotogrammi.
- Si dipinge SOLO dentro la maschera: niente banda nera in alto.
- `lavoro/build_stendardi.py` è lo script v1 buttato, conservato solo
  come riferimento; `lavoro/controllo.py` genera il foglio di controllo;
  `lavoro/build_stendardi_lotto2.py` costruisce solo gelo e tempesta
  (stesso metodo v2, con la variante bordo argento+filo oro per il gelo)
  e NON tocca i file del lotto 1 né riscrive elenco.txt.

## Verifiche eseguite

- diff asta/base vs oro = 0 fuori dal drappo per tutti e 14 i fotogrammi
- misure 256×344 (bandiere) e 160×160 (icone)
- round-trip `.b64` identico su 23/23 file
- ispezione visiva di ogni drappo a grandezza intera (fotogrammi 1 e 2)
  e a zoom sul drappo
- leggibilità a ~50 px: emblema riconoscibile per colore e sagoma;
  perfettamente leggibile nelle icone 160×160; tempesta confrontata
  a 50 px con la bandiera nemica blu (fulmine giallo ben visibile)
- zero pixel quasi-neri in gelo e tempesta
- file del lotto 1 byte-identici prima/dopo il lotto 2 (sha256): tutti
  i 16 PNG/.b64 del lotto 1, i drappi grezzi e build_stendardi_v2.py
  invariati; cambiati solo i 5 file che il lotto 2 doveva aggiornare
  (LEGGIMI.md, elenco.txt, controllo.py, controllo.png e .b64) più un
  .pyc rigenerato dall'import dello script v2

## Limiti noti

Vedi RISPOSTA.md: schiacciamento orizzontale ~28% sui drappi 3:1,
pino del bosco più latifoglia che pino stretto, stella della rosa e corona
un po' piccole nel drappo, a 50 px l'emblema si legge soprattutto per
colore e sagoma.

Lotto 2: il cristallo del gelo è un po' piccolo nel drappo (come la
corona del lotto 1) e il suo cuore dorato è un dettaglio piccolo; la
nuvola della tempesta è presente ma secondaria rispetto al fulmine e
la punta del fulmine tocca il bordo inferiore del drappo. Entrambi gli
stendardi restano riconoscibili a 50 px per colore e sagoma.
