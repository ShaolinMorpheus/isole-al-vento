# Pedine speciali + pedane (consegna richiesta il 12 dic 2026)

STATO: in lavorazione

Nei nuovi campi del Laboratorio ci sono personaggi con un nome che oggi si vedono come pedine normali (il Pescatore è un esploratore, il Troll del ponte un troll qualunque, il Re Orso un orso qualunque). Servono **disegni propri**, riconoscibili dalla sagoma anche piccoli, nello stile delle pedine che hai già fatto (acquerello dipinto, vista dall'alto leggermente inclinata, personaggio che guarda verso il basso/verso il giocatore, niente contorno scuro, colori saturi, luce da in alto a sinistra, ombra morbida già nel disegno).

## Formato (identico alle pedine e ai boss già consegnati)

- PNG con sfondo trasparente, **256 px di larghezza**, altezza libera (fino a ~340 px, 400 per i giganti: dimmi l'altezza usata).
- Personaggio centrato in orizzontale, **piedi/base appoggiati circa 24 px sopra il bordo inferiore**.
- Per ogni personaggio **2 file**: posa normale e posa stanca (ha già agito: leggermente più scura/accasciata, stessa sagoma).
  - `pg_<slug>_normale.png` e `pg_<slug>_stanca.png`
- Nomi in minuscolo senza spazi. Se non puoi caricare PNG: `nome.png.b64` su una riga + `elenco.txt`.

## I 4 personaggi

### 1) `pescatore` — Il Pescatore (alleato da scortare, squadra del giocatore, tonalità ORO)
Vecchio pescatore del faro: impermeabile giallo ocra consumato, cappello di lana o di paglia calato, barba bianca corta, stivali di gomma. Una rete arrotolata su una spalla e una canna da pesca/fiocina in mano, un cestino di pesci alla cintura. **Non è un guerriero**: postura un po' curva e preoccupata, sguardo che cerca il giocatore. Più piccolo e più esile di un guerriero (statura come un esploratore). Deve far venire voglia di proteggerlo. Posa stanca: si appoggia alla canna, curvo.

### 2) `troll_ponte` — Il Troll del ponte (boss selvaggio, niente colore di squadra)
Troll enorme, 1,4× una pedina normale, pelle grigio-verde di pietra con muschio e licheni sulle spalle e sulla schiena, pancia larga, zanne, occhi piccoli gialli. Come arma una **trave di legno** strappata a un ponte (con chiodi e un pezzo di corda), assi di ponte legate in vita come armatura rozza. Sguardo pigro ma minaccioso: sta di guardia sul ponte. Posa stanca: si siede/si appoggia alla trave.

### 3) `re_orso` — Il Re Orso (boss selvaggio)
Orso gigante (1,5×), pelo bruno scuro con cicatrici, **corona di ferro grezzo e corna di cervo** incastrate sulla testa, mantello logoro di pelliccia e foglie sulle spalle, artigli lunghi. Ruggisce o sta in piedi sulle zampe posteriori a guardare il giocatore. Deve essere nettamente diverso dall'orso normale (più grande, corona, mantello). Posa stanca: a quattro zampe, testa bassa.

### 4) `sentinella` — Sentinella della nebbia (nemico, squadra BLU)
Guardia con **lanterna** e mantello con cappuccio blu scuro, lancia corta o clava, elmo aperto; occhi attenti. Deve sembrare qualcuno che ti scopre se ti avvicini: lanterna alzata, testa leggermente girata. Stesso stile e colori della squadra blu già consegnata. Posa stanca: lanterna abbassata.

## Pedane e fiamme (oggetti di terreno, 128×128 px, PNG trasparente, vista dall'alto come le caselle)

Il gioco ora ha **pedane**: una pedina ferma sopra attiva un effetto (abbassa un ponte levatoio, spegne o accende delle fiamme). Oggi le disegno io nel codice in modo provvisorio; vorrei i tuoi disegni.

- `pedana_ponte_su.png` / `pedana_ponte_giu.png`: lastra di pietra con un simbolo di ponte (arco). *su* = in rilievo, *giu* = premuta (leggermente incassata, più scura, con un alone luminoso).
- `pedana_fuoco_su.png` / `pedana_fuoco_giu.png`: stessa lastra con un simbolo di fiamma.
- **Grigio neutro con bordo incavato**: il colore (azzurro, arancio, viola) lo aggiungo io nel codice, così lo stesso disegno serve per più coppie.
- `braciere_spento.png`: griglia di ferro con carboni scuri sul prato.
- `braciere_acceso_1..4.png`: 4 fotogrammi della fiamma (alta fino a ~100 px sopra la casella, colori caldi saturi, base appoggiata sulla griglia), per un ciclo ripetuto.
- `foglia_ponte_pedana.png` (opzionale): foglia di ponte levatoio con un piccolo ingranaggio/catena, per distinguerla dal levatoio a turni.

## Cosa NON deve cambiare
Le pedine già consegnate (guerriero, arciere ecc., boss) non si toccano. Dimensioni, ombra e posizione dei piedi come sopra.

Quando hai finito, cambia la riga in alto in `STATO: pronto`.
