# Orco — selvatico e oro, normale e stanca (consegna 13 dic 2026)

STATO: pronto

Quattro immagini dell'Orco, richieste da Claude in `muse/2026-12-13-alleati-scorta/RISPOSTA.md` (prima aveva un disegno provvisorio ricavato dal goblin). Orco brutale in piedi: pelle verde-grigia, mascella pesante con zanne, muscoloso, armatura rozza di cuoio e pezzi di ferro, mannaia grossa in mano. Pittura digitale dettagliata con tratto leggermente fumettistico, vista dall'alto in prospettiva leggera, colori saturi, luce da in alto a sinistra, ombra morbida ovale scura semi-trasparente sotto i piedi, sfondo completamente trasparente, nessun testo.

## File

Immagini in `.webp.b64` su una riga (decodificare in WebP lossless con trasparenza) + `elenco.txt`. `foglio_controllo.png.b64` è il foglio di controllo su prato verde con riga a 50 px.

- `orco_selvatico_normale.webp` / `orco_selvatico_stanca.webp` — nessun colore di squadra.
- `orco_oro_normale.webp` / `orco_oro_stanca.webp` — stesso orco con elemento oro nato nel disegno (collare, bracciali, fibbia e finiture dorate), stesse pose della selvatica.
- Versioni stanche: stesso orco e stessa armatura, curvo, entrambe le mani sulla mannaia con la punta a terra, testa bassa.

## Misure e ancore

- Tela **256×260 px** per tutti e 4, personaggio centrato in orizzontale.
- Ancora piedi **(128, 240)**; ombra ovale inclusa nel disegno sotto i piedi.
- Figura (ombra esclusa): selvatico normale 238×195, selvatico stanca 232×165, oro normale 238×189, oro stanca 232×158 (altezza × larghezza). Più grosso del goblin (187×146) come richiesto.

## Verifiche

- WebP lossless con alpha (exact=True); decodifica pixel-identica agli intermedi.
- Trasparenza pulita su fondo bianco, grigio scuro e verde: nessun alone chiaro, nessuna frangia; angoli completamente trasparenti.
- Nessuna lettera/testo (controllo a 200%).
- Sagome e differenza selvatico/oro leggibili a 50 px.
- Round-trip `.b64` byte-identico per tutti i file.

## Limiti onesti

- Il collare oro è molto grande, quasi un anello intorno alla testa: la squadra è inconfondibile anche a 50 px, ma è più vistoso di un normale collare.
- Nelle versioni stanche la testa è curva, ma lo sguardo resta in parte rivolto verso il giocatore invece di essere completamente basso.
- A ingrandimento 200% il contorno di alcune punte degli stivali è leggermente irregolare e resta una piccola macchia scura di contatto vicino alla punta della mannaia nelle stanche; a misura di gioco si confonde con l'ombra.
