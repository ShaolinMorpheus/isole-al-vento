# RISPOSTA.md — Lotto 1 stendardi, rifacimento v2

Dubbi e limiti onesti del rifacimento (8 dicembre 2026).

## Bug trovato nel codice ereditato (e corretto)

Il metodo di composizione del v1 NON era interamente giusto, come invece
si pensava: la banda nera in alto sul drappo del primo tentativo veniva
da `shade_factor` in `build_stendardi.py`. Il fattore di piega `f` arriva
a 1,12 e il codice faceva `(f*255).astype(uint8)`: 1,12×255 = 286, che a
8 bit va in overflow (286−256 = 30) e diventa un fattore ~0,11 — nero —
proprio sulle zone chiare in alto del drappo oro. In `build_stendardi_v2.py`
la sfocatura avviene su una scala [0,78–1,12] mappata in [0,255] e
rimappata indietro: la banda nera è sparita (0 pixel quasi-neri in
onda/fuoco/corona; verificato). Il resto del metodo (maschera, pieghe,
macchie con stesso seme, bordo dorato) è rimasto quello del v1.

## Compromesso di mappatura (dichiarato)

I drappi generati sono molto più larghi (3:1, bosco 2:1) del drappo oro
(~1,56:1). Per tenere l'emblema intero (ali della corona, fiamme laterali)
ho usato un overscan orizzontale 1,38× con ritaglio centrale: il prezzo è
uno schiacciamento orizzontale di ~28% sui drappi 3:1 (bosco ~7%). A occhio
il risultato resta naturale — la corona è un po' stretta, la fiamma un po'
stretta — ma è una deformazione reale del dipinto, non un difetto di
montaggio. L'alternativa (ritaglio senza schiacciamento) avrebbe tagliato
le ali della corona e le fiamme laterali; l'alternativa opposta (nessun
ritaglio) avrebbe lasciato bande vuote sopra/sotto. Se l'utente preferisce
emblemi più larghi e accetta ali/fiamme tagliate ai bordi, si può rifare
con overscan minore.

## Limiti per stendardo

- **bosco:** il pino generato è più un pino latifoglia a rami larghi che un
  pino stretto a cono; resta però un albero ben riconoscibile al centro,
  ed è quello che conta a 50 px. Lato sinistro del drappo un po' slavato
  (lavaggio chiaro) rispetto al resto del verde.
- **rosa:** la prima generazione aveva l'interno blu medio (il blu notte
  era solo fuori dal bordo); rigenerata (v2) con interno blu notte scuro
  RGB (14, 31, 55). La stella a 8 punte è corretta (4 punte oro N/E/S/O +
  4 diagonali azzurro chiaro) ma nel drappo piccolo la punta N sfiora il
  bordo superiore — dentro, ma vicina.
- **corona:** corona e ali sono un po' piccole nel drappo (l'emblema
  occupa circa metà larghezza); luminosa e non minacciosa come richiesto.
  Le ali bianche su fondo bianco si leggono grazie ai riflessi oro, ma a
  50 px la corona è soprattutto una macchia oro — riconoscibile, non
  dettagliata.
- **onda / fuoco:** i due più riusciti; onda con onde bianche nette,
  fuoco rosso-arancio senza traccia di verde o blu.
- **A 50 px di altezza** l'emblema si riconosce per colore e sagoma, non
  per dettaglio; il dettaglio pieno è nelle icone 160×160, dove tutti e
  5 gli emblemi sono chiaramente leggibili.

## Altro

- Fotogramma 2: deformazione ondulatoria orizzontale di soli 3 px —
  volutamente leggera; l'emblema non cambia forma, il movimento è
  soprattutto nella fase d'onda della maschera oro. Se in gioco
  l'animazione risulta troppo ferma, alzare l'ampiezza è una riga di
  codice (`WAVE_AMP` in `build_stendardi_v2.py`).
- I drappi generati originali (2736×912, bosco 2240×1120) sono conservati
  in `lavoro/drapes_raw/` con i loro JSON; la rosa v1 scartata è lì
  (`drappo-rosa-0-...`, interno blu medio).
- Non è stato fatto alcun push: consegna solo locale, come richiesto.

---

# Lotto 2 — gelo e tempesta (8 dicembre 2026)

Stesso metodo v2 del lotto 1 (script `lavoro/build_stendardi_lotto2.py`,
che riusa le funzioni di `build_stendardi_v2.py` e costruisce solo i 2
nuovi stendardi). I file del lotto 1 sono byte-identici prima/dopo
(sha256: tutti i 16 PNG/.b64 del lotto 1, i drappi grezzi e lo script v2
invariati; cambiati solo LEGGIMI.md, elenco.txt, controllo.py,
controllo.png/.b64 — l'estensione richiesta — e un .pyc rigenerato).

## Il conflitto del bordo argento (gelo) — come è stato risolto

Il brief chiedeva bordo argento, ma la regola della consegna dice che
ogni bandiera del giocatore ha sempre un dettaglio dorato, perché le
bandiere nemiche sono blu. Risoluzione, in ordine di visibilità:

1. **Filo dorato dentro il bordo argento**: un anello dorato di 2 px
   subito dentro l'argento (stesso oro sfumato degli altri bordi), ben
   visibile sia a grandezza intera sia nell'icona 160×160 — il drappo
   ha quindi una doppia cornice, argento fuori e oro dentro.
2. **Pomo dorato**: asta, pomo, base e ombra sono pixel-identici alla
   bandiera oro, quindi il pomo resta dorato come in tutti gli altri
   stendardi.
3. **Cuore dorato del cristallo**: il drappo generato ha già scintille
   e un bagliore dorato al centro del cristallo (dettaglio piccolo ma
   reale, non aggiunto a programma).

Perché resta riconoscibile come «del giocatore»: il giocatore associa
la propria bandiera all'oro (asta/pomo/bordo degli altri 6 stendardi);
il gelo ha l'oro in tre punti diversi — cornice interna, pomo e cuore
del cristallo — mentre una bandiera nemica blu non ha oro da nessuna
parte. L'argento resta il colore dominante del bordo, come richiesto
dal brief; l'oro non lo copre, lo accompagna.

## La distinzione dal blu nemico (tempesta)

Il blu scuro del drappo è vicino al blu della bandiera nemica, quindi
la distinzione è affidata a tre elementi, non a uno solo:

1. **Fulmine giallo grande**: attraversa quasi tutto il drappo in
   diagonale, molto più luminoso del fondo; a 50 px è una macchia
   gialla inconfondibile, mentre la bandiera nemica è blu uniforme.
2. **Bordo dorato**: come gli altri 5 stendardi del giocatore (il gelo
   ha il filo dorato); la nemica non ha bordo dorato.
3. **Nuvola grigia in alto**: secondo elemento di rottura del blu
   uniforme; la prima generazione (tempesta v1, conservata in
   `drapes_raw/`) aveva la nuvola troppo in alto, tagliata dal bordo
   superiore del drappo — rigenerata (tempesta v2, quella usata) con
   la nuvola nel terzo superiore, intera e ben visibile.

Confronto a 50 px fatto anche contro la bandiera nemica blu: gelo =
bianco-azzurro chiaro, tempesta = blu scuro con macchia gialla,
nemica = blu medio uniforme, oro = oro uniforme. Le quattro si
distinguono tutte a colpo d'occhio.

## Limiti per stendardo (lotto 2)

- **gelo:** il cristallo è un po' piccolo nel drappo (occupa circa
  metà larghezza, come la corona del lotto 1) e il cuore dorato è un
  dettaglio piccolo: a 50 px il gelo si legge soprattutto come
  «bandiera chiara bianco-azzurra con macchia blu al centro», il
  dettaglio pieno è nell'icona 160×160, dove il cristallo è chiaro.
  Lo schiacciamento orizzontale ~28% (drappo grezzo 3:1) si
  ripresenta, come nel lotto 1: il cristallo è un po' più stretto
  che nel dipinto originale.
- **tempesta:** la nuvola è presente ma secondaria rispetto al
  fulmine, e la punta del fulmine tocca il bordo inferiore del
  drappo (il fulmine nel dipinto arriva fino in fondo). Stesso
  schiacciamento ~28% del lotto 1: il fulmine è un po' più ripido
  che nel dipinto originale. A 50 px la nuvola non si legge, ma il
  fulmine sì — ed è quello che distingue la bandiera.
- **Fotogramma 2:** deformazione ondulatoria 3 px come il lotto 1
  (`WAVE_AMP` in `build_stendardi_lotto2.py`); l'emblema non cambia
  forma tra i fotogrammi.
- I drappi grezzi (2736×912) sono in `lavoro/drapes_raw/` con i loro
  JSON; la tempesta v1 scartata è lì, conservata.
- Non è stato fatto alcun push: consegna solo locale, come richiesto.
