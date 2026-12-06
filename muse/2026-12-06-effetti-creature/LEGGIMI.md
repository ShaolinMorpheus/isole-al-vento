# Effetti delle creature nemiche — Gruppo B (6 dic 2026)

Effetti per lupo, orso e goblin, fatti «come il drago» (consegna `muse/2026-12-02-drago/`): pezzi dipinti con ancore dichiarate, loop con chiusura verificata numericamente. Stile acquerello del gioco, colori naturali caldi, luce da alto-sinistra. **Nessun testo nelle immagini** (le icone sono simboli). Misure di lavoro: effetti su casella 256×192 (casella logica 128×96 a 2×), figure grandi 512×512, sfondo trasparente.

**Formato**: ogni immagine è un **WebP lossless** con accanto il suo `.webp.b64` a riga singola (come chiesto in questa commissione). Verifica fatta: decodificando ogni `.webp.b64` si riottiene il `.webp` byte per byte, e il `.webp` decodificato è **pixel-identico** al master PNG conservato in `lavoro/master/` (51/51). Il foglio `controllo.png` (con `controllo.png.b64`) mostra ogni effetto composto su caselle d'erba e sulle creature approvate. Elenco completo in `elenco.txt`.

## Convenzioni di posa (valgono per tutti i pezzi)

- Gli effetti **da casella** (256×192) si disegnano 1:1 sulla casella, senza spostamenti: la loro tela è la casella.
- Le creature e le pedine stanno in casella con la loro ancora (per le creature: (128, altezza−24) del loro sprite). Dove serve un riferimento «sopra la testa», è dato rispetto a quell'ancora.
- I loop sono segnati come **LOOP**: l'ultimo fotogramma si ricollega al primo senza salti (chiusura verificata sotto). Gli altri sono **una passata**: si giocano una volta e finiscono.

## LUPO — branco e ululato

| File | Misura | Tipo | Posa |
|---|---|---|---|
| `lupo_aura_1..4.webp` | 256×192 | LOOP | sulla casella del lupo, **sotto** il lupo (e sotto tutto): alone rosso caldo che si raccoglie a terra sotto il corpo, pulsa piano. |
| `lupo_ululato_1..6.webp` | 512×512 | una passata | vedi regola sotto: le mezzelune nascono alla bocca e salgono verso l'alto-sinistra. |
| `lupo_icona_passo.webp` | 96×96 | ferma | icona zampa + gallone verso l'alto (+1 passo, senza testo): centro icona sopra il lupo, a ancora + (0, −140). |

**Ululato — misura della bocca e regola di posa.** Sullo sprite approvato `lupo_selvatico_normale.png` (256×230, ancora (128, 206)) la bocca aperta sta a (55, 130), cioè **(−73, −76) dall'ancora**. La tela 512×512 dell'ululato ha il suo punto di riferimento in **(256, 300)**: va posata in modo che quel punto coincida con l'ancora del lupo (in pratica: angolo alto-sinistro della tela = ancora del lupo + (−256, −300)). Con questa posa il centro delle mezzelune cade in (162, 218) della tela, cioè a ancora + (−94, −82): appena davanti alle fauci aperte, da dove le onde salgono e si allargano in 6 fotogrammi e svaniscono. Il lupo dello sprite guarda a **sinistra**: se il gioco specchia lo sprite del lupo, va specchiata anche la tela dell'ululato.

## ORSO — colpo che spinge

| File | Misura | Tipo | Posa |
|---|---|---|---|
| `orso_segnale_1..4.webp` | 256×192 | LOOP | sulla casella **davanti** all'orso (quella verso cui guarda: lo sprite guarda a sinistra), sopra il terreno e sotto le unità: bagliore giallo + bordo tratteggiato da onda d'urto che marcia lentamente, come le caselle segnate dal drago. |
| `orso_impatto_1..6.webp` | 256×192 | una passata | sulla casella colpita, sopra il terreno: scoppio di polvere dipinta e crepe che si allargano dal centro (128, 118); al fotogramma 6 la polvere è quasi tutta posata e restano le crepe. Ai fotogrammi 3–4 la polvere deborda dalla casella di ~30 px per lato: è l'esplosione, va disegnata sopra le caselle vicine ma sotto le icone. |
| `orso_icona_stordito_1..4.webp` | 128×128 | LOOP | sopra l'unità colpita: tre stelline dorate orbitano; il **centro dell'orbita è (64, 58)** e va posato sulla sommità della testa dell'unità (per il guerriero oro: 221 px sopra la sua ancora, cioè la sua altezza 245 meno i 24 dell'ancora). |
| `orso_freccia_est/nord/ovest/sud.webp` | 256×192 | ferma | sulla casella dell'unità colpita, punta nel verso della spinta: le frecce est/ovest coprono la larghezza della casella (~228 px), nord/sud l'altezza (~192 px di lunghezza, ~144 di larghezza). |

## GOBLIN — furto e nube

| File | Misura | Tipo | Posa |
|---|---|---|---|
| `goblin_moneta_1..6.webp` | 512×192 | una passata | striscia orizzontale: la moneta vola **da sinistra (vittima) a destra (goblin)** lungo un arco. Ancore di striscia: punto vittima **(56, 138)**, punto goblin **(456, 138)**. |
| `goblin_scintilla.webp` | 128×128 | ferma | centro (64, 64) sul punto del furto (l'ancora della vittima alzata alla mano, vedi sotto). |
| `goblin_nube_entrata_1..6.webp` | 384×320 | una passata | la nube si raccoglie e cresce fino a coprire la casella. |
| `goblin_nube_loop_1..4.webp` | 384×320 | LOOP | la nube resta e si muove piano; copre del tutto chi sta nella casella (verifica sotto). |
| `goblin_nube_uscita_1..4.webp` | 384×320 | una passata | la nube si alza e si dissolve. |
| `goblin_icona_nascosto.webp` | 96×96 | ferma | occhio sbarrato: centro icona sopra la testa dell'unità nascosta (stessa regola dell'icona stordito). |

**Moneta — regola di posa.** La striscia è disegnata per due unità affiancate con le ancore a **400 px** di distanza: si posano i punti (56, 138) e (456, 138) sulle ancore delle due unità **alzate di 64 px** (altezza della mano): angolo alto-sinistro della striscia = ancora della vittima + (−56, −202). La moneta parte dalla vittima al fotogramma 1, culmina a +80 px a metà strada e arriva al goblin al fotogramma 6, ruotando su sé stessa (si vede di taglio ai fotogrammi 2 e 4), con una scia di scintille. Se il goblin sta a **sinistra** della vittima, la striscia va specchiata in orizzontale. Se le unità sono più vicine o lontane di 400 px, centrare la striscia sul punto medio delle due ancore alzate: l'arco si legge comunque.

**Nube — ancora e copertura.** La tela 384×320 è più grande della casella perché la nube deborda e si alza sopra. La sua ancora è **(192, 252)**: va posata in modo che coincida con l'ancora dell'unità che sta nella casella (i piedi): angolo alto-sinistro della tela = ancora dell'unità + (−192, −252). Verifica di copertura fatta sul loop: con un guerriero oro in piedi a quell'ancora, **il 100% dei pixel della pedina sta sotto alpha della nube ≥ 200** (media sul rettangolo della pedina 254/255): nel loop la pedina è invisibile, come nel pannello del foglio di controllo con l'icona «nascosto». La nube copre visivamente anche un pezzo delle caselle vicine: l'ordine di disegno rispetto alle unità vicine lo decide il gioco (consigliato: sopra il terreno e sopra l'unità nascosta, sotto le unità delle caselle vicine).

## Chiusure dei loop (verificate numericamente)

I loop sono costruiti come funzioni periodiche della fase (pulsazioni sinusoidali, tratti che marciano di esattamente un periodo per giro, orbite che avanzano di 2π, strati della nube che si spostano in controfase e tornano a zero): il fotogramma che seguirebbe l'ultimo è stato rigenerato e confrontato col primo.

| Loop | Fotogramma 5 rigenerato − fotogramma 1 |
|---|---|
| `lupo_aura` | diff max **0**, media 0,0 |
| `orso_segnale` | diff max **0**, media 0,0 |
| `orso_icona_stordito` | diff max **0**, media 0,0 |
| `goblin_nube_loop` | diff max **0**, media 0,0 |

## Come sono fatti (metodo dichiarato)

- **Master dipinti generati** per i due pezzi «di materia»: la **polvere** dell'impatto e il **fumo** della nube sono tavole acquerello generate su fondo magenta e ritagliate con chiave cromatica + despill (i master ritagliati sono `lavoro/master_polvere_key.png` e `lavoro/master_fumo_key.png`). La polvere è animata per scala/alfa sul centro d'impatto; la nube è composta da **due strati specchiati** dello stesso master che nel loop si spostano in controfase (±4 px) — il movimento è l'interferenza dei due strati — e in entrata/uscita viene scalata e dissolta attorno alla sua ancora.
- **Costruiti a programma con grana dipinta**: aura (alone frattale che pulsa), segnale (bagliore + tratteggio che marcia), crepe dell'impatto (polilinee frastagliate che si rivelano in sequenza, con cratere scuro al centro), icone (zampa+gallone, stelline orbitanti, occhio sbarrato), moneta (disco d'oro con stella incisa, rotazione simulata per schiacciamento) e frecce (una sagoma sola, ruotata/specchiata per i quattro versi; nord/sud scalate all'altezza della casella). Script riproducibili in `lavoro/` (`build_lupo.py`, `build_orso.py`, `build_goblin.py`, `build_controllo.py`, `verifica.py`).

## Sequenza d'uso consigliata

- **Lupo**: quando il branco è attivo, `lupo_aura` in loop sotto ogni lupo vicino a un compagno; all'ululato, `lupo_ululato` in una passata sopra il lupo che ulula e `lupo_icona_passo` sopra i lupi che guadagnano il passo.
- **Orso**: prima del colpo, `orso_segnale` in loop sulla casella davanti; al colpo, `orso_impatto` in una passata sulla casella colpita + la `orso_freccia_*` del verso di spinta; sull'unità colpita, `orso_icona_stordito` in loop finché dura lo stordimento.
- **Goblin**: al furto, `goblin_scintilla` sul punto di furto e `goblin_moneta` in una passata verso il goblin; per la nube: `goblin_nube_entrata` → `goblin_nube_loop` finché dura → `goblin_nube_uscita`, con `goblin_icona_nascosto` sopra le unità dentro la nube.

## Limiti onesti

- Aura, segnale, stelline, crepe, moneta, frecce e icone sono costruiti a programma (con grana e bordi irregolari): si leggono puliti e coerenti, ma sono un gradino più «puliti» dei due master generati (polvere e fumo), che hanno la pennellata piena delle creature.
- Le mezzelune dell'ululato sono archi stilizzati morbidi, non lavaggi d'acquerello: a misura di gioco si leggono bene come onde sonore; a forte ingrandimento sono volutamente semplici.
- Sul master della polvere, nonostante due passaggi di despill, sulle sfilacciature più alte può restare un filo di alone rosato visibile solo a forte ingrandimento.
- Il movimento del loop della nube è un ribollire lento e discreto (gli strati si spostano di pochi pixel): la sagoma resta quasi ferma, come conviene a una nube che «sta» sulla casella; chi volesse un ribollire forte deve ridisegnare i fotogrammi, non è un parametro.
- Le frecce nord/sud sono lo stesso disegno di est/ovest ruotato e scalato all'altezza della casella: sono ~25% più piccole in area delle orizzontali (la casella è 256×192, non quadrata).
- La striscia della moneta è tarata su ancore a 400 px: con unità molto più vicine la moneta «arriva» oltre il goblin se la striscia non viene centrata come detto sopra.

STATO: pronto
