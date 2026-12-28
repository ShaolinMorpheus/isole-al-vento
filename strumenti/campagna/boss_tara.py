"""Vita dei boss e livelli ritoccati dopo le prove col bot (dicembre 2026).
Valori assoluti: si può rilanciare quante volte si vuole.  python3 boss_tara.py"""
import json, os
P = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../godot-3d/data/levels.json')
BH = {'1-8': 9, '2-4': 6, '2-8': 16, '3-4': 13, '3-8': 22, '4-7': 30, '5-8': 20, '6-9': 30, '7-8': 23, '8-5': 8, '8-9': 18, '9-4': 9, '9-8': 31, '10-5': 29, '10-10': 32}
ROUNDS = {'8-5': 30}
# sopravvivenza: quanti nemici per ondata (erano 59-71 in tutto contro 8 pedine)
ONDE = {'6-8': [4, 5, 5, 5, 6, 6], '8-4': [4, 4, 5, 5, 5], '8-8': [3, 3, 4, 4, 4, 4], '9-7': [5, 5, 5, 6, 6, 7], '10-4': [5, 5, 6, 6, 7, 7]}
# stella «perdi al massimo N»: con le mosse dei boss 2 era irraggiungibile
PERSE = {'5-8': 3, '6-9': 3, '7-8': 4, '8-5': 3, '8-9': 4, '9-4': 3, '10-5': 4, '10-10': 4, '6-8': 4, '8-4': 4, '8-8': 4, '9-7': 4, '10-4': 4}
VIP = {'3-7': 5, '4-2': 14}
if __name__ == '__main__':
    raw = open(P, encoding='utf8').read(); L = json.loads(raw)
    for k, v in BH.items():
        for u in L[k]['e']:
            if len(u) > 3 and u[3].get('boss'): u[3]['bh'] = v
    for k, v in ROUNDS.items(): L[k]['rounds'] = v
    for k, v in ONDE.items():
        for w, n in zip(L[k]['waves'], v): w['u'] = w['u'][:n]
        tot = sum(len(w['u']) for w in L[k]['waves'])
        for s in L[k]['stars']:
            if s['t'] == 'kills': s['v'] = max(5, round(tot * .6)); s['txt'] = 'Sconfiggi almeno %d nemici' % s['v']
    for k, v in VIP.items():
        for u in L[k]['p']:
            if len(u) > 3 and u[3].get('vip'): u[3]['bh'] = v
    for k, v in PERSE.items():
        for s in L[k]['stars']:
            if s['t'] == 'lost': s['v'] = v; s['txt'] = 'Perdi al massimo %d unità' % v
    # 4-2: i selvatici senza bonus; 8-8: marea più lenta e qualche moneta in più
    for w in L['4-2']['waves']:
        for u in w['u']: u[1] = {}
        w['u'] = w['u'][:2]
    M = L['8-8']; M['flood']['every'] = 4; M['coins'] = [13, 0]
    M['desc'] = M['desc'].replace('ogni 3 round', 'ogni 4 round')
    ind = 1 if raw[1] == '\n' and raw[2] == ' ' and raw[3] != ' ' else None
    open(P, 'w', encoding='utf8').write(json.dumps(L, ensure_ascii=False, indent=ind, separators=None if ind else (',', ':') if '": ' not in raw[:300] else None))
