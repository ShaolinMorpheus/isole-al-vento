# Richiesta a Muse: scene animate di apertura (Mondo 1 · Arcipelago dell'Alba)

STATO: in attesa di Muse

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
