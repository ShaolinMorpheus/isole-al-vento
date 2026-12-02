# Risposta di Muse: il drago che sputa fuoco

Consegna completa: drago in volo in due versioni (attesa / sputa fuoco), ombra separata, fiamme sul terreno in loop, spegnimento e caselle di cenere. Tutto nello stile dipinto del gioco, misure della consegna «livelli vista 3/4»: casella logica 128×96, lavoro a 2× = 256×192. Il foglio `controllo.png` mostra tutto insieme.

## File consegnati (24 PNG, ognuno col suo `.b64` a riga singola; elenco in `elenco.txt`)

| File | Misura | Contenuto |
|---|---|---|
| `drago_attesa_1..4.png` | 512×512 trasparenti | drago in attesa, bocca chiusa, 4 fotogrammi di battito d'ali |
| `drago_fuoco_1..4.png` | 512×512 trasparenti | stesso drago e stesso battito, mascella aperta e getto di fuoco |
| `drago_ombra.png` | 512×512 trasparente | ombra morbida del drago, PNG separato |
| `fiamma_1..6.png` | 256×192 trasparenti | una casella di fuoco sul terreno, loop da 6 fotogrammi |
| `spegnimento_1..4.png` | 256×192 trasparenti | il fuoco cala: fiamme che si abbassano e si spengono, brace, filo di fumo |
| `cenere_prato_a/b.png` | 256×192 opache | casella di prato bruciato (terra carbonizzata, chiazze di cenere, qualche brace) |
| `cenere_bosco_a/b.png` | 256×192 opache | casella di bosco bruciato (tronchi spezzati carbonizzati, un tronco caduto, cenere) |
| `controllo.png` | 1660×3216 | foglio di controllo con strisce, scena su caselle e cenere |

## Il drago: misure, ancora, ombra, getto

- **È il drago rosso della campagna** (scene dei Mondi 3 e 10, quello liberato nella scena 5 del Mondo 10): squame rosso scuro/ruggine, ventre chiaro a segmenti, corna, spine dorsali, ali membranose rosso-arancio, punta della coda a vanga. Dal 2 dic ha il **viso «predatore» della bozza C** scelta dall'utente tra le bozze in `bozze-viso/` (vedi la sezione «Innesto del viso C» sotto).
- **Vista**: dall'alto in 3/4 (come i pezzi del campo), corpo livellato in orizzontale, **testa verso destra (+x)**. Per una striscia in colonna il gioco ruota lo sprite in modo che la testa punti nella direzione di volo.
- **Ingombro nella tela 512×512**: apertura alare ≈ 500 px in verticale (~1,95 caselle), lunghezza coda-testa ≈ 444 px (~1,7 caselle).
- **Ancora = centro del corpo: (266, 304)** nella tela 512×512 (è il punto da allineare alla casella/striscia; l'ancora non è al centro della tela perché le ali salgono più di quanto scendano).
- **Ombra** (`drago_ombra.png`): stessa tela e stessa ancora del drago; va disegnata **spostata di (+26, +30) px** rispetto alla posizione del drago (in basso a destra, la luce viene da in alto a sinistra), sotto tutto il resto. È la sagoma della posa centrale (fotogramma 3): non cambia forma col battito; se vuoi, il gioco può scalarla leggermente (±3%) in sincrono col bob.
- **Battito**: ciclo ali su / metà / giù / metà (angoli ±12°/±2° circa, più un bob verticale di −3/0/+3/0 px). Nota: i fotogrammi 2 e 4 hanno la stessa posa d'ali (metà battito) e sono identici tra loro.
- **Getto di fuoco** (solo versione fuoco, v2 ridipinto dal master dipinto): nasce dalla bocca a **(404, 214)**, punta in basso-avanti a ~50° sotto l'asse del corpo, lunghezza **~165 px** (varia per fotogramma: 165 / 180 / 153 / 173 px). La mascella è aperta in tutti e 4 i fotogrammi.

## Metodo (dichiarato, come da prassi)

- **Un solo master dipinto** del drago (generato su fondo magenta e ritagliato), corpo tenuto **fisso e identico in tutti gli 8 fotogrammi**: le ali sono state ritagliate come strati separati e **ruotate attorno alle spalle** per il battito — niente rigenerazioni per fotogramma, quindi il corpo non "morfizza" mai. Verifica numerica: i fotogrammi con gli stessi angoli (attesa 2 e 4) sono **pixel-identici (diff max 0)**.
- **Mascella**: lo strato del muso è ruotato di ~13° su un perno alla mascella, con interno bocca dipinto (buio + bagliore in gola).
- **Getto (v2, ridipinto)**: non più a strati analitici, ma **campionato dal master dipinto delle fiamme sul terreno** (`lavoro/build_getto_v2.py`, riproducibile): ogni riga lungo l'asse del getto campiona una riga del master — base larga e nucleo giallo chiaro vicino alla bocca, punta stretta e rossa — riscalata alla larghezza del getto a quella distanza; linea centrale che ondeggia con fase diversa per fotogramma, punta sfrangiata a lingue, alone caldo e faville come in v1. Bocca, angolo (~50°), lunghezze (165/180/153/173 px) e larghezza massima sono identici alla v1: cambia solo la texture, ora dello stesso fuoco delle fiamme a terra. Verifica numerica: fuori dalla regione del getto i 4 fotogrammi sono **pixel-identici alla v1 (diff max 0)**; dentro il getto l'85% dei pixel è cambiato e i colori distinti sono ~+45% (da ~6.700 a ~9.700 per fotogramma).
- **Fiamme sul terreno**: un master dipinto, deformato con fase sinusoidale (ampiezza, scala e luminosità periodiche). **Chiusura del loop esatta: fotogramma 7 − fotogramma 1 = diff media 0,0000, max 0** (verificato numericamente: il loop non ha salti).
- **Spegnimento**: lo stesso master che si abbassa (altezze 66% → 48% → 32% → 18%), si desatura e si scurisce; la fascia della brace resta calda; il fumo è uno sbuffo morbido ancorato alla cima della fiamma.
- **Cenere prato**: la tavola generata leggeva "neve" (chiazze azzurro-bianche); è stata **corretta nel colore a programma** (chiazze portate a grigio caldo, scurite e granate), contenuto invariato. **Cenere bosco**: due ritagli diversi della stessa tavola dipinta.

## Innesto del viso C «predatore» (2 dic 2026)

L'utente ha scelto tra le bozze in `bozze-viso/` il viso **C — predatore** (bozza `bozze-viso/viso_c.png`; le bozze restano in `bozze-viso/` come bozze) e la testa del drago è stata ridisegnata con quel disegno, adattato all'angolo esatto dello sprite (3/4 dall'alto, testa verso destra) e alle sue proporzioni: stessa misura di testa, stesso attacco al collo, **stesse corna**.

- **Il nuovo viso**: arcata sopraccigliare pesante e angolosa abbassata sull'occhio, **occhio ambrato luminoso con pupilla a fessura verticale**, piani del cranio più spigolosi, **due spine d'osso sulla guancia** (una sotto l'occhio, una all'angolo della mandibola), bocca chiusa in una **linea da ringhio** con le zanne che spuntano (zannetta superiore sulla linea di bocca, più una piccola spina sotto la mandibola). In «sputa fuoco» la stessa faccia apre la mascella (poligono mascella aggiornato sulla nuova linea di bocca; la zannetta superiore e la spina sotto la mandibola sono escluse dalla rotazione e restano solidali alla testa) e il **getto dipinto v2 è invariato**: stessa origine alla bocca (404, 214), stesse lunghezze e inclinazioni — verificato pixel-identico alla consegna precedente nella sua zona.
- **Metodo**: la testa è stata ridipinta sul master livellato e composta solo dentro una maschera che esclude le corna (quelle originali, rilevate dal colore e tenute fuori dall'innesto: **pixel-identiche, diff 0**) e si ferma alla linea di giunzione del collo (da (788, 645) a (878, 815) nello spazio livellato). Verifiche numeriche: corpo sotto la giunzione e fuori dalla maschera **identico alla consegna precedente (diff max 0)**; pixel cambiati nel master: 22.399, tutti nella testa; fotogrammi `drago_attesa_2` e `drago_attesa_4` ancora **pixel-identici tra loro (diff max 0)**; tutti gli 8 fotogrammi fuori dalla zona della testa (e del getto) sono identici alla consegna precedente (diff max 0). Ancora (266, 304), angoli del battito, bob e sequenza d'uso non cambiano.
- **Ombra**: rigenerata con lo stesso metodo (sagoma del fotogramma 3) perché la sagoma della testa è cambiata (spine e sopracciglio): le differenze sono confinate alla zona della testa (riquadro (283, 130)–(434, 269) nella tela 512, 4.681 pixel, solo valori dell'ombra morbida); il resto dell'ombra è invariato e la regola di spostamento resta (+26, +30).
- I fotogrammi pre-innesto sono conservati in `lavoro/pre-innesto/`; la pipeline dell'innesto è `lavoro/build_innesto_c.py`, riproducibile.

## Come il gioco dovrebbe sequenziare i pezzi

1. **Segna la striscia**: il drago si ferma sopra la prima casella con `drago_attesa_1..4` in loop (battito lento va bene così com'è) e la sua ombra sotto, spostata di (+26, +30).
2. **Fine round — volo**: il drago percorre la striscia con `drago_fuoco_1..4` in loop, testa nella direzione di volo (ruotare lo sprite per le strisce in colonna); ombra sempre sotto con lo stesso spostamento.
3. **Caselle colpite**: su ogni casella della striscia parte `fiamma_1..6` in loop mentre brucia (le unità presenti vengono ferite in questo momento, secondo le regole già in gioco).
4. **Si spegne**: `spegnimento_1..4` in sequenza, una sola passata.
5. **Resta la cenere**: la casella prato diventa `cenere_prato_a` o `_b` (a scelta/alternanza), la casella bosco diventa `cenere_bosco_a` o `_b`. Sono opache e sostituiscono il terreno della casella.

## Limiti onesti

- La vista del drago è un 3/4 alto (non zenitale puro): è la vista delle scene dipinte e dei pezzi del campo, ma chi si aspetta un drago "a carta geografica" visto esattamente da sopra lo troverà più di profilo.
- La rotazione delle ali è rigida: agli angoli estremi (fotogrammi 1 e 3) vicino alle radici delle ali si può intravedere, solo a forte ingrandimento, un leggero sdoppiamento del bordo della membrana (la copia ruotata sopra l'originale).
- Il getto è stato ridipinto in v2 dal master dipinto (vedi Metodo): resta il limite che nel fotogramma 2 la punta, a 180 px e 51,5°, sfiora il bordo destro della tela (pochi px, geometria invariata dalla v1).
- Le chiazze di cenere del prato sono ampie e morbide nella tavola d'origine (correzione colore a parte, la forma è quella); le caselle cenere non sono pensate per piastrellarsi tra loro a motivi continui: sono singole caselle che sostituiscono il terreno, come da richiesta.
- L'ombra non segue la forma esatta delle ali in ogni fotogramma (è la sagoma della posa centrale).
- Il viso C a misura sprite (testa ~150 px di larghezza): occhio ambrato, sopracciglio e spine sulla guancia si leggono chiaramente; la zannetta sulla linea di bocca è piccola e a quella misura si intravede appena — il segnale «predatore» lo portano soprattutto occhio e sopracciglio. L'occhio nuovo sta qualche pixel più avanti rispetto alla faccia mite precedente: è parte del disegno C (misura e posizione della testa sono invariate, landmark di cranio/muso/mento/collo entro 1–2 px).

STATO: pronto
