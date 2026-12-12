# Pedine speciali + pedane (consegna richiesta il 12 dic 2026)

STATO: in lavorazione

Nei nuovi campi del Laboratorio ci sono personaggi con un nome che oggi si vedono come pedine normali (il Pescatore è un esploratore, il Troll del ponte un troll qualunque, il Re Orso un orso qualunque), e vorrei anche altri personaggi e animali per variare i livelli. Servono **disegni propri**, riconoscibili dalla sagoma anche piccoli, nello stile delle pedine che hai già fatto (acquerello dipinto, vista dall'alto leggermente inclinata, personaggio che guarda verso il basso/verso il giocatore, niente contorno scuro, colori saturi, luce da in alto a sinistra, ombra morbida già nel disegno).

## Formato (identico alle pedine e ai boss già consegnati)

- PNG con sfondo trasparente, **256 px di larghezza**, altezza libera (fino a ~340 px, 400 per i giganti: dimmi l'altezza usata).
- Personaggio centrato in orizzontale, **piedi/base appoggiati circa 24 px sopra il bordo inferiore**.
- Per ogni personaggio **2 file**: posa normale e posa stanca (ha già agito: leggermente più scura/accasciata, stessa sagoma).
  - `pg_<slug>_normale.png` e `pg_<slug>_stanca.png`
- Nomi in minuscolo senza spazi. Se non puoi caricare PNG: `nome.png.b64` su una riga + `elenco.txt`.

## Proporzioni: misure vere delle pedine già nel gioco (canvas largo 256 px)

Tutti i personaggi stanno nello stesso canvas largo 256 px, con i **piedi 25 px sopra il bordo inferiore**. Quello che cambia è quanto occupa il personaggio. Per non rompere le proporzioni rispetto a quelli che hai già fatto, usa queste misure (altezza × larghezza del solo personaggio, ombra esclusa):

| Esistente | Altezza × larghezza |
|---|---|
| Goblin | 187 × 146 |
| Guerriero | 217 × 209 |
| Esploratore | 232 × 207 |
| Arciere | 253 × 177 |
| Cavaliere (con cavallo) | 257 × 239 |
| Lupo (quadrupede) | 135 × 243 |
| Orso | 207 × 243 |
| Troll | 231 × 243 |
| Golem | 212 × 243 |
| Drago | 256 × 243 |
| Boss umani (Burrasca) | 287 × 254 |
| Gigante di cenere | 370 × 222 (canvas alto 400) |

Regola: più il personaggio è grande **nel mondo**, più riempie il canvas; i piccoli restano piccoli, non vanno ingranditi per riempire. Sfondo **totalmente trasparente** (niente bianco né aloni chiari intorno ai piedi: l'ombra morbida deve essere scura e semi-trasparente, non bianca).

## Formato dei file

- PNG sfondo trasparente, 256 px di larghezza, altezza del canvas = altezza personaggio + 25 px + un po' d'aria (dimmi l'altezza usata).
- Per ogni personaggio **2 file**: posa normale e posa stanca (ha già agito: più scuro/accasciato, stessa sagoma).
  - `pg_<slug>_normale.png` e `pg_<slug>_stanca.png`
- Nomi minuscoli senza spazi. Se non puoi caricare PNG: `nome.png.b64` su una riga + `elenco.txt`.

## Personaggi con nome (già nei livelli, oggi si vedono come pedine normali)

### 1) `pescatore` — Il Pescatore (alleato da scortare, squadra del giocatore, tonalità ORO) — 215 × 150
Vecchio pescatore del faro: impermeabile giallo ocra consumato, cappello di lana o di paglia calato, barba bianca corta, stivali di gomma. Rete arrotolata su una spalla, canna da pesca o fiocina in mano, cestino di pesci alla cintura. **Non è un guerriero**: postura un po' curva e preoccupata, sguardo che cerca il giocatore. Deve far venire voglia di proteggerlo. Stanca: si appoggia alla canna, curvo.

### 2) `troll_ponte` — Il Troll del ponte (boss selvaggio, niente colore di squadra) — 290 × 240
Troll enorme, pelle grigio-verde di pietra con muschio e licheni su spalle e schiena, pancia larga, zanne, occhi piccoli gialli. Arma: una **trave di legno** strappata a un ponte (chiodi, pezzo di corda), assi legate in vita come armatura rozza. Sguardo pigro e minaccioso. Stanca: seduto/appoggiato alla trave.

### 3) `re_orso` — Il Re Orso (boss selvaggio) — 290 × 250
Orso gigante in piedi sulle zampe posteriori, pelo bruno scuro con cicatrici, **corona di ferro grezzo e corna di cervo** sulla testa, mantello logoro di pelliccia e foglie, artigli lunghi, ruggisce verso il giocatore. Nettamente diverso dall'orso normale (più grande, corona, mantello). Stanca: a quattro zampe, testa bassa.

### 4) `sentinella` — Sentinella della nebbia (nemico, squadra BLU) — 235 × 170
Guardia con **lanterna** e mantello con cappuccio blu scuro, lancia corta o clava, elmo aperto, sguardo attento: lanterna alzata, testa girata come chi sta per scoprirti. Stessi colori della squadra blu già consegnata. Stanca: lanterna abbassata.

## Altri personaggi da fare (per riempire campi e missioni future)

### Persone
- `ladro` — Ladro di cristalli (nemico, BLU): magro e agile, cappuccio e mantello corto, sacca di cristalli azzurri luminosi sulla schiena, pugnale. **205 × 140.** Stanca: accovacciato.
- `mercante` — Mercante (alleato/PNG, ORO): tondo e allegro, cappello a tesa larga, zaino enorme pieno di merci e un sacchetto di monete, bastone da viaggio. **215 × 170.** Per la missione «scorta il mercante». Stanca: siede sullo zaino.

### Animali selvatici (nemici, nessun colore di squadra, stile come lupo/orso)
- `cinghiale` — Cinghiale selvatico: tozzo, zanne, setole dritte sul dorso, pronto alla carica a testa bassa. Quadrupede basso: **150 × 215.** Stanca: accasciato di lato.
- `lupo_alfa` — Lupo alfa: più grande e chiaro del lupo normale, pelo grigio-argento, cicatrice sull'occhio, collare di pelo irto. **175 × 250.** Stanca: seduto, orecchie basse.
- `granchio` — Granchio gigante delle spiagge (marea): guscio rosso-corallo con alghe e conchiglie, chele enormi alzate. Basso e largo: **130 × 240.** Stanca: chele abbassate, guscio più scuro.
- `serpente_mare` — Serpente di mare: spire squamose blu-verde che escono dall'acqua, cresta, occhi gialli, bocca aperta. **200 × 220** (la parte di corpo fuori dall'acqua, con un po' di schiuma alla base ma trasparente intorno). Stanca: testa bassa sulle spire.

### Creature
- `spirito_nebbia` — Spirito della nebbia: figura alta e vaporosa, mantello che si sfilaccia in banchi di nebbia, due occhi chiari, lanterna spettrale. Fluttua (la base sfuma). **250 × 190.** Colore freddo bianco-azzurro, ma con **bordi leggibili su prato**, senza bianco pieno. Stanca: più trasparente, ripiegato su sé stesso.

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
