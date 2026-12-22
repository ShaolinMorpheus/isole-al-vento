#!/usr/bin/env python3
"""Livelli con caselle mobili per Isole 3D (zattere, maree, terreno che crolla).

Caratteri speciali nelle mappe:  k = terreno crepato (crolla dopo il passaggio)
                                 m = casella di marea, all'asciutto nei round 1-2 (poi si alterna)
                                 n = casella di marea, allagata nei round 1-2 (poi si alterna)
Le zattere sono in "rafts": {x,y} = casella di partenza (in acqua, 'L'), {dx,dy} = direzione, len = lunghezza del tragitto.
Uso:  python3 strumenti/campagna/livelli_mobili.py     (aggiunge/sostituisce i livelli in godot-3d/data/*.json)
"""
import json, os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
LV = os.path.join(ROOT, 'godot-3d', 'data', 'levels.json')
CP = os.path.join(ROOT, 'godot-3d', 'data', 'campagna.json')
MENU = os.path.join(ROOT, 'godot-3d', 'menu.gd')

def S(t, v, txt): return {'t': t, 'v': v, 'txt': txt}
def guard(t, x, y, wake=3, **kw): return [t, x, y, dict({'mode': 'guard', 'anchor': [x, y], 'wake': wake}, **kw)]

P5 = [['G', 4, 12], ['G', 6, 12], ['A', 5, 12], ['K', 5, 11], ['W', 4, 11]]
P6 = [['G', 4, 12], ['G', 6, 12], ['A', 5, 12], ['K', 5, 11], ['E', 4, 13], ['W', 6, 11]]
ALLOW = ['G', 'A', 'E', 'K', 'W', 'L', 'H']
POOL = {'pool': ['sereno', 'sereno', 'pioggia']}

BASE = dict(seed=0, coins=[6, 0], maxu=8, erupt=4, lvl='normale', weather=POOL, allow=ALLOW, aBoost=0, rb=0,
            ai={'mode': 'guard', 'wake': 3}, rules={'eNoRec': True, 'eNoRf': True, 'wild': True})

def lvl(id, **kw):
    w, n = [int(x) for x in id.split('-')]
    d = dict(BASE, id=id, world=w, n=n)
    d.update(kw)
    return d

NORTH = ["LL...2...LL", "L..F...F..L", "L.........L", "L...F.F...L", "L.........L", "L..F...F..L", "LL.......LL"]
SOUTH = ["LL.......LL", "L...F.F...L", "L.........L", "L..F...F..L", "L....1....L", "LL.......LL"]
CANAL2 = ["LLLLLLLLLLL", "LLLLLLLLLLL"]

LEVELS = [
 lvl('3-9', name='Il traghettatore',
  desc='Un canale largo due caselle separa i due campi. Tre zattere scorrono avanti e indietro: salici in tempo e porta la squadra dall’altra parte.',
  tip='Le zattere si spostano di una casella a ogni round: il riquadro dorato mostra dove andranno. Sali quando è accanto alla riva, scendi quando tocca l’altra. Chi è sopra viaggia con lei.',
  map=NORTH + CANAL2 + SOUTH,
  rafts=[{'x': 3, 'y': 8, 'dx': 0, 'dy': -1, 'len': 1}, {'x': 5, 'y': 7, 'dx': 0, 'dy': 1, 'len': 1}, {'x': 7, 'y': 8, 'dx': 0, 'dy': -1, 'len': 1}],
  p=P5, e=[guard('Z', 3, 3), guard('Z', 7, 3), guard('U', 5, 4), guard('U', 5, 2)],
  rounds=26, goal={'t': 'elim'}, stars=[S('rounds', 20, 'Vinci entro 20 round'), S('lost', 2, 'Perdi al massimo 2 unità')]),
 lvl('4-8', name='Il crollo',
  desc='Un lago è attraversato da una passerella di terra crepata: ogni casella che usi poi sprofonda. Passa in fretta, perché dietro di te non si torna.',
  tip='Il terreno crepato cede appena una pedina lo lascia, a fine round. Attraversa su corsie diverse e non fermarti sul crepato se non serve: dall’altra parte dovrai vincere.',
  map=["LL...2...LL", "L..F...F..L", "L.........L", "L...F.F...L", "L.........L", "L..F...F..L", "LL.......LL", "LLkkkkkkkLL", "LLkkkkkkkLL", "LL.......LL", "L...F.F...L", "L.........L", "L..F...F..L", "L....1....L", "LL.......LL"],
  p=P5, e=[guard('Z', 3, 3), guard('Z', 7, 3), guard('C', 5, 4), guard('U', 5, 2), guard('U', 4, 5)],
  rounds=26, goal={'t': 'elim'}, stars=[S('rounds', 20, 'Vinci entro 20 round'), S('lost', 2, 'Perdi al massimo 2 unità')]),
 lvl('5-9', name='Le maree del faro',
  desc='Due strisce di costa si allagano a turno: quando una è all’asciutto, l’altra è sott’acqua. Raggiungi la meta in cima senza farti sorprendere dalla marea.',
  tip='Le caselle azzurre lampeggianti si allagano al round dopo: chi ci resta sopra finisce in mare. Ogni due round le strisce si scambiano: avanza quando la tua è all’asciutto.',
  map=["LL...T...LL", "L..F...F..L", "L....2....L", "LL.......LL", "L.........L", "LnnnnnnnnnL", "L...FF....L", "L.........L", "LmmmmmmmmmL", "L.........L", "L..F...F..L", "L.........L", "LL.......LL", "L....1....L", "LL.......LL"],
  p=P5, e=[guard('U', 4, 2), guard('Z', 2, 1), guard('Z', 8, 1), guard('C', 5, 4), guard('U', 6, 7)],
  rounds=22, goal={'t': 'reach', 'cells': [[5, 0]]}, rules={'eNoRec': True, 'eNoRf': True, 'wild': True, 'ebb': {'every': 2}},
  stars=[S('rounds', 18, 'Vinci entro 18 round'), S('lost', 1, 'Perdi al massimo 1 unità')]),
 lvl('6-10', name='Zattere gemelle',
  desc='Due zattere scorrono in file parallele, una verso l’altra. Per attraversare devi passare dalla prima alla seconda quando si incrociano.',
  tip='Le due zattere si trovano affiancate ogni quattro round. Aspettale sulla prima, poi salta sulla seconda quando le vedi allineate: il riquadro dorato anticipa le mosse.',
  map=NORTH + CANAL2 + SOUTH,
  rafts=[{'x': 3, 'y': 8, 'dx': 1, 'dy': 0, 'len': 4}, {'x': 7, 'y': 7, 'dx': -1, 'dy': 0, 'len': 4}],
  p=P6, e=[guard('C', 3, 3), guard('C', 7, 3), guard('Z', 3, 4), guard('Z', 7, 4), guard('U', 5, 2), guard('O', 5, 5)],
  rounds=30, goal={'t': 'elim'}, stars=[S('rounds', 24, 'Vinci entro 24 round'), S('lost', 2, 'Perdi al massimo 2 unità')]),
 lvl('7-9', name='Il guado che cede',
  desc='Il branco arriva da nord e deve attraversare un guado di terra crepata. Ogni passaggio lo fa sprofondare: resisti fino al round 12.',
  tip='I nemici attraversano il guado e questo cede dietro di loro. Colpiscili mentre sono sulle caselle crepate e non lasciar conquistare la tua base.',
  map=["L....2....L", "L.........L", "L..F...F..L", "L.........L", "L.........L", "LL.......LL", "LLkkkkkkkLL", "LLkkkkkkkLL", "LLkkkkkkkLL", "LL.......LL", "L...F.F...L", "L.........L", "L..F...F..L", "L....1....L", "LL.......LL"],
  p=P6, e=[], ai={'mode': 'hunt'}, rules={'eNoRec': True, 'eNoRf': True, 'baseFall': True, 'wild': True},
  waves=[{'r': 1, 'u': [['U', {'bh': 1}], ['U', {'bh': 1}], ['Z', {'bh': 1}]], 'at': [[3, 1], [7, 1]]},
         {'r': 4, 'u': [['U', {'bh': 1}], ['Z', {'bh': 1}], ['Z', {'bh': 1}], ['C', {'bh': 1}]], 'at': [[2, 1], [5, 1], [8, 1]]},
         {'r': 7, 'u': [['U', {'bh': 1}], ['U', {'bh': 1}], ['C', {'bh': 1}], ['Z', {'bh': 1}]], 'at': [[3, 1], [5, 1], [7, 1]]},
         {'r': 9, 'u': [['U', {'bh': 1}], ['U', {'bh': 1}], ['O', {'bh': 1}]], 'at': [[2, 1], [5, 1], [8, 1]]}],
  rounds=12, goal={'t': 'survive'}, stars=[S('lost', 2, 'Perdi al massimo 2 unità'), S('kills', 10, 'Sconfiggi almeno 10 nemici')]),
 lvl('8-10', name='Il grande traghetto',
  desc='Il finale dei campi mobili: zattere sul canale, una costa che cede e una striscia di marea. Porta la squadra fino al re nemico.',
  tip='Prima la zattera, poi la costa crepata, infine la marea: tre ostacoli in fila. Il riquadro dorato mostra le zattere, le caselle azzurre la marea in arrivo.',
  map=["LL...2...LL", "L..F...F..L", "L.........L", "L...F.F...L", "LnnnnnnnnnL", "LkkkkkkkkkL", "LL.......LL", "LLLLLLLLLLL", "LLLLLLLLLLL", "LL.......LL", "L...F.F...L", "L.........L", "L..F...F..L", "L....1....L", "LL.......LL"],
  rafts=[{'x': 3, 'y': 8, 'dx': 0, 'dy': -1, 'len': 1}, {'x': 5, 'y': 7, 'dx': 0, 'dy': 1, 'len': 1}, {'x': 7, 'y': 8, 'dx': 0, 'dy': -1, 'len': 1}],
  p=P6, e=[guard('C', 4, 2), guard('C', 6, 2), guard('Z', 3, 3), guard('Z', 7, 3), guard('U', 5, 1), guard('O', 5, 3)],
  rules={'eNoRec': True, 'eNoRf': True, 'wild': True, 'ebb': {'every': 2}},
  rounds=32, goal={'t': 'elim'}, stars=[S('rounds', 26, 'Vinci entro 26 round'), S('lost', 2, 'Perdi al massimo 2 unità')]),
]

def check(l):
    m = l['map']
    assert len(m) == 15 and all(len(r) == 11 for r in m), l['id']
    occ = set()
    for u in l['p'] + l['e']:
        x, y = u[1], u[2]
        assert m[y][x] in '.', (l['id'], u, m[y][x])
        assert (x, y) not in occ, (l['id'], u)
        occ.add((x, y))
    for r in l.get('rafts', []):
        for i in range(r['len'] + 1):
            x, y = r['x'] + r['dx'] * i, r['y'] + r['dy'] * i
            assert m[y][x] == 'L', (l['id'], 'raft', x, y, m[y][x])
    if l['goal']['t'] == 'reach':
        c = l['goal']['cells'][0]; assert m[c[1]][c[0]] == 'T'

def main():
    lv = json.load(open(LV, encoding='utf-8'))
    cp = json.load(open(CP, encoding='utf-8'))
    for l in LEVELS:
        check(l)
        lv[l['id']] = dict(l, stars=l['stars'])
        ent = {'id': l['id'], 'world': l['world'], 'n': l['n'], 'name': l['name'], 'desc': l['desc'], 'boss': False}
        cp['levels'] = [e for e in cp['levels'] if e['id'] != l['id']] + [ent]
    cp['levels'].sort(key=lambda e: (e['world'], e['n']))
    json.dump(lv, open(LV, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    json.dump(cp, open(CP, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    # elenco PLAYABLE di menu.gd
    s = open(MENU, encoding='utf-8').read()
    import re
    m = re.search(r'const PLAYABLE := \[(.*?)\]', s)
    ids = sorted({x.strip('" ') for x in m.group(1).split(',')} | {l['id'] for l in LEVELS}, key=lambda i: tuple(int(p) for p in i.split('-')))
    s = s[:m.start()] + 'const PLAYABLE := [' + ', '.join('"%s"' % i for i in ids) + ']' + s[m.end():]
    open(MENU, 'w', encoding='utf-8').write(s)
    print('ok', [l['id'] for l in LEVELS])

if __name__ == '__main__':
    main()
