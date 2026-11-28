# Creature selvatiche — Gruppo creature (28 nov 2026)

6 creature selvatiche nello stesso stile delle pedine del Gruppo 10 (personaggi v2/v3): illustrazione fantasy dipinta, contorni morbidi, luce da sinistra-alto, vista 3/4 dall'alto, colori saturi. Per ogni creatura 4 file: `selvatico` (nemico del campo, nessun colore di squadra), `oro` (la stessa creatura addomesticata, con un elemento dorato ben visibile), ognuna in versione `normale` e `stanca`.

## File e misure

Tutti i PNG sono trasparenti, larghezza 256 px, ancora a (128, altezza−24): zampe/piedi centrati a x=128 e appoggiati a 24 px dal bordo basso. Nessuna ombra e nessun anello a terra nei file.

| Creatura | Altezza tela | Elemento oro (versione addomesticata) |
|---|---|---|
| orso | 256×290 | collare dorato largo con medaglione rotondo |
| lupo | 256×230 | collare dorato |
| goblin | 256×220 | finiture dorate sulla tunica + cintura dorata con fibbia |
| drago | 256×330 | fascia/collare dorato al collo + anelli dorati alla base delle corna |
| troll | 256×320 | bracciale dorato sul braccio della mazza + fibbia dorata alla cintura |
| golem | 256×300 | fasce dorate a entrambi i polsi |

Nomi file: `<nome>_selvatico_normale.png`, `<nome>_selvatico_stanca.png`, `<nome>_oro_normale.png`, `<nome>_oro_stanca.png`. Ogni PNG ha il suo `.b64` a riga singola. In `controllo/contatto.png` ci sono le 12 normali accanto al guerriero oro (245 px), tutte sulla stessa baseline, per il confronto delle proporzioni.

## Come sono fatte

- Le versioni `selvatico` sono generate dal riferimento di stile del guerriero oro; le versioni `oro` sono generazioni separate che usano il proprio master selvatico come riferimento (l'elemento dorato nasce nel disegno, non è dipinto sopra dopo).
- Ritagliate da fondo magenta #FF00FF con chiave cromatica + despill; il magenta residuo nei file finali è 0 px (verificato anche nei "buchi" interni: tra le zampe, dentro la coda del drago, tra braccio e corpo del troll e del golem).
- Le creature lunghe/larghe (orso, lupo, drago, golem) sono scalate sulla larghezza massima utile (244 px, margine 6 px per lato): la loro altezza disegnata è quindi minore dell'altezza della tela, che resta quella di specifica. Goblin e troll sono scalati in altezza (margine alto 8 px).
- `stanca` (metodo delle pedine v2): saturazione ×0,55, valore ×0,92, schiacciamento verticale 3% ancorato ai piedi, più un leggero inchino della testa (warp morbido sulla zona alta) per orso, lupo, goblin, drago e troll. Per il golem: solo colore e schiacciamento, nessun inchino (testa non distinta dal corpo).

## Verifiche

- Misure esatte 256×altezza di specifica su tutti i 24 file; alpha 0 ai 4 angoli di ogni file; residui magenta 0 px; round-trip `.b64` byte-identico per i 24 PNG e per il foglio di contatto.
- Foglio di contatto guardato a vista: stile coerente col guerriero, goblin chiaramente il più piccolo, drago il più alto, orso il più massiccio tra le bestie; elementi oro visibili su tutte le versioni addomesticate; le stanche si leggono più spente delle normali.

## Note oneste

- Il lupo tende al grigio-bluastro (è nato così nella generazione): si legge comunque come lupo grigio, ma è il pezzo cromaticamente più freddo del set.
- Le finiture dorate sulla tunica del goblin sono discrete; l'elemento che si legge subito è la cintura dorata.
- Il troll oro tiene la mazza dal lato opposto rispetto al selvatico (deriva di posa della generazione separata): è la stessa creatura, ma la posa non è identica.
- Il golem ha una resa leggermente più "lucida" degli altri, pur restando nello stile dipinto del set.

STATO: pronto
