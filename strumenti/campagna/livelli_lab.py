# -*- coding: utf-8 -*-
"""Mappe del Laboratorio con pedane portate nella campagna (v0.24.0).
Le copie dei campi stanno in labs_dump.json (estratte da IAVCamp.labDef). Qui si scelgono livello di destinazione,
nome e stelle. Meteo e difficoltà restano quelli del livello che sostituiscono; il mare (`sea`) non si porta dietro."""
import json, os

_DUMP = json.load(open(os.path.join(os.path.dirname(__file__), 'labs_dump.json'), encoding='utf-8'))

def S(t, v, txt): return {'t': t, 'v': v, 'txt': txt}

def da_lab(lab, stars, vip=None, drop=(), sea=False, **over):
    d = json.loads(json.dumps(_DUMP[lab]))
    if vip:  # (nome vecchio, nome nuovo): cambia il personaggio da scortare ovunque compaia
        s = json.dumps(d, ensure_ascii=False).replace(vip[0], vip[1])
        d = json.loads(s)
    e = {k: d[k] for k in ('name', 'desc', 'tip', 'map', 'seed', 'p', 'e', 'coins', 'rounds', 'goal', 'ai', 'allow', 'pads') if k in d}
    if drop: e['e'] = [u for i, u in enumerate(e['e']) if i not in drop]  # meno nemici (indici di d['e'])
    e['rules'] = {k: v for k, v in d['rules'].items() if sea or k != 'sea'}  # sea = il vento spinge in acqua
    if 'maxu' in d: e['maxu'] = d['maxu']
    e['stars'] = stars
    e.update(over)
    return e

LAB_LIVELLI = {
 # Mondo 2 - Monti della Nebbia
 '2-3': da_lab('lab29', [S('rounds', 26, 'Vinci entro 26 round'), S('lost', 1, 'Perdi al massimo 1 unità')],
               name='La nebbia dei ponti incrociati',
               weather={'pool': ['nebbia', 'nebbia', 'sereno', 'pioggia']}),
 '2-5': da_lab('lab30', [S('rounds', 22, 'Vinci entro 22 round'), S('vipsafe', 0, 'Il Carovaniere non subisce mai danni')],
               vip=('Mercante', 'Carovaniere'), name='La carovana nella nebbia'),
 '2-7': da_lab('lab23', [S('rounds', 24, 'Vinci entro 20 round'), S('lost', 2, 'Perdi al massimo 2 unità')], drop=(4,), rounds=30),
 # Mondo 3 - Terre di Fuoco
 '3-2': da_lab('lab22', [S('rounds', 14, 'Vinci entro 14 round'), S('lost', 1, 'Perdi al massimo 1 unità')],
               weather={'pool': ['sereno', 'vento', 'pioggia', 'sereno']}),  # niente gelo: il ghiaccio salterebbe il fuoco
 '3-7': da_lab('lab28', [S('rounds', 18, 'Vinci entro 18 round'), S('vipsafe', 0, 'Il Mercante non subisce mai danni')]),
 # Mondo 4 - Golfo delle Tempeste
 '4-3': da_lab('lab26', [S('rounds', 25, 'Vinci entro 25 round'), S('lost', 2, 'Perdi al massimo 2 unità')], sea=True),
 '4-4': da_lab('lab24', [S('rounds', 17, 'Vinci entro 17 round'), S('vipsafe', 0, 'Il Messaggero non subisce mai danni')],
               vip=('Mercante', 'Messaggero'), name='Il messaggero e le due porte', sea=True),
 # Mondo 5 - Foresta dei Sussurri
 '5-2': da_lab('lab25', [S('rounds', 22, 'Vinci entro 22 round'), S('lost', 2, 'Perdi al massimo 2 unità')], rounds=28),
}

# Un livello nuovo per spiegare il vento che spinge in mare (mondo 2): un lago e un passaggio stretto, con le stazioni ai due lati.
LAB_LIVELLI['2-6'] = dict(
  name='Il vento sul lago',
  desc='Un lago taglia l’isola in due e il vento soffia forte. Chi si trova sulla riva sbagliata quando il vento gira finisce in acqua.',
  tip='Col vento, a fine round chi sta sulla riva sottovento viene spinto in acqua e annega. Il bosco ripara. Guarda la freccia del vento e tieni le pedine lontane dall’acqua, oppure sul passaggio al centro, al riparo.',
  map=["LL...2...LL", "L....F....L", "L.F.......L", "L.........L", "LL.S.....LL", "LLL.....LLL", "LLLL...LLLL", "LLLL...LLLL", "LLLL...LLLL", "LLL.....LLL", "LL.....S.LL", "L.........L", "L.......F.L", "L....F....L", "LL...1...LL"],
  seed=206, p=[["G", 5, 12], ["A", 4, 13], ["E", 6, 13], ["L", 3, 12]],
  e=[["G", 5, 2, {}], ["A", 4, 1, {}], ["A", 6, 1, {}], ["E", 7, 2, {}], ["L", 3, 2, {}]],
  coins=[4, 0], rounds=26, maxu=8, goal={"t": "stations", "hold": 2}, rules={"sea": 1}, ai={"mode": "stations"},
  weather={"pool": ["vento", "sereno", "vento", "pioggia"]},
  allow=["G", "A", "E", "L", "W", "K"], stars=[S('rounds', 18, 'Vinci entro 18 round'), S('lost', 1, 'Perdi al massimo 1 unità')])
