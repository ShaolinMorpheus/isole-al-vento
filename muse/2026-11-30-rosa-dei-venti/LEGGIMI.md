# La Rosa dei Venti che si ricompone — 11 stati progressivi

La Rosa dei Venti, l'antica bussola-medaglione spezzata in 10 schegge di diamante
(una per mondo), in 11 stati: da `rosa_00` (medaglione vuoto) a `rosa_10`
(Rosa completa e accesa). Pensata per una futura schermata collezione e/o per
la mappa dei mondi: a ogni mondo completato si mostra lo stato successivo.

## Disegno

Medaglione circolare 512×512 su sfondo trasparente, disegnato **a programma**
(una sola base fissa + schegge composite sopra): geometria e disegno sono
identici in tutti gli stati per costruzione, cambia solo il numero di schegge.

- Anello esterno in oro antico (r 236): tacche incise (72, più lunghe agli 8
  punti bussola), 4 borchie cardinali, luce morbida da in alto a sinistra,
  leggera marezzatura d'invecchiamento.
- Disco interno in teal marino profondo (r 198) con stella bussola a 8 punte
  incisa (4 punte lunghe cardinali, 4 corte diagonali) e boss centrale dorato.
- 10 alveoli a rombo verticale su circonferenza r 166, il primo in alto e gli
  altri in senso orario ogni 36°. Alveolo vuoto = incavo scuro con bordo
  dorato sottile: si legge come «pezzo mancante». Scheggia posata = diamante
  sfaccettato (4 faccette + cuore luminoso + scintilla) nel colore del mondo,
  con alone morbido del suo colore.
- Niente contorno scuro, in linea con lo stile del gioco.

## Stato → mondo (colori accent da campagna-livelli.js)

| File | Dopo il mondo | Scheggia aggiunta | Colore |
|---|---|---|---|
| rosa_00 | — (inizio) | nessuna | — |
| rosa_01 | 1 · Arcipelago dell'Alba | in alto | #ffd24a |
| rosa_02 | 2 · Monti della Nebbia | alto-destra | #9fe3ff |
| rosa_03 | 3 · Terre di Fuoco | destra | #ff9a5a |
| rosa_04 | 4 · Golfo delle Tempeste | basso-destra | #8fc7ff |
| rosa_05 | 5 · Foresta dei Sussurri | basso-destra | #a6f08a |
| rosa_06 | 6 · Altopiani del Gelo | in basso | #d6f3ff |
| rosa_07 | 7 · Valle dei Tuoni | basso-sinistra | #c9a6ff |
| rosa_08 | 8 · Arcipelago Spezzato | sinistra-bassa | #7ff0d6 |
| rosa_09 | 9 · Cratere Antico | sinistra-alta | #ff7a4a |
| rosa_10 | 10 · Occhio del Ciclone | alto-sinistra | #ffe17a |

Le schegge restano al loro posto in tutti gli stati successivi. Solo in
`rosa_10` si aggiunge un lieve bagliore caldo complessivo sull'anello
(il disegno del medaglione non cambia).

## Uso in gioco (per Claude)

- Schermata collezione «La Rosa dei Venti»: mostrare `rosa_<mondi completati>`
  al centro, con didascalia del prossimo mondo da conquistare.
- Mappa dei mondi: lo stesso file ridotto in un angolo come indicatore di
  progresso (a 96–128 px le schegge accese si distinguono dagli incavi).
- Transizione fra stati: cross-fade semplice fra `rosa_k` e `rosa_k+1`; le due
  immagini sono allineate pixel per pixel, quindi la scheggia nuova «si
  accende» senza che il medaglione si muova.

## Verifiche (script in lavoro/)

1. **Identità della base** — diff pixel per pixel fra stati consecutivi:
   transizioni 00→01 … 08→09 con **0 pixel** diversi fuori dal riquadro della
   scheggia nuova (rombo 52×70 + alone, margine 62 px). Transizione 09→10:
   0 pixel fuori dall'unione di quel riquadro e della fascia del bagliore
   finale dichiarato (anello r 120–262, 115.039 px, tutti nella fascia).
2. **Conteggio schegge** — campionando il centro di ogni alveolo
   (luminosità + tonalità): lo stato k contiene esattamente le prime k
   schegge, ognuna nel suo alveolo e del suo colore. 11/11 OK; rosa_00: 0.
3. **Alfa e margini** — angoli alfa 0 in tutti gli 11 stati; sagoma del
   medaglione x/y 17..494 (margine 17 px). In rosa_10 il bagliore finale,
   debolissimo, arriva a 4 px dal bordo tela; la sagoma resta a 17 px.
4. **Round-trip .b64** — 14/14 file (11 stati + 3 controlli) byte-identici
   dopo decodifica (confronto SHA-256).

## Limiti dichiarati

- Resa a programma: faccette piatte e gradienti morbidi, pulita e precisa ma
  senza la grana a pennello dei disegni generati; l'oro ha una marezzatura
  procedurale tenue, non una texture dipinta.
- Due coppie di accent sono vicine per scelta dei dati di campagna: M1
  #ffd24a / M10 #ffe17a (ori, adiacenti in alto) e M2 #9fe3ff / M6 #d6f3ff
  (ghiacci, ai lati opposti). A piena misura si distinguono per faccette e
  alone; a misura molto piccola M1+M10 si leggono come una coppia dorata.
- Il bagliore di rosa_10 è l'unica differenza «globale» ammessa fra due stati
  (vedi verifica 1): chi vuole stati rigorosamente locali usi rosa_09→rosa_10
  senza bagliore rigenerando con `final_glow` disattivato in
  `lavoro/build_rosa.py`.

## Controlli

- `controllo/progressione.png` — gli 11 stati in fila su fondo mare del gioco
  (#0e2433).
- `controllo/rosa10_su_scuro.png` / `rosa10_su_chiaro.png` — la Rosa completa
  a piena misura su fondo scuro e su fondo chiaro.

STATO: pronto
