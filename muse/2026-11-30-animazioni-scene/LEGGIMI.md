# Animazioni scene — PILOTA Mondi 1 e 3

Nuovo modello per le scene animate: per ogni scena c'è la versione **pulita**
(la scena SENZA gli elementi che si muovono, col fondo ricostruito) e i
**loop** dei soli elementi mobili, ritagliati su trasparente alla stessa
posizione e scala della scena finale (840×1200). Il gioco disegna la pulita
e sopra i loop: niente più doppioni tra fiamme/bandiere dipinte e animate.

Ogni loop ha 6 frame (`_1` … `_6`) e si richiude su se stesso (frame 7 =
frame 1). Le coordinate sono della scena 840×1200: il frame va disegnato
con l'angolo in alto a sinistra in (x, y), alla sua dimensione naturale
w×h. **Tutti i loop stanno SOPRA la pulita**; dove due loop si toccano,
l'ordine di disegno è quello delle righe in tabella (prima = sotto).

## Mondo 1 — Arcipelago dell'Alba

Pulite: `m1_s1_pulita.png`, `m1_s2_pulita.png`, `m1_s3_pulita.png`,
`m1_s4_pulita.png` (840×1200, opache). Nelle pulite l'asta della bandiera
oro resta dipinta: il loop è solo il panno.

| loop | scena | x | y | w | h | frame | fps | note |
|---|---|---|---|---|---|---|---|---|
| loop_m1_s1_bandiera | S1 | 378 | 689 | 160 | 160 | 6 | 8 | panno oro sull'isolotto in primo piano; è il loop già consegnato con le scene di Mondo 1, invariato |
| loop_m1_s1_schiuma | S1 | 80 | 679 | 718 | 493 | 6 | 6 | increspature intorno ai due isolotti |
| loop_m1_s2_schiuma | S2 | 0 | 581 | 790 | 510 | 6 | 6 | increspature nei canali e intorno agli isolotti (in S2 non c'è bandiera) |
| loop_m1_s3_vele3 | S3 | 540 | 377 | 300 | 328 | 6 | 6 | vele nave destra (la più lontana: disegnarla per prima) |
| loop_m1_s3_vele2 | S3 | 400 | 491 | 240 | 294 | 6 | 6 | vele nave centrale |
| loop_m1_s3_vele1 | S3 | 197 | 408 | 219 | 277 | 6 | 6 | vele nave sinistra |
| loop_m1_s3_bandierina1 | S3 | 317 | 390 | 57 | 25 | 6 | 10 | bandierina nera nave sinistra (solo panno, asta nella pulita) |
| loop_m1_s3_bandierina2 | S3 | 564 | 458 | 75 | 41 | 6 | 10 | bandierina nera nave centrale |
| loop_m1_s3_bandierina3 | S3 | 709 | 346 | 59 | 39 | 6 | 10 | bandierina nera nave destra |
| loop_m1_s3_schiuma1 | S3 | 128 | 618 | 284 | 94 | 6 | 6 | schiuma allo scafo, nave sinistra |
| loop_m1_s3_schiuma2 | S3 | 368 | 703 | 274 | 99 | 6 | 6 | schiuma allo scafo, nave centrale |
| loop_m1_s3_schiuma3 | S3 | 538 | 558 | 299 | 99 | 6 | 6 | schiuma allo scafo, nave destra |
| loop_m1_s3_bandiera | S3 | 140 | 786 | 160 | 160 | 6 | 8 | panno oro sull'isolotto; loop già consegnato, invariato |
| loop_m1_s4_bandiera | S4 | 433 | 656 | 160 | 160 | 6 | 8 | panno oro; loop già consegnato, invariato |
| loop_m1_s4_schiuma | S4 | 34 | 672 | 652 | 477 | 6 | 6 | increspature intorno ai due isolotti |

Ordine di disegno S3: vele3 → vele2 → vele1 → bandierina1/2/3 →
schiuma1/2/3 → bandiera.

## Mondo 3 — Terre di Fuoco

Pulite: `m3_s1_pulita.png`, `m3_s2_pulita.png`, `m3_s3_pulita.png`,
`m3_s4_pulita.png` (840×1200, opache). La pulita S4 è il master invariato:
in quella scena non c'è nessuna fiamma dipinta da cancellare (le fiamme le
aggiunge il loop, come già avveniva).

| loop | scena | x | y | w | h | frame | fps | note |
|---|---|---|---|---|---|---|---|---|
| loop_m3_s1_fumo | S1 | 270 | 0 | 490 | 300 | 6 | 5 | pennacchio del vulcano: alone che respira + ondeggio, bordi sfumati |
| loop_m3_s1_fuoco1 | S1 | 135 | 823 | 160 | 160 | 6 | 9 | fiamme sulla pozza in basso a sinistra; è il loop m3_fuoco già consegnato, all'ancora già consegnata |
| loop_m3_s1_fuoco2 | S1 | 550 | 710 | 160 | 160 | 6 | 9 | fiamme sulla pozza a destra; idem |
| loop_m3_s2_fumo | S2 | 255 | 0 | 435 | 285 | 6 | 5 | pennacchio del vulcano |
| loop_m3_s2_fiamme2 | S2 | 89 | 1050 | 77 | 59 | 6 | 9 | fuoco piccolo a terra, a sinistra |
| loop_m3_s2_fiamme3 | S2 | 664 | 1045 | 86 | 65 | 6 | 9 | fuoco piccolo a terra, a destra |
| loop_m3_s2_fuoco | S2 | 278 | 778 | 279 | 254 | 6 | 9 | fuoco della fucina, estratto dal master e ancorato alla base (disegnarlo per ultimo in S2) |
| loop_m3_s3_fiamme | S3 | 50 | 920 | 190 | 182 | 6 | 9 | fiamme sulla pozza in basso a sinistra |
| loop_m3_s3_fiamme2 | S3 | 560 | 817 | 195 | 97 | 6 | 9 | fiamme sulla pozza a destra |
| loop_m3_s3_soffio | S3 | 337 | 112 | 503 | 461 | 6 | 8 | soffio di fuoco del drago: impulso dalla bocca + onda di luce che viaggia lungo il getto (disegnarlo per ultimo in S3) |
| loop_m3_s4_fuoco1 | S4 | 174 | 695 | 160 | 160 | 6 | 9 | fiamme sulla pozza a sinistra; loop m3_fuoco già consegnato, ancora già consegnata |
| loop_m3_s4_scintille | S4 | 40 | 620 | 360 | 230 | 6 | 8 | scintille che salgono sul campo di lava (sopra fuoco1 dove si sovrappongono) |

In S3 **non c'è un pennacchio dal cratere**: la scena non ha un cratere
con fumo; l'elemento mobile è il soffio del drago, fatto come loop.
In S4 **non c'è un secondo fuoco**: vedi i limiti dichiarati, punto 5.

## Controlli

In `controllo/`: per ogni scena `prova_mN_sN.png` = [pulita + frame 1 di
tutti i suoi loop] affiancata alla scena originale, per verificare che
niente sia duplicato o mancante; più gli ingrandimenti delle ricostruzioni
più difficili (`zoom_pulita_m1_s3.png` vele cancellate,
`zoom_pulita_m3_s1.png` pennacchio, `zoom_pulita_m3_s2.png` fucina,
`zoom_pulita_m3_s3.png` soffio). Nota: i master di Mondo 1 non hanno il
panno della bandiera dipinto (è sempre stato un overlay), quindi nei
fogli di Mondo 1 il panno si vede solo a sinistra, nel composto — è giusto
così.

## Metodo (in breve)

Elementi estratti dal master stesso (stessa pittura, nessun asset
estraneo) e animati per trasformazioni sinusoidali in fase (scala ancorata
alla base per le fiamme, ondeggio + alone per il fumo, onda di
luce/ombreggiatura + micro-spostamento per vele e schiuma, impulso dalla
bocca per il soffio): per questo la chiusura è esatta per costruzione.
Fondi ricostruiti con riempimenti a diffusione/testura dal master e grana
acquerello; per le vele, mare ricostruito riga per riga dai colori ai lati
+ strie di mare aperto; per i pennacchi, velo di foschia con nuvole
trapiantate dal master. Script in `lavoro/` (`lib_anim.py`, `build_m1.py`,
`build_m3.py`, `controlli_m1.py`, `controlli_m3.py`).

## Chiusura dei loop (diff media frame 7 = frame 1)

- Loop nuovi (schiuma, vele, bandierine, fumo, fuochi estratti, soffio,
  scintille): **0,0** — chiusura esatta per costruzione, verificata
  generando il frame a fase 2π e confrontandolo col frame 1.
- Bandiere oro Mondo 1 e loop m3_fuoco (copie dei loop già consegnati e
  validati): bandiere 0,21 (valore del loop originale), fuoco 0,0.

## Limiti dichiarati

1. **Pulita M1 S3 (vele cancellate)**: il mare ricostruito è più morbido
   del dipinto originale; a scena intera si legge come mare calmo, ma
   ingrandito al 200% si vedono chiazze di tessitura diversa. In uso i
   loop delle vele coprono quasi tutta la zona.
2. **Vele**: il movimento è un'onda di luce + spostamento di al massimo
   ~2,5 px: le vele «respirano» ma non si gonfiano davvero (per quello
   andrebbero ridisegnate frame per frame).
3. **Fumo**: è un alone che respira e ondeggia, non sbuffi che salgono e
   si dissolvono; i pennacchi animati coprono il nucleo denso del fumo
   originale, le frange sottili restano come foschia nella pulita.
4. **Fuochi M3 S1/S4**: sono il loop già consegnato alle ancore già
   consegnate; confrontati col master nudo sembrano «aggiunti» perché il
   master non ha fiamme dipinte sulle pozze (le aggiungeva già il gioco).
5. **M3 S4, secondo fuoco NON consegnato**: l'ancora della consegna
   scene (499,960) cade sulla schiena del personaggio col mantello
   giallo — la componente «chiara» da cui era ricavata include il
   mantello — e la fiamma si disegnerebbe sopra il personaggio. Se lo si
   vuole, la pozza libera in basso al centro ha centro circa (495, 1050),
   ancora (415, 970).
6. **Pulite M3 S1/S2 (pennacchi)**: dove stava il fumo c'è un velo di
   foschia ricostruito, più liscio del cielo dipinto e con una banda
   leggermente più scura in cima alla scena 1; nel composto il pennacchio
   animato lo copre quasi tutto.
7. **Pulita M3 S2 (fucina)**: l'interno della fucina è ricostruito scuro
   con un alone di brace ridipinto sull'incudine; fabbri e incudine sono
   intatti, ma la zona riempita è morbida, senza dettaglio dipinto.
8. **Pulita M3 S3 (soffio)**: dove passava il getto resta una foschia
   fumosa morbida: è la ricostruzione più difficile del pilota, perché il
   getto copriva cielo, montagne e parete insieme.
9. Le micro-scintille dipinte nelle scene di Mondo 3 restano nelle pulite
   come tessitura: non sono elementi separabili.

STATO: pronto
