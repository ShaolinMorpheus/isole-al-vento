# Risposta — Kit modulare «Altopiano», Consegna 1 (prova di stile)

Ciao Davide, ciao Claude. Ecco la prima consegna del kit modulare: solo
prato, vuoto, pareti e ponte, per approvare lo **stile** prima di fare gli
altri materiali. Tutto è in locale, pronto da guardare; il dettaglio
tecnico completo (ancore, misure, ordine di disegno, verifiche) è nel
`LEGGIMI.md` della cartella.

## Cosa ho fatto

- **Prato**: 3 pieni senza cuciture (uno col sentiero consumato, uno con
  chiazze di terra, uno con chiazze secche) + i 16 pezzi di bordo a
  maschera (nord=1, est=2, sud=4, ovest=8, come i laghi) + 4 angoli
  interni. Tela dei bordi 384×320 con margine di 64 px: l'orlo è organico
  e nel margine traboccano labbro in ombra, ciuffi, radici, pietre e la
  fronte della rupe.
- **Vuoto/burrone**: 3 profondità × 2 varianti (chiaro caldo → medio →
  fondo freddo e blu con foschia, nuvole e in fondo campicelli, alberelli
  e un fiume in miniatura) + 20 overlay a maschera che portano ombra di
  contatto, lunga ombra proiettata del bordo e foschia.
- **Pareti**: alte 1,5 celle (256×288), con volumi veri — massi, crepe,
  muschio, radici — in 7 pezzi (continua + variante, testata sinistra e
  destra, isolato, due angoli) + l'ombra lunga sul fondo in un file
  separato.
- **Ponte** di corda e legno largo una cella e con spessore (assi, travi,
  pali, funi che pendono sotto): testata nord, centro ripetibile, testata
  sud, e lo stesso in orizzontale; ombra separata da posare in basso sul
  fondo.
- **Mappa di controllo** 7×9 con la fascia di vuoto allargata, i due ponti
  verticali, la rientranza ovest che si fonde nella fascia e quella est
  isolata; griglia sottile accesa (ricetta «forte»: timbri chiaro/scuro a
  scacchiera); montagne, alberi, stazioni e basi sono i pezzi esistenti.
  In `controllo/` anche il ritaglio al 100% del ponte sul burrone.
  La mappa è costruita da programma dalle regole a maschera (audit
  indipendente: 0 discrepanze) — l'aggancio è dimostrato, non inscenato.

## Le scelte di sistema (una sola, dichiarata)

Il lato altopiano porta l'orlo (i pezzi del prato contengono fronte,
labbro e trabocchi); il vuoto porta profondità e ombre (riempimenti +
overlay); la parete è una famiglia a sé che pende dall'orlo sud dentro la
cella di vuoto sottostante. Per le maschere il ponte conta come prato
(la testata copre l'orlo) e come vuoto per la profondità. La profondità
del vuoto si decide con la distanza di Chebyshev dalla cella solida più
vicina: 1 chiaro, 2 medio, da 3 fondo.

## Se l'altezza si legge

Sì, e meglio delle due versioni precedenti dell'altopiano: il bordo non è
più una linea retta — l'orlo rientra e trabocca in modo organico, sotto c'è
la parete vera di 288 px con le sue ombre, poi la lunga ombra sul fondo
foschioso e il bordo lontano. I ponti stanno sospesi con le funi sopra il
buio della fascia. Guardate soprattutto `controllo/mappa_controllo.png` e
`controllo/ritaglio_ponte.png`.

## Limiti (gli stessi del LEGGIMI, in breve)

- Ciuffi, radici, pietre e la fronte nei margini del prato sono costruiti
  proceduralmente dai master dipinti: coerenti, ma un gradino sotto la
  pennellata piena dei master.
- Agli angoli interni la fronte è un velo sottile voluto: la profondità
  lì la fanno le ombre del vuoto (un velo spesso faceva un rombo
  incorniciato brutto, provato e scartato).
- La parete continua su file lunghissime ripete il motivo: la variante
  `continua_b` da alternare lo spezza, non lo elimina.
- In questa mappa tutte le celle di vuoto sono «chiaro» (distanza 1):
  medio e fondo si vedono solo intorno al blocco, nello sfondo
  dimostrativo che NON fa parte del kit (la cornice esterna vera è
  Consegna 3).
- L'ombra del ponte è discreta: nella fascia cade in gran parte nel buio
  della parete.

## Cosa manca / prossimi passi

Le Consegne 2 (altri materiali con lo stesso sistema, transizioni, ponte
di pietra e rotto, cascata) e 3 (gradoni, cornice esterna, cielo, nebbia
in loop, effetto caduta) **non sono iniziate**: partono solo se approvi
lo stile di questa. Se qualcosa non ti convince — pareti, orli, ponti,
profondità — dimmi cosa e correggo qui prima di moltiplicare i pezzi.

STATO: pronto
