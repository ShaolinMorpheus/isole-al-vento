# Isole al Vento — registro modifiche

> **Versioni:** il gioco è in alpha. Il numero interno (v59, v58…) conta le uscite; in gioco si vede come «v0.5.9 alpha» (decine e unità separate: 58 → v0.5.8). Le note qui sotto continuano a essere scritte a ogni modifica ma **in gioco non sono visibili** finché non viene deciso (interruttore `SHOW_LOG` in `www/index.html`).

(Il registro è anche dentro il gioco, ma per ora è nascosto: in gioco si vede solo la versione.)

## v264 — v0.26.4 (15 dic 2026)
- Boss distanziati: scambiato il contenuto di 2-7↔2-4, 3-6↔3-4, 8-7↔8-5, 9-6↔9-4 (in `livelli.py`, `SCAMBI`; id, premio e numero restano al loro posto). Mappa boss: Gigante di cenere ora 3-4.

## v263 — v0.26.3 (14 dic 2026)
- Incendio: fiamme disegnate sopra gli alberi (`wfFlames`) con bagliore; scritte Fuoco/Incendio/Spento più lunghe.

## v262 — v0.26.2 (14 dic 2026)
- Incendio: la pioggia spegne solo metà delle caselle in fiamme (a scacchiera), le altre non si allargano ma si consumano. Campo «L'incendio nel bosco»: prima pioggia al round 8, seconda al 17.

## v261 — v0.26.1 (14 dic 2026)
- Nuova meccanica: ponti al vento (crollano col vento forte, si ricostruiscono col bel tempo).
- Nuova meccanica: incendio nel bosco (si propaga, il vento lo spinge, la pioggia lo spegne, lascia cenere).
- Laboratorio: due campi di prova per queste meccaniche.

## v260 — v0.26.0 (14 dic 2026)
- Quattro campi del Laboratorio in campagna al posto di livelli piatti, stessi numeri (progressi salvi): 3-5 La marcia forzata (`noUndo`), 4-5 Scegli le tue truppe (`pick`, 16 punti/6 pedine), 5-1 L'accampamento degli orchi, 6-1 Il lago che gela. Definiti in `livelli_lab.py` (copia in `labs_dump.json`), esclusi dalla guarnigione Alta (`NOGARR`).
- `campagna.js`: `pickUI()` condivisa tra Laboratorio e campagna (livelli con `pick`). Campi tolti dal Laboratorio (`LABS` vuoto, sezione nascosta).
- Prova: 3-5 Facile 70 / Medio 32 / Alta 0 (con potenziamenti 97/95/50); 4-5 73/48/3 (100/100/77); 5-1 98/95/20; 6-1 il bot non sa attraversare il lago a tempo (da provare a mano).

## v259 — v0.25.9 (14 dic 2026)
- `note()` (campagna) e `toast()`: testi lunghi ≥28/34 caratteri restano almeno 10 s; la nota si chiude con un tocco.
- IA Facile (`always:true` in `AI_LEVELS.facile`): ogni pedina del computer si muove comunque (anche `stay` delle guardie), allontanandosi dal nemico vicino, senza attaccare.
- Gelo: `ORGC` tiene le acque già costruite per chiave (preparate a campo fermo), niente `orgBuild` al cambio; in livelli col gelo l'acqua non è cotta nella cache del terreno e la chiave della cache non dipende dal gelo → niente ricostruzione del terreno. Dissolvenza di 1,8 s (`FRZ_D`). Misura a CPU 4×: picco fotogramma 1100 ms → 100 ms.

## v258 — v0.25.8 (13 dic 2026)
- Mondo 5 da 4 boss a 1: `livelli_lab.py` `_cambia()` — 5-2 elim, 5-5 stazioni (due `S` sulle isole), 5-7 raggiungi (tre `T` in cima); i vecchi boss restano capi forti senza il flag `boss`. 5-5: niente guarnigione in Alta (`NOGARR` in `campagna-diff.js`), `ALTA_BOOST['5-5']` -3. Prova (80 partite): 5-5 Facile 76 / Medio 54 / Alta 0 (con tutti i potenziamenti 70); 5-7 Facile 85 / Medio 67 / Alta 25; 5-2 (pedane) non misurabile dal computer.
- `prova.py`: con IA «guardia» il giocatore automatico va comunque alle stazioni. `package.json` 0.25.8.

## v257 — v0.25.7 (13 dic 2026)
- Bilanciamento boss: prova con 100–150 partite per difficoltà su 4-7, 6-5, 9-2, 1-8. Solo 4-7 (e 10-5) avevano Alta più facile di Medio: l'avversario preciso fa uscire il boss e muore prima del tempo. In `campagna-diff.js` (`BOSSD`): boss ×1,6 vita e +2 attacco in Alta, ×0,85 vita in Medio, −1 attacco in Facile, solo per questi due livelli. 6-5, 9-2 e 1-8 sono già in ordine (differenze solo di rumore). `package.json` 0.25.7.

## v256 — v0.25.6 (13 dic 2026)
- Tasto indietro Android (`www/indietro.js`): chiude le finestre, apre la pausa nei livelli, torna al menu; dalla home due pressioni per uscire.
- Gioco più leggero: governatore dei fotogrammi (30 fps a campo fermo, 60 con azione, nessun disegno sotto menu/campagna); tolta la risoluzione adattiva (`DPRCAP=2.5` fisso).
- Pulizia: ~613 righe di grafica non usata (vista 3/4, zone, mare vecchio, varianti LOOK, pulsanti nascosti) e cartelle immagini morte (v34, terreno-zone, terreno-v2/zone, terreno-unico). Il Costruttore di ponti tolto dal Laboratorio (è il 7-3). `package.json` allineato.

## v255 — v0.25.5 (13 dic 2026)
- Il Costruttore di ponti (lab35) portato in campagna come livello 7-3 (sostituisce «Il ponte crollato»): `da_lab('lab35', ...)` in `livelli_lab.py`, con `viewRows`/`sectors` copiati nel livello. Prova automatica (200 partite, `Isole.simEscort`): Facile ~86%, Medio ~77%, Alta ~39%.
- `campagna-diff.js`: in Facile, per le mappe a settori, un nemico in meno (il più vicino alla partenza).

## v254 — v0.25.4 (13 dic 2026)
- Prestazioni (livelli con molta acqua, in particolare nel gelo): meteo (neve, pioggia, nebbia, vento) su una tela a parte a risoluzione ridotta (`wxBegin/wxEnd`); superficie dell'acqua organica inclusa nella cache del terreno (`orgPrep`, `orgCanBake`, `TCBAKE`; non durante gelo/disgelo animati); riflessi a 1/3 di risoluzione e ridisegnati ogni 0,13 s, nel ghiaccio una volta sola. Misure con CPU rallentata 4×: livello 1-5 a riposo 116 → 71 ms/fotogramma, in gelo 130 → 100 ms (prima del bake).

## v253 — v0.25.3 (13 dic 2026)
- `campagna-diff.js`: per i livelli «raggiungi» a settori (per ora solo lab35) Facile = nemici −1 attacco/−1 vita, Alta = +2 vita/+1 attacco/risveglio +2/−4 round. Gli altri livelli «raggiungi» restano invariati.
- Prova di bilanciamento: nuovo `Isole.simEscort` (giocatore attento: truppe avanti, il Costruttore lavora solo quando è sicuro). lab35, 24 prove: Facile ~88%, Medio ~67–75%, Alta ~42%.

## v252 — v0.25.2 (13 dic 2026)
- Orco: disegni definitivi di Muse (`muse/2026-12-13-orco/`) al posto del provvisorio.
- Difficoltà: tolta la riga «Insane» bloccata dalla scelta (il codice `NAMES[3]` resta).
- lab35: un lupo in meno (U 7,10). Simulazione con bot attento, 10 prove: Facile 50%, Medio 30%, Alta 10%.

## v251 — v0.25.1 (13 dic 2026)
- Musica: `assets/musica/partita.mp3` («Eroi del Medioevo», 96 kbps) come sottofondo di tutte le partite a volume .17 (boss: tema proprio). Le tracce `mondoN.mp3` restano per la mappa dei mondi.

## v250 — v0.25.0 (13 dic 2026)
- Prestazioni: terreno disegnato in una cache (zoom e pan fluidi), animazioni CSS senza filtri, minimappa nascosta quando non serve, risoluzione adattiva (`perfWatch`). Opzioni grafiche di prova bloccate ai valori attuali e nascoste (codice conservato, da eliminare dopo conferma).
- Computer: contatore «mosse N su M», velocità più lenta di base e opzione «Velocità del computer» (lenta/standard/veloce).
- Abilità speciali dal mondo 2 (`abOk`) con spiegazione al primo uso.
- Livello 1-1 con laghetto. Mappe a settori: `def.viewRows`, il settore coperto è mare aperto (niente velo con «?»), dissolvenza e spostamento della camera all'apertura. Costruttore di ponti (lab35) riscritto: mappa lunga 11×26, isole più naturali.

## v248 — v0.24.8 (13 dic 2026)
- Alleati: disegni definitivi di Muse (normali e stanchi) per Guardiano del faro, Vulcanologo e Costruttore di ponti; `BOSSH` a 250.

## v247 — v0.24.7 (13 dic 2026)
- Settori: `def.sectors` (`cells:[x0,y0,x1,y1]`, `pad` o `reach`) coprono parte della mappa con la bruma (`veilDraw`); `g.vm` blocca le caselle, i nemici sotto non agiscono né si vedono; si aprono con `secOpen`. Pedane `vip` (solo la pedina da scortare) e `keep` (ponte che resta giù).
- Laboratorio: nuovo livello «Il Costruttore di ponti» (lab35).
- Personaggi: nuovi alleati Guardiano del faro, Vulcanologo e Costruttore di ponti (schede, frasi, disegni provvisori, `BSS`/`BSSN`/`BSSG`/`BOSSN`/`BOSSH`).
- 4-4 «Il guardiano e le due porte» (era il Messaggero) e 9-3 «Fuga dal cratere» (era la Guida): cambiato il personaggio da scortare.

## v246 — v0.24.6 (13 dic 2026)
- Imprese: nuova scheda «Personaggi» (`renderPersonaggi`, alleati); il conteggio del Bestiario non include più gli alleati.

## v245 — v0.24.5 (13 dic 2026)
- Bestiario: `BSSG` assegna i personaggi speciali a una sezione: Personaggi (solo alleati), Creature selvatiche, Truppe nemiche.

## v244 — v0.24.4 (13 dic 2026)
- Campagna: i campi lab1–lab21 del Laboratorio diventano livelli (`livelli_lab.py`, `da_lab(..., full=True)`: porta anche ondate, drago, correnti, meteo a sequenza) al posto di 3-1, 3-4, 4-1, 4-2, 4-5, 4-6, 5-3, 5-5, 5-7, 6-4, 6-6, 6-7, 7-2, 7-5, 8-2, 8-3, 8-6, 8-7, 9-6, 10-1, 10-9. Ricompense e difficoltà restano quelle del livello sostituito; boss ripetuti con nome nuovo e stesso disegno (Capobranco, Principe delle Maree, Gigante dei tizzoni).
- `applica_manuali`: ondate/drago/correnti/eventi del livello sostituito si tolgono se il nuovo non li porta; il meteo del campo usa il pool del mondo (senza gelo dove c'è acqua da attraversare).
- Laboratorio: restano lab31–lab34 (da provare). Bestiario: «Personaggi».

## v243 — v0.24.3 (12 dic 2026)
- Laboratorio: tolto lab27 «Il cancello a due chiavi» (già in campagna come 1-5).

## v242 — v0.24.2 (12 dic 2026)
- Laboratorio: tolti i campi già finiti in campagna (lab22–26, lab28–30); restano lab1–21 e lab27 + 4 nuovi.
- Nuovo motore: regola `noUndo` (+ `noUndoTitle`, `noUndoWhy`, `noUndoShort`): Annulla bloccato, avviso grande a inizio livello (`#ovWarn`), toast «Ehi capo…» se si tocca Annulla. Campo lab31 «La marcia forzata».
- Nuova truppa nemica Orco (tipo `C`, vita 8, att 4, 2 passi, +3 vita quando abbatte), sprite provvisorio ricavato dal goblin (`assets/pedine/orco_*`), voce nel Bestiario. Campo lab32.
- Scelta delle truppe: campo con `pick:{cap,max,types,slots}` → schermata di scelta (lab33).
- Gelo/disgelo animati nell'acqua organica (`frzCheck`/`frzNow` in `drawOrganic`): il nuovo stato appare dalla riva verso il centro in ~2 s. Campo lab34.

## v241 — v0.24.2 (12 dic 2026)
- Campagna: otto nuovi livelli con pedane, ponti e fiumi di fuoco nei mondi 6–10 (6-2, 6-5, 7-3, 8-5, 9-2, 9-3, 10-3, 10-7).

## v240 (v0.24.0) — 12 dic 2026 · Campagna: pedane, ponti e fuoco nei mondi 2–5
- `strumenti/campagna/livelli_lab.py` + `labs_dump.json`: i campi lab22–30 diventano livelli (2-3, 2-5, 2-7, 3-2, 3-7, 4-3, 4-4, 5-2); nuovo 2-6 «Il vento sul lago» (`rules.sea`)

## v239 (v0.23.9) — 12 dic 2026 · Il ponte si abbassa verso di noi
- `padHinge`: la cerniera del ponte a pedana è sulla riva dalla parte della base nemica (`g.board.base[1]`); foglia alzata e animazione crescono verso la nostra riva

## v238 (v0.23.8) — 12 dic 2026 · Ponte a pedana: un solo disegno
- `terrDraw` salta le celle `dbr===2` (il vecchio ponte legacy restava sotto `padBridge`)
- stato alzato/abbassato del ponte a pedana letto da `g.map` (`P`) invece che da `g.dopen`; dimensioni di `padBridge` limitate alla casella

## v237 (v0.23.7) — 12 dic 2026 · Ponte appoggiato alle rive
- `padBridge`: usa il rettangolo pieno della casella (non la faccia ridotta), allungato del 12% su entrambe le rive; niente clip arrotondata

## v236 (v0.23.6) — 12 dic 2026 · Ponte a pedana ridisegnato
- `padBridge` unico per alzato/abbassato/animazione (sostituisce `padDeck` e `padLeafUp`): occupa tutta la casella, clip rettangolare, nessun tratteggio né catene

## v235 (v0.23.5) — 12 dic 2026 · Acqua sotto il ponte uguale al lago
- `drawOrganic`: le celle `dbr===2` (ponte a pedana) sono sempre acqua nella maschera; `padDeck` disegna solo il ponte (niente più acqua propria)
- Acqua organica: riflessi ×2,8 più veloci, aggiornati ogni 75 ms; onde del lago di ripiego più rapide

## v234 (v0.23.4) — 12 dic 2026 · Ponti a pedana chiari, mare più mosso
- `padDeck`: ponte abbassato con acqua animata sotto (`seaBack` riusato), assi/travi/ombra/schiuma e animazione di discesa (`g.dAnim`); `padLeafUp`: foglia alzata ritta sulla riva + contorno tratteggiato
- `drawSea`/`seaBack`: correnti ×1,8, 44 creste più grandi e veloci, strati che ondeggiano

## v233 (v0.23.3) — 12 dic 2026 · Mondo 1 con pedane
- Nuovo `strumenti/campagna/livelli_manuali.py` (applicato per ultimo da `livelli.py`): livelli disegnati a mano che sostituiscono quelli generati. 1-2 «Il primo ponte» (nuovo, una pedana), 1-5 «Il cancello dell'orso» (Re Orso, due pedane), 1-6 «Il mercante e il faro» (scorta `follow`)
- `bsSeeSp` anche in `startLevel` della campagna

## v232 (v0.23.2) — 12 dic 2026 · Bestiario: personaggi del Laboratorio
- `BSS`/`bsSeeSp`: sezione «Personaggi del Laboratorio» (11 schede, sagoma finché non li incontri in un campo del Laboratorio); contano in `bsCount` (il totale del Bestiario passa da 27 a 38, quindi i premi collezione hanno un nuovo traguardo «completa»)

## v231 (v0.23.1) — 12 dic 2026 · La scorta ti segue
- Scorta che segue (`ex.follow`): `followStep` la muove il computer a ogni round dopo di te (dietro la tua pedina più avanzata, lontano da nemici e trappole); il giocatore non può muoverla. Campo lab30 «La carovana del mercante»
- Bot di prova: `autoPads` assegna da solo le pedine alle pedane utili (`pl.autoPad`); `Isole.simTrace` racconta una prova round per round

## v230 (v0.23.0) — 12 dic 2026 · Sei campi con pedane + il computer usa le pedane
- `aiChoose`: ruolo «pedana» (`ex.pad` = indice pedana, `ex.padWhen` = `always`|`near`): l'unità va sulla pedana, ci resta (colpisce solo chi è a tiro) e, se un nemico la occupa, lo caccia; chi ha il ruolo non «salta» mai il turno (`aiStep`, `L.skip`)
- Laboratorio lab24–lab29: Il mercante e le due porte (scorta, ponte + fuoco), Il ponte dei lupi (due pedane insieme, il guardiano nemico sale solo se ti avvicini), Il duello delle pedane (stazioni, pedana tua e pedana nemica), Il cancello a due chiavi (Re Orso), Il faro e le due fiamme (Pescatore, due cancelli di fuoco in sequenza), La nebbia dei ponti incrociati (nebbia, cristalli, ponti in croce)
- Nomi sprite: Il Mercante, Il Lupo Alfa

## v229 (v0.22.9) — 12 dic 2026 · Altri 7 personaggi di Muse
- `BOSSN`/`BOSSH`: ladro, mercante, cinghiale, lupo_alfa, granchio, serpente_mare, spirito_nebbia (campo `spr` sulle unità dei livelli); usati in lab9, lab17, lab18, lab20, lab22

## v228 (v0.22.8) — 12 dic 2026 · Cambio di round più lento e chiaro
- `roundBeat`: cartello «Round N» con le righe di cosa cambia; `g.vw` mantiene il meteo precedente nel disegno (ghiaccio) per ~1,4 s prima di passare al nuovo, poi pausa di lettura

## v227 (v0.22.7) — 12 dic 2026 · Pedine speciali e pedane di Muse nel gioco
- `spKey(u)`: sprite per nome (Pescatore, Troll del ponte, Re Orso) o per `spr` (sentinella); assets `pedine/boss_<slug>_*.webp`
- pedane/bracieri/foglia da `assets/pedane/*.webp` (anello colorato in codice, fiamma 7 fps)

## v226 (v0.22.6) — 12 dic 2026 · Scritte più lunghe e dentro lo schermo, nebbia senza quadrati, Gigante pulito
- fx: scritte clampate al bordo con misura del testo; pedane 2,6 s
- FOGFX: nucleo nitido sfumato (blur R*.3) invece del quadrato netto
- boss_gigante_normale/stanca: rimosso lo sfondo bianco (a terra ombra scura semitrasparente)

## v225 (v0.22.5) — 12 dic 2026 · Pedane nel Laboratorio
- `g.pads` (def.pads: at, fx 'bridge'|'fire', inv, cells), `padUpdate`/`padEnd`/`padsDraw`; carattere mappa `q` = foglia di ponte a pedana (dbr=2); fuoco 3 danni a fine round
- lab21 La pedana del ponte, lab22 Il cancello di fuoco (fuoco inverso), lab23 Due pedane due ponti

## v224 (v0.22.4) — 12 dic 2026 · Annulla spiega perché, obiettivo compatto, cristallo davanti
- `undoWhy()`: toast col motivo quando Annulla è spento (classe `off`, non più `disabled`)
- `#goalBar`: flex 52/48, font ridotti, dettaglio a capo permesso
- cristallo della scorta disegnato dopo oggetti/alberi

## v223 (v0.22.3) — 12 dic 2026 · Anello blu sulle stazioni nemiche
- anello della stazione tenuta dal nemico da viola (154,134,238) a blu (111,159,224)

## v222 (v0.22.2) — 12 dic 2026 · Annulla anche con la nebbia
- `canUndo`/`undoMove`: tolto il blocco della nebbia per l'annullo della mossa

## v221 (v0.22.1) — 12 dic 2026 · Ponti disegnati migliori, ! delle guardie, mare più mosso
- Ripristinati i ponti disegnati nel codice (rimossi gli asset `ponti/`); crepe progressive (assi storte/saltate, tremolio all'ultimo colpo); levatoio abbassato/alzato più riconoscibile
- `stealthMark`: «!» rosso / «?» giallo sulle guardie nei livelli furtivi
- `undoMove`: con la nebbia il reclutamento si annulla comunque
- `drawSea`: creste d'onda animate e corrente più veloce

## v220 (v0.22.0) — 12 dic 2026 · Ponti di Muse e telecamera sugli effetti di fine round
- `bridgesDraw` / `bridgeRun`: ponti da `www/assets/ponti/*.webp` (testate 120 px + tratto centrale ripetuto; orizzontale ruotato), crepato se usura ≥ metà, `g.brk` per i ponti crollati, levatoio chiuso (metà alta) e alzato
- `endAndShow`: dopo `endTurn` confronta le tue pedine (spostate, morte, ferite) e inquadra la zona 2,6 s con `camLook(…,force)` (anche con la nebbia); animazione `slow` dei fantasmi `envSea` (scivola e affonda)
- Scritta «Il ponte cede!» una sola volta per ponte

## v219 (v0.21.9) — 12 dic 2026 · Nebbia nitida vicino a te, marea senza scritte, zoom standard, rinforzi dopo gli effetti
- `FOGFX`: nucleo nitido sulle caselle viste; `mapRound`: niente `addFx` per casella con la marea, un solo `toast`; `camBack.z=1`; `rfCheck` aspetta `g.fx` e `camAuto`

## v218 (v0.21.8) — 12 dic 2026 · Nebbia più morbida, telecamera ferma con la nebbia
- `camLook` esce se `fogR(g)>0` (nessun inseguimento del turno nemico con la nebbia)
- `FOGFX`: maschera a R=24 px per casella con sfocatura R·0,55, senza il riquadro nitido sovrapposto (prima R=8, blur 3 px + quadrati)

## v217 (v0.21.7) — 12 dic 2026 · Tredici nuove mappe nel Laboratorio
- Laboratorio da 7 a 20 campi (`lab8`–`lab20` in `www/campagna.js`, blocco `Object.assign(LABS,{…})`): lab8 Il pescatore e il faro (scorta, crack 5, onde selvatiche), lab9 Ladri di cristalli (carry 2, ponti levatoi ogni 2 round), lab10 L'atollo (marea), lab11 Il troll del ponte (boss Troll), lab12 Marea di goblin (survive + marea), lab13 Il drago dell'arcipelago (survive, drago a striscia ogni 2 round, ponti che cedono), lab14 La ghiacciaia (stazioni su isolotti, meteo «gelo»), lab15 Vortici gemelli, lab16 Caccia al tesoro (3 forzieri nascosti + marea), lab17 Notte di nebbia (furtività, fog 4, stealth 2), lab18 Il gigante e il vulcano (boss Golem + eruzioni), lab19 Rapide dell'orso (boss Orso, correnti sui ponti), lab20 Il Re della marea (boss, marea + ponte levatoio)
- `labDef(id)` ora legge da ogni campo: `coins`, `maxu`, `goal`, `ai`, `allow`, `waves`, `events`, `flood`, `dragon`, `erupt`, `mk`, `stars` (i vecchi sette campi non cambiano); `finishLab` vale per `lab\d*` (anche lab10–lab20)
- Banner dell'obiettivo con forzieri nascosti: «Trova i N forzieri nascosti» (prima: «Porta il protetto su tutte le bandierine»)
- Provati con partite automatiche (computer contro computer), bot di scorta/trasporto/tesoro e percorso furtivo controllato con ricerca a griglia

## v216 (v0.21.6) — 12 dic 2026 · Brani sempre quelli nuovi
- Tutti i brani (`menu`, `mondo1-10`, `boss`) hanno `?m=3` nell'indirizzo (script in `<head>`, `bgmSet`, storia): la cache del telefono (HTTP e service worker) non può servire una copia vecchia di `menu.mp3`. Il vecchio file non esiste più nel gioco da v0.19.4 (era 2,3 MB)

## v215 (v0.21.5) — 12 dic 2026 · Audio sistemato, correnti più morbide, due stazioni
- Bug: lo script in `<head>` faceva partire `menu.mp3` senza guardare `isole-mus` → con musica spenta ripartiva dopo la pagina Privacy (navigazione vera → ricarica). Ora controlla `isole-mus`, e `dropEarly()` se spenta
- Bug: la musica anticipata non era tracciata (`AUD`) e `acx()` riattivava `AudioContext` da timer in background. Ora `track()` blocca `play()` in background (riparte al ritorno), `acx()` non riattiva se `document.hidden`/`away`, eventi aggiuntivi (`pause`/`resume`/`freeze`/`pageshow`) e controllo di sicurezza ogni 1,5 s
- Correnti: due frecce con dissolvenza, ciclo ~4 s (prima ~0,8 s a scatti); pulsazione del riquadro più lenta
- Laboratorio: lab4–lab7 con 2 stazioni (x=3 e x=7)

## v214 (v0.21.4) — 11 dic 2026 · Laboratorio: ponti che cedono, correnti, marea e ponte levatoio
- 4 nuovi campi in `LABS` (campagna.js, ora con `rules` e `sp` per campo): «Ponti traballanti» (`rules.crack:3`), «Correnti» (caselle `cur` verso il mare), «Marea montante» (caselle `a/b/c`, `rules.tide`), «Ponte levatoio» (caselle `d/e`, `rules.draw`) — tutti con 3 stazioni da tenere
- Motore (solo se la regola è attiva): `mapEnd` (ponti usurati cedono a fine round), `mapRound` (marea e ponti levatoi al cambio di round), `trapAt` (IA: vento, corrente, marea, ponte che cede/si alza); le correnti ora possono portare in mare
- Avvisi disegnati sulla mappa (crepe, onde, riquadri arancioni, frecce rosse) e testi in `terrInfo`
- Simulazione IA vs IA (20 partite): ponti buono 100% / medio 70%, correnti 100% / 55%, marea 100% / 50%, levatoio 80% / 60%; prova rapida «Tutto ok»

## v213 (v0.21.3) — 11 dic 2026 · Laboratorio: Scilla e Cariddi e Isola del Ciclope
- Laboratorio con 3 campi (`LABS` in campagna.js): «Isole e ponti», «Scilla e Cariddi» (stretto, 1 ponte centrale, 2 scogli con stazione, vento E/O frequente), «Isola del Ciclope» (vulcano, 2 ponti, stazioni ai lati)
- Simulazione IA vs IA (30 partite): Scilla buono 90% / medio 43% (≈3 annegati per parte), Ciclope buono 100% / medio 70%
- Telecamera nemica: zoom 1,4× (era 1,8×)

## v212 (v0.21.2) — 11 dic 2026 · Il campo non sparisce più quando tocchi una pedina
- Telecamera del turno nemico meno ravvicinata: zoom minimo 1,4× (era 1,8×)
- Causa: selezionando una pedina con abilità compariva la barra gialla `#bAb` come riga in più nel piede → `#stage` si accorciava → `ResizeObserver` → `size()` azzerava il canvas e ricostruiva le cache del terreno (cs 36→32)
- `#bAb` ora è dentro `#infoWrap`, a destra del pannello info (posizione assoluta): nessun cambio di altezza; testo corto (`s`) negli schermi bassi
- `size()` riassegna `cv.width/height` solo se cambiano e ridisegna subito (`drawFrame`)
- Testi adattati alla misura reale (`fitInfo`/`fitAb`/`fitsIn`): carattere ridotto fino a 0,72 → versione corta (`s`) → solo titolo; riga di suggerimento nascosta come ultima risorsa. Provato con caratteri ×1,0 / ×1,15 / ×1,3 su 5 schermi, 9 classi × 5 stati: nessun testo tagliato
- `#info>*,#bAb>*{flex:none}`: il titolo `<b>` (overflow:hidden) non si schiaccia più a altezza 0; bordo del pulsante abilità 8px; colori leggibili in ricarica/attiva
- `#tools` ad altezza fissa e `#toast` che non la allarga: i messaggi a due righe non cambiano più la misura del campo

## v211 (v0.21.1) — 11 dic 2026 · Laboratorio: Isole e ponti
- Regola `rules.sea`: i laghi diventano mare; `isSea`/`drownAt`; `windPlan` restituisce `[u,x,y,1]` per chi finisce in mare e `windPush` lo uccide (`spKill`); `pushInfo`/`hitOf` con `sea` (Sciamano: danno letale, la pedina scivola in acqua); il computer evita le caselle in cui il vento lo butterebbe in mare (-14)
- Carattere `=` nelle mappe: ponte di legno (`g.bridge`, disegnato in `terrDraw`); scheda casella «Ponte»/«Mare»; anteprima vento rossa con «Annega!»; `splash()` e suono `splash`
- `www/campagna.js`: `labDef()` (mappa 11×15, 3 isole, 4 ponti, 2 stazioni nelle calette, meteo a sequenza), `renderLab`, `finishLab`; scheda «Laboratorio» in Sfida, senza premi né statistiche

## v210 (v0.21.0) — 11 dic 2026 · Reliquie e livelli più tosti
- `IAV.onRelic`/`IAV.relicApply` (reliquie ogni 4 round nell'infinita, `g.rmv` per i passi); `AI_MS` Medio-Resisti {noise 1.8, skip .1, rec .6}; SURV 3-4→9, 4-2→5, 8-8→2; ALTA_BOOST 2-6→1, 4-5→4 (prova: Alta pot-buono 2-6 92→66%, 4-5 83→58%)

## v209 (v0.20.9) — 11 dic 2026 · Informazioni legali (bozza)
- `www/privacy.html`, `www/termini.html` (bozze con segnaposto gialli: nome sviluppatore, email, data, pubblico, annunci), sezione «Informazioni legali» nelle impostazioni; `strumenti/prova-rapida/prova.py` (prova prima di ogni rilascio)

## v208 (v0.20.8) — 11 dic 2026 · Solo verticale, schermi piccoli e gioco più leggero
- `#rotaMsg`: avviso in orizzontale (touch, h≤700); media query `max-height:740/640` per pannelli compatti; PNG→WebP (381 file: terreni lossy q95, il resto lossless) e riferimenti aggiornati; menu.mp3 112 kbps senza copertina; boot 4,8 s la prima volta, 2 s poi (`iav_bootseen`), tocco per saltare

## v207 (v0.20.7) — 11 dic 2026 · Via la barra vuota
- `#bAb[hidden]{display:none!important}`: il `display:flex` annullava l'attributo hidden e la barra restava visibile vuota

## v206 (v0.20.6) — 11 dic 2026 · Caricamento più robusto
- Preload immagini UI: fino a 3 tentativi se falliscono, riferimenti tenuti in `window.__keep`

## v205 (v0.20.5) — 11 dic 2026 · Segnalini nelle Sfide
- Esploratore solo in campagna e solo per le Imprese; `dyMk`: chip «1» rosso / ✓ verde per regalo, missioni, sfida del giorno, prove settimanali

## v204 (v0.20.4) — 11 dic 2026 · L'Esploratore ti avvisa
- `scoutSay/scoutHome/scoutCamp`: fumetto con l'Esploratore che indica il tasto con notifiche (menu e campagna), sparisce da solo o al tocco

## v203 (v0.20.3) — 11 dic 2026 · Notifiche per i premi delle collezioni
- `colTiers`/`colReady`/`goalsReady`: i premi collezione (bestiario, titoli) pronti entrano nei contatori di `acBadge`, `campBadge` e delle schede `.gsB`

## v202 (v0.20.2) — 11 dic 2026 · Nuova illustrazione di caricamento
- `assets/schermate/caricamento.webp` sostituita con l'illustrazione di Gemini (672x1456, ritagliata a 9:19.5)

## v201 (v0.20.1) — 10 dic 2026 · Musica subito
- `menu.mp3` tagliata di 0.12 s all'inizio (silenzio); `bgmSet('menu')` parte a volume pieno senza fade-in

## v200 (v0.20.0) — 10 dic 2026 · Tasto indietro verso la locandina
- `#poster` (locandina senza barra) e `#bPoster` nel menu iniziale; tocco sulla locandina per tornare al menu

## v199 (v0.19.9) — 10 dic 2026 · Caricamento più lungo
- `#boot`: durata minima `MINMS=4800`; la barra mostra `min(caricamento vero, tempo)`; `finish` solo con entrambi al 100% (limite di sicurezza 25 s invariato)

## v198 (v0.19.8) — 10 dic 2026 · Nuova locandina di caricamento
- `assets/schermate/caricamento.webp` (immagine di Davide/Muse) come sfondo di `#boot`; linee di vento nascoste, logo più in alto

## v197 (v0.19.7) — 10 dic 2026 · Nebbia leggera, telecamera del nemico, imprese riordinate
- `FOGFX`: nebbia a meta' risoluzione, solo sul campo, ridisegnata ~12 volte al secondo, pattern in cache e chiave maschera senza sort (nel test: da 18 a ~29 fps)
- `camLook/camRelease/camStep`: nel turno del computer la camera zooma (1.8x) su chi muove/attacca e poi torna alla vista precedente; `pointerdown` sul campo la interrompe
- `renderImprese`: un solo riquadro; `renderDiary` spostato in `renderTitles`

## v196 (v0.19.6) — 10 dic 2026 · Menu con cornice fissa, imprese in un riquadro
- `#ovStart .card.menu`: `max-height:calc(100dvh - 72px)` e `.sc` scorrevole (la cornice `border-image` non si stira piu'); `toggle` fa scorrere fino alla voce aperta
- `renderImprese`: un solo riquadro `.acBox` con titolo, filtri e righe; il diario passa sopra

## v195 (v0.19.5) — 10 dic 2026 · Suono sul tasto Campagna
- `quiet()` (6 s di silenzio dopo i tasti della schermata iniziale, pensato per «Gioca») non scatta più per `#bCamp`

## v194 (v0.19.4) — 10 dic 2026 · Nuova musica del menu
- `assets/musica/menu.mp3` sostituita con «Eroi del Medioevo» (caricata da Davide)

## v193 (v0.19.3) — 10 dic 2026 · Suoni e musica più equilibrati
- `sfx` tap/sel: volumi da ~.07 a ~.2; musica menu .35→.45, mondi .3→.38, boss .4→.5

## v192 (v0.19.2) — 9 dic 2026 · Pioggia come prima
- `mvOf` torna a `max(1,v-1)` con pioggia; testi allineati

## v191 (v0.19.1) — 9 dic 2026 · Testi pioggia
- `WEATHER`/`WXL`: testi allineati a `mvOf`

## v190 (v0.19.0) — 9 dic 2026 · Pioggia meno pesante
- `mvOf`: con pioggia `v=max(min(v,2),v-1)` (prima `max(1,v-1)`)

## v189 (v0.18.9) — 9 dic 2026 · Musica ferma in background
- `window.Audio` avvolto per tenere traccia degli elementi audio: `bgOff`/`bgOn` su `visibilitychange`/`pagehide`; dopo 10 minuti via, `location.reload()`

## v188 (v0.18.8) — 9 dic 2026 · Musica del menu ovunque
- `menuBgm()` all'avvio, `openCamp` usa `menu` (non più musica del mondo); retry a ogni gesto finché l'audio non parte

## v187 (v0.18.7) — 9 dic 2026 · Musica del menu, niente recluta al primo turno
- `assets/musica/menu.mp3` (paulyudin, caricata da Davide): `menuBgm()` la avvia in `showStart`, `bMenu`, `bTut`, `closeCamp` e al primo tocco se la schermata iniziale è aperta
- `canRecruit`: con `g.round<2` risponde «Dal secondo round» (giocatore e computer)

## v186 (v0.18.6) — 9 dic 2026 · Bestie dai boschi, turno più rapido
- `woodNear()`: nei livelli `wild` le ondate compaiono su caselle di bosco libere (metà alta del campo, lontane dalle tue unità)
- `livelli_tara._surv`: nei livelli selvatici le unità extra per ondata sono `max(2, round(ex*.4))` (1-4: da 32 a ~22 bestie)
- `computerTurn`: `AIS` temporaneo cresce con il numero di pedine nemiche (max x2.8), ripristinato a fine turno

## v185 (v0.18.5) — 9 dic 2026 · Meteo più chiaro
- `addFx` con durata (`dur`, 3400 ms per gli eventi), testo centrato e più piccolo se lungo
- Previsione vento: casella destinazione tratteggiata + chip con freccia sulla pedina (tolte frecce e pedine fantasma)
- `drawUnit`: su una stazione meteo la pedina è scalata .8 e spostata di lato; resta solo l'anello di squadra

## v184 (v0.18.4) — 9 dic 2026 · Mappa: pallini a tema
- `nodeOff()`: scostamento dei pallini dalla linea (mondo 1 valori di Davide in `NODE_OFF1`, altri mondi per regola); medaglie in CSS con variabili `--n1..--nt` per mondo e emblemi `WEM`; spunta `CKI` sui livelli completati
- `ui-overrides.json` con `_clear` (v1): toglie le modifiche locali della mappa ormai integrate

## v183 (v0.18.3) — 9 dic 2026 · Nuova schermata di caricamento
- `#boot` a tutto schermo: `assets/schermate/sfondo_menu.webp` con zoom lento, `logo_titolo.png`, linee di vento, barra con riflesso, consigli a rotazione (`tips`)

## v182 (v0.18.2) — 9 dic 2026 · Editor interfaccia
- `www/editor-ui.js`: editor (Impostazioni → «Editor interfaccia», password) con scritta, spostamento, scala, nascondi, annulla, copia JSON; modifiche in localStorage `iav-ui` e ufficiali in `www/ui-overrides.json` (letto all'avvio)
- Imprese: filtri dentro il riquadro di testa

## v181 (v0.18.1) — 9 dic 2026 · Filtro Completate
- `acF` in `renderImprese`: filtri Tutte / Da fare / Completate; badge `gsN` sulla linguetta Imprese

## v180 (v0.18.0) — 9 dic 2026 · Imprese più belle, boss in ombra
- `IC`/`ICT` in `campagna.js`: 56 icone diverse (una per impresa, riempimento morbido) e classi `t-xx` in `campagna.css` per il colore del medaglione; le imprese completate tengono la propria icona (medaglione verde)
- Boss non incontrati: `assets/pedine/boss_*_sil.png` (sagome piene generate dalle pedine, alfa rinforzata); `bsPic` le usa al posto della pedina colorata

## v179 (v0.17.9) — 9 dic 2026 · Gioco più leggero
- Pedine su richiesta (`guNeedU`/`guNeedN`, `guPend`): carica solo i tipi presenti nel livello e i boss del livello; all'avvio solo l'esploratore
- Creature (`crLoad`) solo se ci sono orso, lupo o goblin; `crUnder` non le carica più da solo
- `REST` del caricamento iniziale senza le pedine (116 invece di 152 file)
- Tessere dei vecchi laghi (`lago_m`/`ghiaccio_m`, 32 file + `gpKeyGrass`) caricate solo come ripiego dopo 8 s se l'acqua organica non è partita
- Avvio: da 350 file / 24,5 MB a 227 file / 15,6 MB; confronto pixel prima/dopo su 27 livelli senza differenze

## v178 (v0.17.8) — 9 dic 2026 · Arsenale più ordinato
- Potenziamenti: un solo riquadro `cmUp` con titolo e righe unità (`arIn`)

## v177 (v0.17.7) — 9 dic 2026 · Difficoltà all'inizio, menu riordinato
- `diffDialog()` in `campagna.js`: scelta difficoltà al primo avvio (dopo la storia, prima del campo di prova) e cambio dal menu/scheda livello; con `ADS.on()` il primo cambio chiede `ADS.rewarded`, poi libero per `DIFF_FREE_MIN` (60) minuti (`S.adDiff`); con pubblicità spente cambia subito
- Home campagna: riquadro unico `cmHub` (Riprendi, Stagione 1, Rosa dei Venti, Difficoltà) sotto i Forzieri
- Campo di prova: `PRMAP` con stazione in basso e alberi lontani dalle pedine
- Testi: «punti vita ciascuna» (Cura, Benedizione)

## v176 (v0.17.6) — 9 dic 2026 · Vento ben visibile
- Anteprima del vento in `drawFrame`: casella di partenza tratteggiata, casella di arrivo colorata, freccia larga con scie animate, pedina fantasma (`drawUnit` con flag `GHOST`, senza segni d'azione); oro = tue, viola = nemiche

## v175 (v0.17.5) — 9 dic 2026 · Vento sugli arcieri, frecce in Facile
- Arcieri: `rgTo(g,u,p,e)` = gittata ±1 secondo il vento rispetto alla direzione del bersaglio (contro -1, a favore +1); usata in `targetsFrom`, contrattacco, IA e testi
- Facile: `intents()` prevede la mossa del nemico con `aiChoose` (senza caso) e `drawFrame` disegna frecce rosse tratteggiate + cerchio sul bersaglio; solo Facile (campagna `camp.diff===0` e partita rapida), mai in tutorial/2 giocatori

## v174 (v0.17.4) — 9 dic 2026 · Alta più dura
- Alta (Stazioni/Sterminio): bonus nemico per mondo `ABH/ABA` in `campagna-diff.js` + ritocco per livello `ALTA_BOOST` in `livelli_tara.py` (campo `aBoost`); guarnigione in più al round 1 e rinforzi dal mondo 3, mai nei livelli `wild` (1-5)
- Prova automatica: Alta vince ~22% (senza potenziamenti), ~33% (metà), ~81% (tutti)

## v173 (v0.17.3) — 8 dic 2026 · Bilanciamento
- Livelli «Resisti»: ondate più grandi e nemici con più vita/attacco (scala `SURV_SCALA` in `strumenti/campagna/livelli_tara.py`, un gradino per livello scelto con la prova automatica)
- Difficoltà: Media = nemico distratto (`AI_M`, nei Resisti `AI_MS`); Alta = nemico preciso (`AI_A`), +1 vita ai soldati e rinforzi nelle missioni Stazioni/Sterminio (ondate a 25% e 50% dei round, 2 unità dal mondo 5)
- `FOE` (crescita dei nemici con i mondi) da 0.5 a 0.25
- Nuovo `livelli_tara.py`: ritocchi per singolo livello (nemici tolti, vita in meno, round in più, boss alleggeriti)
- Nuovi strumenti `strumenti/bilanciamento/` (prova automatica su tutti i livelli, riepilogo, tabella)

## v172 (v0.16.12) — 8 dic 2026 · Colori a due giocatori
- `colO(o)`: colore dello schieramento = giocatore vero (`g.seat`) in pedine, basi, bandiere, bordi stazione; `tileSig` include il seggio

## v171 (v0.16.11) — 8 dic 2026 · Sagome da scoprire
- Arsenale: righe bloccate con sola sagoma, `???` e livello di sblocco; Bestiario: sagome con bagliore su fondo opaco; testo «Lo incontri»

## v170 (v0.16.10) — 8 dic 2026 · Negozio e recensione
- `IAP`/`renderShop`/`reviewMaybe`: acquisti con `@capgo/native-purchases` (id `perle_500`, `togli_pubblicita`) e recensione con `@capacitor-community/in-app-review`; plugin solo in `package.play.json` + permesso BILLING in `build-play.yml`; senza plugin il negozio è nascosto

## v169 (v0.16.9) — 8 dic 2026 · Sfida con codice
- `ccSeed/ccDef/startCC/renderCC/finishCC` (`S.cc`): codice (3-6 caratteri) → seed → `freeDef('sorpresa')` con missione `seed%5`; punteggio 400−10×round−20×perse+5×uccisioni (min 50); 15 perle alla prima vittoria per codice

## v168 (v0.16.8) — 8 dic 2026 · Due giocatori
- `g.duo`, `startHot/handover/flipSeat`: a ogni cambio turno si ruota il campo di 180° e si scambiano gli schieramenti (coins, bonus, sc, hold, rf.done, wx.dir, g.hot, g.dburn); `#ovHot` schermata di passaggio; `g.seat` indica il giocatore reale

## v167 (v0.16.7) — 8 dic 2026 · Livelli segreti e premi collezione
- `colRewards` (`S.col`): traguardi 5/10/15/tutte per bestiario e titoli
- `SEC`/`secDef`/`renderSec`/`finishSec`: 5 campi `freeDef` con seed fisso, sblocco con condizioni, premio una tantum (`S.sec`) con perle + forziere

## v166 (v0.16.6) — 8 dic 2026 · Sopravvivenza infinita
- `freeDef('inf')` (60 round, 29 ondate crescenti), `S.inf {best,bestR,day,n,plays}`, `renderInf/startInf/finishInf`, impresa `inf30`; punteggio=(round-1)*10+uccisioni*3; perle min(60,1.2×round) per le prime 3 partite al giorno

## v165 (v0.16.5) — 8 dic 2026 · Fango e strade
- mappe: `B` fango (`g.mud`, costo 2) e `R` strada (`g.road`, +1 passo a inizio turno); `terrDraw`; generatore `strumenti/campagna/livelli_terreno.py` (applica_terreno)

## v164 (v0.16.4) — 8 dic 2026 · Eventi a sorpresa
- `surPlan/surprise` (`g.sur`): un evento per livello a round 3–8 (tempo/amico/agguato/tesoro), solo livelli campagna `N-N`, non 1-1/1-2 né boss

## v163 (v0.16.3) — 8 dic 2026 · Brezza e il finale
- `GDL/gdPick/gdBubble/gdStart/gdNote` (guida Brezza con l'immagine dell'Esploratore); carta finale Stagione 1 alla chiusura del mondo 10 (+300 perle)

## v162 (v0.16.2) — 8 dic 2026 · Abilità speciali
- `AB`/`abLeft`/`abCan`/`abUse`/`abClear`: una abilità per classe (E Scatto, G Grido, A Raffica, K Carica, B Tiro mirato, W Onda, L Muro, H Benedizione, R Stendardo), ricarica in round (`u.abR`); effetti temporanei `tb/bm/arm/sh` azzerati a inizio turno; bottone `#bAb` (`renderAb`); solo `g.camp`, solo unità del giocatore

## v161 (v0.16.1) — 8 dic 2026 · Veterani
- `g.st.kt` (uccisioni per classe), `RKT/RKB/rankOf/rankB`: gradi I–V a 15/50/120/250/500 uccisioni, bonus +1 vita/attacco alternati in `upgMap`; `S.xp`; stelline in `hpBar`; riga `.arRank` in Arsenale

## v160 (v0.16.0) — 8 dic 2026 · Forzieri
- `CHT`/`chestGive`/`chestRoll`/`chestOpen`/`chestStrip`: 4 posti (`S.ch`), tempi 5 min/30 min/2 h/4 h, apertura anticipata ~1 perla ogni 4 min, notifica locale (id 3000+), badge su Campagna; premi dal livello (legno/argento/oro, magico sul primo boss; ripetizioni 40% legno)

## v159 (v0.15.9) — 8 dic 2026 · Fine turno che pulsa
- `#bEnd.rdy` quando tutte le unità del giocatore sono nello stato «done» (non in tutorial, non durante animazioni)

## v158 (v0.15.8) — 8 dic 2026 · Tasto Recluta
- `#bRec.rdy`: padding-right 46px così la scritta si sposta a sinistra del «+»

## v157 (v0.15.7) — 8 dic 2026 · Stendardi della base
- Disegni di Muse (consegna-1) integrati in `www/assets/oggetti/`, `SKINS_ON=true`

## v156 (v0.15.6) — 8 dic 2026 · Preparazione stendardi
- Negozio stendardi in Arsenale (`SKINS`, `S.skin`, `S.skins`, `renderSkins`), spento finché `SKINS_ON` è falso (si prova con localStorage `isole-skins`=1); `icona_oro.png`; il gioco carica `bandiera_<slug>_1.png` e usa l'oro se manca

## v155 (v0.15.5) — 8 dic 2026 · Più effetto e segnalazioni
- combo di uccisioni (comboN/comboT), rallentatore sulla vittoria (slowT), premi visibili nel calendario dei regali, registro errori `isole-errlog` + pulsante «Segnala un problema»

## v154 (v0.15.4) — 8 dic 2026 · Imprese in diretta
- `achPop()`: riquadro «Impresa sbloccata!» (coda, 3,8 s) al termine di ogni partita; `S.apop` ricorda quelle già annunciate

## v153 (v0.15.3) — 8 dic 2026 · Pulsanti più evidenti
- Selettore Imprese/Titoli/Bestiario non più trasparente: pulsanti pieni con cornice dorata

## v152 (v0.15.2) — 8 dic 2026 · Volumi separati e mosse del computer
- `fxOut()`/`muOut()`: due bus audio (effetti, musica) con volume 0-100% (`isole-vs`, `isole-vm`); musica mp3 e sintetica scalate con VM; `AIS` (isole-ais) velocizza computerTurn (attese e passo di cammino) 1×/1,8×/3×

## v151 (v0.15.1) — 8 dic 2026 · Bestiario e titoli
- campagna.js: tab Imprese con sotto-sezioni (`gsub`), Bestiario (15 creature + 12 boss, scoperti con `S.bs` o dai livelli completati), 19 titoli (`TITLES`, scelta in `S.title`, nuovo titolo segnalato a fine livello), titolo nel Diario e nel testo di condivisione

## v150 (v0.15.0) — 8 dic 2026 · Mappa viva
- campagna.js `ambient()` + CSS: nuvole con ombra, uccelli, lucciole (braci nei mondi 3, 9, 10); solo animazioni CSS, ferme con «riduci animazioni». Niente barche: la mappa è di terra, non di mare

## v149 (v0.14.9) — 8 dic 2026 · Pedine vive
- Respiro (scala verticale ±1,3% con fase per pedina) e saltello alla selezione (0,42 s + atterraggio); spenti con «riduci animazioni»

## v148 (v0.14.8) — 8 dic 2026 · Meteo più vivo
- Pioggia: gocce inclinate in caduta e spruzzi ellittici sul terreno; vento: scie curve nella direzione del vento (strato procedurale sopra le tessere, spento con «riduci animazioni»)

## v147 (v0.14.7) — 8 dic 2026 · Statistiche anonime e soccorso con video
- stats.js / stats-config.js: eventi anonimi (level_start, level_end, level_quit, upgrade, gift_claim, mission_claim, ad_rewarded) verso Google Analytics 4; spenti finché `ga` è vuoto; chiedono il permesso
- «Riprova con il soccorso (video)» dopo una sconfitta
- Flag `S.noads` per l'acquisto «Senza pubblicità» (banner e schermo intero disattivati, restano i video volontari)

## v146 (v0.14.6) — 8 dic 2026 · Condividi il risultato
- Pulsante «Condividi il risultato» dopo tre stelle, un boss sconfitto o un mondo completato (testo pronto + link)

## v145 (v0.14.5) — 8 dic 2026 · Scene di storia
- Scheda a tutto schermo prima di ogni boss (pedina, nome, sfida), una volta per livello
- Scheda del boss sconfitto con le sue ultime parole
- Scheda di fine mondo con la Rosa dei Venti, racconto della scheggia, Mira e prossima tappa (10 testi nuovi)

## v144 (v0.14.4) — 8 dic 2026 · Musica dei mondi e dei boss
- La musica di ogni mondo suona sulla mappa e nei livelli, con dissolvenza
- Nuovo tema dei boss (strumenti/audio/boss_theme.py → assets/musica/boss.mp3)
- Il volume scende con gli effetti del meteo; la musica della storia mette in pausa quella di gioco

## v143 (v0.14.3) — 8 dic 2026 · Soccorso dopo le sconfitte
- Dopo 3 sconfitte di fila nello stesso livello: soccorso gratis (+2 vita), dopo 5 (+3 vita e +1 attacco)
- Si attiva dalla scheda del livello o dal pulsante dopo la sconfitta; vale per una partita

## v142 (v0.14.2) — 7 dic 2026 · Recluta e stazioni più chiari
- Tasto Recluta luminoso e pulsante con «+» quando si può reclutare
- Spiegazione di Recluta più chiara (livello 1-2, rivista da tutti)
- Stazioni meteo: serve una pedina sopra; spiegato nel tutorial, nell'obiettivo e al livello 1-3
- Freccia dorata sulle stazioni libere nei primi due mondi

## v141 (v0.14.1) — 7 dic 2026 · Più sensazioni
- Blocco di un attimo sul colpo che uccide e sui colpi in mischia (hit-stop)
- Boss sconfitto: blocco lungo, onde d'oro, scintille, scossa forte, suono grave con accordo, vibrazione
- Fine livello: suono per ogni stella, perle che salgono con ticchettio
- Tintinnio di perle per regalo, missioni, imprese
- Vibrazione di vittoria e sconfitta

## v140 — 7 dic 2026 · Pannelli più vivi
- Pannelli del menu con fondo azzurro pieno (colori vivi come prima)
- Titoli in oro senza contorno del testo, solo ombra scura

## v139 — 7 dic 2026 · Titoli più leggibili
- Titoli dei pannelli in oro con contorno scuro e filetto sotto, distinti dal testo bianco
- Titoli più grandi in Sfide, Campagna e Arsenale

## v138 — 7 dic 2026 · Motivi per tornare
- Regalo di accesso giornaliero (5-15 perle, 7 giorni), serie di giorni che sale anche solo ritirando il regalo
- Un giorno saltato perdonato a settimana (la serie non si azzera)
- Tre missioni al giorno (4-6 perle ciascuna, bonus 5 se le fai tutte)
- Conti alla rovescia su regalo, missioni, sfida e prove settimanali
- Sfida del giorno, settimana di prove e Torre bloccate fino al livello 1-4
- Promemoria serali con notifiche locali (plugin @capacitor/local-notifications, icona ic_stat_isole): 19:00 regalo/sfida, 21:30 serie a rischio; richiesta dopo il primo regalo, interruttore nelle impostazioni
- Titolo scheda: «Sfide»

## v137 — 7 dic 2026 · Primo avvio migliorato
- Ordine del primo livello: storia → campo di prova breve (10 passi) → livello
- Suggerimenti guidati una tantum: livello 1-2 (monete, Recluta, Annulla, meteo, legenda, rinforzi) e livello 3-1 (vulcano, cenere, lava)
- Livelli 1-1, 1-2, 1-3: nessuna scelta di difficoltà (si gioca a Medio)
- Prima vittoria: pulsante «Potenzia le tue unità» che apre l'Arsenale con una guida (pulsante lampeggiante, spiegazione di perle e livelli)
- Menu: nascosta la voce «Gioca contro il computer» (disabilitata)
- Simulazione dei livelli 1-1…1-8 per un giocatore senza potenziamenti: tutti facili, 1-6 (messaggero) il più duro

## v136 — 7 dic 2026 · Tutorial più breve
- Primo avvio: campo di prova di 10 passi (muovere, attaccare, fine turno) invece di 21; meteo, monete, rinforzi e vulcano si imparano giocando
- La guida completa (21 passi) resta dal pulsante Tutorial nel menu

## v135 — 7 dic 2026 · Il drago fa da solo
- Niente drago insieme ai boss: tolto dal 10-10 (Signore dei Venti) e le strisce di fuoco dal 3-8 (Re del Vulcano)
- 10-8: il drago fugge verso le montagne, non più verso la fortezza del Signore dei Venti

## v134 — 7 dic 2026 · Pedine boss
- 12 pedine boss uniche di Muse (normale e stanca), una per ogni boss, al posto delle pedine normali

## v133 — 7 dic 2026 · Targhette e lanciere
- Targhetta col nome sopra boss, protetti (Messaggero, Ginevra, Maestra Sorgente, Staffetta…), prigionieri e drago
- Lanciere ingrandito del 14% (era più piccolo delle altre pedine)
- Richiesta a Muse: 12 pedine boss uniche (`muse/2026-12-07-boss/`)

## v132 — 7 dic 2026 · Boss sempre più forti
- Boss di mondo in crescita: Burrasca 20/5, Nebbia 22/5, Vulcano 26/6, Fulmine 30/7, Druido 34/7, Regina del Gelo 36/8, Tuoni 38/8, Maree 42/9, Titano 46/9, Bora 40/9, Signore dei Venti 52/10 (vita/attacco)
- Guardie dei boss 2-8, 5-8, 7-8 e 10-10 ridotte di 1-2 unità per non alzare troppo la difficoltà totale

## v131 — 7 dic 2026 · Bilanciamento campagna
- Nemici più forti man mano che si avanza (dal mondo 2): ricevono circa metà dei potenziamenti massimi del mondo
- Potenziamenti per unità: sei gradini, ognuno +1 vita o +1 attacco; ogni unità cresce di circa 2-3 volte (prima fino a 7 volte per le deboli)
- Costi: 30, 70, 115, 170, 250, 345 perle (totale 980 per unità): non si può portare tutto al massimo, si sceglie
- Boss più morbidi: Signora della Nebbia (2-8), Re del Vulcano (3-8), Druido Antico (5-8)
- Mostri (goblin, troll, golem, drago) crescono con i mondi come gli altri nemici
- Prove: strumento di simulazione (computer contro computer) su tutti i livelli prima e dopo

## v130 — 6 dic 2026 · Livello unità e vento
- Arsenale: «Liv. N» (da 1 a 7) su ogni unità; in partita, toccando una tua pedina compare «Liv. N» nel pannello
- Corretto: nei livelli 3-1, 4-5 e 9-5 il vento da ovest (scritto «W» invece di «O») bloccava il gioco a fine turno
- Strumento di sviluppo `Isole.simLevel` per le prove di bilanciamento

## v129 — 6 dic 2026 · Mappa dall'alto
- Mappa della campagna come in origine: mondo 1 in alto, si scende; Stagione 2 in fondo; carte (Stagione, Rosa dei Venti) in cima

## v128 — 6 dic 2026 · Invita un amico
- Menu: pulsante «Invita un amico»: menu di condivisione del telefono con tutte le app (serve il nuovo APK, plugin Share); altrimenti pannello con WhatsApp, Telegram, Facebook, X, SMS, Email e copia link

## v127 — 6 dic 2026 · Premi con video (prova)
- Dopo una sconfitta: «Riprova con un'unità in più» (video)
- Menu pausa: «Annulla questo turno» (video, 3 volte per livello): si torna a come era a inizio turno
- Scheda livello: «+1 unità in questo livello» (video, tranne 1-1)
- Sfida del giorno: «Raddoppia il premio» (video)
- I video sono ancora finti («prova»): si attivano da «Pubblicità (prova)»; gli annunci veri arrivano con AdMob al lancio su Play Store

## v126 — 6 dic 2026 · Design mix (prova)
- Impostazioni grafiche: «Design mix» acceso/spento. Solo livello 1-1: campo rialzato con dirupi, ponti e vuoto (grafica provvisoria disegnata dal codice, non di Muse)
- Nuova casella «ponte» (si attraversa come terreno normale); il vuoto è invalicabile

## v125 — 6 dic 2026 · Terreno a zone (prova)
- Nuovo terreno di Muse senza altezze: 7 materiali con transizioni, griglia e dettagli; si attiva dal pulsante «Terreno (prova)» (ultima opzione). Nessuna regola cambiata

## v124 — 6 dic 2026 · Effetti per orso, lupi e goblin
- Orso: spinge indietro di 1 casella e a volte stordisce (salta il turno); la casella colpita si segna un attimo prima del colpo
- Lupi: aura del branco (+1 danno per lupo vicino) e, ogni 4 round, ululato che dà +1 passo ai lupi vicini
- Goblin: ruba 1 moneta e si nasconde in una nuvola di fumo (da lontano non si può colpire)
- Grafica di Muse (gruppo B)

## v123 — 6 dic 2026 · Custodi della Rosa e scene rifatte
- Nuovo nome del gruppo: «I Custodi della Rosa» (al posto della Compagnia dell'Alba); la cartografa Mira ora si chiama Ginevra, il Custode Ruggero (nomi provvisori)
- Storia: i protagonisti sono le stesse unità che muovi; tolto il Pattinatore dal mondo 6
- Cinque scene di storia rifatte da Muse in stile acquerello unico (mondo 1 scene 1 e 4, mondo 3 scena 4, mondo 4 scena 2, mondo 6 scena 2)

## v122 — 1 dic 2026 · Il computer non salta più i turni
- Il drago che vola c'è solo nei livelli 3-4 e 3-8 (niente doppio drago); arriva in volo sulla striscia; computer e attacchi più lenti
- Il drago in campo sputa un getto di fuoco (fiamme dipinte) al posto della freccia
- Fuoco del drago: stessa gittata (10 caselle) a ogni difficoltà, danno 1 Facile / 2 Normale / 3 Difficile
- Drago in campo: resta fermo davanti alla striscia finché non sputa
- Fiamme del drago: restano accese 3 secondi su ogni casella, poi si spengono in 2 secondi
- Vento e drago: il drago non viene spostato dal vento; vento a favore +3 caselle di fuoco, contrario −3
- Drago in campo: striscia di fuoco segnata nel tuo turno, soffio a fine turno più lento; niente più sparo da lontano
- Se non ha mosse utili o salta l'azione, fa una piccola mossa tranquilla (senza attaccare né avanzare); se proprio non può muoversi resta fermo con «…»
- Il computer cammina più piano e fa una pausa tra un'unità e l'altra
- Avvio: il caricamento non si ripete più due volte (la pagina non si ricarica più da sola); banner del menu in basso, in campagna resta in alto
- Menu sviluppatore (password): «Vista 3/4 (prova di Muse)» mostra i livelli 1-1/1-2/1-3 nella nuova grafica obliqua, le pedine e i pezzi (solo da guardare)
- Menu sviluppatore (password): «Campo in vista 3/4 (prova)» rende giocabili 1-1, 1-2, 1-3 con la grafica obliqua di Muse (righe 128×96, pezzi e pedine dipinti); spento = come prima
- Drago (3-3, 3-4, 3-8, 7-7, 10-8, 10-10): avviso, striscia di fuoco fino a 10 caselle che ferisce tutti, terreno bruciato; zone gialle di pericolo più trasparenti; menu livelli con nome del mondo all'inizio e nomi non tagliati
- Il turno dura di più con più unità; mai un turno lampo
- Recluta e rinforzi: icone sostituite dalle pedine vere

## v121 — 1 dic 2026 · Pubblicità di prova
- Striscia in alto (menu e campagna); annuncio a schermo intero di prova tra un livello e l'altro (ogni 4 passaggi, min. 3 minuti)

## v120 — 1 dic 2026 · Meteo, aiuti e prospettiva
- Riquadro meteo: «Poi» e nome del meteo dentro il riquadro, senza tagli
- Badge degli aiuti più piccolo, cresce verso destra
- Menu sviluppatore: «Prospettiva inclinata (prova)» (inclinazione CSS del campo, tocco corretto)

## v119 — 1 dic 2026 · Correzioni
- Il ciclo di disegno non si ferma più dopo un errore (causa dello schermo vuoto su tutti i livelli); se succede compare un messaggio con l'errore
- Mappa campagna: Partita in corso, Stagione 1 e Rosa dei Venti spostate in basso

## v118 — 30 nov 2026 · Settimana di prove e Torre
- Settimana di prove: 3 prove uguali per tutti, nuove ogni settimana, con modificatori; bonus se completate tutte
- Torre delle Prove: 10 piani, esercito che si porta dietro le ferite, record salvato
- Al posto delle sfide libere (la sfida del giorno resta)

## v117 — 30 nov 2026 · Sfide libere e diario
- Scheda Sfida: missione a sorpresa e Sopravvivenza (20 round, record), con 5 modificatori; premi per le prime 3 vittorie del giorno
- Diario della Rosa dei Venti e 4 imprese nuove

## v116 — 30 nov 2026 · Meccaniche nuove
- Caselle speciali (correnti, ghiaccio, vortici, lava) in 17 livelli; nebbia di guerra in 4
- Missioni nuove: Faro (4-2), Marea (8-8), Contrabbando (5-6), Ostaggio (5-7), Silenzio (7-6), Tesoro (3-7); alleato prigioniero (5-2)
- Eventi meteo a sorpresa in 11 livelli
- Codice: `strumenti/campagna/livelli_mecc.py` (applica le meccaniche ai livelli generati)

## v115 — 30 nov 2026 · Loop meteo e bandiere nuovi
- Pioggia M4/M7 e neve M6 a 10 frame (tile 420×600 senza cucitura); bandiere oro e bandierine M1 con onda vera a 8 frame. Solo nel visualizzatore: in gioco le animazioni restano spente
- Non integrato: loop bandiera M4 S4 (serve la scena pulita del Mondo 4 con l'asta)

## v114 — 30 nov 2026 · Salvataggio e codice
- Autosave ogni 8 s e all'uscita; codice di salvataggio da copiare/incollare

## v113 — 30 nov 2026 · Consegne di Muse
- Quinta carta Mondo 10, Cristallo di Muse, pilota animazioni M1+M3 nel visualizzatore

## v112 — 30 nov 2026 · Mira scortata, meteo a copione, Titano segnalato
- 2-3 con Mira da scortare; meteo a copione in 10 livelli; stella «protetto + nessuna perdita»; segnale sul Titano

## v111 — 30 nov 2026 · Scorta inversa e rifiniture
- Scorta al contrario con il Cristallo della Tempesta (5-6, 8-3)
- Stelle-sfida «stazioni insieme» e «nessuno sul ghiaccio»
- Tutor del Doma; le domate cadute non tornano

## v110 — 30 nov 2026 · Scorte VIP diverse
- VIP lento (6-5, 9-3) e scorta a tappe (2-5, 4-4, 8-6)

## v109 — 30 nov 2026 · Doma, stelle nuove, Titano
- Doma delle creature (30% di vita, 3 monete), alleata nei livelli successivi
- Stelle-sfida nuove su 16 livelli
- Titano di Magma vulnerabile vicino all'eruzione

## v108 — 30 nov 2026 · Mappa verso l'alto e storia
- Mappa capovolta: si sale dal basso
- Carte-storia coerenti con i livelli; battute di Mira e dei boss; 10-8 «Libera il drago»

## v107 — 30 nov 2026 · Rosa dei Venti
- Scheda «La Rosa dei Venti» nella mappa della Campagna: una scheggia per ogni boss sconfitto

## v106 — 30 nov 2026 · Visualizzatore senza fiamme doppie
- Tolte fiamme e bandiere animate sovrapposte a quelle disegnate
- «Disabilitato per il momento» dentro il tasto Gioca contro il computer

## v105 — 30 nov 2026 · Gioca contro il computer bloccato
- La sezione non si apre più; sotto resta l'avviso «disabilitato per il momento»

## v104 — 30 nov 2026 · Menu semplificato
- Difficoltà, continua, gioca e numero mappa dentro «Gioca contro il computer» (disabilitato, avviso evidente)
- Livello e stelle sotto Campagna più grandi

## v103 — 30 nov 2026 · Visualizzatore: scene intere
- Il visualizzatore usa una sola immagine per scena più gli effetti sopra: niente più rettangoli mancanti sul telefono

## v102 — 30 nov 2026 · Scene ferme e partita veloce disabilitata
- Scene dei mondi ferme (immagini Muse); animazioni solo nel visualizzatore con password
- Partita veloce contro il computer disabilitata per il momento

## v101 — 30 nov 2026 · Visualizzatore animazioni dei mondi
- Con la password, in Impostazioni: tasto per vedere le scene animate di ogni mondo, senza testo

## v100 — 30 nov 2026 · Scene animate di tutti i mondi
- Mondi 3–10 animati: fiamme, braci, lucciole, fulmini, pioggia, neve, bandiere; livelli di sfondo fermi per evitare difetti

## v99 — 30 nov 2026 · Scene più fluide, stelle e tutorial da giocare
- Scene dei mondi precaricate e mostrate sempre al primo livello di ogni mondo; animazioni solo su nebbia, fiamme, bandiere, nave
- Stella centrale della vittoria non più tagliata
- Il tutorial termina con una mini battaglia da giocare

## v98 — 30 nov 2026 · Scene animate del Mondo 2
- Le 4 scene del Mondo 2 di Muse (5 livelli ciascuna + fiamme delle lanterne) sono nel gioco, animate come quelle del Mondo 1

## v97 — 30 nov 2026 · Tutorial su un campo di prova
- Tutorial guidato su una mappa di prova (nessuna vittoria/sconfitta), con riquadri illuminati e prove vere: muovi, attacca, fine turno, eruzione e cenere
- Livello 1 della campagna: parte da qui; ogni nuovo personaggio sbloccato ha il suo mini campo di prova alla partita dopo
- Il pulsante «Tutorial» del menu usa lo stesso campo di prova

## v96 — 30 nov 2026 · Menu iniziale: si scorre fino in fondo
- Corretta l'altezza della schermata (padding fuori misura): la riga con la versione ora è raggiungibile

## v95 — 30 nov 2026 · Tutorial completo, legenda e menu più chiari
- Livello 1: guida iniziale sulle truppe; mini tutorial per ogni personaggio sbloccato
- Recluta con costo in monete; icona aiuti pulsante; meteo con «Poi:» e legenda «i»; tutorial su cenere e colore del riquadro corretti
- «Gioca contro il computer» temporaneamente non disponibile

## v94 — 30 nov 2026 · Livelli con le stazioni: la missione è obbligatoria
- Eliminare tutti i nemici non basta più a vincere nei livelli «tieni le stazioni»: il computer manda altre truppe finché non si tengono le stazioni

## v93 — 30 nov 2026 · Aggiornamento automatico più sicuro
- Prima di ricaricarsi per una versione nuova la pagina scarica il file aggiornato (niente più versione vecchia dalla cache)

## v92 — 30 nov 2026 · La nuova grafica (Bozza C) diventa il gioco vero
- Cornice oro e caratteri nuovi nel menu e nelle finestre, mini mappa, laghi morbidi, potenziamenti con conferma: ora anche nel link web

## v91 — 29 nov 2026 · Meno memoria: niente chiusure su iPhone
- Tele della riva dei laghi, acqua morbida e terreno continuo con dimensione limitata (iPhone chiudeva la pagina nei livelli grandi con laghi)

## v90 — 29 nov 2026 · Fine livello: tasto sempre raggiungibile
- Finestra di fine livello scorrevole dentro la cornice (tasto «Prossimo livello» non tagliato su iPhone); finestre alte come lo schermo reale

## v89 — 29 nov 2026 · Bozza: torna il terreno di prima
- Bozza: ripristinato il terreno a caselle nitido; il terreno continuo a zone resta solo come prova (pulsante aspetto)

## v88 — 29 nov 2026 · Bozza: bordi delle zone a ciuffi, neve e cenere
- Bozza: confini delle zone con le fasce di transizione di Muse; versioni neve (meteo gelo) e cenere (livelli col vulcano) delle zone

## v87 — 29 nov 2026 · Bozza: terreno a zone con le texture di Muse
- Bozza: zone di terra, sabbia, pietra, erba secca e fango (texture Muse) e nuovi dettagli scelti per zona; erba verde invariata

## v86 — 29 nov 2026 · Bozza: fine degli scatti e terreno a zone
- Bozza: terreno a zone disegnato una sola volta (niente scatti), più dettagli sul prato

## v85 — 29 nov 2026 · Bozza: laghi organici di Muse, erba come prima
- Bozza: laghi e fiumi di forma morbida con le texture di Muse (acqua, fondale, riva, riflessi, ninfee, canne, sassi)
- Bozza: tornano l'erba e gli alberi originali (niente più terreno continuo)

## v84 — 29 nov 2026 · Fine del tremolio, riva dei laghi e alberi più pieni
- Corretto: lo schermo tremava nei livelli senza vulcano (es. 7-7)
- Alberi e rocce davanti a una pedina: opacità 70% (prima 42%)
- Bozza: riva continua attorno ai laghi; pannello informazioni di nuovo alto

## v83 — 29 nov 2026 · Bozza: terreno continuo con griglia leggibile
- Nella Bozza il terreno e' continuo (niente solchi tra le caselle) e la griglia e' sottile ma leggibile, anche sopra i laghi

## v82 — 29 nov 2026 · Laghi senza quadrati chiari
- Il prato attorno ai laghi di Muse viene tolto: sotto resta il prato vero del campo, anche negli spazi tra le caselle

## v81 — 29 nov 2026 · Laghi uniti e in movimento
- Le caselle d'acqua vicine si fondono (niente spazi tra una e l'altra) e l'acqua si muove piano

## v80 — 29 nov 2026 · Potenziamenti più ricchi e pedine più in basso
- Potenziamenti: 6 livelli per unità (prima 3), costi 20/45/75/115/165/230 perle, i livelli si aprono ai mondi 1/2/3/5/7/9
- Conferma prima di potenziare, con «prima → dopo» (vita e attacco)
- Dopo 2 sconfitte di fila compare il promemoria per potenziare le truppe (se hai perle)
- Pedine disegnate più in basso nella casella

## v79 — 29 nov 2026 · Vento: frecce di lato
- Anteprima del vento: la freccia non copre più la pedina, è spostata di lato

## v78 — 29 nov 2026 · Nemici visibili dall’inizio
- Livelli «resisti»: la prima ondata è già in campo al round 1

## v77 — 29 nov 2026 · Storia più coerente
- Rosa dei Venti, Mira e Compagnia dell’Alba nei testi dei livelli
- Drago ferito fugge sempre (3-3, 7-7, 10-8, 10-10)
- 10-3: scorta Mira; 10-7: Custode con le nove schegge

## v76 — 29 nov 2026 · Via i bip del meteo
- Tolti i tintinnii acuti di pioggia e gelo a inizio round

## v75 — 29 nov 2026 · Sblocca livelli per le prove
- Impostazioni: tasto con password che sblocca tutti i livelli

## v74 — 29 nov 2026 · Drago, troll e golem
- Drago volante con soffio di fuoco in linea (ricarica 3 turni), troll che rigenera, golem immune al fuoco, draghi che fuggono

## v73 — 28 nov 2026 · Versione web per iPhone
- Manifest e icona: si aggiunge alla Home da Safari e si apre a schermo intero

## v72 — 28 nov 2026 · Via il suono da allarme
- Tolti i bip acuti del sereno e il ronzio della nebbia a inizio round

## v71 — 28 nov 2026 · Nemici visibili al primo turno
- Con la nebbia, al primo round vedi tutti i nemici

## v70 — 28 nov 2026 · Niente bandiera nemica contro le bestie
- Nei livelli con goblin, lupi e orsi non compare la base con la bandiera avversaria

## v69 — 28 nov 2026 · Creature disegnate da Muse
- Orso, Lupo e Goblin con le immagini definitive
- Drago, Troll e Golem pronti per i prossimi mondi

## v68 — 28 nov 2026 · Mondo 1: orsi, lupi e goblin
- Creature selvatiche: Orso, Lupo, Goblin (immagini provvisorie)
- Mondo 1: Il branco, La tana dell'orso, Il messaggero braccato da goblin e lupi
- Mappe del mondo 1 più grandi e varie

## v67 — 28 nov 2026 · Mappa a tutto schermo, meteo in cima
- La mappa occupa tutta la larghezza dello schermo, senza cornice
- Meteo e round nella striscia in alto, accanto alla fotocamera

## v66 — 28 nov 2026 · Vulcano sempre visibile, messaggi fuori dalla mappa
- Niente più alberi o montagne che coprono il vulcano (mappe casuali e campagna)
- Il messaggio nero sta nella riga dei comandi, fuori dalla mappa, e resta più a lungo

## v65 — 28 nov 2026 · Comandi davvero fuori dalla mappa, Cura a scelta
- Menu, aiuti e zoom stanno in una riga sopra la mappa, fuori dal campo
- Il messaggio nero (meteo ecc.) compare in basso nella mappa
- Cornice gialla attorno alla mappa più sottile: mappa più grande
- Il Guaritore torna come prima: cura da solo le unità vicine a inizio turno
- L'aiuto Cura della campagna lo decidi tu: tocchi l'unità ferita da curare e torna a piena vita; l'aiuto si consuma solo dopo il tocco (toccando altrove annulli)

## v64 — 28 nov 2026 · Comandi fuori dalla mappa, meno monete, Guaritore a scelta
- Menu, aiuti e zoom stanno in una fascia sopra la mappa: non coprono più le caselle
- L'obiettivo della campagna è sotto la mappa, più grande
- Le monete arrivano più piano: +1 a round (invece di +2), più le stazioni
- Livello Normale: il computer recluta e agisce meno spesso
- Il Guaritore cura quando lo decidi tu: tocca un amico ferito accanto (casella verde) per curarlo di 2

## v63 — 27 nov 2026 · Pedine in alto non più tagliate
- Sopra la mappa c'è ora un po' di spazio: le pedine della prima riga non vengono più tagliate dalla cornice a inizio partita

## v62 — 26 nov 2026 · Caricamento più sicuro
- Se un'immagine non arriva alla prima apertura (rete lenta) il gioco riprova da solo: niente più campo vuoto da riaprire

## v61 — 26 nov 2026 · Menu scorrevole, pannello stabile
- Il menu principale scorre col dito anche con le sezioni aperte (lo scorrimento restava bloccato nella lista interna)
- Il pannello informazioni in basso in partita ha altezza fissa: toccando le pedine il campo non si muove più su e giù

## v60 — 26 nov 2026 · Stagione 1: 10 mondi
- La campagna passa da 3 a 10 mondi e da 24 a 83 livelli (7–10 livelli per mondo), presentata come «Stagione 1»
- Nuovi mondi: Golfo delle Tempeste, Foresta dei Sussurri, Altopiani del Gelo, Valle dei Tuoni, Arcipelago Spezzato, Cratere Antico, Occhio del Ciclone; ognuno con colore di mappa, meteo e boss proprio
- Campi fino a 14×19 e fino a 10 unità per parte nei mondi finali; scorta anche in modalità ondate (4-2)
- Mappa: barra per saltare ai mondi, intestazione «Stagione 1» con avanzamento, cartello «Stagione 2 · Arriverà prossimamente» in fondo
- Stelle per aprire i mondi: 32, 42, 53, 65, 76, 88, 100 (mondi 4–10)
- Nuove imprese (livelli, stelle, nemici, boss, difficoltà Alta, un traguardo per mondo); «Leggenda» = tutti gli 83 livelli
- Dati dei livelli generati da `strumenti/campagna/livelli_dati.py` + `livelli_mondi4.py`; bilanciati con simulazioni IA contro IA

## v59 — 25 nov 2026 · Versione alpha, registro nascosto
- La versione si vede come «v0.5.9 alpha» invece di «versione 59»
- Il registro modifiche non è più leggibile in gioco (resta qui e nell'array `CHANGELOG`); si riattiva con `SHOW_LOG`

## v58 — 25 nov 2026 · Difficoltà della campagna
- Nella scheda di ogni livello: Facile / Medio / Alta (scelta salvata). Insane c'è ma è bloccata col lucchetto
- Facile: avversario più lento, nemici un po' più fragili, +1 vita alle tue unità, più monete e 2 round extra. Medio: avversario più mite del normale, qualche moneta in più. Alta: avversario normale (mai il «difficile»)
- Perle: ×0,6 Facile, ×1 Medio, ×1,5 Alta; stelle uguali; si vede la difficoltà con cui hai vinto il livello
- Nuove imprese per la difficoltà Alta
- Livelli 1-7, 2-1, 2-6 e 3-1 più alla portata
- Corretto: i messaggi brevi nei menu della campagna ora si vedono

## v57 — 25 nov 2026 · Scheda livello compatta
- La scheda di un livello sta tutta nello schermo: titolo con X per chiudere, mappa piccola accanto a obiettivo e stelle, tasto «Inizia» (o «Riprendi» / «Ricomincia») sempre visibile in basso, senza scorrere

## v56 — 25 nov 2026 · La Campagna
- Nuovo tasto «Campagna»: 3 mondi, 24 livelli (campi da 7×9 a 13×17) con mappa, meteo e obiettivo propri
- Obiettivi: tieni le stazioni, elimina tutti, resisti alle ondate, porta il messaggero alla meta, sconfiggi il boss (uno per mondo)
- 3 stelle per livello (vittoria + due sfide bonus); servono stelle per aprire i mondi 2 e 3
- Perle di ricompensa e Arsenale: 3 potenziamenti per unità, validi solo in campagna; nuove unità sbloccabili completando i livelli
- Aiuti in partita (Cielo sereno, Cura, Rinforzo), 31 Imprese, Sfida del giorno con serie di giorni
- Salvataggio della campagna separato dalla partita veloce (che resta invariata)
- Spazio pubblicitario pronto ma spento («Pubblicità (prova)» nelle impostazioni mostra striscia e finto video)
- Corretto: «Continua partita» non resta più visibile senza una partita da riprendere

## v55 — 24 nov 2026 · Terreno a caselle separate di base
- Il terreno predefinito è «a caselle separate» (la variante scelta); le altre restano nel tasto «Terreno (prova)»

## v54 — 24 nov 2026 · Vulcano ben visibile e Fine turno pulito
- Zona di danno del vulcano molto più visibile: caselle arancio piene con bordo che pulsa e numeri −3 / −1 grandi, già dal round prima (più tenui) e forti nel round dell'eruzione; cenere calda (−1) più evidente
- Tasto «Fine turno» che pulsa: alone morbido che segue la forma, senza rettangolo attorno

## v53 — 24 nov 2026 · Più spettacolo
- Montagne a colori naturali (pietra calda, un po' di muschio, niente neve bianca)
- Pedine più grandi; tasto «Dimensione pedine (prova)»: normali / grandi / molto grandi
- Combattimento più spettacolare: scintille con coda, onda d'urto, arco di taglio, scia della freccia, numeri di danno più grandi, scossone a ogni colpo
- Vulcano scenografico: fumo e bagliore che crescono verso l'eruzione; tremolio d'eruzione lento e ondeggiante (diverso da quello dei colpi), pioggia di cenere, vibrazione a onde
- Schermate di vittoria (coriandoli) e sconfitta (pioggia) animate

## v52 — 24 nov 2026 · Menu che scorrono
- Menu iniziale scorrevole con le tendine aperte; menu di gioco, registro e Recluta con cornice intera e lista scorrevole, «Chiudi» sempre visibile

## v51 — 24 nov 2026 · Mappe più ricche e pedine ferme
- Mappe con meno zone vuote (boschi, monti e laghi dove c'era solo prato), simmetriche e con le corsie libere
- Solo la pedina selezionata fa l'animazione su e giù; le altre stanno ferme

## v50 — 24 nov 2026 · Tornano le prove grafiche
- Tasti «Grafica di prova», «Oggetti 3D», «Terreno (prova)» di nuovo nelle Impostazioni e nel menu di gioco (valgono le scelte salvate)
- Mare attorno al campo: ora è una prova a parte, spenta di base (il campo torna com'era)

## v49 — 24 nov 2026 · Mare, spiaggia e onde attorno all'isola
- Campo di gioco come isola nel mare: acque basse, schiuma animata, spiaggia, onde che scorrono (col vento nella sua direzione), riflessi di sole, ombre di nuvole, colori diversi con gelo e nebbia
- Scheda meteo e monete in alto sistemate (niente testo a capo o tagliato col vento)

## v48 — 24 nov 2026 · Caricamento pulito e più veloce
- Schermata di caricamento con barra, font inclusi, immagini dei menu in WebP, cache sul telefono (service worker)

## v47 — 24 nov 2026 · Menu adattato allo schermo
- La scheda del menu iniziale si scala per stare sempre intera (cornice compresa); tolta la bandiera dietro l'isoletta

## v46 — 24 nov 2026 · Isoletta ridisegnata e sfondo naturale
- Nuova isoletta con vulcano e palme; sfondo del menu senza neve, a colori naturali

## v45 — 24 nov 2026 · Grafica pastello in tutti i menu
- Cornice a pali con corda ritorta, bottoni, campi, pannelli e schede in tavolozza pastello; nuova isoletta; sfondi schiariti; testi più leggibili

## v44 — 24 nov 2026 · Menu con lettere dipinte (set v5)
- Scritte fisse del menu come immagini dipinte di Muse; pezzi rifiniti; sfondo nitido

## v43 — 23 nov 2026 · Correzione bottoni del menu
- Altezza minima dei bottoni forzata (erano schiacciati sul telefono)

## v42 — 24 nov 2026 · Menu iniziale rifatto
- Pezzi Muse menu-v4 e cornice v6; bottoni a 9 parti

## v41 — 23 nov 2026 · Suono sui tasti dei menu
- Piccolo suono a ogni tasto dei menu

## v40 — 23 nov 2026 · Nuovo menu iniziale
- Menu iniziale con i pezzi di Muse (menu-v3), margine pannello 200 px

## v39 — 23 nov 2026 · Grafica fissa
- Grafica di prova, Oggetti 3D e Terreno sempre attivi e tolti dai menu

## v38 — 23 nov 2026 · Corsie libere e Facile più semplice
- Mappe con una corsia libera a sinistra e una a destra; Facile: rinforzi solo Guerriero, Arciere, Esploratore

## v37 — 23 nov 2026 · Normale più facile da battere
- Computer in Normale meno preciso (più errori, a volte salta un'unità); Facile più morbido; Difficile invariato

## v36 — 23 nov 2026 · Nuova icona dell'app
- Icona di Muse v3 (vulcano, bandiere oro e blu pari) per tutte le densità Android

## v35 — 23 nov 2026 · Partita più lunga
- Stazioni da tenere 3 round di fila, massimo 36 round
- Tutorial: i tuoi personaggi sono quelli color oro, evidenziati

## v34 — 23 nov 2026 · Barra vita del guerriero più alta
- Barra della vita del Guerriero più in alto, si vede l'elmo

## v33 — 23 nov 2026 · Basi, bandiere e sconfitta in blu
- Basi, bandiere e schermata di sconfitta di Muse (squadra blu); gemelli oro rifatti

## v32 — 23 nov 2026 · Barra vita sopra la pedina
- La barra della vita sta fuori dalla sagoma, sopra la testa

## v31 — 23 nov 2026 · Pedine stanche e colore blu
- Posa stanca di Muse senza filtro grigio; colore avversario dell'interfaccia blu

## v30 — 23 nov 2026 · Nuovi personaggi e squadra blu
- Pedine di Muse (9 unità, oro/blu, normale/stanca) con «Grafica di prova»; il computer è blu
- Nuove unità: Lanciere, Guaritore, Balestriere, Alfiere (rinforzi, reclutamento, computer)
- Ancora da allineare al blu: basi, bandiere, interfaccia

## v29 — 22 nov 2026 · Pedine visibili dietro agli oggetti
- Oggetti (alberi, montagne, vulcano) trasparenti quando davanti a una pedina: la pedina resta dietro

## v28 — 22 nov 2026 · Rinforzi a scelta
- Rinforzo gratuito a scelta tra 2 unità (stessa offerta per entrambi), ogni 3 round dal round 4
- Si possono attraversare le proprie unità (non fermarcisi sopra)
- Facile: niente reclutamento con le monete

## v27 — 22 nov 2026 · Nuovo scopo: le stazioni meteo
- Base nemica non fa più vincere; si vince tenendo le 2 stazioni per 2 round di fila o eliminando tutte le unità
- Allo scadere dei 28 round vince chi ha controllato di più le stazioni
- IA orientata alle stazioni; avanzamento mostrato nel pannello round

## v26 — 19 nov 2026 · Anemometro più fluido
- 24 fotogrammi di Muse (Gruppo 9) per la rotazione fluida; velocità maggiore

## v25 — 19 nov 2026 · Terreno di Muse
- Zone di terra, sabbia, erba secca, sassi, fango; rive dei laghi; dettagli sparsi (Gruppo 8 di Muse)

## v24 — 19 nov 2026 · Solo verticale e caselle su prato unico
- Orientamento bloccato in verticale (manifest Android + blocco web)
- Terreno «caselle separate su prato unico»

## v23 — 19 nov 2026 · Menu in partita
- Tasto menu sul campo: riprendi, menu principale (salvata), suoni/vibrazione/musica/grafica
- Interruttore vibrazione
- Workflow APK: verifica firma + release «ultimo» scaricabile direttamente

## v22 — 19 nov 2026 · Suono di selezione, vibrazione, menu riordinato
- Suono + micro vibrazione alla selezione di una pedina
- Vibrazione nativa nell'app Android (plugin Haptics + permesso VIBRATE; serve nuovo APK)
- Menu iniziale a tendine, contenuto dentro la cornice

## v21 — 19 nov 2026 · Più spazio al campo, vita con numero, pedine animate
- Pannelli meteo/dati più piccoli: campo più grande
- Barra vita più grossa con numero
- Unità pronte: salto + alone dorato; usate: grigie
- Pedine animate (respiro, passo, sciamano che fluttua)
- Prato gigante con chiazze variegate
- Prova «Terreno» nel menu: caselle continue, 6 aspetti; di base «tutt’uno» (erba sfumata senza bordi, laghi fusi nel prato, griglia appena accennata)

## v20 · 19 nov 2026 — Si capisce quali unità si muovono
- Anello dorato (da muovere), rosso (può attaccare), spunta (finita); conteggio nel pannello; Fine turno pulsa solo a fine azioni.

## v19 · 19 nov 2026 — Pericolo eruzione sopra agli alberi
- Segni di pericolo del vulcano disegnati sopra oggetti e unità, più marcati.

## v18 · 19 nov 2026 — Musica e suoni del meteo
- Musica di sottofondo sintetizzata (tasto «Musica»), suoni del meteo di qualche secondo a ogni round, audio in pausa in secondo piano.

## v17 · 19 nov 2026 — Grafica di prova: schermate di Muse
- Sfondo e logo del menu, sfondi vittoria/sconfitta/pareggio dietro «Grafica di prova». Icona app e caricamento non ancora attivi.

## v16 · 19 nov 2026 — Grafica di prova: interfaccia di Muse
- Pannelli a 9 parti, bottoni a 3 stati, zoom, icone meteo/unità/moneta dietro «Grafica di prova».

## v15 · 19 nov 2026 — Cenere calda, riepilogo, pedina stanca
- Cenere dell'eruzione calda per 1 round (−1), riepilogo di fine partita, pedina stanca più bassa.

## v14 · 19 nov 2026 — Grafica di prova: effetti e meteo di Muse
- Meteo a tessere, fiocchi/foglie, colpi e frecce disegnati, eruzione con lava/fumo/cenere, caselle libere/attacco/pericolo e anello di selezione.

## v13 · 19 nov 2026 — Grafica di prova: pedine di Muse
- 5 unità × oro/viola, posa normale e stanca, dietro «Grafica di prova».

## v12 · 18 nov 2026 — Percorso a passi, bandiere fluide, oggetti 3D di prova
- Le pedine camminano casella per casella. Bandiere con stoffa a strisce, ondeggiamento continuo e più rapido. Tasto «Oggetti 3D (prova)»: alberi/montagne variati e sconfinanti.

## v11 · 18 nov 2026 — Suoni, partita salvata, mappe a numero
- Suoni/vibrazione (spegnibili), «Continua partita», mappe a numero + «Rigioca questa mappa», annulla recluta, serie e vittoria più veloce nelle statistiche.

## v10 · 18 nov 2026 — Grafica di prova: oggetti di Muse
- Con «Grafica di prova» accesa: pini/boschetti, montagne, stazione meteo animata (3 fotogrammi, velocità secondo il meteo), bandiere oro/viola, vulcano a 3 stati (calmo / arde a ≤1 round / eruttato).
- Pedine ed effetti ancora vettoriali. Regole invariate.

## Versione 9 — 17 nov 2026 — Grafica di prova: terreno di Muse
- Nuovo tasto «Grafica di prova» nel menu iniziale (spento di default). Acceso, le caselle usano i disegni di Muse (consegna terreno v2): prato, stazione meteo, bosco, lago, ghiaccio, monte, cenere e basi oro/viola.
- Più semplice: niente fronte di terra marrone né strati sotto le caselle. Ogni casella è la sola faccia del disegno di Muse, con angoli arrotondati e un filo di spazio verde scuro tra le vicine.
- Spento, il gioco resta com'è; la scelta resta salvata sul telefono.
- Vulcano, oggetti alti, pedine ed effetti restano vettoriali in attesa dei disegni di Muse.
- I disegni si caricano solo quando accendi il tasto. Regole e bilanciamento invariati.

## Versione 8 — 17 nov 2026 — Versione app per Android
- Il gioco si installa come app Android (Capacitor) e si carica da GitHub Pages: gli aggiornamenti arrivano da soli.
- Schermo intero senza barre di Android; margini di sicurezza per notch e angoli arrotondati.
- Pagina «Serve internet» con tasto Riprova se manca la connessione.
- Regole, grafica e bilanciamento invariati rispetto alla versione 7.

## Versioni 1–7 (24–25 ott 2026)
Vedi il registro dentro il gioco: mappa 9×13 con zoom, vista mezzo 3D, animazioni di combattimento, tutorial, vulcano e stazioni meteo, tre livelli del computer, Cavaliere e Sciamano.
