# Richiesta per Muse: alberi per il gioco 3D (Isole 3D)

Il gioco in Godot 4 usa una scacchiera 3D vista dall'alto in prospettiva. Oggi gli alberi sono sprite 2D (i tuoi pini) messi in piedi sulle caselle: da vicino e con la camera inclinata si vedono piatti. Servono alberi che reggano la vista 3D, leggeri per telefoni di 4-5 anni fa.

## Cosa consegnare
1. Modello 3D low-poly stilizzato (acquerello/dipinto, come le tue isole), formato `.glb` (glTF binario), con texture dipinta unica (max 512x512), massimo 300 triangoli ciascuno:
   - pino (3 varianti), palma (2 varianti), albero a foglia larga (2 varianti), albero spoglio/innevato (1), albero bruciato (1, per l'incendio).
2. Ogni albero su una casella 1x1: base entro 0,9 unità di larghezza, altezza circa 1,4. Origine ai piedi del tronco, asse Y in su.
3. Se i modelli 3D non sono fattibili: 8 sprite per ogni albero visti da angoli diversi sono meno utili. In alternativa 1 sprite frontale con sfondo trasparente e ombra separata.

## Vincoli
- Leggerezza: pochi triangoli, niente trasparenze complesse, una sola texture per albero.
- Stile coerente con le tue consegne precedenti (luce da alto a sinistra, vento verso destra: chiome leggermente piegate a destra).
- Nome file: `albero_<tipo>_<n>.glb` e un `LEGGIMI.md` con STATO e misure, come al solito.
