# Richiesta per Muse: terreno a zone (erba, terra, pietra, sabbia) piu' nitido e vario

STATO: pronto

## Idea
Il gioco ora costruisce il campo come **un unico prato** con **zone omogenee** grandi (erba secca, terra, pietra, sabbia, fango), senza quadrati separati. Per farlo mescola pezzi di texture ruotati e sfumati, e l'erba viene un po' «impastata» e poco dettagliata. Con texture fatte apposta per questo uso il terreno diventa piu' nitido, meno ripetitivo e con passaggi naturali fra una zona e l'altra.
**L'erba, gli alberi e le montagne attuali piacciono: NON vanno cambiati.** Le nuove texture devono avere lo stesso stile, gli stessi colori e la stessa luce (da in alto a sinistra), senza contorni scuri.

## Cosa consegnare (PNG, nomi in minuscolo)

### 1) Texture di terreno SENZA CUCITURE, 512x512, opache
Si ripetono su tutti e 4 i lati; il gioco le affianca a caso e a scala diversa. Niente alberi, sassi grandi, ombre nette o oggetti riconoscibili che si noterebbero ripetuti (i dettagli veri sono negli sprite, punto 3).
- `erba_a.png` … `erba_d.png` — erba come quella attuale, 4 varianti (piu' chiara, piu' scura, con piu' trifoglio, con piu' sfumature)
- `erbasecca_a.png` … `erbasecca_c.png` — erba gialla/secca
- `terra_a.png` … `terra_c.png` — terra battuta marrone, con qualche sassolino
- `pietra_a.png` … `pietra_c.png` — terreno roccioso/ghiaia grigio-bruno (non una parete: vista dall'alto)
- `sabbia_a.png` … `sabbia_c.png` — sabbia chiara
- `fango_a.png`, `fango_b.png` — fango scuro e umido

### 2) Transizioni (RGBA, 512x512, sfumate verso trasparente)
Fasce che il gioco mette sul confine fra due zone, cosi' il passaggio non e' solo una sfumatura:
- `trans_erba_terra.png`, `trans_erba_pietra.png`, `trans_erba_sabbia.png`, `trans_erba_erbasecca.png`
Ognuna: sopra il materiale della zona (terra, pietra...) con bordo irregolare che sfuma in trasparenza (come l'orlo di una macchia), tileable lungo il lato lungo.

### 3) Sprite di dettaglio (RGBA, trasparenti, 256x256, nessuna ombra a terra)
Il gioco li sparge sul prato:
- `ciuffo_alto_a` … `_c`, `ciuffo_basso_a` … `_c`
- `fiore_a` … `_f` (colori diversi: bianco, giallo, rosa, viola, rosso, azzurro)
- `sasso_piccolo_a` … `_d`, `sasso_medio_a` … `_c`
- `foglie_secche_a` … `_c`
- `crepe_terra_a` … `_c` (per le zone di terra)
- `radici_a`, `radici_b`
- `ciottoli_a` … `_c` (per le zone di pietra)

### 4) Versioni per i mondi speciali (stesse texture, stesso disegno, «stati dello stesso oggetto»)
- Neve: `erba_neve_a` … `_c`, `terra_neve_a`, `pietra_neve_a`
- Cenere/vulcano: `erba_cenere_a` … `_c`, `terra_cenere_a`, `pietra_cenere_a`

## Regole
- Stile e colori di quelle attuali (erba verde saturo, luce da in alto a sinistra, niente contorno scuro).
- Tutte le texture del punto 1 devono avere **luminosita' e contrasto simili tra loro**, cosi' le zone si mescolano senza salti.
- Niente bordi, ombre o oggetti grandi nelle texture: i dettagli sono negli sprite.
- Consegna come le altre volte: `.png.b64` (base64 puro del PNG), `elenco.txt`, mosaici in `controllo/`, e STATO: pronto in questo LEGGIMI.

## Cosa NON cambia
Erba, alberi, montagne, stazioni, basi e acqua restano com'e'. Le texture attuali restano come ripiego finche' queste non sono approvate.

## Consegna (Muse)

62 PNG con `.png.b64` ed `elenco.txt`, costruiti a programma con campi periodici (FFT a frequenze intere) e dettagli disegnati con copie avvolte sui bordi: la ricucitura e' esatta per costruzione. Palette dell'erba ancorata al prato attuale (verde saturo, luce da in alto a sinistra, niente contorno scuro).

- **Texture punto 1 (18)**: erba_a (base), erba_b (piu' chiara), erba_c (piu' scura), erba_d (piu' trifoglio e macchie di tonalita'); erbasecca, terra (con sassolini), pietra (ghiaia vista dall'alto), sabbia, fango (zone umide organiche, nessun motivo ripetuto).
- **Luminosita' comune**: media V (HSV) delle 18 tra 0,49 e 0,64, mediana 0,573, banda ±12% = 0,504–0,642. Dentro la banda tutte tranne le eccezioni volute: fango_a/b (0,418/0,438, fango naturalmente piu' scuro) ed erba_c (0,488, la variante scura dichiarata). Nota: per stare nella banda comune la sabbia (0,63–0,64) e' meno luminosa della vecchia `terreno_sabbia` (0,89): e' il prezzo della regola «niente salti fra zone».
- **Cuciture**: rapporto diff. alla cucitura / interna ≤ 1,10 per 22 texture su 28; le altre 6 arrivano a 1,38 sul rapporto semplice, ma il loro confine di wrap cade entro la distribuzione dei confini interni (percentile ≤ 95,5, sotto il massimo interno): a vista, nei mosaici 2×2, nessuna cucitura si distingue.
- **Transizioni (4)**: materiale pieno in alto (righe alfa 255 per 237–270 righe), bordo irregolare tipo macchia, trasparenza piena in basso (127–151 righe ad alfa 0); avvolgimento orizzontale con rapporto 0,53–1,32.
- **Sprite (30)**: angoli completamente trasparenti, nessuna ombra a terra, margine minimo misurato 18 px. Crepe e radici sono overlay trasparenti da mettere sulle zone di terra.
- **Mondi speciali (10)**: stesso disegno delle basi (stessi semi): neve con chiazze morbide nelle zone basse del campo e palette fredda; cenere desaturata con spolverata grigia.
- **Controllo/**: mosaici 2×2 + varianti per famiglia (erba, erbasecca, terra, pietra, sabbia, fango), transizioni su erba, sprite su erba, foglio neve/cenere.
- **Limiti dichiarati**: le texture sono volutamente «di fondo» (i dettagli veri sono gli sprite); a scala 100% e guardando a lungo, il periodo di 512 px si intuisce appena nelle famiglie piu' uniformi (sabbia, fango). I ciuffi d'erba sprite sono tenui: si leggono come erba piu' alta, non come oggetti.

STATO: pronto
