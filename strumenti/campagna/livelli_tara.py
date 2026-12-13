# -*- coding: utf-8 -*-
"""Taratura finale dei livelli (si applica DOPO la generazione e le meccaniche).
Qui stanno tutti i ritocchi di bilanciamento, in un punto solo, così si vedono e si cambiano facilmente.
Si misurano con strumenti/bilanciamento/prova.py (vedi LEGGIMI.md lì accanto).

  SURV    : livelli «Resisti» - gradino della scala SURV_SCALA (nemici in più in ogni ondata, vita e attacco in più).
  TARA[id]: ritocchi di un singolo livello
      drop=[i,...]   toglie i nemici con quegli indici (nell'elenco del livello)
      ebh/eba=n      vita/attacco in più (o in meno se negativo) a tutti i nemici normali
      boss_bh/boss_ba=n   idem solo per il boss
      rounds/coins=n round in più / monete di partenza in più
      alta=n         (Stazioni/Sterminio) in Alta i nemici hanno n vita in più e n/2 attacco in più, oltre al bonus del mondo
"""
# Scala di intensità (nemici in più per ondata, vita in più, attacco in più) e quale gradino usa ogni livello «Resisti».
# I gradini sono stati scelti con la prova automatica: ognuno è il più duro che lascia ~65% di vittorie senza potenziamenti.
SURV_SCALA = [(2, 0, 0), (3, 0, 0), (4, 0, 0), (4, 1, 0), (5, 1, 0), (5, 1, 1), (6, 1, 1), (6, 2, 1), (7, 2, 1), (8, 2, 1), (8, 3, 1), (9, 3, 2)]
SURV = {'1-4': 5, '2-4': 4, '3-4': 9, '4-2': 5, '4-6': 9, '5-4': 5, '6-3': 3, '6-8': 4, '7-4': 5, '8-4': 2, '8-8': 2, '9-4': 9, '9-7': 5, '10-4': 8}

TARA = {
    # --- livelli troppo duri anche con tutti i potenziamenti, o che senza potenziamenti non si vincono quasi mai
    '1-5': dict(drop=[2, 3, 4], ebh=-2, rounds=4),
    '1-6': dict(drop=[2, 4]),
    '2-3': dict(ebh=-1),
    '2-5': dict(drop=[3, 4, 5], rounds=3),
    '2-7': dict(drop=[1, 2, 3], ebh=-1, rounds=3),
    '4-4': dict(drop=[3], ebh=-1),
    '6-4': dict(ebh=-1),
    '6-7': dict(drop=[0], ebh=-1),
    '7-3': dict(ebh=-1),
    '7-7': dict(drop=[3], ebh=-1),
    '8-6': dict(ebh=-1),
    '9-6': dict(drop=[2], ebh=-1),
    '10-3': dict(drop=[4, 5, 6], ebh=-1, rounds=3),
    '10-8': dict(drop=[2, 6], ebh=-1),
    '10-9': dict(drop=[8, 9], ebh=-1),
    # --- boss che con il giocatore automatico non si battono nemmeno in Facile (quelli sotto il 60% di vittorie)
    '1-8': dict(boss_bh=-4),
    '2-8': dict(boss_bh=-2, boss_ba=-1),
    '5-8': dict(boss_bh=-11, boss_ba=-1, drop=[5, 6]),
    '6-9': dict(boss_bh=-14, boss_ba=-2, drop=[1, 5, 6]),
    '7-8': dict(boss_bh=-12, drop=[1, 5]),
    '8-9': dict(boss_bh=-9),
    '10-5': dict(boss_bh=-5),
    '10-10': dict(boss_bh=-10, boss_ba=-1, drop=[8]),
}

# Ritocchi della difficoltà Alta per livello (vedi «alta=n» sopra): servono ai livelli che il giocatore automatico vince sempre anche in Alta.
ALTA_BOOST = {"1-2": 4, "1-3": 1, "1-5": -1, "1-7": 2, "2-2": 3, "3-2": 3, "3-3": 9, "3-5": 3, "4-3": 1, "4-5": 4, "5-5": -3, "6-6": 1, "7-1": 1, "7-2": 3, "7-5": 4, "7-7": 1, "8-2": 2, "8-5": 2, "9-5": 1, "10-1": 1, "10-2": 2, "10-6": 3, "6-4": -5, "9-6": -3, "10-9": -7, "6-7": -1, "10-8": -1, "2-6": 1, "4-1": -1}
for _i, _n in ALTA_BOOST.items():
    TARA.setdefault(_i, {})['alta'] = _n

def _ex(u):
    if len(u) < 4 or not isinstance(u[3], dict):
        u[:] = u[:3] + [{}]
    return u[3]

def _star_kills(lv, n):
    for s in lv.get('stars', []):
        if s['t'] == 'kills':
            s['v'] = max(5, round(n * .6)); s['txt'] = 'Sconfiggi almeno %d nemici' % s['v']

def _surv(lv):
    ex, bh, ba = SURV_SCALA[SURV.get(lv['id'], 0)]
    if (lv.get('rules') or {}).get('wild'): ex = max(2, round(ex * .4))   # bestie selvatiche: ondate piu' piccole (prima erano sciami, e il turno del computer durava una vita)
    n = 0
    for wave in lv.get('waves', []):
        base = [list(u) for u in wave['u']]
        for i in range(ex):
            s = base[i % len(base)]
            wave['u'].append([s[0], dict(s[1]) if len(s) > 1 and isinstance(s[1], dict) else {}])
        for u in wave['u']:
            if len(u) < 2 or not isinstance(u[1], dict): u[:] = [u[0], {}]
            if bh: u[1]['bh'] = u[1].get('bh', 0) + bh
            if ba: u[1]['ba'] = u[1].get('ba', 0) + ba
        n += len(wave['u'])
    _star_kills(lv, n)

def applica_tara(levels):
    for lv in levels:
        if (lv.get('goal') or {}).get('t') == 'survive' and lv.get('waves'):
            _surv(lv)
        t = TARA.get(lv['id'])
        if not t: continue
        es = lv['e']
        for u in es: _ex(u)
        if t.get('drop'):
            keep = [u for i, u in enumerate(es) if i not in t['drop']]
            lv['e'] = es = keep
        for u in es:
            ex = u[3]
            if ex.get('boss'):
                if t.get('boss_bh'): ex['bh'] = max(0, ex.get('bh', 0) + t['boss_bh'])
                if t.get('boss_ba'): ex['ba'] = max(0, ex.get('ba', 0) + t['boss_ba'])
            else:
                if t.get('ebh'): ex['bh'] = ex.get('bh', 0) + t['ebh']
                if t.get('eba'): ex['ba'] = ex.get('ba', 0) + t['eba']
        if t.get('alta'): lv['aBoost'] = t['alta']
        if t.get('rounds'): lv['rounds'] += t['rounds']
        if t.get('coins'): lv['coins'][0] += t['coins']
    return levels
