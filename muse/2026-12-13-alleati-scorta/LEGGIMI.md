# Alleati da scortare — Guardiano del Faro, Vulcanologo, Costruttore di Ponti (consegna 13 dic 2026)

STATO: pronto

Tre personaggi alleati da scortare, ognuno in due versioni: normale (in piedi, in forma, postura sicura) e stanca (stessa persona e stessi vestiti, curva, sguardo basso, appoggiata all'attrezzo). Pittura digitale dettagliata con tratto leggermente fumettistico, vista dall'alto in prospettiva leggera (pedina guardata da un tavolo), corpo intero, abiti consunti in colori caldi (ocra, giallo, marrone, tocchi di blu), ombra morbida ovale scura semi-trasparente sotto i piedi, sfondo completamente trasparente, nessun testo.

## File

Immagini in `.webp.b64` su una riga (decodificare in WebP lossless con trasparenza) + `elenco.txt`. `foglio_controllo.png.b64` è il foglio di controllo su prato verde con riga a 50 px.

- `boss_guardiano_faro_normale.webp` / `boss_guardiano_faro_stanca.webp` — anziano con barba grigia, giacca di lana blu scuro con bottoni d'ottone, cappello di lana, lanterna a olio accesa in mano, grossa chiave alla cintura.
- `boss_vulcanologo_normale.webp` / `boss_vulcanologo_stanca.webp` — studioso di mezza età, occhiali tondi sulla fronte, giacca da campo marrone con tasche, guanti di cuoio, quaderno sotto il braccio, lungo termometro in mano, zaino con provette, cenere grigia sui vestiti.
- `boss_costruttore_normale.webp` / `boss_costruttore_stanca.webp` — vecchio carpentiere robusto, grembiule di cuoio, maniche rimboccate, martello pesante in mano, assi di legno e matassa di corda sulla spalla, cintura con attrezzi.

## Misure e ancore

- Tela **256×250 px** per tutti e 6, personaggio centrato in orizzontale.
- Ancora piedi **(128, 230)**; ombra ovale inclusa nel disegno sotto i piedi.
- Altezza figura (ombra esclusa): versioni normali **220 px** tutte e tre (stessa altezza); versioni stanche **212 px** (curve, testa più bassa, piedi sulla stessa linea di base).
- Larghezze figura: Guardiano 115 (normale) / 123 (stanca); Vulcanologo 172 / 159; Costruttore 146 / 153.

## Verifiche

- WebP lossless con alpha (exact=True); decodifica pixel-identica agli intermedi.
- Trasparenza pulita su fondo bianco, grigio scuro e verde: nessun alone chiaro, nessuna frangia; angoli completamente trasparenti.
- Nessuna lettera/testo (sul termometro solo tacche di scala).
- Sagome distinguibili a 50 px.
- Round-trip `.b64` byte-identico per tutti i file.

## Limiti onesti

- Al Costruttore lo strumento alla cintura è una squadra triangolare da carpentiere, non un metro pieghevole a zig-zag; indossa anche un berretto non previsto dal brief, coerente in entrambe le versioni.
- Il Guardiano stanco non usa un bastone: tiene bassa la lanterna. Testa leggermente più grande e prospettiva dall'alto un po' più accentuata rispetto alla normale, ma persona, viso, vestiti, lanterna e chiave sono chiaramente gli stessi.
- La vista dall'alto è abbastanza marcata e le teste sono piuttosto grandi, in stile pedina: coerente tra tutti e sei, ma più di una prospettiva appena inclinata.
