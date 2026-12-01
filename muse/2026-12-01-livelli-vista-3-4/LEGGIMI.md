# Livelli 1-1, 1-2, 1-3 in vista 3/4 dipinta — pezzi separati su griglia esatta

## ⚠ PROVA PER UNA NUOVA GRAFICA

Questa cartella è una **PROVA**: testa una possibile nuova grafica del campo (vista 3/4 obliqua) sui primi tre livelli della campagna. **Non è la grafica definitiva e non sostituisce quella attuale del gioco.** Il motore non va modificato per adottarla finché Davide non la approva dopo averla valutata.

Versione di produzione della `bozza_dipinta/` (cartella `2026-12-01-prospettiva-campo/`): i primi tre livelli della campagna ricostruiti nella vista 3/4 obliqua con **pezzi dipinti separati**, composti a programma sulla **griglia ortografica esatta** — niente convergenza prospettica del dipinto libero: ogni casella è identica, 128×96 logici, lavoro a 2× = **256×192**.

## Verifica mappe (passo 0, obbligatoria)

`www/campagna-livelli.js` è stato **ri-scaricato dal repo live** (SHA blob `50258ff0…`) e confrontato cella per cella con la copia del 2026-11-30 e con i dati dell'incarico: **mappe e liste unità di 1-1, 1-2 e 1-3 sono IDENTICHE** (dettaglio in `lavoro/verifica-mappe.txt`). Unica correzione rispetto al testo dell'incarico: la cella superiore del laghetto-gruppo di 1-3 è a **(7,5)**, non (8,5) — vale la mappa verificata, e la composizione segue la mappa.

Legenda: `.` prato · `F` foresta · `M` montagna · `S` stazione · `1` base giocatore · `2` base nemica · `L` lago. Coordinate unità `[tipo, colonna, riga]`, riga 0 = alto. G guerriero, A arciere, E esploratore, L lanciere.

## Geometria e regole di composizione

- Casella 256×192 (2× di 128×96). Margine alto (headroom) **500 px** sopra la riga 0 per i pezzi alti, riempito con lo stesso prato: è un margine di presentazione, non fa parte del campo.
- Tele: 1-1 = **1792×2228** (7×9) · 1-2 = **2048×2612** (8×11) · 1-3 = **2560×2996** (10×13).
- Ordine di disegno: terreno → laghetti → righe da dietro a davanti; in ogni riga prima gli oggetti (F/M/S/basi), poi le pedine di quella riga.
- **Ancora di ogni pezzo/pedina: centro-basso della casella** — il fondo del pezzo coincide col bordo inferiore della casella (laghetti: +4 px di affondamento). I pezzi possono salire sopra la casella e coprire quella dietro.

## Pezzi (tutti dipinti a generazione su magenta #FF00FF e ritagliati, salvo dove detto)

Terreno — texture opache piastrellabili 256×192, periodiche (FFT su toro), palette campionata dalla bozza dipinta; NON ritagliate da magenta:

| File | Uso |
|---|---|
| `terreno_erba.png` / `terreno_erba_b.png` | Prato, due varianti alternate a scacchiera sulle celle |
| `terreno_acqua.png` | Texture acqua del set (nel foglio); nelle composizioni l'acqua la portano i pezzi laghetto |

Oggetti trasparenti, vista 3/4 frontale, luce alto-sinistra, niente contorno scuro:

| File | Misura (px) | Note |
|---|---|---|
| `pezzo_albero.png` | 508×540 | **Riuso dichiarato** di `bozza_dipinta/elemento_albero.png`, riscalato |
| `pezzo_bosco.png` | 448×516 | Grappolo per le celle F (2 alberi + cespuglio) |
| `pezzo_montagna.png` | 490×406 | Picco roccioso caldo; largo ~1,9 caselle: su M adiacenti si fonde in catena |
| `pezzo_stazione.png` | 182×356 | Anemometro del gioco su base di pietre (2ª generazione: coppe piccole, palo sottile; la 1ª, coppe enormi, è stata scartata) |
| `pezzo_base_oro.png` | 400×386 | Campo fortificato, bandiera ORO nata nel dipinto |
| `pezzo_base_blu.png` | 484×386 | Stessa costruzione, bandiera BLU ACCIAIO nata nel dipinto (nessun ricolor a programma) |
| `pezzo_laghetto_singolo.png` | 310×286 | Laghetto da 1 cella, usato 2 volte in 1-3 |
| `pezzo_laghetto_doppio.png` | 258×430 | Laghetto verticale da 2 celle (1-3: (3,1)-(3,2)) |
| `pezzo_laghetto_gruppo.png` | 810×470 | Laghetto a macchia da 4 celle (1-3: (7,5),(6,6),(7,6),(8,6)); schiacciato in verticale del 12% per stare nelle 2 righe, coerente con la vista schiacciata |

Pedine trasparenti, 3/4 frontale da camera alta, disegni fedeli al Gruppo 10, colori di squadra **nati nella generazione** (nemico = blu acciaio realistico, viola assente; audit magenta sui ritagli: 0 residui opachi):

| File | Misura (px) |
|---|---|
| `pedina_guerriero_oro.png` / `pedina_guerriero_blu.png` | 365×396 / 379×396 |
| `pedina_arciere_oro.png` / `pedina_arciere_blu.png` | 330×460 / 337×460 (arco verticale, come la bozza A approvata) |
| `pedina_esploratore_oro.png` / `pedina_esploratore_blu.png` | 356×426 / 364×426 (cappello a tesa larga, cannocchiale, zaino con rotoli) |
| `pedina_lanciere_blu.png` | 328×566 — scalato sul **corpo** (390 px): la lancia lunga porta il totale oltre, come nel Gruppo 10 è la pedina più alta |

Regola F dichiarata: cella F con almeno un vicino F ortogonale → `pezzo_bosco`; cella F isolata → `pezzo_albero`. In questi tre livelli **tutte** le F hanno un vicino, quindi nelle composizioni compare solo il bosco; l'albero resta nel set per le F isolate degli altri livelli.

Niente varianti «stanche»: solo le posizioni di partenza, come da incarico.

## Piazzamenti (verificati cella per cella contro le mappe)

**1-1 «Primi passi»** — terreno: F×8, M×2, S×2, base oro (3,8), base blu (3,0).
Unità oro: G(3,7), A(4,8), E(2,8) · Unità blu: G(3,1), E(4,0).

**1-2 «Vento di prua»** — terreno: M×4, S×2, base oro (4,10), base blu (4,0).
Unità oro: G(4,9), A(5,10), E(3,10) · Unità blu: G(4,1), G(5,0), A(3,0), E(4,2).

**1-3 «Lance e scudi»** — terreno: F×9, M×4, S×2, L×8 in 4 laghetti (doppio, gruppo, 2 singoli), base oro (5,12), base blu (5,0).
Unità oro: G(5,11), A(6,12), E(4,12) · Unità blu: G(5,1), L(6,0), A(4,0), E(5,2).

Esito verifiche (`lavoro/verifica_composizioni.json`): conteggi F/M/S/L/basi coincidenti con le stringhe di mappa in tutti e tre i livelli; **unità piazzate = unità attese, celle identiche (5/5, 7/7, 7/7)**; celle L della mappa = celle coperte dai pezzi laghetto (8/8 in 1-3). Round-trip .b64: **23/23 PNG** byte-identici (le tre composizioni sono divise in parti numerate `.b64.1/.2/.3` perché il singolo .b64 supera ~4,4 MB: vanno concatenate in ordine e decodificate).

## Limiti onesti

- **Ombre**: le generazioni dipingevano l'ombra di base in toni magenta/viola (pozze rosa sotto i pezzi). Sono state rimosse in ritaglio e sostituite da **un'ombra morbida a programma identica per tutti** (ellisse sfumata composta nello sprite, come già dichiarato nelle bozze prospettiva); le pozze chiare ai piedi delle pedine sono state convertite in ombra calda. Resta un velo rosato minimo alla base del bosco, visibile solo a forte ingrandimento.
- **Il terreno è a programma**, non dipinto a mano: è il compromesso per avere piastrellabilità esatta nella palette dipinta. La mano è più «vellutata» dei pezzi; nessuna linea di cucitura (rumore continuo su toro), ma a confronto diretto i pezzi dipinti sono più ricchi.
- **Sconfinamenti**: le rive dei laghetti e le chiome/montagne escono di qualche decina di px dalle loro celle (effetto naturale); la montagna sulle celle di bordo esce leggermente dalla tela. Il laghetto doppio sconfina ~46 px sopra la sua riga superiore.
- **Basi coperte alla partenza**: nelle tre mappe le unità iniziali stanno intorno e davanti alle basi e le coprono in parte (ordine di disegno fedele: le righe davanti coprono quelle dietro). È la formazione vera di inizio partita; i pezzi base sono interi nel set.
- La stazione è un ridisegno in vista 3/4 dell'anemometro del Gruppo 9, non un suo ritaglio: proporzioni coerenti, non identiche al pixel.

STATO: pronto
