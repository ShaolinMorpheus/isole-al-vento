# Prova di bilanciamento

Il computer gioca al posto del giocatore su tutti i livelli (senza disegno) e salva le percentuali di vittoria.

    cd www && python3 -m http.server 8124 &
    python3 strumenti/bilanciamento/prova.py --n 12 --profs base,mid,pot --out risultati.json   # ~8 minuti
    python3 strumenti/bilanciamento/riepilogo.py risultati.json     # medie
    python3 strumenti/bilanciamento/tabella.py risultati.json       # livello per livello

- **base / mid / pot**: nessun potenziamento / metà / tutti quelli disponibili nel mondo.
- **medio / buono**: giocatore automatico impreciso / preciso. Non usa abilità, aiuti o animali: è un giocatore prudente, non uno bravo.
- **Resisti**: si prova anche *fermo* (difende e recluta), *att* (attacca) e *immobile* (non fa niente).
- Non misurabili dal computer: 3-7, 5-6, 5-7, 8-3 (obiettivi speciali) e 7-6 (furtività).
- I ritocchi ai livelli stanno in `strumenti/campagna/livelli_tara.py` (poi `python3 strumenti/campagna/livelli.py`); le difficoltà in `www/campagna-diff.js`; `FOE` in `www/campagna.js`.
