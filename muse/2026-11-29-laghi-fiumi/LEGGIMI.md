# Richiesta per Muse: laghi grandi e fiumi (16 tessere che si uniscono)

Oggi ogni casella d'acqua e' una pozza isolata. Vogliamo che le caselle d'acqua vicine si **fondano**: un gruppo diventa un laghetto grande, due o piu' in fila diventano un fiume.

## Cosa consegnare
16 tessere **256x256 px**, PNG, stesso stile, luce e erba di `terreno_lago_a.png`. Nome: `terreno_lago_m00.png` ... `terreno_lago_m15.png`.
Il numero e' la somma dei lati in cui l'acqua **continua nella casella accanto**: Nord = 1, Est = 2, Sud = 4, Ovest = 8.

| file | acqua continua verso | forma |
|---|---|---|
| m00 | nessuno | pozza isolata (come ora) |
| m01 / m02 / m04 / m08 | N / E / S / O | testa di fiume: acqua che esce da un solo lato |
| m05 | N+S | fiume dritto verticale |
| m10 | E+O | fiume dritto orizzontale |
| m03 / m06 / m12 / m09 | N+E / E+S / S+O / O+N | curva di fiume o angolo del lago |
| m07 / m14 / m13 / m11 | N+E+S / E+S+O / S+O+N / O+N+E | bordo dritto di lago (un lato con riva) o incrocio a T |
| m15 | tutti | acqua piena, centro del lago |

## Regole importanti
- Dove l'acqua **continua**, l'acqua deve toccare il bordo della tessera **alla stessa posizione e larghezza** (centro, circa 40% del lato) su tutte le tessere: cosi' si incollano senza stacchi. Nel centro m15 l'acqua copre tutto il bordo.
- Dove l'acqua **non continua**, c'e' la riva (sabbia + sassi + erba) come nella pozza attuale. La sabbia e' dentro la tessera: il gioco non la aggiunge piu'.
- Il fiume e' largo circa meta' casella, il lago pieno occupa tutta la casella.
- Colore dell'acqua uguale su tutte (stesso turchese), niente ombre che finiscano sul bordo.
- Bonus (se c'e' tempo): stesse 16 tessere per il ghiaccio (`terreno_ghiaccio_m00..15.png`).

## Prompt pronto da incollare
"Set di 16 tessere quadrate 256x256 per un gioco a griglia vista dall'alto, stile pittorico morbido come le tessere esistenti: prato verde con fiorellini, acqua turchese con ninfee. Le tessere si uniscono come un tileset: ogni lato che continua l'acqua ha un varco d'acqua largo il 40% e centrato, uguale su tutte le tessere; ogni lato senza acqua ha riva con sabbia chiara, sassi e erba. 16 combinazioni dei lati Nord, Est, Sud, Ovest (pozza isolata, 4 teste di fiume, 2 fiumi dritti, 4 curve, 4 tratti a T o riva di lago, 1 centro tutto acqua)."

## Come la useremo
Appena le consegni, in gioco il lago si sceglie da solo la tessera giusta (gia' pronto nel codice, attivo solo nella Bozza finche' non approviamo).
