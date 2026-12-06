# Scene storia rifatte — stile unico (5 scene)

Rifacimento di 5 scene illustrate della storia in UNO stile unico: acquerello dipinto a mano, colori naturali caldi, linee morbide, profondità su più livelli. Riferimenti di stile: Mondo 4 scena 1, Mondo 1 scena 3, Mondo 4 scena 4. I personaggi sono dipinti con lo STESSO livello di dettaglio dello sfondo: niente figure stilizzate o da cartone (era il difetto da correggere). Formato 840×1200 verticale, nessun testo nelle immagini.

Per ogni scena: `mX_sN_pulita.png` (la scena completa appiattita) + 5 livelli separati per l'animazione, derivati dal master con taglio e ricostruzione (inpaint), con verifica di ricomposizione contro il master:

- `mX_sN_1_cielo.png` — cielo opaco, senza nuvole
- `mX_sN_2_nuvole.png` — nuvole (o neve/fumo, secondo la scena)
- `mX_sN_3_terreno.png` — mare / lago / campo di lava
- `mX_sN_4_lontano.png` — elementi lontani
- `mX_sN_5_vicino.png` — primo piano: isola e personaggi / molo e figure / Ginevra / drago e compagnia

**Ordine di disegno: cielo → lontano → terreno → nuvole → vicino.**

## Cast e nomi (PROVVISORI)

I nomi sono provvisori, servono solo per questo LEGGIMI: nelle immagini non c'è testo e potranno cambiare. I protagonisti sono le unità oro del gioco, nelle loro uniformi, dipinte:

- **Arduino** — il Guerriero (elmo crestato, scudo rotondo)
- **Folco** — l'Arciere (cappuccio, arco lungo, faretra)
- **Bernardo** — il Lanciere (elmo con cresta oro, lancia)
- **Riccardo** — il Cavaliere (armatura completa oro, lancia da giostra)
- **Merlo** — lo Sciamano (cappuccio, bastone con sfera azzurra)
- **Agnese** — la Guaritore (veste bianca, gemma verde)
- **Ginevra** — la cartografa: cappello e mantello blu, treccia, la bussola rotta (la Rosa dei Venti) in mano. **Ginevra sostituisce Mira** (stesso aspetto, nuovo nome provvisorio).
- Il gruppo si chiama **«I Custodi della Rosa»** e **sostituisce «Compagnia dell'Alba»** ovunque.
- **Ruggero** è il nome provvisorio del Custode (non compare in queste 5 scene).
- Esploratore e Alfiere NON compaiono come protagonisti; gli abitanti del posto restano comparse senza nome.

Foglio di controllo del cast: `controllo/foglio_cast.png` (i 7 protagonisti ingranditi: fronte/tre quarti da Mondo 1 scena 4, di spalle da Mondo 1 scena 1).

## Mondo 1 scena 1 — `m1_s1` (rifatta)

Alba: il sole sorge sul mare con il suo riflesso; in primo piano la riva dell'isola con la bandiera oro (asta con pomo, il panno è del gioco come nelle scene Mondo 1 già consegnate) e TUTTI e 7 i protagonisti di spalle che guardano l'alba, riconoscibili dagli attrezzi delle pedine. Isolotto con palme lontano a destra (livello lontano).

- Ricomposizione vs master: differenza media **0,97**
- Centratura: sole centroide x=402 (−18 px dall'asse 420), riflesso in asse; gruppo in primo piano centroide x=422
- Limiti dichiarati: la riva in primo piano è grande ed esce dal bordo inferiore del quadro (non è un isolotto intero circondato dal mare come la vecchia scena 1); le figure sono di spalle, i volti non si vedono (i fronti sono nel foglio cast dalla scena 4)

## Mondo 1 scena 4 — `m1_s4` (rifatta)

Pieno giorno: la grande isola di casa in primo piano, la bandiera oro al vento sull'asta, TUTTI e 7 i protagonisti sull'isola intorno all'asta. Isolotto lontano a sinistra (livello lontano).

- Ricomposizione vs master: differenza media **0,235** (era 0,24 prima della correzione attrezzi)
- Centratura: isola e gruppo centroide x=411; asta a x≈400, panno oro che sventola a destra
- **Correzione attrezzi m1_s4** (6 dic 2026, su richiesta dell'utente): ritoccato il master e ri-derivati i 5 livelli con la stessa pipeline. (1) Rimossa la faretra sulle spalle di Arduino: restano elmo crestato, spada e scudo rotondo; la faretra dietro il cappuccio di Folco è la sua e resta. (2) L'arco lungo è ora impugnato da Folco (la sua mano, con le dita sull'asta, e il suo braccio dal cappuccio) e la lama grigia curva al suo fianco è stata rimossa (resta un piccolo pugnale nel fodero alla cintura). (3) Bernardo impugna la sua lancia: mano guantata sull'asta al petto, punta d'acciaio in alto tra le fronde. (4) Il bastone con la sfera è impugnato da Merlo (mano e manica marrone dal suo mantello); Riccardo tiene solo l'asta della bandiera e lo scudo, non tocca il bastone. I ritocchi toccano solo le zone degli attrezzi: 37.839 pixel cambiati sul master (3,8% del quadro; nuclei delle 5 maschere 24.471 px, il resto è la sfumatura dei bordi), fuori dalle zone il master è identico byte per byte. Bernardo resta in parte coperto da Ginevra (composizione invariata). Nella scena 1 gli attrezzi sono quelli giusti per ciascuno

## Mondo 4 scena 2 — `m4_s2` (rifatta, Golfo delle Tempeste)

Il porto nella tempesta: Ginevra INTERA sul molo, con i PIEDI SULLE ASSI del molo (nella scena consegnata le gambe sparivano sotto l'acqua: difetto corretto), la bussola rotta alzata in mano; accanto a lei il nostromo come comparsa senza nome, che indica le navi. Flotta a vela e faro acceso sugli scogli (livello lontano).

- Ricomposizione vs master: differenza media **1,90** (la più alta della consegna: il cielo è quasi tutto nuvole di tempesta e il livello cielo è ricostruito a texture sotto di esse)
- Misure: Ginevra intera nel quadro, riquadro x 534–796, y 616–1062, stivali sulle assi asciutte del molo che riempie il basso del quadro; nostromo riquadro x 100–388, y 548–1112; la coppia ha centro ≈ x 462
- Limiti dichiarati: le strisce di pioggia restano dipinte nel livello cielo; il livello nuvole contiene le nubi di tempesta

## Mondo 6 scena 2 — `m6_s2` (rifatta, Altopiani del Gelo)

Ginevra SOLA al centro del lago ghiacciato, china sulla BUSSOLA GELATA (la bussola rotta coperta di ghiaccio e ghiaccioli) che tiene protesa sul ghiaccio per provarla; i 6 Custodi sono in fondo, piccoli sulla riva tra gli abeti (uno a cavallo: Riccardo). Montagne e abeti come nelle scene Mondo 6 consegnate, lieve bufera, palette fredda. Niente pattinatore, niente sciarpa rossa, niente bandiere, niente corda.

- Ricomposizione vs master: differenza media **0,06**
- Banda superiore libera per la neve del gioco: il livello nuvole ha alpha azzerato nelle prime 84 righe; il crinale più alto arriva a y=47, la mediana delle creste è a y=153; sotto y=555 i brillii del ghiaccio restano nel livello terreno (non scivolano se il livello nuvole si muove)
- Centratura: figura centroide x=356 (−64 px dall'asse: il valore include treccia e mantello svolazzanti a sinistra; la testa è a x≈365 e la bussola gelata che sta provando è a x≈437, +17 dall'asse)
- Limiti dichiarati: Ginevra porta anche un piccolo ciondolo a forma di bussola alla cintura, oltre alla bussola gelata in mano (duplicazione del generatore, dichiarata); il cielo del livello 1 è ricostruito a texture, come già dichiarato per le scene Mondo 6

## Mondo 3 scena 4 — `m3_s4` (rifatta, Terre di Fuoco)

Il DRAGO ROSSO FERITO in fuga, GRANDE nel cielo: è il drago del gioco, il disegno «predatore» della consegna drago (squame rosse, occhio ambrato a fessura, spine sulle guance, corna, ali ampie). La ferita si legge senza sangue: la membrana dell'ala destra è strappata con buchi sfrangiati, graffi chiari sul collo e sul fianco, un filo di fumo da una narice, testa bassa e stanca. Sotto, i 7 Custodi davanti al campo di lava lo guardano andare, tra le scintille.

- Ricomposizione vs master: differenza media **0,81**
- Misure: drago riquadro x 18–838, y 8–467 (occupa quasi tutta la larghezza nella metà alta), centroide (446, 195); compagnia in basso, y 830–1146
- Limiti dichiarati: le scintille sono dipinte nei livelli (cielo e terreno), non sono un loop animato a parte; dietro il drago le rocce del livello lontano sono ricostruite con inpaint

## Note tecniche

- Master generati a 1264×1824 e portati a 840×1200 con un ritaglio centrale verticale di 18 px (9 sopra e 9 sotto) e ricampionamento Lanczos: nessuna deformazione.
- Livelli derivati dal master con il procedimento della serie (taglio guidato da maschere + ricostruzione inpaint delle parti coperte); la `pulita` è il master appiattito.
- Fogli di controllo in `controllo/`: per ogni scena il master affiancato alla sua ricomposizione dai 5 livelli, più il foglio cast.
- Ogni PNG è anche in formato `.b64` su una riga (nessun file supera ~2,9 MB in .b64: nessuna divisione in parti).
- Script di lavoro in `lavoro/` (`prepara.py`, `processa.py`, `foglio_cast.py`, `codifica.py`).

STATO: pronto
