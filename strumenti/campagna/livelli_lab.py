# -*- coding: utf-8 -*-
"""Mappe del Laboratorio con pedane portate nella campagna (v0.24.0).
Le copie dei campi stanno in labs_dump.json (estratte da IAVCamp.labDef). Qui si scelgono livello di destinazione,
nome e stelle. Meteo e difficoltà restano quelli del livello che sostituiscono; il mare (`sea`) non si porta dietro."""
import json, os

_DUMP = json.load(open(os.path.join(os.path.dirname(__file__), 'labs_dump.json'), encoding='utf-8'))

def S(t, v, txt): return {'t': t, 'v': v, 'txt': txt}

def da_lab(lab, stars, vip=None, drop=(), sea=False, full=False, **over):
    d = json.loads(json.dumps(_DUMP[lab]))
    if vip:  # (nome vecchio, nome nuovo): cambia il personaggio da scortare ovunque compaia
        s = json.dumps(d, ensure_ascii=False).replace(vip[0], vip[1])
        d = json.loads(s)
    e = {k: d[k] for k in ('name', 'desc', 'tip', 'map', 'seed', 'p', 'e', 'coins', 'rounds', 'goal', 'ai', 'allow', 'pads', 'viewRows', 'sectors') if k in d}
    if drop: e['e'] = [u for i, u in enumerate(e['e']) if i not in drop]  # meno nemici (indici di d['e'])
    e['rules'] = {k: v for k, v in d['rules'].items() if sea or k != 'sea'}  # sea = il vento spinge in acqua
    if 'maxu' in d: e['maxu'] = d['maxu']
    if full:  # campo del Laboratorio portato per intero: ondate, drago, correnti..., meteo a sequenza, truppe ammesse del livello sostituito
        for k in ('waves', 'flood', 'dragon', 'sp', 'mk', 'events'):
            if d.get(k): e[k] = d[k]
        if d.get('weather', {}).get('seq'): e['weather'] = {'seq': d['weather']['seq']}
        e.pop('allow', None)
    e['stars'] = stars
    e.update(over)
    return e

LAB_LIVELLI = {
 # Mondo 2 - Monti della Nebbia
 '2-3': da_lab('lab29', [S('rounds', 28, 'Vinci entro 28 round'), S('lost', 1, 'Perdi al massimo 1 unità')],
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
 '4-4': da_lab('lab24', [S('rounds', 17, 'Vinci entro 17 round'), S('vipsafe', 0, 'Il Guardiano del faro non subisce mai danni')],
               vip=('Mercante', 'Guardiano del faro'), name='Il guardiano e le due porte', sea=True),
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


# ---------------------------------------------------------------------------------------------------------------
# Mondi 6-10 (v0.24.2): mappe nuove, più difficili, con pedane, ponti e fuoco. Stesso linguaggio dei campi del
# Laboratorio: `q` = foglia di ponte, pedana azzurra = ponte, pedana arancio (`fx:'fire', inv`) = spegne il fuoco.
def g(t, x, y, wake=3, **k):
    """Difensore fermo che si sveglia solo se qualcuno si avvicina."""
    d = {'mode': 'guard', 'anchor': [x, y], 'wake': wake}
    d.update(k)
    return [t, x, y, d]

ALLOW = ["G", "A", "E", "K", "W", "L", "H", "B"]
R_ = {"eNoRec": True, "eNoRf": True}
RW = {"eNoRec": True, "eNoRf": True, "wild": True}

LAB_LIVELLI.update({
 # Mondo 6 - Altopiani del Gelo (niente gelo nel meteo: il ghiaccio salterebbe i ponti)
 '6-2': dict(
  name='I due salti del ghiacciaio',
  desc='Due canali di ghiaccio nero uno dopo l’altro. Il primo ponte si abbassa dalla tua riva, il secondo solo da una pedana sull’isola in mezzo, dove ti aspettano i lupi.',
  tip='Lascia una pedina ferma sulla prima pedana e passa. Sull’isola, un’altra pedina deve restare sulla seconda: i lupi attaccano appena il primo ponte si abbassa, tienili a bada con il tank.',
  map=["LL...T...LL", "L.F.....F.L", "L....2....L", "LL.......LL", "LLLLLqLLLLL", "LL.......LL", "L...F.F...L", "L.........L", "LL.......LL", "LLLLLqLLLLL", "LL.......LL", "L..F...F..L", "L.........L", "LL.......LL", "LLL..1..LLL"],
  seed=602, p=[["G", 5, 13], ["G", 4, 12], ["A", 6, 13], ["K", 5, 12], ["E", 4, 13]],
  e=[g('U', 4, 2, spr='lupo_alfa'), g('Z', 3, 1), g('Z', 7, 1), g('U', 3, 7), g('U', 7, 7)],
  coins=[5, 0], rounds=28, maxu=8, goal={"t": "reach"}, rules=RW, ai={"mode": "guard", "wake": 3},
  weather={"pool": ["nebbia", "sereno", "vento", "nebbia"]},
  pads=[{"at": [8, 12], "fx": "bridge", "cells": [[5, 9]]}, {"at": [8, 6], "fx": "bridge", "cells": [[5, 4]]}],
  allow=ALLOW, stars=[S('rounds', 20, 'Vinci entro 20 round'), S('lost', 1, 'Perdi al massimo 1 unità')]),
 '6-5': dict(
  name='Il passo dei tre ponti',
  desc='Il Mulattiere deve portare il suo carico oltre il canale. Ci sono tre ponti, alzati, e ognuno ha la sua pedana: quanti ne apri è una tua scelta.',
  tip='Il Mulattiere ti segue da solo. Il ponte in mezzo basta per passare, ma i lupi e i goblin escono da tutti e tre appena si abbassano: chi apre di più prende i nemici di lato, e li lascia passare anche a loro.',
  map=["LL...T...LL", "L.F.....F.L", "L....2....L", "LL.......LL", "L.........L", "LL.......LL", "LLqLLqLLqLL", "LL.......LL", "L...F.F...L", "L.........L", "L..F...F..L", "L.........L", "LL.......LL", "L.........L", "LLL..1..LLL"],
  seed=605, p=[["H", 4, 13, {"vip": True, "follow": True, "name": "Il Mulattiere", "bh": 3}], ["G", 5, 13], ["A", 6, 13], ["K", 5, 12], ["E", 3, 12]],
  e=[g('U', 3, 3), g('U', 7, 3), g('Z', 5, 2)],
  coins=[5, 0], rounds=32, maxu=8, goal={"t": "reach", "vip": True}, rules=RW, ai={"mode": "guard", "wake": 3},
  weather={"pool": ["nebbia", "sereno", "vento", "nebbia"]},
  pads=[{"at": [1, 10], "fx": "bridge", "cells": [[2, 6]]}, {"at": [5, 10], "fx": "bridge", "cells": [[5, 6]]}, {"at": [9, 10], "fx": "bridge", "cells": [[8, 6]]}],
  allow=ALLOW, stars=[S('rounds', 19, 'Vinci entro 19 round'), S('vipsafe', 0, 'Il Mulattiere non subisce mai danni')]),
 # Mondo 7 - Valle dei Tuoni
 # Mondo 8 - Arcipelago Spezzato
 '8-5': dict(
  name='Le tre isole',
  desc='Tre isole in fila, una stazione su ognuna. Tienile tutte e tre: ma i ponti si abbassano solo con le pedane e il nemico ha una sentinella che non lascia mai la sua.',
  tip='La prima pedana abbassa il ponte verso l’isola di mezzo, la seconda quello verso il nemico. Chi sta su una pedana non può muoversi: scegli bene chi.',
  map=["LLL.....LLL", "L....2....L", "L...F.F...L", "L..S......L", "LL.......LL", "LLLqLLLLLLL", "LL.......LL", "L...F.F...L", "L.......S.L", "LL.......LL", "LLLLLLLqLLL", "LLS......LL", "L...F.F...L", "L....1....L", "LLL.....LLL"],
  seed=805, p=[["G", 5, 12], ["A", 4, 13], ["A", 6, 13], ["K", 3, 12], ["E", 7, 12]],
  e=[g('L', 8, 2, spr='sentinella', pad=1, padWhen='always'), g('G', 5, 2), g('A', 4, 1), g('A', 6, 1), g('K', 3, 2), g('E', 7, 2, spr='ladro'), g('G', 4, 3), g('A', 6, 3)],
  coins=[5, 0], rounds=36, maxu=8, goal={"t": "stations", "hold": 3}, rules=R_, ai={"mode": "stations"},
  pads=[{"at": [2, 12], "fx": "bridge", "cells": [[7, 10]]}, {"at": [8, 6], "fx": "bridge", "cells": [[3, 5]]}],
  allow=ALLOW, stars=[S('rounds', 30, 'Vinci entro 30 round'), S('lost', 2, 'Perdi al massimo 2 unità')]),
 # Mondo 9 - Cratere Antico (fuoco)
 '9-2': dict(
  name='Colata di lava',
  desc='Raggiungi la torre oltre due fiumi di lava: tre caselle di fuoco ciascuno. Il fuoco si spegne solo finché una pedina preme la pedana arancio del suo fiume.',
  tip='Una pedina ferma sulla pedana della tua isola spegne il primo fuoco; sull’isola di mezzo un’altra pedina spegne il secondo. Il fuoco brucia 3 a chi resta sulla lava a fine round: l’Esploratore e il Cavaliere (4 passi) la attraversano in un turno.',
  map=["LL...T...LL", "L.F..2..F.L", "LLLLLLL.LLL", "LLLLLLL.LLL", "LLLLLLL.LLL", "LL.......LL", "L...F.F...L", "L.........L", "LLL.LLLLLLL", "LLL.LLLLLLL", "LLL.LLLLLLL", "L.........L", "L...F.F...L", "L.........L", "LLL..1..LLL"],
  seed=902, p=[["G", 5, 13], ["G", 4, 12], ["A", 6, 13], ["K", 5, 12], ["E", 4, 13]],
  e=[g('Z', 4, 1), g('Z', 6, 1), g('A', 3, 1), g('G', 4, 0), g('U', 3, 7), g('U', 7, 7)],
  coins=[6, 0], rounds=30, maxu=8, goal={"t": "reach"}, rules=RW, ai={"mode": "guard", "wake": 3},
  pads=[{"at": [8, 12], "fx": "fire", "inv": True, "cells": [[3, 8], [3, 9], [3, 10]]}, {"at": [8, 6], "fx": "fire", "inv": True, "cells": [[7, 2], [7, 3], [7, 4]]}],
  allow=ALLOW, stars=[S('rounds', 22, 'Vinci entro 22 round'), S('lost', 2, 'Perdi al massimo 2 unità')]),
 '9-3': dict(
  name='Fuga dal cratere',
  desc='Il Vulcanologo deve uscire dal cratere. Un ponte alzato e, oltre, un fiume di lava: ogni passaggio ha la sua pedana, e i lupi di roccia ti aspettano sull’isola di mezzo.',
  tip='Il Vulcanologo ti segue da solo. La pedana azzurra, sulla tua riva, abbassa il ponte. La pedana arancio, sull’isola di mezzo, spegne la lava: lascia lì una pedina finché il Vulcanologo passa, e non farla fermare sul fuoco.',
  map=["LL...T...LL", "L.F.....F.L", "LL...2...LL", "LLLLL.LLLLL", "LLLLL.LLLLL", "LLLLL.LLLLL", "LL.......LL", "L...F.F...L", "L.........L", "LL.......LL", "LLLLqLLLLLL", "LL.......LL", "L...F.F...L", "L.........L", "LLL..1..LLL"],
  seed=903, p=[["H", 4, 13, {"vip": True, "follow": True, "name": "Il Vulcanologo", "bh": 3}], ["G", 5, 13], ["A", 6, 13], ["K", 5, 12], ["E", 3, 12]],
  e=[g('Z', 4, 2), g('Z', 6, 2), g('U', 3, 1), g('E', 5, 1, spr='ladro'), g('U', 3, 8), g('U', 7, 8)],
  coins=[5, 0], rounds=30, maxu=8, goal={"t": "reach", "vip": True}, rules=RW, ai={"mode": "guard", "wake": 3},
  weather={"pool": ["sereno", "vento", "pioggia"]},
  pads=[{"at": [8, 12], "fx": "bridge", "cells": [[4, 10]]}, {"at": [2, 7], "fx": "fire", "inv": True, "cells": [[5, 3], [5, 4], [5, 5]]}],
  allow=ALLOW, stars=[S('rounds', 22, 'Vinci entro 22 round'), S('vipsafe', 0, 'Il Vulcanologo non subisce mai danni')]),
 # Mondo 10 - Occhio del Ciclone
 '10-3': dict(
  name='La staffetta del ciclone',
  desc='Ponti da abbassare, poi un fiume di fuoco, poi la fortezza. Il ciclone vuole che la tua staffetta arrivi in cima: scegli chi preme le pedane e chi corre.',
  tip='Due ponti, due pedane: apri quello che preferisci. Sull’isola di mezzo, la pedana arancio spegne il fuoco davanti alla fortezza: una pedina resta lì, le altre corrono. Il fuoco brucia 3: sono due caselle, le attraversano tutti.',
  map=["LLLL..T..LLLL", "LL....2....LL", "L.F.......F.L", "LL.........LL", "LLLLLL.LLLLLL", "LLLLLL.LLLLLL", "LLLLLL.LLLLLL", "LL.........LL", "L...F...F...L", "L...........L", "LL.........LL", "LLLLqLLLLqLLL", "LL.........LL", "L..F.....F..L", "L...........L", "LL.........LL", "LLLL..1..LLLL"],
  seed=1003, p=[["G", 6, 15], ["G", 5, 14], ["A", 7, 15], ["K", 6, 14], ["E", 7, 14], ["G", 8, 15], ["W", 4, 15]],
  e=[g('K', 5, 2), g('A', 4, 2), g('A', 8, 2), g('G', 6, 2), g('U', 9, 8)],
  coins=[6, 0], rounds=34, maxu=8, goal={"t": "reach"}, rules=RW, ai={"mode": "guard", "wake": 3},
  weather={"pool": ["sereno", "vento", "pioggia", "nebbia"]},
  pads=[{"at": [2, 14], "fx": "bridge", "cells": [[4, 11]]}, {"at": [10, 14], "fx": "bridge", "cells": [[9, 11]]}, {"at": [3, 8], "fx": "fire", "inv": True, "cells": [[6, 4], [6, 5]]}],
  allow=ALLOW, stars=[S('rounds', 26, 'Vinci entro 26 round'), S('lost', 2, 'Perdi al massimo 2 unità')]),
 '10-7': dict(
  name='Il ponte del ciclone',
  desc='Tre ponti, ma servono due pedane premute insieme per abbassarli. Oltre il canale, un fiume di fuoco e la fortezza di Bora.',
  tip='Due pedine ferme sulle due pedane azzurre tengono i tre ponti giù. Sull’isola di mezzo, una terza pedina sulla pedana arancio spegne il fuoco. Tre pedine ferme, le altre combattono: scegli quelle giuste.',
  map=["LLLL..T..LLLL", "LL....2....LL", "L.F.......F.L", "LLLLLL.LLLLLL", "LLLLLL.LLLLLL", "LLLLLL.LLLLLL", "LL.........LL", "LLLqLLqLLqLLL", "LL.........LL", "L...F...F...L", "L...........L", "L..F.....F..L", "LL.........LL", "L...........L", "L...........L", "LL.........LL", "LLLL..1..LLLL"],
  seed=1007, p=[["G", 6, 15], ["G", 5, 14], ["A", 7, 15], ["K", 6, 14], ["E", 7, 14], ["W", 5, 15], ["G", 8, 15], ["A", 4, 15]],
  e=[g('K', 4, 6), g('A', 6, 6), g('A', 3, 2), g('G', 5, 2), g('G', 7, 2)],
  coins=[7, 0], rounds=36, maxu=8, goal={"t": "reach"}, rules=R_, ai={"mode": "guard", "wake": 2},
  weather={"pool": ["sereno", "vento", "pioggia", "nebbia"]},
  pads=[{"at": [2, 10], "fx": "bridge", "cells": [[3, 7], [6, 7], [9, 7]]}, {"at": [10, 10], "fx": "bridge", "cells": [[3, 7], [6, 7], [9, 7]]}, {"at": [3, 6], "fx": "fire", "inv": True, "cells": [[6, 3], [6, 4]]}],
  allow=ALLOW, stars=[S('rounds', 28, 'Vinci entro 28 round'), S('lost', 2, 'Perdi al massimo 2 unità')]),
})

# ---- Campi del Laboratorio (lab1-lab21) al posto di livelli monotoni ----
LAB_LIVELLI.update({
 # Mondo 3 - Terre di Fuoco
 '3-1': da_lab('lab3', [S('rounds', 17, 'Vinci entro 17 round'), S('lost', 1, 'Perdi al massimo 1 unità')], full=True, drop=(3, 4), rounds=22, sea=True),
 '3-4': da_lab('lab13', [S('lost', 3, 'Perdi al massimo 3 unità'), S('kills', 11, 'Sconfiggi almeno 11 nemici')], full=True, sea=True),
 # Mondo 4 - Golfo delle Tempeste
 '4-1': da_lab('lab1', [S('rounds', 14, 'Vinci entro 14 round'), S('lost', 1, 'Perdi al massimo 1 unità')], full=True, sea=True, drop=(3, 4), rounds=20),
 '4-2': da_lab('lab8', [S('rounds', 16, 'Vinci entro 16 round'), S('vipsafe', 0, 'Il Pescatore non subisce mai danni')], full=True, sea=True),
 '4-5': da_lab('lab10', [S('rounds', 16, 'Vinci entro 16 round'), S('lost', 2, 'Perdi al massimo 2 unità')], full=True, sea=True, drop=(4,)),
 '4-6': da_lab('lab12', [S('lost', 3, 'Perdi al massimo 3 unità'), S('kills', 14, 'Sconfiggi almeno 14 nemici')], full=True, sea=True),
 # Mondo 5 - Foresta dei Sussurri
 '5-3': da_lab('lab17', [S('rounds', 20, 'Vinci entro 20 round'), S('lost', 1, 'Perdi al massimo 1 unità')], full=True, sea=True),
 '5-5': da_lab('lab19', [S('rounds', 19, 'Vinci entro 19 round'), S('lost', 2, 'Perdi al massimo 2 unità')], full=True),
 '5-7': da_lab('lab11', [S('rounds', 17, 'Vinci entro 17 round'), S('lost', 2, 'Perdi al massimo 2 unità')], full=True),
 # Mondo 6 - Altopiani del Gelo
 '6-4': da_lab('lab14', [S('rounds', 18, 'Vinci entro 18 round'), S('lost', 2, 'Perdi al massimo 2 unità')], full=True, sea=True),
 '6-6': da_lab('lab21', [S('rounds', 20, 'Vinci entro 20 round'), S('lost', 2, 'Perdi al massimo 2 unità')], full=True, drop=(4,)),
 '6-7': da_lab('lab16', [S('rounds', 17, 'Vinci entro 17 round'), S('lost', 1, 'Perdi al massimo 1 unità')], full=True),
 # Mondo 7 - Valle dei Tuoni
 '7-2': da_lab('lab4', [S('rounds', 15, 'Vinci entro 15 round'), S('lost', 1, 'Perdi al massimo 1 unità')], full=True, sea=True, drop=(4,)),
 '7-5': da_lab('lab5', [S('rounds', 14, 'Vinci entro 14 round'), S('lost', 2, 'Perdi al massimo 2 unità')], full=True, sea=True),
 # Mondo 8 - Arcipelago Spezzato
 '8-2': da_lab('lab6', [S('rounds', 15, 'Vinci entro 15 round'), S('lost', 2, 'Perdi al massimo 2 unità')], full=True, sea=True),
 '8-3': da_lab('lab9', [S('rounds', 28, 'Vinci entro 28 round'), S('lost', 2, 'Perdi al massimo 2 unità')], full=True, sea=True),
 '8-6': da_lab('lab2', [S('rounds', 15, 'Vinci entro 15 round'), S('lost', 2, 'Perdi al massimo 2 unità')], full=True, sea=True),
 '8-7': da_lab('lab20', [S('rounds', 20, 'Vinci entro 20 round'), S('lost', 2, 'Perdi al massimo 2 unità')], full=True, sea=True),
 # Mondo 9 - Cratere Antico
 '9-6': da_lab('lab18', [S('rounds', 19, 'Vinci entro 19 round'), S('lost', 2, 'Perdi al massimo 2 unità')], full=True),
 # Mondo 10 - Occhio del Ciclone
 '10-1': da_lab('lab15', [S('rounds', 17, 'Vinci entro 17 round'), S('lost', 2, 'Perdi al massimo 2 unità')], full=True, drop=(4,)),
 '10-9': da_lab('lab7', [S('rounds', 16, 'Vinci entro 16 round'), S('lost', 2, 'Perdi al massimo 2 unità')], full=True, sea=True),
})
# boss già presenti altrove: stesso disegno, nome nuovo
def _rename_boss(key, old, new, spr):
    e = LAB_LIVELLI[key]['e']
    for u in e:
        if len(u) > 3 and u[3].get('name') == old:
            u[3]['name'] = new; u[3]['spr'] = spr
for _u in LAB_LIVELLI['4-2']['p']:  # il Pescatore segue la pedina più avanzata, come gli altri personaggi da scortare
    if len(_u) > 3 and _u[3].get('vip'): _u[3]['follow'] = True
_rename_boss('5-5', 'Il Re Orso', 'Il Capobranco', 'Il Re Orso')
_rename_boss('8-7', 'Re delle Maree', 'Il Principe delle Maree', 'Re delle Maree')
_rename_boss('9-6', 'Il Gigante di cenere', 'Il Gigante dei tizzoni', 'Il Gigante di cenere')

# Mondo 7 - Valle dei Tuoni (v0.25.5): il Costruttore di ponti prende il posto del vecchio «Il ponte crollato».
# Strada lunga a settori: ogni ponte riparato scopre altra mappa (sectors). Vento che spinge in acqua come nel Laboratorio.
LAB_LIVELLI['7-3'] = da_lab('lab35', [S('rounds', 25, 'Vinci entro 25 round'), S('vipsafe', 0, 'Il Costruttore di ponti non subisce mai danni')], sea=True,
                     weather={'seq': _DUMP['lab35']['weather']['seq'], 'pool': ['sereno', 'pioggia', 'nebbia', 'vento']})

# Mondo 5 (v0.25.8): da 4 boss a 1 (resta solo il Druido Antico, 5-8). Stesse mappe del Laboratorio, obiettivo diverso:
# 5-2 elimina il branco, 5-5 tieni le stazioni sulle rapide, 5-7 raggiungi la riva oltre il ponte del troll. I vecchi boss restano come capi forti ma non sono più «il boss».
def _cambia(key, goal, righe=None, desc=None, tip=None, blurb=None):
    L = LAB_LIVELLI[key]
    L['goal'] = goal
    for u in L['e']:
        if len(u) > 3 and u[3].get('boss'):
            u[3].pop('boss', None)
    if righe:
        m = [list(r) for r in L['map']]
        for (x, y, ch) in righe: m[y][x] = ch
        L['map'] = [''.join(r) for r in m]
    if desc: L['desc'] = desc
    if tip: L['tip'] = tip
    if blurb: L['blurb'] = blurb

_cambia('5-2', dict(t='elim'), desc='Il Lupo Alfa e il suo branco stanno oltre il canale. I ponti si abbassano solo se due pedane sono premute insieme: la tua e quella del guardiano. Elimina tutto il branco.',
        blurb='Elimina il branco oltre il canale.')
_cambia('5-5', dict(t='stations', hold=2), righe=[(5, 8, 'S'), (5, 1, 'S')],
        desc='Tre isole unite da passerelle sulle rapide: la corrente butta in acqua chi si ferma sul tratto sbagliato. Tieni le due stazioni, in mezzo e in cima, dove il Capobranco ti aspetta.',
        blurb='Tieni le due stazioni sulle rapide.')
_cambia('5-7', dict(t='reach'), righe=[(4, 1, 'T'), (5, 1, 'T'), (6, 1, 'T')],
        desc='Un troll sbarra l’unico ponte lungo. C’è anche un guado nel fango, ma passa un uomo alla volta. Basta che uno dei tuoi arrivi alla riva in cima.',
        blurb='Passa il ponte del troll e raggiungi la riva in cima.')

# v0.26.0: quattro campi del Laboratorio entrano in campagna al posto di livelli piatti (stessi numeri: i progressi restano).
#  3-5 La marcia forzata (senza Annulla) · 4-5 Scegli le tue truppe (16 punti) · 5-1 L'accampamento degli orchi (nuovo nemico: l'Orco) · 6-1 Il lago che gela (gelo e disgelo animati)
_SEQ = lambda k: {'seq': _DUMP[k]['weather']['seq'], 'pool': ['sereno', 'pioggia', 'nebbia', 'vento']}
LAB_LIVELLI['3-5'] = da_lab('lab31', [S('rounds', 18, 'Vinci entro 18 round'), S('lost', 2, 'Perdi al massimo 2 unità')], sea=True, weather=_SEQ('lab31'), aBoost=0, lvl='normale')
LAB_LIVELLI['5-1'] = da_lab('lab32', [S('rounds', 16, 'Vinci entro 16 round'), S('lost', 2, 'Perdi al massimo 2 unità')], sea=True, weather=_SEQ('lab32'), aBoost=0)
LAB_LIVELLI['4-5'] = da_lab('lab33', [S('rounds', 18, 'Vinci entro 18 round'), S('lost', 3, 'Perdi al massimo 3 unità')], sea=True, weather=_SEQ('lab33'), aBoost=0, p=[['G', 4, 12], ['A', 5, 12], ['A', 6, 12], ['L', 3, 12]],
    pick={'cap': 16, 'max': 6, 'types': ['G', 'A', 'E', 'K', 'W', 'L', 'H', 'B'], 'slots': [[4, 12], [6, 12], [5, 12], [3, 12], [7, 12], [5, 11]], 'def': ['G', 'A', 'A', 'L']})
LAB_LIVELLI['6-1'] = da_lab('lab34', [S('rounds', 18, 'Vinci entro 18 round'), S('nothaw', 0, 'Nessuna unità sul ghiaccio quando il gelo finisce')], sea=True, weather=_SEQ('lab34'), aBoost=0)
