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

---

# Consegna (Muse, 29 nov 2026)

## Contenuto
- **16 tessere lago** `terreno_lago_m00..m15.png` (256×256) + **16 tessere ghiaccio bonus** `terreno_ghiaccio_m00..m15.png`, ognuna anche in `.png.b64` a riga singola. Elenco in `elenco.txt` (32 nomi).
- `controllo/`: `mosaico_lago.png` (lago 3×3: centro m15, bordi m07/m11/m13/m14, angoli m03/m06/m09/m12), `mosaico_fiume.png` (rete 7×4 con dritti m05/m10, curve m03/m06/m09/m12, incroci a T m13/m14, teste m01/m02/m04/m08), `mosaico_lago_ghiaccio.png` (stesso lago col set ghiaccio). Anche in `.b64`.
- Script in `lavoro/` (`build_tiles.py`, `verify.py`, `report_verifica.json`, `masks.npz`).

## Metodo (perche' la geometria regge)
La forma dell'acqua NON e' generata a mano libera: e' costruita a programma a 4× (1024 px) come campo di distanza — un disco centrale + un canale per ogni lato che continua (raggio 204 a 4×) + un rigonfiamento verso l'angolo interno tra due lati che continuano (interno di curva e di lago) — con un rumore morbido sul contorno che **svanisce vicino ai bordi**, cosi' il varco sul bordo e' esatto. Le texture (prato, acqua turchese, sabbia, ghiaccio) sono dipinte proceduralmente nello stile di `terreno_lago_a.png`; la base dell'acqua e la sabbia chiara vicino ai bordi sono **condivise e periodiche** tra tutte le tessere, cosi' il tono continua attraverso le cuciture; i dettagli (ninfee, scintille, sassi, fiori, crepe del ghiaccio) stanno sempre a distanza di sicurezza dai bordi e dai varchi.

## Verifiche (tutte superate, dettaglio in `lavoro/report_verifica.json`)
- **Profili bordo 16×4 esatti** su entrambi i set, misurati sulla maschera finale e (per il lago) anche classificando il colore dei PNG: lato che continua = acqua esattamente nei pixel **77..179**; lato con riva = zero acqua sul bordo; m15 = tutto il bordo acqua.
  - Nota di convenzione: l'apertura continua geometrica e' simmetrica, 76,8..179,2 px. A maggioranza d'area i pixel pieni sono 77..178; il pixel 179 e' un pixel di confine (coperto ~20%) ed e' posto ad acqua col colore piatto del varco, identico su tutte le tessere; il pixel 76 (coperto ~20%) resta riva. Il profilo campionato e' quindi esattamente [77..179] ovunque, e alle cuciture acqua incontra acqua e riva incontra riva.
- **Test cuciture sui mosaici**: lago 12/12 e fiume 21/21 — dentro il varco le due colonne a cavallo della cucitura sono acqua al 100% (soglia 99,5%), appena fuori dal varco 0% acqua (la sabbia si incontra con la sabbia).
- **Giudizio visivo sui mosaici**: il lago si legge come UN lago (tono continuo, griglia delle tessere invisibile nell'acqua) e il fiume come UN fiume (curve con interno pieno, incroci a T, teste tonde).
- Round-trip `.b64`: 32/32 byte-identici.

## Limiti dichiarati
- Ai **vertici interni** di un lago (dove si incontrano 4 tessere) resta una piccola croce di sabbia con un rombo d'erba di ~15–20 px: e' il minimo geometrico con varchi al 40% (l'acqua si ferma a ~2 px dall'angolo per non sporcare i profili); a scala di gioco si legge come un isolotto/ciuffo sulla riva interna.
- Le tessere nuove sono **piatte a tutta superficie**: non hanno la fascia di terra (sezione del blocco) in basso come le tessere terreno del Gruppo 1 — con la fascia, lago e fiume non potrebbero fondersi in tutte e quattro le direzioni senza strisce di terra in mezzo all'acqua.
- Il set ghiaccio usa il suolo innevato chiaro con rive di neve (come da specifica del bonus); la tessera `terreno_ghiaccio_a` esistente ha invece l'erba verde intorno alla pozza gelata: se si preferisce quella variante, il set si rifa' cambiando solo il fondo.
- La texture del prato non e' disegnata per ricucirsi tra tessere di terra (come gia' le tessere esistenti del gioco): la continuita' garantita e' quella di acqua, sabbia e ghiaccio.
- Le ninfee a questa scala si leggono come piccoli dischi verdi con eventuale fiorellino; le crepe del ghiaccio sono linee chiare sottili, volutamente discrete.

STATO: pronto
