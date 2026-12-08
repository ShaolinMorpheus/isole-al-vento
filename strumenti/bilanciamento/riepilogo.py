#!/usr/bin/env python3
"""Riepilogo di un file di risultati di prova.py: medie per obiettivo e per difficoltà, più la lista dei livelli fuori fascia."""
import json, sys
r = json.load(open(sys.argv[1]))
def get(i, d, p, s, m='att'):
    x = r[i].get(f'{d}|{p}|{s}|{m}'); return None if x is None else round(100 * x['win'])
def mean(xs):
    xs = [x for x in xs if x is not None]; return round(sum(xs) / len(xs)) if xs else None
ids = [i for i in r if r[i]['goal'] not in ('carry',) and not (r[i]['goal'] == 'reach' and i in ('3-7', '5-7'))]
print('MEDIE (senza boss | boss)  [giocatore: medio/buono, potenziamenti: base/pot]')
for d, nd in ((0, 'Facile'), (1, 'Medio'), (2, 'Alta')):
    row = []
    for p in ('base', 'pot'):
        for s in ('medio', 'buono'):
            nb = mean([get(i, d, p, s) for i in ids if r[i]['goal'] != 'boss' and r[i]['goal'] != 'survive'])
            bo = mean([get(i, d, p, s) for i in ids if r[i]['goal'] == 'boss'])
            sv = mean([get(i, d, p, s, 'fermo') for i in ids if r[i]['goal'] == 'survive'])
            sa = mean([get(i, d, p, s) for i in ids if r[i]['goal'] == 'survive'])
            row.append(f'{p[:3]}-{s[:3]} {nb}|b{bo}|rF{sv}/rA{sa}')
    print(f'{nd:6}', '  '.join(row))
