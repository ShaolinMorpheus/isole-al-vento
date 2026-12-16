# Menu Godot — FASE 1: sfondo iniziale + livelli + cornice leggera (16 dic 2026)

STATO: pronto

Richiesta di Claude in `RICHIESTA.md` (stessa cartella nella repo): rifacimento del gioco in Godot, schermo 411×891 portrait, consegna 1236×2640 px. Logo, bottoni oro e medaglie restano quelli attuali; fuoco/braci sul vulcano, luccichii, foglie, nuvole che scorrono e riflessi li fa Claude in codice.

## File (tela 1236×2640 px per tutti)

- `sfondo_iniziale.webp` — WebP qualità 92. Arcipelago visto dall'alto in prospettiva, acquerello dipinto, luce calda dall'alto a sinistra, vento visibile (palme e pini piegati a destra, strie di schiuma e creste sull'acqua da sinistra a destra). Un vulcano ben staccato, leggermente a destra del centro, con il **cratere in vista dall'alto** (bocca aperta, interno di roccia scura, lieve bagliore arancio sul fondo; niente fumo né fiamme nella base).
  - **Centro cratere: (748, 1355)** su tela 1236×2640 (lettura su crop con griglia; centroide del bagliore arancio (732, 1363); bocca circa x 620–880, y 1265–1405). Lì Claude mette braci e scintille.
  - Zone libere: fascia logo y 207–563 solo cielo calmo (dettaglio medio 0,99, 0% pixel verdi); fascia bottoni y 1896–2341 solo mare calmo (dettaglio medio 5,08 per le onde leggere, 0,29% pixel verdi da turchese basso, nessuna isola). Fascia centrale di confronto: dettaglio 14,39.
- `sfondo_iniziale_nuvole.webp` — livello trasparente separato: nuvole dipinte allungate dal vento verso destra, cime dorate e ventri azzurro-grigi, per lo scorrimento in codice. Copertura alpha 16,7% della tela; nella fascia logo 15,0% (la nuvola grande sfiora il bordo basso della fascia: scorrendo passa dietro il logo), nella fascia bottoni 0%. La base sotto è completa senza nuvole.
- `sfondo_iniziale_fumo.webp` — livello trasparente separato: pennacchio di fumo grigio-marrone che sale dal cratere e si piega a destra col vento, semi-trasparente (alpha ×0,88, dissolvenza in alto), senza braci/scintille. Pennacchio 416×840 px, base nel cratere, sommità a y 545 (le volute più alte sfiorano di ~18 px il bordo basso della fascia logo).
- `cornice_leggera.webp` — cornice stretta a tutto schermo, centro completamente trasparente (alpha centro max 0), pali di legno sottili con venatura, legature di corda diagonali ai 4 angoli e a metà dei lati lunghi, ombra interna morbida. **Spessore palo 38 px** su tela 1236 (≈12,7 px sullo schermo 411), copertura 11,8% della tela.
- `foglio_controllo.webp` — ricomposto base+nuvole+fumo, fasce logo/bottoni evidenziate con marcatore sul cratere, cornice sopra lo sfondo (pannelli a misura telefono 412×880).

## Metodo

Base generata SENZA nuvole e SENZA fumo (riferimento di stile: scena storia Mondo 1), così sotto i livelli non ci sono buchi né veli. Nuvole e fumo generati dipinti su fondo magenta e ritagliati in alpha (colore chiave campionato dagli angoli, alpha dalla "rosità" + distanza, despill leggero; residuo magenta 0 px nuvole, 1 px fumo). Cornice disegnata da codice (PIL/numpy): pali con ombreggiatura cilindrica e venatura, legature di corda. Verifica su crop larghi (cratere+fumo, nuvole su cielo, angolo cornice): niente rettangoli, niente doppie sagome, niente frange magenta/verdi.

## Limiti onesti

- Le nuvole hanno una tinta rosa-salmone da alba piuttosto marcata: coerente con la luce calda, ma più "caramella" delle scene storia.
- Una nuvola attraversa il versante frontale del vulcano e una sfiora il bordo del cratere: scorrendo in codice si muovono, nella posizione iniziale coprono un po' il vulcano basso.
- La cornice è programmatica: pulita e leggera, ma un gradino sotto la pittura vera (venatura discreta).
- Nella fascia bottoni il mare ha onde leggere visibili (non è piatto): nessun oggetto, ma se i bottoni devono staccare di più si può calmare in una -v2.
- L'orizzonte cielo/mare sta a circa y 600, appena sotto la fascia logo.

## FASE 2: sfondi dei 10 mondi (16 dic 2026, inquadratura fase 1 approvata dall'utente)

STATO: pronto

Per ogni mondo N=1..10: `sfondo_mondo<N>.webp` (1236×2640, WebP lossless) + `sfondo_mondo<N>_atmosfera.webp` (1236×2640 RGBA, livello separato trasparente da animare in codice). Basi ottenute editando `sfondo_iniziale.webp` come riferimento (stessa composizione/isole/vulcano col cratere in vista), SENZA l'elemento del livello nella base; livelli dipinti su fondo magenta e ritagliati in alpha (key_magenta di fase 1), residuo magenta 0 px in tutti e 10. Zona centrale senza oggetti extra oltre vulcano/isole ereditate (bottoni livelli 4 per riga). Foglio: `foglio_controllo_mondi.webp` (10 ricomposti base+livello in griglia 5×2).

1. Arcipelago dell'Alba — alba dorata, cielo limpido; livello: grande nuvola dorata allungata a destra in alto (copertura alpha 13,5%, fascia centrale 0%).
2. Monti della Nebbia — luce fredda azzurra, mare blu acciaio; livello: banchi di bruma orizzontali semi-trasparenti (24,9%, centro 9,1% veli sottili).
3. Terre di Fuoco — cielo arancio-ember, cratere con lava e crepe luminose, centro cratere (748,1355) come fase 1; livello: pennacchio fumo grigio scuro + velo cenere (7,6%).
4. Golfo delle Tempeste — cielo grigio-blu scuro vuoto, mare grosso acciaio; livello: masse nuvole temporalesche in alto (21,6%, centro 0,96%).
5. Foresta dei Sussurri — bosco verde scuro fitto, mare smeraldo; livello: veli diagonali di luce oro-verde + foglie ai bordi (50,0% copertura ma alpha media bassa, centro calmo).
6. Altopiani del Gelo — isole innevate, mare congelato pallido; livello: veli di neve soffiata/tormenta bianco-azzurri (47,4%, alpha media bassa).
7. Valle dei Tuoni — viola-grigio temporalesco, mare ardesia-viola; livello: nuvole viola-grigie + veli di pioggia (24,9%, centro 15,3%).
8. Arcipelago Spezzato — mezzogiorno turchese luminoso, bassifondi menta; livello: nuvola bianca leggera ventre turchese (13,7%, centro 0,27%).
9. Cratere Antico — notte vulcanica quasi nera, magma e vene lava, centro cratere (740,1340); livello: fumo denso scuro + cenere (5,5%).
10. Occhio del Ciclone — squarcio di luce dorata in cielo drammatico; livello: spirale di nuvole grigio-viola bordi dorati (35,5%, centro 20,4% braccia laterali).

### Limiti onesti fase 2
- Mondi 7 e 8: vulcano slittato un po' verso centro-sinistra rispetto a fase 1 (cratere in vista, inquadratura non pixel-identica). Mondo 9 cratere (740,1340), spostamento minimo.
- Dettaglio fascia centrale più alto che in fase 1 in alcuni mondi (1/2 ~19,7/19,2; 10 21,24; 3/4 ~18,4/19,2; 7/8 ~16/17,8) per contrasto saturo di mare/vegetazione: composizione stessa, fondo bottoni più vivo. Mondo 9 calmo (8,93), mondo 5 13,56, mondo 6 16,52.
- Mondo 1 nuvola grande ventre rosa-salmone marcato; mondo 2 lieve alone lilla nel banco all'orizzonte e vegetazione un po' desaturata; mondo 3 mare ancora turchese/vegetazione oliva (più tramonto vulcanico che cenere) e velo cenere con lieve tono rosato; mondo 4 nuvole pesanti coprono gran parte del terzo superiore/fascia logo; mondo 5 mare smeraldo luminoso e foglie un po' grandi/realistiche; mondo 6 base molto pallida basso contrasto, veli tormenta pesanti alto/basso, ghiaccio può leggersi mare pallido; mondo 7 pioggia più verticale che diagonale e a destra; mondo 8 ponti di sabbia deboli (bassifondi/canali, non veri ponti), nuvola principale grande/solida; mondo 9 colonna fumo dritta/stretta, bagliore base pennacchio può leggersi un po' fiamma, riflesso rosso forte in basso a sinistra; mondo 10 base più dorata/luminosa che tempestosa (dramma dal livello), braccia spirale scendono ai lati fino a ~y1400.
- Livelli PNG mondi 5/6/10 pesano ~2,9–3,8 MB (veli diffusi).


## Formato di consegna (16 dic 2026)

Tutte le immagini sono **WebP qualità 92** (scelta dell'utente per peso nel gioco: totale circa 14 MB invece di 56,5 MB lossless; a misura di telefono la differenza è praticamente nulla, alpha dei livelli pulita). I master lossless restano in locale da Muse, non nella repo. Immagini in `.webp.b64` su una riga (decodificare in WebP) + `elenco.txt`. `RICHIESTA.md` di Claude resta nella cartella, non toccata.
