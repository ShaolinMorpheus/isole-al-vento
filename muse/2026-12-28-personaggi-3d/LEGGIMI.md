STATO: pronto — foglio altezze + passo 2 + sagome boss + bozzetti boss 6×2 (fogli precedenti approvati/caricati)

# Bozzetti a colori boss — 6 boss × 2 varianti

Cartella `bozzetti/`: un foglio per boss (`bozzetto_bora.png`, `bozzetto_burrasca.png`, `bozzetto_fulmine.png`, `bozzetto_druido.png`, `bozzetto_gelo.png`, `bozzetto_principe_maree.png`) con le due varianti affiancate e accanto la sagoma nera del guerriero in scala, più `bozzetti_riepilogo.png` con tutti e sei. Sorgenti singole 1536×2048 in `lavoro/bozzetti_raw/`, script `lavoro/componi_bozzetti.py`. Niente upload: in attesa di verdetto.

Scala fogli **4 px/cm** (riepilogo 1,7 px/cm), stessa linea di terra. Altezza boss misurata alla cima della testa, extra (vela, cresta, ciuffo, palchi, quadrante, corna) in più stimati visivamente per la composizione: Bora 235 cm, Burrasca 230, Fulmine 215, Druido 310 alla testa dell'uomo, Regina del Gelo 250, Principe delle Maree 220; guerriero 190 cm alla calotta, cresta in più. Vista frontale; Druido tre quarti leggero frontale-laterale in entrambe le varianti (mostra busto separato e corpo cervo intero). Mani vuote, nessun effetto/testo, sfondo grigio chiaro uniforme nelle sorgenti (nei fogli le figure sono composte su grigio uniforme).

Differenze tra varianti: Bora 1 placche-scudo rettangolari chiare / 2 placche trapezoidali basse e acciaio scuro, gonna più lunga; Burrasca 1 vela crema rattoppo rosso vino, più pulito / 2 vela rosso vino, più cirripedi e rame; Fulmine 1 becco uncinato e giacca lunga / 2 becco massiccio tipo pellicano e giacca corta con più alamari; Druido 1 palchi larghi, corteccia chiara, molto muschio/foglie / 2 palchi alti ramificati, corteccia scura, molti funghi; Gelo 1 dischi/colonnine argento e quadrante a disco pieno / 2 dischi ghiaccio, colonnine spesse, cristalli enormi, quadrante ad anello; Principe 1 pinne larghe a triangolo, più indaco / 2 pinne raccolte ondulate, più bianco, perle grandi.

## Correzioni permanenti boss (28 dic 2026, valide da ora in poi)

- Altezze boss alla cima della testa; vele, creste, corna, quadranti, anelli e ali vanno IN PIÙ. Ogni boss in piedi chiaramente più alto e imponente del guerriero (190 cm). Alla testa: Burrasca 230, Fulmine 215, Bora 235, Regina del Gelo 250, Signore dei Venti 300.
- Bora: generale massiccio non fata; spalle/petto larghi; vele di spalla basse, spesse, squadrate come placche d'armatura in fuori, niente ali; cresta dritta all'indietro corta; gonna di lame pesanti fino al ginocchio; gambe corazzate robuste.
- Burrasca: corpo-botte dominante; vela metà, dritta dietro la schiena e centrata; testa, barba due punte, timone spalla destra e gamba sinistra di legno ben visibili.
- Fulmine: vero uccello marino; becco lungo grosso sporgente in basso anche di fronte; collo da uccello, petto gonfio; ali-braccia larghe penne grandi; zampe palmate grandi; ciuffo di penne, non fulmine disegnato.
- Druido: centauro; busto uomo-albero dal petto del cervo, alto e separato, spalle larghe, braccia staccate, barba di radici; palchi sulla testa dell'uomo; nessun muso di cervo.
- Regina del Gelo: parte bassa oggetto clessidra (due bulbi tondi uguali, strozzatura stretta, due dischi piatti larghi sopra/sotto, quattro colonnine ai lati), non vestito; quadrante con lancette visibili.
- Principe delle Maree: testa di manta liscia larga, corna morbide, occhi ai lati; niente capelli/viso umano/gonna/stivali; piedi palmati.
- Re Orso: anello di ferro calato sulla fronte, non sospeso sopra la testa.
- Re delle Maree: due torri ben separate e distanti sul guscio.
- Titano: profilo esatto.

Limiti dichiarati bozzetti: Bora tende al mecha/robot e proporzioni tarchiate, placche v1 alte fino a metà elmo; Burrasca vela v1 larga quasi quanto il corpo (area minore, non domina), braccia ~35°; Fulmine testa girata ~15° in entrambe, dita v1 tipo artigli; Druido v1 foglie numerose a ciuffi e corteccia chiara calda, orecchie a punta non richieste, transizione petto-busto morbida; Gelo stile semi-realistico pallido, lancette v1 centro nascosto dietro la testa, quadrante v2 ad anello con terza punta, lieve alone/ombra residua alla base v1 nel foglio composto; Principe torso/bacino un po' femminili (corazza v2 tipo reggiseno), testa leggermente a 3/4, pinne assottigliate ai bordi, indaco v1 vicino al limite blu pieno.

---

# Foglio delle sagome dei boss (sezione 1)

`foglio_sagome_boss.png` (6518×2571 px): sagome NERE piene dei 17 boss nuovi (solo testo sezione 3, nessuna vecchia immagine usata come riferimento) più guerriero 190 cm per confronto, in ordine di campagna su due file con linea di terra comune, sfondo grigio chiaro, nome e altezza sotto ogni sagoma. Scala unica **3 px/cm**: altezza sagoma in pixel = cm × 3 esatta per ogni boss (Titano 1140 px, Lupo alfa 405 px); guerriero corpo 570 px = 190 cm fino alla calotta dell'elmo, cresta in più (sagoma totale 623 px). Bipedi di fronte, quadrupedi (Troll del ponte, Druido, Re delle Maree, Titano, Lupo alfa) di profilo laterale. Per i boss l'altezza è alla sommità totale della sagoma (vela, ponte e lampioni, palchi, quadrante, cresta, ali e anello inclusi), armi escluse (mani vuote, nessuna arma disegnata).
`foglio_sagome_boss_controllo80.png`: stessa scala ridotta con sagoma più alta = 80 px, per il controllo di leggibilità in piccolo.
Metodo: ogni boss generato separatamente su fondo magenta uniforme, sagoma ricavata per chiave colore (vuoti interni preservati: arco del ponte, anello rosa dei venti), ridimensionata a scala esatta. Sorgenti a colori in `lavoro/boss_raw/`, script `lavoro/componi_sagome_boss.py`. Niente upload: in attesa di ok.

Coppie simili differenziate e verificate in nero pieno anche nella striscia a 80 px:
- Gigante di cenere (altissimo, magro, ricurvo, mani-ramo) contro Gigante dei tizzoni (tozzo, quasi largo quanto alto, pancia-fornace tonda, comignolo sulla spalla).
- Signore dei Tuoni (corna larghe curve + gobba) contro Re del Vulcano (cresta spinosa a corona, coda grossa di lato, massa tonda della sacca golare) contro Re Orso (orso eretto semplice, anello-corona).
- Signora della Nebbia (campana triangolare + antenne) contro Regina del Gelo (clessidra a vita stretta + quadrante a punte) contro Generale Bora (vele-ventaglio alle spalle, vita strettissima, cresta a falce) contro Signore dei Venti (4 ali + anello rosa dei venti).
- Principe delle Maree (bipede snello, pinne triangolari, coda) contro Re delle Maree (tartaruga quadrupede con coralli/torri sul guscio).
- Capitano Burrasca, Troll del ponte e Re del Vulcano rigenerati una volta perché in nero la vela, l'arco del ponte e la coda/sacca non si leggevano: ora vela triangolare staccata, arco con vuoto visibile e due lampioni, coda separata dalla gamba.

Limiti dichiarati: Druido in sagoma si legge soprattutto come cervo con palchi enormi, il busto di vecchio si fonde col collo; Generale Bora con vele a ventaglio e cresta piegata di lato ricorda un po' una fata in piccolo; clessidra della Regina del Gelo in nero si legge anche come gonna lunga; becco dell'Ammiraglio Fulmine invisibile di fronte (restano ciuffo a saetta e giacca lunga); torri del Re delle Maree fuse in un unico complesso sul guscio; gobba del Signore dei Tuoni fusa con la testa in un'unica massa; Principe delle Maree nella sorgente a colori ha testa umana con capelli e gonna/stivali aggiunti (in sagoma le pinne e la coda si leggono, da correggere nel bozzetto a colori); Titano leggermente a 3/4 invece che profilo rigoroso.

---

# Passo 2 — Guerriero e arciere per Meshy

Cartelle `guerriero/` e `arciere/`, ciascuna con `fronte.png`, `lato.png` (profilo sinistro), `dietro.png`, `arma_1.png`, `arma_2.png`. Foglio di controllo: `foglio_controllo_passo2.png` (guerriero sopra, arciere sotto; colonne fronte/lato/dietro/arma_1/arma_2). Niente upload: in attesa di verdetto e prova Meshy di Davide.

Stessi personaggi, visi e costumi del foglio altezze approvato (immagini singole in `lavoro/raw/` usate come riferimento di identità). Posa ad A, braccia staccate dai fianchi a circa 45° (arciere circa 35–40°), mani vuote, piedi dritti in avanti, nessuna ombra a terra, nessun effetto, nessun testo. Sfondo grigio chiaro uniforme originale della generazione, personaggio NON ritagliato: solo ridimensionamento dell'intera immagine e allineamento su tela comune con estensione dei bordi dello sfondo.

## Misure

- Tela unica 1728×2304 px (3:4) per tutte e 10 le immagini, scala unica **10 px/cm**, stessa linea dei piedi (y=2200) per le 6 viste personaggio.
- Guerriero: corpo 1903 px dalla calotta dell'elmo (cresta esclusa) ai piedi ≈ 190 cm; cresta circa 17 cm in più (totale sagoma 2076–2085 px nelle tre viste).
- Arciere: 1739–1743 px dal cappuccio ai piedi ≈ 174 cm nelle tre viste.
- Armi alla stessa scala, centrate: spada 950 px = 95 cm, scudo 650 px di diametro = 65 cm, arco 1500 px = 150 cm, freccia 750 px = 75 cm (lunghezza non specificata nelle istruzioni, assunti 75 cm).
- Sfondo: bordi uniformi (deviazione standard sui bordi ≤ circa 3 livelli); il grigio non è identico tra un'immagine e l'altra (guerriero circa RGB 209/205/200, arciere circa 224/222/219, armi 196–231) perché è quello originale di ogni generazione.

## Regole permanenti dell'utente (28 dic 2026, valide da ora in poi)

1. Altezze misurate alla cima della testa, dell'elmo o del cappuccio, SENZA cresta, pennacchi o punte, che vanno in più (guerriero 190 cm fino alla calotta, alfiere 186, lanciere 184; guerriero chiaramente il più alto a piedi).
2. Guerriero: spallacci arancio-oro con solo il bordo d'acciaio; gambe un po' più lunghe.
3. Braccia in posa ad A a circa 45°, ben staccate dai fianchi; piedi dritti in avanti.
4. Sfondo: non ritagliare il personaggio, lasciare lo sfondo uniforme originale; grigio medio per chi ha vestiti chiari (guaritore, balestriere); nessun buco nella stoffa, nessun alone vicino ai piedi.
5. Alfiere: mantellina, pantaloni, guanti e stivali marrone SCURO; arancio-oro solo corazza, fascia e cresta.
6. Cavaliere: più piccolo di circa il 10% rispetto al cavallo.
7. Esploratore: viso più adulto, circa 30 anni, con un po' di barba.
8. Balestriere: dardi con la punta da un lato solo.

## Limiti dichiarati passo 2

- Mani vuote ma più aperte che semichiuse a presa; dita visibili.
- Nelle viste laterali il braccio vicino al corpo scende più verticale (circa 20–25°) che nel frontale: in profilo la posa ad A si legge meno.
- Cresta del guerriero più grande a criniera nel profilo che nel frontale/dietro.
- Lama della spada e punta della freccia con tinta acciaio azzurrina; nessuna parte di squadra blu.
- Armi piccole nella tela perché alla stessa scala dei personaggi (freccia in particolare sottile): se Meshy fatica, si possono rigenerare ingrandite.
- Faretra dell'arciere coerente nelle tre viste (frecce sopra la spalla destra, bracciale sul braccio sinistro).

---

# Foglio delle altezze — squadra

`foglio_altezze_squadra.png` (3382×1220 px, in `.png.b64` su una riga): 9 personaggi di fronte, stessa linea di terra, stessa scala 4 px/cm, righe ogni 50 cm (0–250), sfondo grigio chiaro uniforme, nessuna ombra. Proporzioni adulte (teste circa 1/6,5–1/7), costumi e colori squadra oro come da sezione 3 di ISTRUZIONI.md.

Altezze in pixel verificate nel foglio (esatte): esploratore 164 cm = 656 px, balestriere 170 = 680, arciere 174 = 696, guaritore 176 = 704, sciamano 178 = 712, lanciere 184 = 736, alfiere 186 = 744, guerriero 190 = 760, cavaliere a cavallo 255 = 1020.

Nota: altezza misurata alla sommità della sagoma, cappello/elmo/cresta inclusi; la sommità della testa sta qualche cm sotto per esploratore, lanciere, alfiere e guerriero.

Limiti dichiarati: esploratore dal viso molto giovane; guaritore con occhi grandi da cartoon; sciamano molto massiccio (circa 6–6,5 teste) con amuleto a teschio evidente; guerriero con spallacci d'acciaio bordati d'arancio invece che interamente arancio-oro e gambe un po' tozze; cavaliere con mani sulle redini ed emblemi solari su corazza e gualdrappa non richiesti; dardi del balestriere con punta a entrambe le estremità; pantaloni del lanciere grigio-blu molto desaturati sotto il gonnellino; piede destro ruotato in fuori per esploratore e arciere.

In attesa dell'ok di Davide prima del passo 2 (guerriero e arciere per la prova Meshy). ISTRUZIONI.md non toccata.