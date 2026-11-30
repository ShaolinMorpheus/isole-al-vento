# RISPOSTA — cosa non è chiuso perfettamente

## Chiusure esatte (verificato numericamente, diff media 0,0)

- **Tutti i loop consegnati** si richiudono esattamente: pioggia M4,
  pioggia M7, neve M6 (frame 11 = frame 1) e le 7 bandiere (frame 9 =
  frame 1). Nessuna eccezione.
- **Avvolgimento pioggia**: le cuciture del mosaico stanno *sotto* il
  livello delle discontinuità interne (verticale: percentile 2,9 per M4
  e 0,2 per M7 — la cucitura è più liscia di quasi tutte le coppie di
  colonne interne). Qui non c'è niente di imperfetto da segnalare.

## Punti non perfetti, in ordine di importanza

1. **Neve — misura di cucitura sopra la media interna (ma avvolgimento
   esatto).** Nel frame 1 la diff media sulla cucitura verticale è 4,62
   contro 2,63 di media interna (percentile 90,7). Non è una
   discontinuità del disegno: ogni fiocco è disegnato a tutte e 9 le
   copie di wrap, quindi il pattern è continuo per costruzione. Il numero
   viene da due cause misurabili: un paio di fiocchi grandi e luminosi
   siedono proprio sul bordo (la loro pendenza locale è più ripida della
   media di un campo quasi vuoto) e la riduzione LANCZOS dal
   supersampling tratta i bordi della tela in modo non perfettamente
   periodico. Nel foglio `controllo/m6_neve_tile2x2.png` non si vede
   nessuna linea; resta però l'unica misura non "pulita" della consegna,
   e la segnalo invece di nasconderla.

2. **Mondo 4 S4 — il loop c'è, ma oggi non ha dove agganciarsi.** Il
   riquadro (356, 994, 84×64) è misurato sulla **madre**. Nei livelli
   consegnati, però, l'asta dorata è quasi sparita: in
   `m4_s4_5_vicino` resta solo un resto dorato di pochi pixel a
   (358–365, 1074–1081), e il Mondo 4 non ha una scena pulita (non era
   nel pilota). Così com'è, posando il loop il panno fluttuerebbe senza
   asta. Diventa utilizzabile quando il Mondo 4 avrà la sua pulita con
   l'asta ripristinata alla posizione misurata (asse x≈363, pomello
   y≈996). Il composto di controllo è fatto sulla madre proprio perché è
   l'unica base dove l'asta esiste intera.

3. **Mondo 3 — la bandiera non esiste.** Il compito dava per possibili
   panni oro sugli isolotti dei Mondi 3 e 4: nel Mondo 3 non ce n'è
   nessuno, in nessuna delle 4 madri (controllate una per una). Quindi
   per il Mondo 3 non ho consegnato nulla e non c'è nessuna pulita da
   aggiornare: non è un pezzo mancante, è un pezzo che non esiste.

4. **Le bandiere sono renderizzate, non dipinte.** Il panno è
   ri-renderizzato a ogni frame da un modello parametrico (onda
   viaggiante, ampiezza crescente alla punta, ombreggiatura dalle
   pieghe): sagoma e pieghe cambiano davvero (IoU sagoma frame 1/5 =
   0,60–0,70, diff media tra frame consecutivi 5,7–14,1). Ma la
   superficie è quella di un render pulito — grana procedurale regolare,
   niente pennellata d'acquerello — ed è visibilmente più "liscia" del
   panno dipinto originale, soprattutto nel composto a quadro intero.
   Il teschio delle bandierine è un glifo ridisegnato semplificato,
   più rotondo dell'originale dipinto.

5. **Pioggia — velocità a strati, non per goccia.** Dentro ogni strato
   di profondità le gocce condividono la stessa velocità (3 velocità in
   tutto: 60/120/240 px per frame); a variare sono lunghezza, alfa e
   posizione. È la stessa struttura delle tile consegnate (campo unico
   traslato), ma se si vogliono velocità individuali per goccia vanno
   quantizzate ai multipli del tile: fattibile, non fatto qui.

6. **Pioggia — inclinazione nel disegno, non nella caduta.** Le strisce
   sono inclinate di 17,4° (angolo misurato sulle tile consegnate) ma la
   caduta è verticale, come nelle tile consegnate: una goccia non scorre
   lungo la propria striscia. Scelta ereditata e dichiarata, non un
   errore di chiusura.

7. **Coordinate inventario M4 S2/S3 stimate.** I riquadri delle bandiere
   solo dipinte del Mondo 4 (3 bandierine in S2, la bandiera
   dell'ammiraglia in S3) sono stimati da ritagli ingranditi delle madri
   con incertezza ±5–6 px: panni piccoli, sfocati o lontani, non
   misurabili per segmentazione in modo affidabile. Le coordinate delle
   bandiere consegnate e dei loop esistenti (M8, M10) sono invece quelle
   misurate nelle rispettive consegne.

8. **Bandierina3 M1 S3 — attaccatura spostata nel riquadro.** Nel
   riquadro del pilota (59×39) il panno parte da x=15, non dal bordo:
   il riquadro include spazio vuoto a sinistra. L'ho mantenuto identico,
   come richiesto (stesse coordinate del pilota), ma va saputo se si
   confrontano i riquadri tra loro.

---

## Note di Claude (integrazione)

- Integrati nel visualizzatore: pioggia M4/M7 e neve M6 (10 frame, sostituiscono i vecchi da 6), bandiere oro M1 S1/S3/S4 e bandierine M1 S3 (8 frame, stesse coordinate). In gioco le animazioni restano spente per scelta di Davide.
- NON integrato: `loop_m4_s4_bandiera` — manca la pulita del Mondo 4 con l'asta ripristinata. Se Davide vuole l'animazione lì, serve quella pulita.
- Restano col metodo vecchio `m8_bandiera` e `m10_bandiera`; M4 S2/S3 non hanno loop.
- La cucitura della neve la verifichiamo a occhio sul telefono di Davide.
