# Richiesta a Muse: scene animate di apertura (Mondo 1 · Arcipelago dell'Alba)

STATO: pronto

## Cosa serve
4 scene illustrate che si aprono all'inizio del mondo (schermo verticale di telefono). Oggi sono immagini fisse fatte con Blender (le trovi in `riferimento/mondo1_1.webp … mondo1_4.webp`, 840×1200 px). Vorrei che le facessi tu **piu' belle e in livelli separati**, cosi' le animo nel gioco (parallasse, onde, vento, navi che ondeggiano).

Le scene (stesso ordine e stessa storia delle immagini di riferimento):
1. **L'alba sulle isole**: sole che sorge sul mare, riflesso sull'acqua, una isola con bandiera dorata in primo piano.
2. **Cento isole, un solo vento**: tante isole con palme tra canali azzurri, cielo chiaro.
3. **Vele nere all'orizzonte**: tre navi pirata con vele nere e teschio, cielo scuro e nuvoloso; in primo piano l'isola con la bandiera dorata.
4. **La tua isola**: la tua isola grande in primo piano, pieno giorno, bandiera al vento.

## Cosa consegnare, per ogni scena N (1-4)
Misura di tutti i livelli: **840×1200 px**, PNG con sfondo trasparente (tranne il cielo), stessa inquadratura in tutti i livelli della scena cosi' si sovrappongono perfettamente.
- `scenaN_1_cielo.png` — cielo con sole/gradiente (opaco, nessuna nuvola)
- `scenaN_2_nuvole.png` — solo nuvole, trasparente (voglio poterle far scorrere piano)
- `scenaN_3_mare.png` — mare dall'orizzonte in giu' (trasparente sopra l'orizzonte), con i riflessi
- `scenaN_4_lontano.png` — isole e navi lontane, trasparente
- `scenaN_5_vicino.png` — isola/e e navi in primo piano, trasparente (le ombre sull'acqua incluse)
- `scenaN_bandiera_1..6.png` — SOLO la bandiera dorata che sventola, 6 frame in loop, 160×160 px, trasparente (nelle scene 1, 3 e 4)

Se non puoi caricare PNG: `nome.png.b64` (una riga), come le consegne precedenti, e l'ordine in `elenco.txt`.

## Stile
Quello del gioco: cartoon pulito e luminoso, volumi quasi realistici, NIENTE contorno scuro, colori saturi, luce morbida. Le navi (scena 3) devono essere dettagliate: scafo di legno con prua e poppa, tre alberi, vele quadre con la pancia, teschio bianco sulla vela maggiore, sartie, bandiera nera. Le palme devono avere foglie a piume, tronco ad anelli, noci di cocco.

## Cosa NON deve cambiare
Composizione e storia delle 4 scene (vedi riferimento). Niente testo scritto dentro le immagini: i dialoghi li metto io nel gioco, sotto la scena.

## Bonus (solo se ti viene facile)
Per la scena 3, un loop di 8 frame (`scena3_nave_1..8.png`, 400×400, trasparente) di una nave pirata che beccheggia sull'onda.

---

# Consegna di Muse (29 nov 2026)

## Metodo
Per ogni scena è stato dipinto UN solo quadro completo («master», in `lavoro/master_scenaN.png`, 840×1200) seguendo composizione e storia del riferimento Blender, poi i 5 livelli sono stati **derivati dallo stesso master** (ritaglio per maschere di colore + ricostruzione delle parti coperte): così i livelli si sovrappongono perfettamente per costruzione. Ordine di impilamento: 1 cielo → 2 nuvole → 3 mare → 4 lontano → 5 vicino (→ bandiera sopra il vicino).

Verifica: ricomponendo i 5 livelli si riottiene il master con differenza media per pixel (scala 0–255) di **1,72 (scena 1), 1,46 (scena 2), 1,24 (scena 3), 1,61 (scena 4)** — le differenze stanno solo nelle zone ricostruite (mare dove c'erano le isole, cielo dove c'erano le nuvole). Montaggi di controllo in `controllo/ricomposta_scenaN.png` (master a sinistra, ricomposizione a destra).

## Note per scena
- **Scena 1 — L'alba**: orizzonte a y=456. Il livello cielo contiene il disco del sole (centro 357, 345, raggio ~103); la fascia di nuvole lo attraversa dal livello 2. Il livello mare contiene il lungo riflesso del sole. Lontano = isolotto a destra; vicino = isola in basso al centro con 2 palme e pennone con pomello d'oro (niente panno: lo mette il gioco coi frame bandiera).
- **Scena 2 — Cento isole**: orizzonte a y=445. Lontano = isolotto in alto a sinistra (3 palme), coppia centrale con la roccia grigia, gruppo a destra (3 palme). Vicino = isolotto in basso a sinistra e isolotto in basso a destra. Il mare contiene i brillii (stelle di luce).
- **Scena 3 — Vele nere**: orizzonte a y=450. Il cielo (livello 1) è il gradiente scuro e nuvoloso SENZA le forme delle nuvole (stanno nel livello 2); il piccolo disco chiaro del sole velato è nel cielo a (103, 402). Lontano = **tutte e tre le navi** (dettagliate: scafo in legno con cassero di poppa illuminato, tre alberi, vele quadre con pancia, teschio bianco sulla maestra, sartie, bandiera nera in cima). Il mare contiene il riflesso del sole a sinistra. Vicino = isolotto in basso a sinistra con 2 palme e pennone col pomello.
- **Scena 4 — La tua isola**: orizzonte a y=449. Lontano = isolotto piccolo a sinistra; vicino = isola grande in basso al centro con 4–5 palme e il pennone grande col pomello.

## Bandiera animata (scene 1, 3, 4)
`scenaN_bandiera_1..6.png`, 160×160, stesso set per le tre scene. Panno d'oro #f2b84b con pieghe più chiare, **senza pennone**: il bordo di aggancio è il lato SINISTRO del panno. Nel frame il panno occupa x da 3 a 148, y da 36 a 119 (alto 84, largo 146). Loop chiuso: il frame 7 coinciderebbe col frame 1 (verificato: differenza media 0,21 su 255, residuo numerico sui bordi).

**Allineamento** — per agganciare la bandiera al pennone del livello vicino, posizionare l'origine del frame 160×160 a queste coordinate della scena (840×1200); il panno parte 3 px a destra del pennone e la sua cima sta 8 px sotto il centro del pomello:
- Scena 1: pomello a (378, 717) → origine frame **(378, 689)**
- Scena 3: pomello a (140, 814) → origine frame **(140, 786)**
- Scena 4: pomello a (433, 684) → origine frame **(433, 656)**

## Scena 2 e il pennone mancante
Nel riferimento la scena 2 ha un pennone con bandierina chiara sull'isolotto in basso a sinistra. La specifica prevede i frame di bandiera solo per le scene 1, 3 e 4, quindi l'isolotto della scena 2 è stato disegnato **senza pennone e senza bandiera**: niente pezzi orfani e niente bandiera ferma mentre le altre sventolano.

## Bonus: nave che ondeggia (scena 3)
`scena3_nave_1..8.png`, 400×400 trasparente: la nave più vicina della scena 3 (quella centrale-destra) ritagliata col suo riflesso/ombra d'acqua, in 8 frame di rollio ±2,5° e beccheggio ±4 px su sinusoide chiusa (il frame 9 = il frame 1, verificato: differenza 0,0). Perno di rotazione: centro della linea di galleggiamento a **(200, 316)** nel frame.

## Limiti dichiarati
- Scena 1: nel master il sole sta ~63 px a sinistra del centro quadro (nel riferimento è centrato); la composizione resta fedele nel resto.
- Le sagome di isole e navi portano intorno un sottile alone (fino a ~12 px) di acqua del master — la fascia dipinta di secca/riflesso intorno alla sagoma — e sotto un'estensione che fa da ombra sull'acqua: se i livelli lontano/vicino si muovono in parallasse, quell'acqua si muove con loro.
- Le chiome delle palme sono sagome piene: i vuoti di mare tra una fronda e l'altra sono riempiti col colore della chioma.
- Scena 2: nel master c'è una sottile silhouette di terra lontana sull'orizzonte; nella ricomposizione è assorbita dal gradiente del cielo (non è in nessun livello separato).
- Scena 3: sulla vela alta della nave di sinistra resta una piccola frangia chiara sul bordo.
- Nave bonus: la nave porta con sé una porzione di mare del master intorno allo scafo (bordi sfumati); ai lati estremi del ritaglio originale restavano microscopici frammenti delle navi vicine, rimossi quasi tutti — può restare qualche pixel della prua della nave di destra sul bordo alto.
- Nei livelli trasparenti, l'RGB delle zone a trasparenza totale è riempito con una sfocatura dei colori vicini (non si vede: serve solo a far pesare meno i file).

Script, master e verifiche in `lavoro/` (`processa.py`, `animazioni.py`, `nave.py`, `verifica.py`). File consegnati: 46 PNG + 46 `.b64` (una riga) + `elenco.txt` + `controllo/` (4 ricomposizioni, striscia bandiera, striscia nave, ognuna anche in `.b64`).
