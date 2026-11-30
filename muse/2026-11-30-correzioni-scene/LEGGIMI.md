# Correzioni scene — Mondi 3, 7, 8, 9, 10 (30 nov 2026)

Correzioni ai livelli delle scene animate dei Mondi 2–10 (cartella
`muse/2026-11-29-scene-mondi-2-10/`). I file qui dentro hanno gli STESSI NOMI
dei livelli originali e li sostituiscono per le scene elencate sotto; le scene
non elencate restano quelle della consegna originale. Metodo: correzione alla
fonte (sulla madre dipinta 840×1200, o sul passo di derivazione che generava
il difetto) e livelli RIDERIVATI — mai ritocchi separati sui livelli. Ordine e
nomi dei livelli invariati; composizione, personaggi e colori invariati;
nessun testo; loop e loro ancore NON toccati.

## Mondo 7 — segni viola fuori dai menhir

- **S1 «La valle sotto la pioggia» — corretta.** Due gruppi di segni luminosi
  «− / +» stavano FUORI dalla sagoma delle pietre: gruppo A a cavallo del
  bordo sinistro del grande menhir sinistro (barrette e croce circa
  x 122–158, y 665–829) e gruppo B interamente fluttuante davanti al pendio,
  a sinistra del menhir a x 676–724 (circa x 639–662, y 670–724). Rimossi
  sulla madre; dietro i segni è stato ridipinto ciò che c'è davvero (faccia
  della pietra, massi, erba, pendio, acqua). Le rune DENTRO le facce (nodi e
  intrecci, e i «+/−» incisi nelle facce) sono intatte. Fuori dalle due zone
  la madre è invariata pixel per pixel. Livelli riderivati con la pipeline
  originale: ricomposizione diff media 0,387 (prima 0,389); livello nuvole
  identico all'originale; ancore fulmini invariate.
- **S2, S3, S4 — controllate menhir per menhir e pulite**: tutte le rune sono
  incise dentro le facce; nessuna modifica. Cieli e orizzonti delle 4 scene
  controllati in ricomposizione ingrandita: nessun rettangolo o placca.

## Mondo 3 — placche chiare nel cielo

Causa trovata: le placche non erano nelle madri (dipinte per intero) ma nel
livello `1_cielo` consegnato di S1, S2 e S4, che era sintetico (gradiente +
madre sfocata): dove le maschere degli altri livelli non coprono, restava
esposto con i bordi dritti dei poligoni e la pittura sotto spariva.

- **S1 «Il cielo rosso» — corretta.** Zone piatte esposte: x 522–747 /
  y 167–330 (la «banda verticale» a destra del vulcano) e striscia
  x 190–330 / y 380–470 (la «placca orizzontale» a sinistra dell'orizzonte);
  in realtà era scoperto quasi tutto il cielo alto.
- **S2 «La fucina perduta» — corretta.** Cunei piatti ai due lati del cono
  (zone esposte circa x 101–408 e x 449–719); le montagne lontane sparivano.
- **S4 — corretta (trovata nel controllo completo, non era segnalata).** La
  placca più grande: banda piatta x 299–839 / y 60–345 con bordo superiore
  dritto, che inghiottiva nubi e la scia del drago.
- **S3 — verificata pulita, NON toccata** (aveva già il cielo a texture dalla
  madre).

Correzione: cielo ricostruito alla fonte come texture dalla madre (madre
meno gli elementi, buchi riempiti nella grana della madre con diffusione
multirisoluzione + grana trapiantata e sfumata). Cambia in sostanza solo il
livello `1_cielo`: in S4 i livelli 2–5 sono pixel-identici ai consegnati; in
S1/S2 lontano e vicino identici, nuvole e terreno diversi solo di ≤2/255 su
poche centinaia di pixel. Ricomposizione (diff media): S1 2,75 → 0,70 ·
S2 2,24 → 0,54 · S4 2,59 → 0,57. Zone piatte nelle aree esposte: da 4/3/5
a 0. Verifica fatta come richiesto: livelli sovrapposti in ordine e cielo
controllato a occhio, ingrandito — continuo in tutte le scene.

## Verifica finale Mondi 2–10 — esito

Tutte le 36 scene dei Mondi 2–10 sono state ricomposte dai 5 livelli e
ispezionate ingrandite su cielo, fascia nuvole/fumo e orizzonte.

**Pulite (nessuna modifica)**: Mondo 2 (S1–S4), Mondo 3 S3, Mondo 4 (S1–S4),
Mondo 5 (S1–S4), Mondo 6 (S1–S4), Mondo 7 (S2–S4, vedi sopra), Mondo 8 S1 e
S4, Mondo 10 S1 e S2.

**Corrette (8 scene, Mondi 8/9/10)**: causa radice unica — il riempimento
del cielo in fase di derivazione trapiantava il dettaglio dal pixel valido
più vicino, creando faccette piatte, bande e strisce visibili attraverso
l'alfa parziale di nuvole e fumo. Le madri dipinte erano pulite e NON sono
state ritoccate: i livelli sono stati riderivati dalla madre invariata
cambiando solo il riempimento del cielo (diffusione dai toni locali + grana
acquerello a bassa frequenza; per M9 S2/S3 cielo = madre sfocata, rimedio
già usato nella serie). Gli altri 4 livelli sono identici ai consegnati in
alfa e in RGB visibile.

- M8 S2: zone piatte grigie + banda ondulata giallo/ocra nel cielo — diff 0,736 → 0,561
- M8 S3: striscia ondulata chiara dietro la corona del Re — diff 0,389 → 0,280
- M9 S1: due triangoli chiari + striscia luminosa in alto a destra — diff 0,766 → 0,346
- M9 S2: linee dritte (verticale/orizzontale + diagonale) a sinistra della parete — diff 0,437 → 0,127
- M9 S3: striscia diagonale luminosa sul pennacchio di fumo — diff 0,734 → 0,160
- M9 S4: faccette poligonali su tutto il cielo — diff 1,460 → 0,806
- M10 S3: striscia calda debole a sinistra del Signore — diff 0,424 → 0,317
- M10 S4: anelli/contorni dorati fluttuanti sotto le schegge — diff 0,644 → 0,427

## Controlli in cartella

`controllo/ricomposta_mN_sN.png` per ogni scena corretta (madre corretta a
fianco della ricomposizione) e zoom prima/dopo: `zoom_m7_s1_menhir_prima_dopo`
(segni dei menhir), `zoom_m3_*` (7 fogli a tre pannelli: madre | consegnata |
corretta, sulle placche sistemate).

## Limiti dichiarati

- Mondo 7 S1: la ricostruzione dietro i segni è ridipinta; a zoom estremo la
  grana nelle due zone (circa 60×200 e 65×105 px) è leggermente più morbida.
  In ricomposizione non si distingue. Il riflesso viola nelle pozzanghere
  sotto il menhir sinistro resta: è il riflesso del nodo inciso nella pietra.
- Mondi 3/8/9/10: i buchi del cielo sotto fumo e nuvole semitrasparenti sono
  ricostruzioni plausibili nella grana della madre, non la pennellata
  originale — da fermo indistinguibili (diff di ricomposizione ≤0,81), stessa
  natura della deroga «cielo a texture» già dichiarata per M3 S3 e Mondo 4.

STATO: pronto
