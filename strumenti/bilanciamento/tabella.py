#!/usr/bin/env python3
"""Tabella per livello: vittorie % (giocatore buono / medio, con o senza potenziamenti) in Facile, Medio, Alta."""
import json, sys
r = json.load(open(sys.argv[1]))
g = lambda i, k: (lambda x: '  -' if x is None else f"{round(100*x['win']):3d}")(r[i].get(k))
print('id    obiettivo  | FACILE bm bb pm pb | MEDIO bm bb pm pb | ALTA bm bb pm pb')
for i, x in r.items():
    ks = lambda d: ' '.join(g(i, f'{d}|{p}|{s}|att') for p, s in (('base', 'medio'), ('base', 'buono'), ('pot', 'medio'), ('pot', 'buono')))
    extra = ''
    if x['goal'] == 'survive':
        extra = '  fermo(M,pb)=' + g(i, '1|pot|buono|fermo') + ' fermo(A,bb)=' + g(i, '2|base|buono|fermo')
    print(f"{i:5} {x['goal'][:6]:6}   | {ks(0)} | {ks(1)} | {ks(2)}{extra}")
