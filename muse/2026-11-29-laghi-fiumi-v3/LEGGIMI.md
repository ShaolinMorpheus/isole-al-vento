# Laghi e fiumi — v3 (correzione dei «punti senza bordi»)

## Cosa corregge questa v3

Nella v2 il riempimento d'angolo portava l'acqua **a filo del vertice**
della tessera: dove un angolo riempito guardava l'angolo d'erba di una
tessera vicina (per esempio una tessera di bordo lago sopra la testa di
un fiume), l'acqua toccava l'erba **senza bordo di sabbia**.

In v3 il riempimento resta, ma tiene un **orlo di sabbia lungo entrambi
i lati all'angolo riempito**: il disco di riempimento è tagliato dalla
retta diagonale a 13 px (a 256) dal vertice, quindi:

- l'acqua si ferma a **12–13 px dal vertice** lungo ciascun lato
  (misurato sulle maschere finali, entrambi i set);
- al vertice resta un **piccolo triangolo di sabbia** (cateti ~13 px,
  ipotenusa ~18 px, tono di riva bagnata sul lato acqua);
- la fascia di sabbia corre continua lungo **tutto** il contorno
  dell'acqua dentro la tessera, anche lungo il taglio dell'orlo.

Cambiano solo le tessere con angoli riempiti: m03, m06, m09, m12
(1 orlo) e m07, m11, m13, m14 (2 orli). **m00, le teste (m01, m02, m04,
m08), i dritti (m05, m10) e m15 sono byte-identici alla v2** (verificato:
maschere identiche e file PNG identici byte per byte, in entrambi i
set). Texture, stile, nomi e distanze di sicurezza dei dettagli sono
quelli della v2.

## Regola dei profili bordo v3 (dichiarata)

Su un lato che continua, il profilo d'acqua sul bordo è:

- **segmento centrato px 77..179**, come in v1/v2;
- più, all'estremità il cui angolo è riempito, il **segmento d'angolo
  accorciato dall'orlo**: px **12..76** (estremità Ovest/Nord) e/o px
  **180..243** (estremità Est/Sud). Il vertice stesso (px 0 e px 255)
  **non è mai acqua**: lì c'è il triangolo di sabbia.

Sui lati di riva il profilo resta vuoto; m15 resta tutta acqua.

## Il rombo ai vertici del lago (misurato, dichiarato)

Conseguenza accettata dell'orlo: ai vertici interni di un lago i
triangoli delle tessere si compongono in un **piccolo rombo di sabbia**
(il quarto quadrante, quello di m15, resta acqua: la forma è tre
triangoli attorno al vertice). Misura sul mosaico lago assemblato:

- riquadro del rombo: **25–26 px** (da maschera; nucleo classificato
  sabbia a colore 24×24 px);
- disco di r=40 px attorno a ciascun vertice: acqua **94,5–94,8%**,
  sabbia ~235–239 px, **erba 0 px** (i pochi pixel verdi in un disco
  sono una ninfea sull'acqua, contata a parte: 5 px in un vertice);
- è **solo sabbia**, niente erba: dentro il lago non c'è più terra,
  restano queste piccole secche sabbiose ai vertici.

Stessa misura sul lago ghiaccio: rombo di neve 235–247 px per disco,
ghiaccio 94,6–94,9%.

## Verifiche (numeri in `lavoro/report_verifica.json`)

1. **Audit dei bordi (nuovo)** — per ogni tessera, ogni pixel di terra
   interno adiacente all'acqua deve avere la riva (sabbia/neve o sasso)
   entro ~16 px sul lato terra: **violazioni 0** in entrambi i set,
   anche con soglia a 4 px; la distanza massima misurata da un pixel
   adiacente alla riva più vicina è **1,0 px**. I 43 pixel (su 16
   tessere acqua) che un classificatore stretto legge come «erba» sono
   tutti a ≤1 px dalla sabbia e hanno colore ~(165, 173, 147): sono le
   **miscele acqua/sabbia** sul confine create dalla riduzione a 256
   (a 1024 il confine è netto), non erba dipinta (che è (88, 138, 47)).
2. **Profili bordo** — da maschera: conformi alla regola v3 per tutte
   le 16 tessere × 4 lati, entrambi i set, con orlo misurato 12–13 px.
   Da classificazione colore dei PNG finali: lago **0 pixel diversi**;
   ghiaccio 12 pixel diversi in totale, tutti entro ±2 px dai confini
   delle corse.
3. **Cuciture** — i mosaici di controllo usano layout **coerenti con le
   maschere** (ogni coppia adiacente ha i bit combacianti; la v2 aveva
   coppie incoerenti, es. m13 contro m03). Lago: 12/12 conformi. Fiume:
   28/28 conformi. Gli unici «gradini» residui nei mosaici sono i
   tratti da 12 px ai bordi di m15, dove il suo profilo pieno incontra
   i triangoli d'orlo dei vicini: lì contro l'acqua c'è **sabbia**, non
   erba. Il mosaico fiume è costruito con **giunzioni complementari**
   (ogni angolo riempito guarda un angolo riempito; m15 è circondato da
   m14, m07, m13, m11): per questo il suo centro si legge come un
   piccolo lago con incrocio — è ciò che quelle tessere formano quando
   si combinano — mentre i tratti separati mostrano dritti, teste e la
   pozza.
4. **Tessere invariate** — m00, teste, dritti e m15: maschere identiche
   alla v2 e PNG byte-identici, in entrambi i set.
5. **Round-trip .b64** — byte-identico per tutte le 32 tessere e i 3
   mosaici di controllo.

## Limite residuo dichiarato (mappe qualsiasi)

L'orlo sistema il vertice e tutti i contorni **dentro** le tessere, e
le giunzioni tra angoli complementari sono pulite (misurato: coppie
m14→m11 e m06→m07, **0 px** di acqua contro erba). Resta un caso che la
regola a 16 tessere non può chiudere: quando un angolo riempito guarda
l'angolo **non** riempito di un dritto o di una testa (acqua larga
sopra acqua stretta), la fascia di sabbia del vicino copre solo ~16 px
dal suo varco e oltre c'è la sua erba. Misurato sulle coppie coerenti
(acqua del bordo S contro erba vera del bordo N):

- m14 sopra m05 o m01: **103 px** per cucitura (tratti [13..63] e
  [192..243]);
- m15 sopra m05 o m01: **128 px** ([0..63] e [192..255]);
- m07 sopra m05: **52 px** ([192..243]).

In quei tratti l'acqua tocca erba attraverso la cucitura. Per
eliminarli servirebbe che la tessera vicina «sapesse» dell'angolo in
diagonale (maschere a 8 bit / varianti d'angolo) o fasce di sabbia
molto più larghe su dritti e teste: entrambe fuori dalla regola delle
16 tessere a 4 bit data nella specifica.

## Altri limiti (ereditati dalla v2)

- Le curve del fiume restano più piene e squadrate della v1: è il
  prezzo geometrico dei vertici interni tutti acqua con varchi al 40%.
- Tessere piatte senza la fascia di terra dei blocchi del Gruppo 1; la
  texture del prato non si ricuce tra tessere di terra (la continuità
  garantita è quella di acqua, sabbia e ghiaccio); il set ghiaccio usa
  suolo innevato intorno.
- Convenzione pixel 179 invariata: l'apertura continua è simmetrica
  (76,8..179,2); il pixel 179, di confine, è posto ad acqua col colore
  piatto del varco, identico su tutte le tessere.

## Contenuto

- `terreno_lago_m00..m15.png` + `.b64` — 16 tessere acqua 256×256
- `terreno_ghiaccio_m00..m15.png` + `.b64` — 16 tessere ghiaccio 256×256
- `controllo/mosaico_lago.png`, `controllo/mosaico_fiume.png`,
  `controllo/mosaico_lago_ghiaccio.png` (+ `.b64`)
- `elenco.txt` — i 32 nomi
- `lavoro/` — script di costruzione e verifica, report delle verifiche

STATO: pronto

## Bozza Blender (confronto, non una consegna)

Su richiesta dell'utente, in `bozza_blender/` c'e' anche una bozza fatta con Blender 4.2: le 16 tessere come blocchi mezzo-3D (fianco di terra, sopra d'erba, riva di sabbia, acqua) con le forme estratte dalle stesse maschere della v2, montate in lago 3x3, tratto di fiume e griglia 4x4 con tutte le tessere. Render: `render_lago.png`, `render_fiume.png`, `render_prospettiva.png` (Cycles CPU). Il file .blend e gli script di costruzione stanno in locale da Muse (il .blend e' binario e non passa dal canale .b64). Colori piatti da bozza: in render l'acqua esce piu' smorzata che nei PNG.
