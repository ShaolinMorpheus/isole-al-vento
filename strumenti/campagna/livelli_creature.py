# -*- coding: utf-8 -*-
"""Mondi 2-10: livelli con creature selvatiche (O orso, U lupo, Z goblin, T troll, Q golem, D drago) e mappe più varie.
Questi livelli SOSTITUISCONO quelli con lo stesso id in livelli_dati / livelli_mondi4 (vedi applica() in fondo)."""
from livelli_mondi4 import lv, G, BOSS, VIP, WV, WS

WILD = dict(eNoRec=True, eNoRf=True, wild=True)
WILD_SV = dict(eNoRec=True, eNoRf=True, baseFall=True, wild=True)

def Gf(t, x, y, **k):
    return dict(t=t, at=(x, y), mode='guard', anchor='self', **k)

NEW = [
    # ---------------- MONDO 2 · Monti della Nebbia
    lv('2-4', 'Lupi della nebbia', 10, 14, 'Dalla nebbia escono i lupi, a branchi. Non li vedi finché non sono addosso: resisti fino al round 10.',
       'survive', terrain=dict(F=.08, M=.09), bands=[dict(ch='M', fy=0.35, th=1, gaps=[0.2, 0.7], gw=0)], rounds=10, coins=5, p='GGAAE',
       waves=WV((2, 'UU', [.3, .7]), (4, 'UUZ', [.15, .5, .85]), (6, 'UUUZ', [.2, .45, .7, .9]), (8, 'UUUUZZ', [.1, .3, .5, .7, .9, .5])),
       wx=['nebbia', 'nebbia', 'sereno', 'pioggia'], rules=dict(WILD_SV), ai=dict(mode='hunt'),
       stars=[('lost', 2), ('kills', 10)]),
    lv('2-7', 'Il ponte del troll', 11, 15, 'Un solo ponte attraversa il fiume e sotto c’è un troll. La Staffetta deve passare: tienila viva.',
       dict(t='reach', vip=True), terrain=dict(F=.14, M=.04), bands=[dict(ch='L', fy=0.46, th=2, gaps=[0.5], gw=0)], targets=[(0.5, 0.04)],
       rounds=16, coins=4, p=[VIP('E', 'La Staffetta', 5), 'G', 'G', 'A', 'L'],
       e=[Gf('T', 0.5, 0.36), Gf('Z', 0.3, 0.25), Gf('Z', 0.7, 0.25), Gf('U', 0.5, 0.2)],
       wx=['nebbia', 'sereno', 'pioggia'], rules=dict(WILD), ai=dict(mode='guard', wake=4)),

    # ---------------- MONDO 3 · Terre di Fuoco
    lv('3-3', 'Il drago ferito', 11, 15, 'Un drago sorvola il vulcano. Feriscilo abbastanza e scapperà: la missione sarà vinta. Attenzione al suo soffio di fuoco!',
       'elim', terrain=dict(F=.07, M=.07), vol=(0.5, 0.5), erupt=4, stations=[(0.2, 0.3)], rounds=20, coins=6, sym=False,
       p='GAEKL', e=[dict(t='D', at=(0.5, 0.12), flee=True, mode='hunt'), Gf('Z', 0.3, 0.12), Gf('Z', 0.7, 0.12)],
       wx=['sereno', 'vento', 'pioggia'], rules=dict(WILD), ai=dict(mode='hunt'), stars=[('rounds', 14), ('lost', 2)]),
    lv('3-6', 'Il Gigante di cenere', 11, 17, 'Un golem di roccia dorme sulla cenere. Non teme il fuoco e ogni colpo vale uno in meno: serve pazienza.',
       'boss', terrain=dict(F=.05, M=.10), vol=(0.5, 0.55), erupt=3, rounds=26, coins=9, p='GAELKW', sym=False,
       e=[BOSS('Q', 0.5, 0.1, 'Il Gigante di cenere', 6, 0), Gf('O', 0.25, 0.16), Gf('O', 0.75, 0.16), Gf('Z', 0.4, 0.2), Gf('Z', 0.6, 0.2)],
       wx=['sereno', 'vento', 'gelo'], stars=[('rounds', 20), ('lost', 2)]),
    lv('3-7', 'La caverna dei goblin', 12, 16, 'Una fitta rete di rocce e cunicoli, piena di goblin e di un orso che li comanda. Eliminali tutti.',
       'elim', terrain=dict(F=.04, M=.16), rounds=22, coins=5, p='GGAELK', sym=False,
       e=[Gf('Z', 0.2, 0.15), Gf('Z', 0.35, 0.1), Gf('Z', 0.5, 0.15), Gf('Z', 0.65, 0.1), Gf('Z', 0.8, 0.15), Gf('O', 0.5, 0.06), Gf('U', 0.25, 0.28), Gf('U', 0.75, 0.28)],
       wx=['sereno', 'pioggia', 'nebbia'], rules=dict(WILD), ai=dict(mode='guard', wake=3)),

    # ---------------- MONDO 4 · Golfo delle Tempeste
    lv('4-6', 'Sciame di goblin', 11, 15, 'Dalla scogliera arrivano goblin a sciami. Sono fragili ma tantissimi: resisti fino al round 12.',
       'survive', terrain=dict(F=.12, M=.03, L=.04), rounds=12, coins=8, p='GGAALH', sym=False,
       waves=WS((2, 'ZZZ', [(0.0, 0.3), (0.5, 0.0), (1.0, 0.3)]), (4, 'ZZZZ', [(0.1, 0.0), (0.4, 0.0), (0.7, 0.0), (1.0, 0.1)]),
                (6, 'ZZZUU', [(0.0, 0.4), (1.0, 0.4), (0.5, 0.0), (0.2, 0.0), (0.8, 0.0)]),
                (8, 'ZZZZOZ', [(0.0, 0.3), (1.0, 0.3), (0.5, 0.0), (0.3, 0.0), (0.7, 0.0), (0.5, 0.1)]),
                (10, 'ZZZZUUZ', [(0.0, 0.2), (1.0, 0.2), (0.5, 0.0), (0.25, 0.0), (0.75, 0.0), (0.0, 0.5), (1.0, 0.5)])),
       wx=['vento', 'pioggia', 'vento', 'sereno'], rules=dict(WILD_SV), ai=dict(mode='hunt'), stars=[('lost', 2), ('kills', 15)]),

    # ---------------- MONDO 5 · Foresta dei Sussurri
    lv('5-2', 'Il bosco dei lupi', 11, 15, 'Il branco vive nel cuore del bosco. Tra gli alberi li vedi tardi: avanza in gruppo ed eliminali.',
       'elim', terrain=dict(F=.30, M=.04), rounds=20, coins=5, p='GGAAEL', sym=False,
       e=[Gf('U', 0.25, 0.22), Gf('U', 0.5, 0.15), Gf('U', 0.75, 0.22), Gf('U', 0.35, 0.3), Gf('U', 0.65, 0.3), Gf('O', 0.5, 0.06)],
       wx=['sereno', 'nebbia', 'pioggia'], rules=dict(WILD), ai=dict(mode='guard', wake=4)),
    lv('5-4', 'Radura assediata', 11, 15, 'Una piccola radura e creature che sbucano da ogni lato del bosco. Resisti fino al round 12.',
       'survive', terrain=dict(F=.32, M=.03), blobs=[(0.5, 0.78, 3, 2.5, '.')], rounds=12, coins=8, p='GGAAEH', sym=False,
       waves=WS((2, 'UZ', [(0.0, 0.3), (1.0, 0.3)]), (4, 'UUZ', [(0.0, 0.4), (1.0, 0.4), (0.5, 0.0)]), (6, 'OUZ', [(0.0, 0.3), (1.0, 0.3), (0.5, 0.0)]),
                (8, 'UUZZ', [(0.0, 0.3), (1.0, 0.3), (0.3, 0.0), (0.7, 0.0)]), (10, 'OOUZ', [(0.0, 0.3), (1.0, 0.3), (0.3, 0.0), (0.7, 0.0)])),
       wx=['nebbia', 'sereno', 'pioggia'], rules=dict(WILD_SV), ai=dict(mode='hunt'), stars=[('lost', 2), ('kills', 11)]),
    lv('5-7', 'La tana del troll', 12, 16, 'Un troll rigenera le ferite a ogni turno: devi colpirlo forte, tutti insieme, o non cadrà mai.',
       'elim', terrain=dict(F=.24, M=.06), rounds=24, coins=6, p='GAELKH', sym=False,
       e=[Gf('T', 0.5, 0.08), Gf('O', 0.3, 0.14), Gf('O', 0.7, 0.14), Gf('U', 0.2, 0.25), Gf('U', 0.8, 0.25), Gf('Z', 0.5, 0.2)],
       wx=['sereno', 'nebbia', 'pioggia'], rules=dict(WILD), ai=dict(mode='guard', wake=4), stars=[('rounds', 18), ('lost', 2)]),

    # ---------------- MONDO 6 · Altopiani del Gelo
    lv('6-3', 'Lupi delle nevi', 11, 15, 'Dalle creste scende il branco, in ondate sempre più grosse. Resisti fino al round 11.',
       'survive', terrain=dict(F=.04, M=.12, L=.05), rounds=11, coins=7, p='GGAALH', sym=False,
       waves=WS((2, 'UU', [(0.3, 0.0), (0.7, 0.0)]), (4, 'UUU', [(0.2, 0.0), (0.5, 0.0), (0.8, 0.0)]), (6, 'UUUO', [(0.15, 0.0), (0.4, 0.0), (0.6, 0.0), (0.85, 0.0)]),
                (8, 'UUUUO', [(0.1, 0.0), (0.3, 0.0), (0.5, 0.0), (0.7, 0.0), (0.9, 0.0)])),
       wx=['gelo', 'gelo', 'nebbia', 'sereno'], rules=dict(WILD_SV), ai=dict(mode='hunt'), stars=[('lost', 2), ('kills', 10)]),
    lv('6-7', 'Il tempio di cristallo', 12, 16, 'Due golem di ghiaccio custodiscono il tempio, con i balestrieri alle spalle. Gli archi rimbalzano: usa le lame.',
       'elim', terrain=dict(F=.03, M=.09, L=.04), rounds=26, coins=8, p='GGLLKHW', sym=False,
       e=[Gf('Q', 0.4, 0.1), Gf('Q', 0.6, 0.1), Gf('B', 0.3, 0.05), Gf('B', 0.7, 0.05), Gf('G', 0.5, 0.17), Gf('L', 0.25, 0.2), Gf('L', 0.75, 0.2)],
       wx=['gelo', 'sereno', 'nebbia'], rules=dict(WILD), ai=dict(mode='guard', wake=4)),

    # ---------------- MONDO 7 · Valle dei Tuoni
    lv('7-4', 'Il branco della tempesta', 12, 16, 'Un temporale senza fine e creature a ondate: lupi, goblin e orsi. Resisti fino al round 12.',
       'survive', terrain=dict(F=.09, M=.05, L=.05), rounds=12, coins=9, p='GGAALHK', sym=False,
       waves=WV((2, 'UUZ', [.2, .5, .8]), (4, 'OUZ', [.2, .5, .8]), (6, 'UUUZZ', [.1, .3, .5, .7, .9]), (8, 'OOUU', [.2, .4, .6, .8]),
                (10, 'OTUUZ', [.15, .35, .5, .65, .85])),
       wx=['pioggia', 'pioggia', 'pioggia', 'vento'], rules=dict(WILD_SV), ai=dict(mode='hunt'), stars=[('lost', 2), ('kills', 14)]),
    lv('7-7', 'La cavalcata del drago', 13, 17, 'Il drago, schiavo di una scheggia, è tornato nella valle: vola sopra i laghi e soffia fuoco in linea. Feriscilo e fuggirà.',
       'elim', terrain=dict(F=.07, M=.05, L=.08), rounds=28, coins=9, p='GAELKWHB', sym=False,
       e=[Gf('D', 0.5, 0.1, flee=True), Gf('T', 0.3, 0.16), Gf('T', 0.7, 0.16), Gf('O', 0.5, 0.22), Gf('U', 0.2, 0.28), Gf('U', 0.8, 0.28)],
       wx=['pioggia', 'sereno', 'vento'], rules=dict(WILD), ai=dict(mode='guard', wake=5), stars=[('rounds', 22), ('lost', 3)]),

    # ---------------- MONDO 8 · Arcipelago Spezzato
    lv('8-7', 'L’isola dei goblin', 12, 17, 'Un’isola pullula di goblin e di un troll che li guida. Sbarca, tieni il fronte ed eliminali.',
       'elim', terrain=dict(F=.14, M=.05, L=.06), bands=[dict(ch='L', fy=0.55, th=1, gaps=[0.2, 0.8], gw=0)], rounds=26, coins=8, p='GAELKWH', sym=False,
       e=[Gf('T', 0.5, 0.08), Gf('Z', 0.25, 0.14), Gf('Z', 0.4, 0.2), Gf('Z', 0.6, 0.2), Gf('Z', 0.75, 0.14), Gf('Z', 0.5, 0.28), Gf('U', 0.2, 0.3), Gf('U', 0.8, 0.3)],
       wx=['sereno', 'vento', 'pioggia'], rules=dict(WILD), ai=dict(mode='guard', wake=4)),

    # ---------------- MONDO 9 · Cratere Antico
    lv('9-4', 'Gli spiriti di roccia', 12, 16, 'Dal cratere si staccano golem di pietra: il fuoco non li tocca. Resisti fino al round 12.',
       'survive', terrain=dict(F=.05, M=.09), vol=(0.5, 0.5), erupt=3, rounds=12, coins=9, p='GGAALHK', sym=False,
       waves=WV((2, 'QZ', [.3, .7]), (4, 'QUU', [.15, .5, .85]), (6, 'QQZZ', [.2, .4, .6, .8]), (8, 'QOUU', [.15, .4, .6, .85]), (10, 'QQTUU', [.1, .3, .5, .7, .9])),
       wx=['sereno', 'vento', 'pioggia'], rules=dict(WILD_SV), ai=dict(mode='hunt'), stars=[('lost', 2), ('kills', 11)]),
    lv('9-6', 'Le fucine dei golem', 13, 17, 'Tre golem e due troll lavorano alla forgia. Colpiscili tutti insieme: i troll guariscono, i golem no.',
       'elim', terrain=dict(F=.05, M=.1), vol=(0.5, 0.5), erupt=3, rounds=28, coins=10, p='GAELKWH', sym=False,
       e=[Gf('Q', 0.3, 0.12), Gf('Q', 0.5, 0.08), Gf('Q', 0.7, 0.12), Gf('T', 0.25, 0.22), Gf('T', 0.75, 0.22), Gf('Z', 0.5, 0.2)],
       wx=['sereno', 'vento', 'gelo'], rules=dict(WILD), ai=dict(mode='guard', wake=4)),

    # ---------------- MONDO 10 · Occhio del Ciclone
    lv('10-8', 'Libera il drago', 13, 17, 'Il drago, prigioniero della scheggia, fugge verso la fortezza del Signore dei Venti: raggiungilo e liberalo prima che si ritiri. Non va ucciso. Eruzioni, vento e creature in mezzo.',
       'elim', terrain=dict(F=.07, M=.06, L=.04), vol=(0.5, 0.5), erupt=3, rounds=24, coins=10, p='GAELKWHB', sym=False,
       e=[dict(t='D', at=(0.5, 0.1), flee=True, mode='hunt'), Gf('T', 0.3, 0.16), Gf('T', 0.7, 0.16), Gf('Q', 0.5, 0.2), Gf('U', 0.2, 0.26), Gf('U', 0.8, 0.26), Gf('O', 0.5, 0.28)],
       wx=['sereno', 'vento', 'pioggia', 'gelo'], rules=dict(WILD), ai=dict(mode='guard', wake=5), stars=[('rounds', 18), ('lost', 3)]),
]

def applica(specs):
    nuovi = {s['id']: s for s in NEW}
    out = [nuovi.pop(s['id'], s) for s in specs]
    assert not nuovi, 'id non trovati: %s' % list(nuovi)
    # ritocchi: creature a guardia dei boss già esistenti
    for s in out:
        if s['id'] == '5-8': s['e'] += [Gf('O', 0.3, 0.22), Gf('O', 0.7, 0.22)]
        if s['id'] == '10-10': s['e'] += [dict(t='D', at=(0.5, 0.24), flee=True, mode='hunt')]
    return out
