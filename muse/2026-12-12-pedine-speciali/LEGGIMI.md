STATO: pronto

# Pedine speciali + pedane e fiamme

## Commissione (prompt integrale)

«Nei nuovi campi del Laboratorio ci sono personaggi con un nome che oggi si vedono come pedine normali (il Pescatore è un esploratore, il Troll del ponte un troll qualunque, il Re Orso un orso qualunque). Servono disegni propri, riconoscibili dalla sagoma anche piccoli, nello stile delle pedine che hai già fatto (acquerello dipinto, vista dall'alto leggermente inclinata, personaggio che guarda verso il basso/verso il giocatore, niente contorno scuro, colori saturi, luce da in alto a sinistra, ombra morbida già nel disegno).

Formato (identico alle pedine e ai boss già consegnati):
- PNG con sfondo trasparente, 256 px di larghezza, altezza libera (fino a ~340 px, 400 per i giganti: dimmi l'altezza usata).
- Personaggio centrato in orizzontale, piedi/base appoggiati circa 24 px sopra il bordo inferiore.
- Per ogni personaggio 2 file: posa normale e posa stanca (ha già agito: leggermente più scura/accasciata, stessa sagoma).
  - pg_<slug>_normale.png e pg_<slug>_stanca.png
- Nomi in minuscolo senza spazi. Se non puoi caricare PNG: nome.png.b64 su una riga + elenco.txt.

I 4 personaggi:
1) pescatore — Il Pescatore (alleato da scortare, squadra del giocatore, tonalità ORO). Vecchio pescatore del faro: impermeabile giallo ocra consumato, cappello di lana o di paglia calato, barba bianca corta, stivali di gomma. Una rete arrotolata su una spalla e una canna da pesca/fiocina in mano, un cestino di pesci alla cintura. Non è un guerriero: postura un po' curva e preoccupata, sguardo che cerca il giocatore. Più piccolo e più esile di un guerriero (statura come un esploratore). Deve far venire voglia di proteggerlo. Posa stanca: si appoggia alla canna, curvo.
2) troll_ponte — Il Troll del ponte (boss selvaggio, niente colore di squadra). Troll enorme, 1,4× una pedina normale, pelle grigio-verde di pietra con muschio e licheni sulle spalle e sulla schiena, pancia larga, zanne, occhi piccoli gialli. Come arma una trave di legno strappata a un ponte (con chiodi e un pezzo di corda), assi di ponte legate in vita come armatura rozza. Sguardo pigro ma minaccioso: sta di guardia sul ponte. Posa stanca: si siede/si appoggia alla trave.
3) re_orso — Il Re Orso (boss selvaggio). Orso gigante (1,5×), pelo bruno scuro con cicatrici, corona di ferro grezzo e corna di cervo incastrate sulla testa, mantello logoro di pelliccia e foglie sulle spalle, artigli lunghi. Ruggisce o sta in piedi sulle zampe posteriori a guardare il giocatore. Deve essere nettamente diverso dall'orso normale (più grande, corona, mantello). Posa stanca: a quattro zampe, testa bassa.
4) sentinella — Sentinella della nebbia (nemico, squadra BLU). Guardia con lanterna e mantello con cappuccio blu scuro, lancia corta o clava, elmo aperto; occhi attenti. Deve sembrare qualcuno che ti scopre se ti avvicini: lanterna alzata, testa leggermente girata. Stesso stile e colori della squadra blu già consegnata. Posa stanca: lanterna abbassata.

Pedane e fiamme (oggetti di terreno, 128×128 px, PNG trasparente, vista dall'alto come le caselle):
Il gioco ora ha pedane: una pedina ferma sopra attiva un effetto (abbassa un ponte levatoio, spegne o accende delle fiamme). Oggi le disegno io nel codice in modo provvisorio; vorrei i tuoi disegni.
- pedana_ponte_su.png / pedana_ponte_giu.png: lastra di pietra con un simbolo di ponte (arco). su = in rilievo, giu = premuta (leggermente incassata, più scura, con un alone luminoso).
- pedana_fuoco_su.png / pedana_fuoco_giu.png: stessa lastra con un simbolo di fiamma.
- Grigio neutro con bordo incavato: il colore (azzurro, arancio, viola) lo aggiungo io nel codice, così lo stesso disegno serve per più coppie.
- braciere_spento.png: griglia di ferro con carboni scuri sul prato.
- braciere_acceso_1..4.png: 4 fotogrammi della fiamma (alta fino a ~100 px sopra la casella, colori caldi saturi, base appoggiata sulla griglia), per un ciclo ripetuto.
- foglia_ponte_pedana.png (opzionale): foglia di ponte levatoio con un piccolo ingranaggio/catena, per distinguerla dal levatoio a turni.

Cosa NON deve cambiare: le pedine già consegnate (guerriero, arciere ecc., boss) non si toccano. Dimensioni, ombra e posizione dei piedi come sopra.
Quando hai finito, cambia la riga in alto in STATO: pronto.»

## Consegna

18 pezzi + foglio di controllo. Ogni PNG ha il suo `nome.png.b64` su una riga; elenco completo in `elenco.txt`.

### Personaggi (PNG trasparente, larghezza 256, ancora (128, H−24), piedi 24 px sopra il bordo inferiore, ombra morbida nel disegno)

| File | Tela | Figura (l×a) | Note |
|---|---|---|---|
| pg_pescatore_normale.png | 256×342 | 147×310 | Impermeabile giallo ocra, cappello di lana, barba bianca, rete arrotolata sulla spalla, canna in mano, cestino di pesci alla cintura, sguardo preoccupato verso il giocatore. La tela è più alta dell'esploratore (264) perché la canna sale sopra la testa; la statura del corpo è da esploratore. |
| pg_pescatore_stanca.png | 256×342 | 172×283 | Appoggiato alla canna con entrambe le mani, curvo, testa bassa. |
| pg_troll_ponte_normale.png | 256×335 | 248×289 | Enorme, pelle grigio-verde con muschio e licheni, pancia larga, zanne, trave di ponte con chiodi e corda sulla spalla, assi legate in vita. La larghezza (trave) limita l'altezza: tela 335 ≈ 1,37× il guerriero (245). |
| pg_troll_ponte_stanca.png | 256×335 | 235×303 | Seduto a terra, appoggiato alla trave piantata accanto a lui. |
| pg_re_orso_normale.png | 256×399 | 165×367 | In piedi sulle zampe posteriori, ruggisce, corona di ferro con corna di cervo, mantello di pelliccia e foglie, cicatrici, artigli lunghi. |
| pg_re_orso_stanca.png | 256×399 | 191×299 | A quattro zampe di profilo, testa bassa, corona inclinata. |
| pg_sentinella_normale.png | 256×314 | 248×281 | Armatura blu acciaio, mantello blu scuro, elmo aperto, lancia corta, lanterna accesa alzata, sguardo attento leggermente girato. |
| pg_sentinella_stanca.png | 256×314 | 210×262 | Cappuccio tirato su, lanterna abbassata, spalle curve, lancia verso il basso. |

Posa stanca = posa diversa (come da commissione) + trattamento coerente con le pedine consegnate: saturazione ×0,55, valore ×0,92. Stessa scala della posa normale, stessa tela, piedi alla stessa ancora.

### Pedane e fiamme (PNG trasparente, vista dall'alto)

| File | Misura | Ancora | Note |
|---|---|---|---|
| pedana_ponte_su.png | 128×128 | centro (64,64) | Lastra di pietra grigio neutro, bordo incavato, simbolo ponte inciso (impalcato, paletti, arco, pile). In rilievo: più chiara, smusso con luce alto-sinistra. |
| pedana_ponte_giu.png | 128×128 | centro (64,64) | Stessa lastra e stesso simbolo, premuta: incassata, più scura, alone luminoso neutro attorno al simbolo. |
| pedana_fuoco_su.png | 128×128 | centro (64,64) | Stessa lastra, simbolo fiamma inciso. In rilievo. |
| pedana_fuoco_giu.png | 128×128 | centro (64,64) | Stessa lastra e stesso simbolo, premuta con alone neutro. |
| braciere_spento.png | 128×128 | centro griglia (64,64) | Griglia di ferro con barre e rivetti, carboni scuri con cenere, su una chiazza di prato dipinta inclusa nel pezzo. |
| braciere_acceso_1..4.png | 128×228 | centro griglia (64,164) | La casella è nei 128 px in basso (y100–228): allineare il basso della tela alla casella. Fiamma con base sulla griglia, punta fino a ~100 px sopra il bordo superiore della casella. Ciclo di 4 fotogrammi, consigliati 6–8 fps. |
| foglia_ponte_pedana.png | 128×128 | centro (64,64) | Foglia di ponte levatoio vista dall'alto: assi con venature, due bande di ferro con rivetti, ingranaggio in basso al centro e catena fino all'angolo in alto a destra. |

Le pedane sono in grigio neutro (canali R=G=B sulla pietra): il colore di coppia va aggiunto nel codice. Le due coppie condividono la stessa lastra e la stessa grana; cambiano solo simbolo e stato su/giu.

### Foglio di controllo

`foglio_controllo.png` (1104×1484): personaggi normali e stanchi a misura piena su prato, personaggi a 50 px di altezza, pedane a misura piena e a 64 px, braciere spento, foglia ponte, 4 fotogrammi del braciere acceso.

## Metodo

- Personaggi: dipinti a coppie (posa normale + stanca nella stessa immagine, fondo magenta piatto) con riferimento di stile delle pedine/creature già consegnate; ritagliati dal magenta con despill, erosione 1 px e piumatura; scalati alla misura, centrati, ombra morbida ellittica aggiunta sotto i piedi. Sorgenti e script in `lavoro/`.
- Pedane, braciere, foglia: disegno programmatico con grana dipinta (supersample 3×), per grigio neutro esatto, lastra identica tra le coppie e ciclo fiamma chiuso per costruzione (parametri periodici in fase: altezza, oscillazione, scintille, bagliore dei carboni).

## Verifiche

- Round-trip `.b64` → PNG identico byte per byte e pixel per pixel: 19/19 file.
- Chiusura ciclo braciere: fotogramma a fase 2π (il quinto) identico al fotogramma 1, diff massima 0, diff media 0,0.
- Personaggi centrati (centro figura x=127–127,5), piedi a H−24, margine in alto ≥8 px, larghezza figura ≤248 px.
- Trasparenza controllata su fondo bianco, grigio scuro e verde: nessuna frangia magenta, nessun alone (controllo anche a 400% sul bordo barba/cappello del Pescatore).
- Controllo anti-lettere a 200% su tutti i personaggi: nessuna scritta, nessuna lettera.
- Leggibilità a ~50 px di altezza: sagome e colori distinguibili (giallo Pescatore, verde massiccio Troll, bruno Re Orso con corna, blu Sentinella con lanterna).
- Simboli pedane leggibili a 128 px e a 64 px.

## Limiti onesti

- La vista dei personaggi è un po' più frontale delle pedine Gruppo 10 (più vicina ai boss): la sagoma si legge meglio, ma dall'alto puro non è identica alle pedine normali.
- Pescatore: tela 342 px (sopra i ~340 indicati) perché la canna alzata deve starci tutta; il corpo è da esploratore. Se serve, si può accorciare la canna in una -v2.
- Troll: la trave larga limita la scala a 256 px di larghezza; tela 335 px (1,37× il guerriero) invece di 1,4× pieni.
- Sentinella stanca: cappuccio tirato su, mentre nella posa normale l'elmo è scoperto; stesso personaggio e stessi colori, ma il copricapo cambia tra le pose.
- Pedane, braciere e foglia sono disegno programmatico con grana dipinta: puliti e coerenti, un gradino sotto la pennellata piena dei personaggi. La fiamma è a strati stilizzati (gocce sovrapposte con grana), non dipinta a mano fotogramma per fotogramma.
- Il braciere include una chiazza di prato dipinta sotto la griglia (come da commissione «sul prato»): su terreno non erboso la chiazza si vedrà; se serve, la tolgo in una -v2 lasciando solo griglia e ombra.
