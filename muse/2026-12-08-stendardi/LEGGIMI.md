# Stendardi della base da sbloccare — 8 bandiere personalizzabili

STATO: richiesta (da fare)

Il giocatore può spendere le perle (la moneta del gioco) per cambiare la **bandiera sulla sua base**. È un cosmetico: non cambia il gioco, ma dà un obiettivo in più e un modo per sentire «il campo è mio». Oggi la bandiera della base del giocatore è quella oro (`bandiera_oro_1.png`, `bandiera_oro_2.png`, i due fotogrammi che si alternano per fare l'onda). Servono **7 stendardi nuovi** nello stesso stile, uno più bello dell'altro. L'oro attuale resta quella di partenza (gratis).

## Gli 8 stendardi (slug → idea → come si sblocca)

| # | Slug | Idea | Prezzo in perle |
|---|---|---|---|
| 0 | `oro` | quella che c'è già, NON da rifare | gratis |
| 1 | `onda` | azzurro mare, onde bianche stilizzate, bordo dorato | 40 |
| 2 | `bosco` | verde foresta, un pino o una foglia grande al centro | 40 |
| 3 | `fuoco` | rosso e arancio, fiamma o vulcano stilizzato | 60 |
| 4 | `gelo` | bianco-azzurro, cristallo di ghiaccio, bordo argento | 60 |
| 5 | `tempesta` | blu scuro, fulmine giallo e nuvola | 90 |
| 6 | `rosa` | la Rosa dei Venti ricamata su fondo blu notte, bordo oro | 120 |
| 7 | `corona` | il più prezioso: bianco e oro, corona alata del Signore dei Venti (come quella del boss finale ma luminosa, non minacciosa) | 200 |

## Formato (identico a `bandiera_oro_1.png`/`_2.png`)

- PNG con sfondo trasparente, **256 × 344 px**, asta e base nella stessa posizione delle bandiere esistenti (la sostituzione deve essere precisa, senza spostamenti).
- **2 fotogrammi** per stendardo (onda): `bandiera_<slug>_1.png` e `bandiera_<slug>_2.png`. Lo stendardo cambia, l'asta no.
- Stessa luce (alto-sinistra), stessa prospettiva e stesso trattamento delle bandiere di oggi. Nessun testo scritto.
- Deve leggersi bene anche piccolo (in gioco è alta circa una casella) e restare riconoscibile come «bandiera del giocatore» anche se cambia colore: tieni sempre un **bordo o un dettaglio dorato** per distinguerla dalle bandiere nemiche (che sono blu).
- In più, per la schermata di scelta: **`icona_<slug>.png`**, 160 × 160 px, il solo drappo (senza asta) ben centrato. 7 icone, più `icona_oro.png` della bandiera esistente.

Totale: 14 bandiere (7 × 2) + 8 icone = 22 file.

## Consegna

Cartella `muse/2026-12-08-stendardi/consegna-1/`. Se preferisci a lotti va bene: scrivi in `STATO.md` quali stendardi sono pronti (consiglio di cominciare da `onda`, `bosco`, `fuoco`, `rosa` e `corona`). In `RISPOSTA.md` annota eventuali dubbi. Claude integra la schermata di scelta e il negozio appena arrivano i primi.
