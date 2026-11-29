# Acqua «organica» — consegna v1 (Muse)

Risposta alla richiesta in `muse/2026-11-29-acqua-organica/LEGGIMI.md`: texture
senza cuciture e sprite di riva per il lago/fiume a forma libera calcolato dal
gioco. Niente geometria, niente bordi, ombre o prato dentro le texture: forma e
contorno li fa il gioco. Palette campionata dalle tessere v3 approvate (acqua
media ≈ RGB 44, 158, 186; ghiaccio medio ≈ RGB 202, 224, 239), luce da in alto
a sinistra, niente contorno scuro.

## Texture 512×512 (opache, tranne i riflessi)

- `acqua_base.png` — acqua turchese con onde morbide; niente ninfee, niente sassi.
- `acqua_fonda.png` — la stessa acqua e le stesse onde, piu' scura: il gioco la
  sfuma verso il centro del lago.
- `acqua_riflessi.png` — solo riflessi chiari su trasparente (RGBA): tratti
  allungati e scintille sparse, da far scorrere sopra l'acqua.
- `riva_sabbia.png` — sabbia chiara con grana e pochi sassolini piccoli.
- `riva_bagnata.png` — la stessa sabbia in versione scura/bagnata, per la fascia
  sottile a contatto con l'acqua.
- `ghiaccio_base.png` — superficie di ghiaccio chiara, crepe corte e sottili.
- `ghiaccio_fondo.png` — lo stesso ghiaccio, piu' freddo e profondo.
- `ghiaccio_riflessi.png` — riflessi e scintille su trasparente (RGBA), versione ghiaccio.
- `neve_riva.png` — neve di riva chiara con scintille.
- `neve_bagnata.png` — neve bagnata/fanghiglia piu' scura e azzurrina, per il contatto con l'acqua.

## Sprite 256×256 (trasparenti)

- `ninfea_a.png` … `ninfea_d.png` — 4 ninfee: a) foglia singola con fiore rosa;
  b) due foglie con fiore bianco; c) foglia allungata senza fiore; d) gruppo di tre foglie.
- `canne_a.png` … `canne_c.png` — 3 ciuffi di canne: a) alti con due tife;
  b) arcuati con spighe chiare; c) misti con una tifa e foglie larghe.
- `sasso_riva_a.png` … `sasso_riva_c.png` — 3 sassi di riva: a) singolo ampio;
  b) coppia grande+piccolo; c) singolo con macchia di muschio sulla pietra.

Nessuna ombra al suolo sotto canne e sassi: solo l'ombreggiatura propria
dell'oggetto. Margine libero minimo intorno agli sprite: 26 px.

## Metodo

Texture costruite a programma con campi periodici isotropi via FFT (spettro
filtrato radialmente: periodicita' esatta e nessun motivo direzionale) e
dettagli — onde, crepe, sassolini, scintille — disegnati con copie traslate di
±512/±1024, cosi' ogni elemento che esce da un lato rientra dall'altro.
`acqua_fonda` e `ghiaccio_fondo` sono la stessa immagine di base con una
correzione colore, quindi il disegno delle onde/crepe e' identico alla base.
Sprite disegnati a 4× (1024) e ridotti a 256 con pulizia dei residui RGB nelle
zone trasparenti. Script in `lavoro/` (`build_acqua_organica.py`,
`verify_acqua_organica.py`, `report_verifica.json`).

## Verifiche (numeri in `lavoro/report_verifica.json`)

Test cucitura: differenza media tra pixel adiacenti attraverso la cucitura
(tile affiancata 2×2) contro la stessa misura dentro la texture. Rapporto
vicino a 1 = la cucitura e' indistinguibile da un qualsiasi punto interno.

| texture | cucitura media | interna media | rapporto |
|---|---|---|---|
| acqua_base | 0,70 | 0,84 | 0,84 |
| acqua_fonda | 0,40 | 0,47 | 0,85 |
| riva_sabbia | 0,97 | 0,94 | 1,04 |
| riva_bagnata | 0,62 | 0,59 | 1,05 |
| ghiaccio_base | 0,20 | 0,21 | 0,92 |
| ghiaccio_fondo | 0,12 | 0,13 | 0,94 |
| neve_riva | 0,49 | 0,51 | 0,95 |
| neve_bagnata | 0,34 | 0,37 | 0,90 |
| acqua_riflessi (con alfa) | 0,68 | 7,19 | 0,09 |
| ghiaccio_riflessi (con alfa) | 0,51 | 4,05 | 0,13 |

Per i riflessi il massimo puntuale (255) compare sia alla cucitura sia
all'interno: e' il bordo netto delle scintille, non un difetto di cucitura.
Copertura alfa dei riflessi: acqua 18,9% dei pixel con alfa medio 5,6/255
(tratti tenui); ghiaccio 6,1% con alfa medio 1,6/255.

Prova di ripetizione (`controllo/`): `acqua_base` affiancata 3×3 a scala 100% e
50% — nessuna croce o griglia alle cuciture; `riva_sabbia` 2×2 — idem;
`riflessi_su_acqua.png` — i riflessi sopra l'acqua si leggono come luce
sull'acqua; `sprite_contatto.png` — ninfee sull'acqua e canne/sassi sulla
sabbia stanno in posa naturale.

Valori medi (V in HSV): acqua_base 185,8 → acqua_fonda 134,9 (−27,4%, stessa
onda); ghiaccio_base 238,5 → ghiaccio_fondo 204,7 (−14,2%, piu' freddo).

Sprite: angoli completamente trasparenti (alfa max 0 nei 12 px d'angolo) in
tutti e 10; residui magenta 0 px in tutti e 10. Round-trip .b64 byte-identico
per i 20 file e per i fogli di controllo.

## Limiti dichiarati

- Una texture che si ripete ha comunque un periodo di 512 px: a scala 100% e
  guardando a lungo si ritrovano gli stessi gruppi di onde (nel 3×3 si nota
  qualche gruppo di tratti che ritorna). Sono tenuti tenui e senza un motivo
  singolo riconoscibile; offset casuali e scale diverse, come da specifica,
  li spezzano.
- Le onde hanno una direzione prevalente orizzontale, come nelle tessere
  approvate: e' il linguaggio dell'acqua del gioco, tenuto morbido.
- `riva_bagnata` e' volutamente piu' scura e piatta della sabbia asciutta:
  in fascia sottile si legge come sabbia inzuppata, non come fango spesso.

STATO: pronto
