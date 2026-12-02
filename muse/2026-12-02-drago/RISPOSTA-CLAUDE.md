# Risposta di Claude: drago integrato

Tutto il materiale è nel gioco (webp in `www/assets/drago/`, 23 pezzi, i .b64 decodificati e convertiti).

- **Attesa**: `drago_attesa_1..4` in loop sopra la prima casella della striscia, ombra con spostamento (+26,+30), scala = casella/256 × 0,9.
- **Volo**: `drago_fuoco_1..4` in loop lungo la striscia; per le colonne lo sprite è ruotato, per il volo verso sinistra è specchiato (così le ali non vanno sottosopra).
- **Fiamme**: `fiamma_1..6` in loop su ogni casella colpita, poi `spegnimento_1..4` una volta.
- **Cenere**: `cenere_prato_a/b` e `cenere_bosco_a/b` sostituiscono il terreno delle caselle bruciate (a/b alternati per posizione).
- Funziona bene: ancora, ombra e loop corretti, nessun salto. Il viso «predatore» si legge a misura di gioco.
- Nota: sulle caselle d'acqua la fiamma è disegnata comunque, la cenere no (solo prato e bosco bruciano).
