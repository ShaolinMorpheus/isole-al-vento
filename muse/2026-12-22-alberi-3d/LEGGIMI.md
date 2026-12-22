# Alberi 3D per Isole 3D (Godot 4) — consegna 22 dic 2026, revisione

STATO: pronto (niente caricamento sul repo)

Nove alberi veri in 3D low-poly al posto degli sprite piatti, stile dipinto come le isole: pennellata morbida a lavaggi larghi, colori saturi e vivi, luce da alto a sinistra cotta in texture e vertex color, chiome leggermente piegate a destra col vento (tronchi palme curvi a destra, apici pini e chiome latifoglie spostati a destra).

## Correzioni della revisione (verdetto utente 22 dic 2026)

1. **Texture più dipinta**: via la trama a «pelo» e il contrasto granuloso; lavaggi morbidi sfocati, verdi saturi vicini ai pini 2D già consegnati, shading vertex color più dolce.
2. **Varietà pini**: pino 1 alto e stretto (altezza 1,50, larghezza 0,67), pino 2 medio (1,28 × 0,76), pino 3 basso e tozzo (1,05 × 0,87) — un bosco non sembra fatto di copie.
3. **Palme più basse e tozze**: tronco più spesso e corto, chioma proporzionata; altezze totali 1,19 e 1,09 (sotto ~1,25), non sporgono sopra le unità.
4. **Latifoglia senza mele rosse**: frutti rimossi del tutto, niente da confondere con segnalini ed effetti.
5. **Spoglio e bruciato senza piedistallo**: solo tronco e rami, origine ai piedi; via il cumulo di neve a terra e il disco di cenere con le braci — il terreno lo mette il gioco. Resta la neve sui rami dello spoglio.
6. **Peso dichiarato**: triangoli reali e dimensione texture di ciascuno in tabella sotto.

## File e misure (verificate rileggendo i .glb)

| File | Descrizione | Triangoli | Texture | Ingombro X×Z | Altezza Y | Peso |
|---|---|---:|---:|---:|---:|---:|
| `albero_pino_1.glb` | Pino alto e stretto, 4 palchi | 268 | 512×512 | 0.67 × 0.64 | 1.50 | 88 KB |
| `albero_pino_2.glb` | Pino medio, 4 palchi | 268 | 512×512 | 0.76 × 0.74 | 1.28 | 85 KB |
| `albero_pino_3.glb` | Pino basso e tozzo, 3 palchi | 208 | 512×512 | 0.87 × 0.82 | 1.05 | 81 KB |
| `albero_palma_1.glb` | Palma bassa, tronco curvo tozzo, 9 fronde, noci di cocco | 166 | 512×512 | 0.70 × 0.72 | 1.19 | 101 KB |
| `albero_palma_2.glb` | Palma bassa, tronco molto curvo tozzo, 8 fronde, datteri | 182 | 512×512 | 0.68 × 0.70 | 1.09 | 102 KB |
| `albero_latifoglia_1.glb` | Chioma tonda alta, senza frutti | 188 | 512×512 | 0.82 × 0.67 | 1.34 | 94 KB |
| `albero_latifoglia_2.glb` | Chioma larga e bassa, senza frutti | 148 | 512×512 | 0.80 × 0.61 | 1.15 | 90 KB |
| `albero_spoglio_1.glb` | Solo tronco e rami spogli, neve sui rami (niente disco a terra) | 254 | 512×512 | 0.55 × 0.57 | 1.31 | 92 KB |
| `albero_bruciato_1.glb` | Solo tronco e rami carbonizzati, monconi spezzati (niente disco di cenere/braci) | 210 | 512×512 | 0.67 × 0.60 | 1.26 | 94 KB |

`foglio_anteprima.png` — i 9 alberi su scacchiera di prova 1×1 (prato, sabbia sotto le palme, neve sotto lo spoglio, terra bruciata sotto il bruciato: le caselle sono solo anteprima, non fanno parte dei modelli) in vista dall'alto in prospettiva come nel gioco, più vista frontale di controllo. Ordine in entrambe le viste: pino 1-2-3, palma 1-2, latifoglia 1-2, spoglio, bruciato.

## Specifiche rispettate

- **Massimo 300 triangoli** per albero (conteggi esatti in tabella, verificati rileggendo i .glb).
- **Una sola texture per albero, 512×512**, incorporata nel .glb (atlante dipinto: fogliame, corteccia, accenti, fronde con alpha per le palme).
- **Origine ai piedi del tronco** (0,0,0 alla base), **asse Y in su** (convenzione glTF/Godot): posizionare il nodo al centro della casella, senza offset.
- **Ingombro entro 0,9×0,9** (1 casella = 1 unità); altezze in tabella (pini 1,50/1,28/1,05 per varietà, palme ≤1,19, resto circa 1,15–1,34).
- Una sola mesh e un solo materiale per albero (PBR metallic 0, roughness 1, alpha MASK per le fronde, double-sided): leggero per telefoni di 4-5 anni fa, circa 80–102 KB a file.
- Niente ombra disegnata nel modello (la fa Godot), niente testo, niente disco/piedistallo sotto nessun albero.

## Note d'uso in Godot

- Importare i .glb così come sono: texture e materiale sono già dentro.
- I vertex color portano la luce cotta da alto-sinistra: se nel materiale importato non risultano attivi, abilitare «Vertex Color → Use as Albedo» (la texture da sola resta comunque leggibile).
- Le fronde delle palme usano alpha cutout (MASK, soglia 0,45): niente trasparenza ordinata da gestire.
- Per varietà sulla mappa: ruotare l'albero su Y con angoli casuali e scalare 0,9-1,1 rompe la ripetizione senza nuovi file (il vento a destra ruota con l'albero: se il vento deve restare coerente, limitare la rotazione a ±40°). I tre pini sono già tre taglie diverse: mescolarli nel bosco.

## Metodo e verifiche

Geometria procedurale (palchi conici per i pini, fronde a striscia con alpha per le palme, ciuffi icosaedrici per le latifoglie, rami ricorsivi per spoglio e bruciato) e texture dipinta a lavaggi morbidi via codice; .glb scritti e poi **riletti per verifica**: triangoli, ingombro, origine a y=0, una sola texture 512×512 incorporata, un solo materiale. Anteprime renderizzate rileggendo i .glb (rasterizzatore software con z-buffer, texture, alpha mask e vertex color), non dalla geometria in memoria. Sorgenti in `lavoro/` (build_trees.py, render_preview.py, texture di controllo, verifica.json).

## Limiti onesti

- La pennellata ora è molto morbida: da vicino il fogliame è quasi un lavaggio piatto e la forma la portano le faccette low-poly e lo shading; a misura di gioco è il registro delle isole dipinte.
- Le fronde delle palme restano strisce con foglioline in alpha: dall'alto leggono bene, di lato un po' rigide/a stella.
- Lo spoglio dall'alto è il meno leggibile: rami sottili e cuscini di neve piccoli (senza più il cumulo a terra che aiutava a collocarlo).
- Le chiome latifoglie mostrano le faccette low-poly (voluto, stile dipinto low-poly).
