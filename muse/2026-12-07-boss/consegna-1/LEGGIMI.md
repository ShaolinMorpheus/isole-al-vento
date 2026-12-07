# Boss — Consegna 1 (12 boss: lotto 1 + lotto 2)

Pedine boss nuove, una diversa per ogni boss della campagna. Oggi i boss sono
pedine normali e non sembrano boss: questi sono personaggi unici, disegnati da
zero (mai ricolorazioni delle pedine esistenti), nello stesso stile delle
pedine approvate del Gruppo 10 (acquerello dipinto, vista dall'alto
leggermente inclinata, personaggio rivolto verso il basso, luce da
alto-sinistra, niente contorno scuro, colori saturi).

## Contenuto (12 boss, 24 file)

Lotto 1 (approvato dall'utente il 7 dic 2026):

| # | Boss | File | Altezza | Colore dominante |
|---|------|------|---------|------------------|
| 1 | Capitano Burrasca | `boss_burrasca_normale.png` / `_stanca.png` | 320 px | rosso scuro / nero + oro |
| 2 | Signora della Nebbia | `boss_nebbia_normale.png` / `_stanca.png` | 330 px | grigio-azzurro pallido / bianco |
| 3 | Re del Vulcano | `boss_vulcano_normale.png` / `_stanca.png` | 336 px | basalto scuro + lava arancione |
| 4 | Il Gigante di cenere | `boss_gigante_normale.png` / `_stanca.png` | 400 px | cenere grigia + occhi rossi |
| 12 | Signore dei Venti (boss finale) | `boss_venti_normale.png` / `_stanca.png` | 331 px | azzurro + oro |

Lotto 2:

| # | Boss | File | Altezza | Colore dominante |
|---|------|------|---------|------------------|
| 5 | Ammiraglio Fulmine | `boss_fulmine_normale.png` / `_stanca.png` | 335 px | blu notte + oro + ciano elettrico |
| 6 | Druido Antico | `boss_druido_normale.png` / `_stanca.png` | 335 px | verde muschio + marrone corteccia |
| 7 | Regina del Gelo | `boss_gelo_normale.png` / `_stanca.png` | 334 px | blu ghiaccio + bianco |
| 8 | Signore dei Tuoni | `boss_tuoni_normale.png` / `_stanca.png` | 334 px | ardesia scura + viola tempesta |
| 9 | Re delle Maree | `boss_maree_normale.png` / `_stanca.png` | 336 px | verde acqua + corallo |
| 10 | Titano di Magma | `boss_titano_normale.png` / `_stanca.png` | 329 px | roccia nera + magma arancio-rosso |
| 11 | Generale Bora | `boss_bora_normale.png` / `_stanca.png` | 332 px | argento + azzurro-grigio pallido |

Tutti i PNG sono trasparenti, larghezza 256 px, personaggio centrato,
piedi (pixel solidi) a circa 24 px dal bordo inferiore: ancora (128, H−24),
come le pedine del Gruppo 10. I boss sono più grandi di una pedina normale
(circa 1,3–1,5 volte) e crescono in imponenza verso il 12; il Gigante è il
più massiccio di tutti, Venti il più maestoso.

## Stanca

Stessa sagoma della normale, derivata a programma (mai ridisegnata):
saturazione ×0,55, valore ×0,92, schiacciamento verticale ~3% con i piedi
riancorati, testa inchinata con una leggera deformazione (applicata a
Burrasca, Vulcano, Gigante e Venti; per Nebbia solo schiacciamento e
desaturazione — vedi RISPOSTA.md). Nel lotto 2 l'inchino è applicato a
Maree, Titano, Gelo, Tuoni e Bora; per Fulmine e Druido solo
schiacciamento e desaturazione (bicorno e corna rischiavano artefatti
col warp). Stessa tela, stessa ancora.

## Formato

PNG trasparente + `.b64` a riga singola (round-trip verificato su tutti i
file). Foglio di controllo in `controllo/controllo.png` (+ `.b64`,
2000×2170): i 12 boss a grandezza intera (righe lotto 1 + lotto 2), le
righe di leggibilità della sagoma a ~50 px di altezza e i confronti
normale/stanca (Burrasca/Venti e Titano/Bora). Script di verifica e di
codifica in `lavoro/` (`verifica.py`, `controllo.py`, `codifica.py`,
`controllo_lotto2.py` e gli script per boss in `lavoro/<slug>/`).

## Regole rispettate

Niente testo, niente segni rossi, niente corone di gioco: l'indicatore lo
disegna il gioco. (La corona della Rosa dei Venti del Signore dei Venti fa
parte del personaggio, non è un indicatore: vedi la nota in RISPOSTA.md.)
Ogni boss ha forma e colore dominante diversi dagli altri undici. Titano
è un colosso di magma senza corona (diverso dal Re del Vulcano, re
coronato); Bora è un generale magro in argento con due lame (diverso dal
Signore dei Venti, azzurro-oro con corona della Rosa).

## Limiti dichiarati

- La trasparenza è stata ricavata a programma da immagini generate su fondo
  chiaro (flood-fill + decontaminazione dell'alone): verificata pulita su
  fondi scuri e chiari, ma non è mascheratura nativa.
- Lotto 1: i cinque boss portano sotto i piedi un lavaggio chiaro ad
  acquerello (ombra morbida dipinta): sulla pedina di riferimento del
  Gruppo 10 l'ombra disegnata non c'è, qui c'è ed è chiara — su caselle
  molto scure si legge chiara, non scura. Lotto 2: ombra scura morbida
  sotto i piedi (correzione applicata, i file del lotto 1 sono rimasti
  come approvati).
- Lotto 1, Venti: restano letterine «N» di 1–2 px sulla corona della
  Rosa. Lotto 2: controllo a zoom 200% su tutti e sette, zero testo.
- A ~50 px i dettagli fini non sopravvivono (solo sagoma e blocchi di
  colore); la Nebbia a 50 px su fondo scuro è la più tenue dei dodici,
  seguita da Gelo e Bora (pallidi).
- Dettagli e dubbi per boss in RISPOSTA.md.

STATO: pronto
