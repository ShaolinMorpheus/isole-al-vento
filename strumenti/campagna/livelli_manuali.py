# -*- coding: utf-8 -*-
"""Livelli disegnati a mano (v0.23.3): sostituiscono quelli generati con lo stesso id. Si applicano per ULTIMI
(dopo meccaniche, terreno e taratura), quindi la taratura automatica non li tocca. Nascono dai campi del Laboratorio
con pedane (pedane = ponti levatoi e fuoco che si attivano con una pedina sopra; `q` = foglia di ponte a pedana)."""

def S(t, v, txt): return {'t': t, 'v': v, 'txt': txt}
ALLOW = ["G", "A", "E", "L", "W"]

MANUALI = {
 '1-1': dict(  # v0.25.0: il primo campo ha un laghetto da aggirare (stesso resto)
  desc='Il tuo primo campo, piccolo e tranquillo, con un laghetto da aggirare. Due stazioni meteo, poche unità e cielo sereno.',
  map=["M..2..F",".....FF","......F",".S.....","..LL...","..L..S.","F......","FF.....","F..1..M"]),
 '1-2': dict(
  name='Il primo ponte',
  desc='Un canale taglia l’isola in due e il ponte è alzato. Il nemico presidia l’altra riva: apri la strada e tieni le due stazioni.',
  tip='Il quadrato azzurro è una pedana: finché una tua pedina ci resta sopra, il ponte è abbassato. Lascia lì una pedina, e passa con le altre.',
  map=["LL..2..LL","L.F...F.L","L.......L","LL..S..LL","L.......L","LL.....LL","LLLLqLLLL","LL.....LL","L..F.F..L","L...S...L","L.......L","L.F...F.L","LL..1..LL"],
  seed=102, p=[["G",3,11],["A",5,11],["E",4,10]],
  e=[["G",4,2,{}],["A",3,1,{}],["E",5,1,{}]],
  coins=[3,0], rounds=16, goal={"t":"stations","hold":2}, rules={"eNoRec":True,"eNoRf":True},
  ai={"mode":"stations"}, lvl='facile', weather={"pool":["sereno"],"seq":["sereno","sereno","sereno","sereno"]},
  allow=["G","A","E"], stars=[S('rounds',10,'Vinci entro 10 round'),S('lost',1,'Perdi al massimo 1 unità')],
  pads=[{"at":[1,10],"fx":"bridge","cells":[[4,6]]}]),
 '1-5': dict(
  name='Il cancello dell’orso',
  desc='Il Re Orso e il suo branco vivono oltre un unico ponte, alzato. Si abbassa solo se due pedane lontane sono premute insieme.',
  tip='Servono due pedine ferme, una su ogni pedana: il ponte resta giù finché ci stanno sopra. Le bestie non si muovono finché non ti avvicini troppo. Il Re Orso, ferito, si arrabbia.',
  map=["LLL.....LLL","LL..F.F..LL","L....2....L","L.........L","LL.......LL","LLLLLqLLLLL","LL.......LL","L...F.F...L","L.........L","L.........L","L..F...F..L","L.........L","LL.......LL","L.........L","LLL..1..LLL"],
  seed=105, p=[["G",5,13],["G",4,12],["A",6,13],["E",4,13],["L",6,12]],
  e=[["O",5,2,{"name":"Il Re Orso","spr":"Il Re Orso","bh":-3,"mode":"guard","anchor":[5,2],"wake":3}],["U",4,3,{"spr":"cinghiale","mode":"guard","anchor":[4,3],"wake":3}],["U",6,3,{"spr":"cinghiale","mode":"guard","anchor":[6,3],"wake":3}],["Z",3,2,{"mode":"guard","anchor":[3,2]}]],
  coins=[6,0], rounds=26, goal={"t":"elim"}, rules={"eNoRec":True,"eNoRf":True,"wild":True},
  ai={"mode":"guard","wake":4}, lvl='normale', weather={"pool":["sereno","sereno","pioggia"]},
  allow=ALLOW, stars=[S('rounds',18,'Vinci entro 18 round'),S('lost',1,'Perdi al massimo 1 unità')],
  pads=[{"at":[1,9],"fx":"bridge","cells":[[5,5]]},{"at":[9,9],"fx":"bridge","cells":[[5,5]]}], aBoost=-1),
 '1-6': dict(
  name='Il mercante e il faro',
  desc='Un mercante amico di Ginevra deve portare le sue casse al faro, dall’altra parte dell’isola. Non lo muovi tu: ti segue da solo. Apri la strada e abbassa il ponte.',
  tip='Il Mercante cammina dietro la tua pedina più avanzata e non si getta tra i nemici: fai piazza pulita davanti. Una pedina ferma sulla pedana abbassa il ponte. Se il Mercante cade, la missione è fallita.',
  map=["LL...T...LL","L.F.....F.L","L....2....L","LL.......LL","LLLLLqLLLLL","LL.......LL","L...F.F...L","L.........L","LL.......LL","L.........L","L.........L","L...F.F...L","L.........L","L.........L","LLL..1..LLL"],
  seed=106, p=[["H",4,13,{"vip":True,"follow":True,"name":"Il Mercante","bh":3}],["G",5,13],["G",6,12],["A",6,13],["E",3,12]],
  e=[["Z",4,2,{"mode":"guard","anchor":[4,2],"wake":3}],["Z",6,2,{"mode":"guard","anchor":[6,2],"wake":3}],["U",5,1,{"mode":"guard","anchor":[5,1],"wake":3}]],
  coins=[3,0], rounds=18, goal={"t":"reach","vip":True,"cells":[[5,0]]}, rules={"eNoRec":True,"eNoRf":True,"wild":True},
  ai={"mode":"guard","wake":3}, lvl='normale', weather={"pool":["sereno","sereno","pioggia"]},
  allow=ALLOW, stars=[S('rounds',13,'Vinci entro 13 round'),S('vipsafe',0,'Il Mercante non subisce mai danni')],
  pads=[{"at":[8,9],"fx":"bridge","cells":[[5,4]]}]),
}

from livelli_lab import LAB_LIVELLI
MANUALI.update(LAB_LIVELLI)

def applica_manuali(levels):
    out = []
    for lv in levels:
        m = MANUALI.get(lv['id'])
        if not m:
            out.append(lv); continue
        n = dict(lv)
        for k, v in m.items(): n[k] = v
        n['reward'] = lv.get('reward', {})
        for k in ('mk', 'sp', 'events', 'waves', 'flood', 'dragon'):  # extra del livello sostituito: restano solo se li porta il nuovo
            if k not in m: n.pop(k, None)
        n.pop('aiOv', None)
        w = m.get('weather')
        if w is not None and 'pool' not in w:  # meteo: sequenza del campo + pool del mondo (senza gelo dove c'è acqua da attraversare)
            pool = list((lv.get('weather') or {}).get('pool') or ['sereno', 'vento', 'pioggia'])
            if n.get('rules', {}).get('sea') or n.get('pads'): pool = [x for x in pool if x != 'gelo'] or ['sereno', 'vento', 'pioggia']
            n['weather'] = dict(w, pool=pool)
        if 'aBoost' not in m: n.pop('aBoost', None)
        out.append(n)
    return out
