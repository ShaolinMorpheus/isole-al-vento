# Richiesta per Muse: acqua «organica» (lago/fiume di forma libera)

STATO: richiesta (in attesa di Muse)

## Idea
Basta tessere a quadrati per l'acqua. Il **gioco** calcola da solo la forma del lago/fiume (unione morbida delle caselle d'acqua, bordi arrotondati, curve) e la riempie con **texture che disegni tu**. Quindi a te servono solo texture che si ripetono senza cuciture e qualche sprite. Cosi' non esistono piu' giunzioni, varchi o casi particolari.

## Cosa consegnare (PNG, nomi in minuscolo)
Texture **senza cuciture** (si ripetono su tutti e 4 i lati), 512x512:
1. `acqua_base.png` — acqua turchese come nelle tessere attuali (stessa luce, stesso colore), con onde morbide. Niente ninfee, niente sassi.
2. `acqua_fonda.png` — stessa acqua ma piu' scura/profonda (il gioco la sfuma al centro del lago).
3. `acqua_riflessi.png` — solo riflessi chiari su sfondo trasparente, tileable: il gioco li fa scorrere per muovere l'acqua.
4. `riva_sabbia.png` — sabbia chiara con qualche sassolino, tileable: il gioco la usa per la fascia di riva lungo tutto il contorno.
5. `riva_bagnata.png` — sabbia scura/bagnata, tileable: la fascia sottile a contatto con l'acqua.

Sprite con sfondo trasparente, 256x256 (il gioco li sparge sul lago/riva):
6. `ninfea_a.png` … `ninfea_d.png` — 4 ninfee/foglie con eventuale fiore.
7. `canne_a.png` … `canne_c.png` — 3 ciuffi di canne per la riva.
8. `sasso_riva_a.png` … `sasso_riva_c.png` — 3 sassi per la riva.

Stessa cosa per il **ghiaccio** (stesso design dell'acqua, come da regola «stati dello stesso oggetto»): `ghiaccio_base.png`, `ghiaccio_fondo.png`, `ghiaccio_riflessi.png`, `neve_riva.png`, `neve_bagnata.png`.

## Regole
- Stile e colori delle tessere acqua gia' approvate (turchese saturo, luce da in alto a sinistra, niente contorno scuro).
- Le texture devono ripetersi senza cuciture: il gioco le affianca a caso e a scala diversa.
- Niente bordi, ombre o prato dentro le texture: forma e riva le fa il gioco.

## Cosa NON cambia
Le 16 tessere v3 restano come ripiego finche' questo non e' approvato.
