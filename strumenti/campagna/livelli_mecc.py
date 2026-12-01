"""Meccaniche nuove della campagna (caselle speciali, nebbia, missioni, eventi, alleati).

Si applica a ogni livello già generato (dict `lv`), in modo deterministico: stesso livello -> stesso risultato.
Se una missione non trova uno schema valido (es. nessun percorso), il livello resta com'era.
"""
import random
from collections import deque

WALK = set('.FSTP12C')
DIRS4 = ((1, 0), (-1, 0), (0, 1), (0, -1))

# caselle speciali: id -> (tipo, quante)
SPECIALI = {
    '4-1': [('cur', 2)], '4-3': [('cur', 2)], '8-1': [('cur', 2)], '8-5': [('cur', 2)],
    '6-1': [('ice', 5)], '6-4': [('ice', 6)], '6-6': [('ice', 6)], '2-6': [('ice', 4)],
    '10-1': [('vor', 1)], '10-2': [('vor', 1)], '10-6': [('vor', 2)], '10-3': [('vor', 1)],
    '3-1': [('lava', 3)], '3-5': [('lava', 4)], '9-1': [('lava', 3)], '9-5': [('lava', 4)], '9-6': [('lava', 4)],
}
NOTE_SP = {
    'cur': 'Le frecce azzurre sono correnti: a fine round spingono di una casella.',
    'ice': 'Le caselle di ghiaccio fanno scivolare fino a 3 caselle nella direzione del passo.',
    'vor': 'I vortici viola si collegano a coppie: entrando in uno, esci dall’altro.',
    'lava': 'La lava arancione toglie 1 vita a fine round a chi ci resta sopra.',
}
# drago: sputa fuoco su una striscia di caselle (avviso un round prima, a fine round ferisce tutti e brucia il terreno)
DRAGHI = {
    '3-3': dict(from_=2, every=4, len=8, dmg=2), '3-4': dict(from_=2, every=3, len=10, dmg=3), '3-8': dict(from_=3, every=4, len=10, dmg=3),
    '7-7': dict(from_=2, every=3, len=10, dmg=3), '10-8': dict(from_=2, every=3, len=10, dmg=3), '10-10': dict(from_=3, every=4, len=10, dmg=3),
}
NEBBIA = {'7-5': 3, '6-6': 3, '9-5': 3, '5-5': 3}
EVENTI = {
    '1-7': [dict(r=6, wx='pioggia', msg='Burrasca improvvisa!')],
    '2-5': [dict(r=7, wx='nebbia', msg='La nebbia cala di colpo!')],
    '2-8': [dict(r=9, wx='gelo', msg='Gelo improvviso!')],
    '3-3': [dict(r=6, wx='vento', dir='E', msg='Colpo di vento!')],
    '4-4': [dict(r=8, wx='pioggia', msg='Scroscio improvviso!')],
    '5-8': [dict(r=8, wx='nebbia', msg='Nebbia nel bosco!')],
    '6-5': [dict(r=9, wx='gelo', msg='Il gelo si richiude!')],
    '7-1': [dict(r=9, wx='vento', dir='O', msg='Raffica improvvisa!')],
    '8-1': [dict(r=8, wx='pioggia', msg='Temporale a sorpresa!')],
    '10-3': [dict(r=8, wx='nebbia', msg='La nebbia cala di colpo!')],
    '10-7': [dict(r=10, wx='vento', dir='N', msg='Tramontana improvvisa!')],
}


def _walk(rows, x, y):
    return 0 <= y < len(rows) and 0 <= x < len(rows[0]) and rows[y][x] in WALK


def _bfs(rows, start, bad=lambda x, y: False):
    seen = {start}; q = deque([start])
    while q:
        x, y = q.popleft()
        for dx, dy in DIRS4:
            n = (x + dx, y + dy)
            if n not in seen and _walk(rows, *n) and not bad(*n):
                seen.add(n); q.append(n)
    return seen


def _find(rows, ch):
    for y, r in enumerate(rows):
        if ch in r: return (r.index(ch), y)
    return None


def _used(lv):
    u = {(q[1], q[2]) for q in lv['p'] + lv['e']}
    u |= {tuple(c) for c in lv['goal'].get('cells', [])}
    return u


def _free_cells(lv, rnd, ymin=0.0, ymax=1.0, avoid=3, plain=True):
    rows = lv['map']; h = len(rows); w = len(rows[0])
    b0, b1 = _find(rows, '1'), _find(rows, '2')
    used = _used(lv)
    out = []
    for y in range(h):
        if not (ymin * h <= y <= ymax * h): continue
        for x in range(w):
            if rows[y][x] != '.' if plain else rows[y][x] not in '.F': continue
            if (x, y) in used: continue
            if b0 and abs(x - b0[0]) + abs(y - b0[1]) < avoid: continue
            if b1 and abs(x - b1[0]) + abs(y - b1[1]) < avoid: continue
            out.append((x, y))
    rnd.shuffle(out)
    return out


def _speciali(lv, rnd):
    spec = SPECIALI.get(lv['id'])
    if not spec: return
    sp = []; take = set(); used = _used(lv); notes = []
    for kind, n in spec:
        cand = _free_cells(lv, rnd, 0.25, 0.75)
        cand = [c for c in cand if c not in take]
        if kind == 'cur':
            # due piccoli tratti di corrente in direzioni opposte, in orizzontale
            made = 0
            for (x, y) in cand:
                d = 'E' if made == 0 else 'O'
                seg = [(x + i, y) for i in range(3)]
                if all(c in cand for c in seg) and not any(c in take for c in seg):
                    for c in seg: sp.append([c[0], c[1], 'cur', d]); take.add(c)
                    made += 1
                    if made >= n: break
        elif kind == 'vor':
            for k in range(n):
                cs = [c for c in cand if c not in take]
                a = next((c for c in cs), None)
                if not a: break
                b = next((c for c in cs if abs(c[0] - a[0]) + abs(c[1] - a[1]) >= 6), None)
                if not b: break
                sp.append([a[0], a[1], 'vor', k + 1]); sp.append([b[0], b[1], 'vor', k + 1]); take |= {a, b}
        else:
            for c in [c for c in cand if c not in take][:n]:
                sp.append([c[0], c[1], kind]); take.add(c)
    if sp:
        lv['sp'] = sp
        lv['desc'] += ' ' + ' '.join(NOTE_SP[k] for k in sorted({s[2] for s in sp}))


def _faro(lv, rnd):
    rows = lv['map']; b0 = _find(rows, '1')
    cand = [c for c in _free_cells(lv, rnd, 0.55, 0.9, avoid=2, plain=False) if abs(c[0] - b0[0]) + abs(c[1] - b0[1]) <= 4]
    if not cand: return
    x, y = cand[0]
    lv['p'].append(['G', x, y, dict(vip=True, name='Faro', still=True, bh=8)])
    lv['mk'] = 'faro'
    lv['desc'] = 'Il Faro guida le navi nella tempesta e non può muoversi. Difendilo per tutto il tempo: se cade, la missione è fallita. Il nemico arriva a ondate.'
    lv['tip'] = 'Tieni le tue unità attorno al Faro: chi lo colpisce non deve poterlo raggiungere.'
    lv['stars'] = [lv['stars'][0], dict(t='vipsafe', v=0, txt='Il Faro non subisce mai danni')]


def _marea(lv, rnd):
    lv['flood'] = dict(every=3, stop=3)
    lv['mk'] = 'marea'
    lv['desc'] += ' La marea sale dal basso: ogni 3 round una riga di campo finisce sott’acqua (−2 vita a chi c’è sopra). Risali verso l’alto.'
    w = dict(lv.get('weather') or {})
    if 'pool' in w: w['pool'] = [p for p in w['pool'] if p != 'gelo']
    lv['weather'] = w


def _contrabbando(lv, rnd):
    rows = lv['map']; c0 = lv['goal']['cells'][0]
    cand = [c for c in _free_cells(lv, rnd, 0.0, 0.5, avoid=3) if abs(c[0] - c0[0]) + abs(c[1] - c0[1]) >= 4]
    if not cand: return
    lv['goal']['cells'] = [list(c0), list(cand[0])]; lv['goal']['n'] = 2
    lv['mk'] = 'contrabbando'
    lv['desc'] = 'Due casse di contrabbando sono nascoste sulla riva nemica. Portale alla tua base una alla volta: chi porta una cassa rallenta di un passo. La seconda compare dopo la prima consegna.'
    lv['rounds'] += 6
    lv['stars'] = [(dict(s, v=s['v'] + 6, txt=s['txt'].replace(str(s['v']), str(s['v'] + 6))) if s['t'] == 'rounds' else s) for s in lv['stars']]


def _ostaggio(lv, rnd):
    rows = lv['map']; b0, b1 = _find(rows, '1'), _find(rows, '2')
    reach0 = _bfs(rows, b0)
    cand = [c for c in _free_cells(lv, rnd, 0.0, 0.45, avoid=3, plain=False) if c in reach0]
    # meta: una casella libera accanto alla tua base
    used = _used(lv)
    ring = sorted(((b0[0] + dx, b0[1] + dy) for dx in range(-2, 3) for dy in range(-2, 3) if 0 < abs(dx) + abs(dy) <= 2), key=lambda c: abs(c[0] - b0[0]) + abs(c[1] - b0[1]))
    goal = next((c for c in ring if _walk(rows, *c) and c not in used and rows[c[1]][c[0]] == '.'), None)
    if not cand or not goal: return
    x, y = cand[0]
    lv['p'].append(['E', x, y, dict(vip=True, capt=True, name='Il prigioniero', bh=2)])
    lv['goal'] = dict(t='reach', vip=True, cells=[list(goal)])
    lv['mk'] = 'ostaggio'
    lv['desc'] = 'Un prigioniero è legato nell’accampamento nemico. Raggiungilo con una tua unità per liberarlo, poi riportalo alla tua base: se cade, la missione è fallita.'
    lv['tip'] = 'Il prigioniero non si muove finché un tuo compagno non gli è accanto.'
    lv['rounds'] += 5
    lv['stars'] = [lv['stars'][0], dict(t='vipsafe', v=0, txt='Il prigioniero non subisce danni')]
    lv['stars'] = [(dict(s, v=s['v'] + 5, txt=s['txt'].replace(str(s['v']), str(s['v'] + 5))) if s['t'] == 'rounds' else s) for s in lv['stars']]


def _silenzio(lv, rnd):
    rows = lv['map']; b0 = _find(rows, '1')
    R = 2
    foes = [(q[1], q[2]) for q in lv['e']]
    near = lambda x, y: any(abs(x - a) + abs(y - b) <= R for a, b in foes)
    reach0 = _bfs(rows, b0, near)
    h = len(rows)
    cand = [(x, y) for (x, y) in reach0 if y <= h * 0.45 and not near(x, y) and (x, y) not in _used(lv)]
    if not cand: return
    cand.sort(key=lambda c: (c[1], rnd.random()))
    lv['goal'] = dict(t='reach', cells=[list(cand[0])])
    lv['rules'] = dict(lv.get('rules') or {}, stealth=R)
    lv['ai'] = dict(mode='guard', wake=1)
    lv['mk'] = 'silenzio'
    lv['desc'] = 'Le guardie dormono. Raggiungi la meta senza farti vedere: se una tua unità arriva a ' + str(R) + ' caselle da una guardia, scatta l’allarme e la missione è fallita.'
    lv['tip'] = 'Cerca il percorso lontano dalle guardie: boschi e rocce ti aiutano ad aggirarle.'
    lv['stars'] = [lv['stars'][0], dict(t='lost', v=0, txt='Non perdere nessuna unità')]
    lv['rounds'] = max(lv['rounds'], 20)


def _tesoro(lv, rnd):
    rows = lv['map']; b0 = _find(rows, '1')
    reach0 = _bfs(rows, b0)
    cand = [c for c in _free_cells(lv, rnd, 0.15, 0.75, avoid=3, plain=False) if c in reach0]
    pick = []
    for c in cand:
        if all(abs(c[0] - p[0]) + abs(c[1] - p[1]) >= 4 for p in pick): pick.append(c)
        if len(pick) == 3: break
    if len(pick) < 3: return
    lv['goal'] = dict(t='reach', all=True, hidden=True, cells=[list(c) for c in pick])
    lv['mk'] = 'tesoro'
    lv['desc'] = 'Tre forzieri sono nascosti nella caverna. Avvicinati a 2 caselle per vederli, poi raccoglili con una tua unità, in qualunque ordine. I goblin ti danno la caccia.'
    lv['rounds'] += 4
    lv['stars'] = [(dict(s, v=s['v'] + 4, txt=s['txt'].replace(str(s['v']), str(s['v'] + 4))) if s['t'] == 'rounds' else s) for s in lv['stars']]


def _alleato(lv, rnd):
    rows = lv['map']; b0 = _find(rows, '1')
    reach0 = _bfs(rows, b0)
    cand = [c for c in _free_cells(lv, rnd, 0.2, 0.5, avoid=3, plain=False) if c in reach0]
    if not cand: return
    x, y = cand[0]
    lv['p'].append(['H', x, y, dict(capt=True, name='Guaritore prigioniero')])
    lv['mk2'] = 'alleato'
    lv['desc'] += ' Nel bosco c’è un Guaritore prigioniero: avvicinati con una tua unità per liberarlo, si unirà a te.'


MISSIONI = {'4-2': _faro, '8-8': _marea, '5-6': _contrabbando, '5-7': _ostaggio, '7-6': _silenzio, '3-7': _tesoro, '5-2': _alleato}


def applica(lv):
    rnd = random.Random(hash(lv['id']) & 0xffff if False else sum(ord(c) * (i + 3) for i, c in enumerate(lv['id'])))
    before = repr(lv)
    if lv['id'] in MISSIONI: MISSIONI[lv['id']](lv, rnd)
    _speciali(lv, rnd)
    if lv['id'] in DRAGHI:
        d = dict(DRAGHI[lv['id']]); d['from'] = d.pop('from_')
        lv['dragon'] = d
        lv['desc'] += ' Il drago vola sopra il campo: le caselle segnate sono la sua prossima striscia di fuoco, ferisce tutti e brucia il terreno.'
    if lv['id'] in NEBBIA:
        lv['rules'] = dict(lv.get('rules') or {}, fog=NEBBIA[lv['id']])
        lv['desc'] += ' Nebbia di guerra: vedi solo a ' + str(NEBBIA[lv['id']]) + ' caselle dalle tue unità.'
    if lv['id'] in EVENTI:
        lv['events'] = EVENTI[lv['id']]
        lv['desc'] += ' Attenzione: a metà partita il meteo può cambiare di colpo.'
    return lv
