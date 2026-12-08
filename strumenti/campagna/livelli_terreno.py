"""Terreno speciale (v0.16.5): fango (B, costa 2 passi) e strada (R, +1 passo a chi inizia il turno li').
Si applica ai livelli ancora senza boss, lontano da basi, stazioni, bersagli e truppe iniziali. Deterministico."""
class _R:
    def __init__(self, s): self.s = s
    def __call__(self):
        self.s = (self.s * 1103515245 + 12345) & 0x7fffffff
        return self.s / 0x7fffffff

def applica_terreno(levels):
    rnd = _R(7)
    for l in levels:
        if l['id'] in ('1-1', '1-2') or (l.get('goal') or {}).get('t') == 'boss' or l['n'] < 3:
            continue
        H, W = len(l['map']), len(l['map'][0])
        g = [list(r) for r in l['map']]
        pts = [(u[1], u[2]) for u in (l.get('p') or []) + (l.get('e') or [])]
        for w in (l.get('waves') or []):
            pts += [(a[0], a[1]) for a in (w.get('at') or [])]
        def occ(x, y):
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    a, b = x + dx, y + dy
                    if 0 <= a < W and 0 <= b < H and g[b][a] in 'S12TVL': return True
            return any(abs(px - x) + abs(py - y) <= 1 for px, py in pts)
        wd, n = l['world'], l['n']
        use_mud = wd in (2, 4, 5, 8, 9) or (n % 4 == 0 and wd != 1)
        use_road = wd in (1, 3, 6, 7, 10) and n % 2 == 1
        if use_mud:
            for _ in range(2):
                for _t in range(40):
                    x = 1 + int(rnd() * (W - 2)); y = 2 + int(rnd() * (H - 4))
                    cells = [(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)][:2 + int(rnd() * 3)]
                    if all(a < W and b < H and g[b][a] == '.' and not occ(a, b) for a, b in cells):
                        for a, b in cells: g[b][a] = 'B'
                        break
        if use_road:
            y0 = next((i for i, r in enumerate(g) if '1' in r), -1)
            if y0 >= 0:
                x0 = g[y0].index('1'); d = -1 if y0 > H / 2 else 1; y = y0 + d; k = 0
                while 0 <= y < H and k < 5:
                    if g[y][x0] == '.' and not occ(x0, y): g[y][x0] = 'R'; k += 1
                    elif g[y][x0] != '.': break
                    y += d
        l['map'] = [''.join(r) for r in g]
    return levels
