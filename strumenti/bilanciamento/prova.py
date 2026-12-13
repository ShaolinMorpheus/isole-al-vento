#!/usr/bin/env python3
"""Prova di bilanciamento automatica di «Isole al Vento» (v2).
Il computer gioca al posto del giocatore su tutti i livelli della campagna, senza disegno.
Prima:  cd www && python3 -m http.server 8124 &
Uso:    python3 strumenti/bilanciamento/prova.py [--n 12] [--ids 1-1,2-3|all] [--diffs 0,1,2] [--profs base,pot]
                                                  [--str medio,buono] [--pre prove.js] [--out file.json] [--jobs 2]
 base = nessun potenziamento comprato; mid = metà di quelli disponibili in quel mondo; pot = tutti.
 medio = giocatore automatico impreciso (salta turni); buono = preciso.
 Nei livelli «Resisti» si prova anche: fermo (difende sul posto e recluta), att (attacca), immobile (non fa NIENTE: non muove, non attacca, non recluta).
Il giocatore automatico NON usa abilità, aiuti, animali: è prudente e un po' limitato. Serve a trovare livelli estremi e a vedere la curva."""
import argparse, json, sys, time
from multiprocessing import Pool
from playwright.sync_api import sync_playwright

URL = 'http://localhost:8124/index.html'

JS = """([id,d,prof,strength,N,mode])=>{
  const l=CAMP_LEVELS.find(x=>x.id===id);
  const gt=(l.goal&&l.goal.t)||'stations';
  let def=CAMP_BAL.foeScale(CAMP_DIFF.apply(l,d),l.world);
  const cells=[];(def.map||[]).forEach((r,y)=>{for(let x=0;x<r.length;x++)if(r[x]==='T')cells.push([x,y])});
  def=JSON.parse(JSON.stringify(def));
  def.p=(def.p||[]).map(u=>{const ex=Object.assign({},u[3]||{});
    if(gt==='elim'||gt==='boss')ex.mode='hunt';
    else if(gt==='survive'){if(mode==='fermo'||mode==='immobile'){ex.mode='guard';ex.anchor=[u[1],u[2]];ex.wake=3}else ex.mode='hunt'}
    else if(gt==='stations'&&(def.ai||{}).mode==='guard')ex.mode='stations';
    else if(gt==='reach'&&cells.length){ex.mode='guard';ex.anchor=cells[0];ex.wake=1}
    return [u[0],u[1],u[2],ex]});
  const kmax=CAMP_BAL.UPW.filter(x=>x<=l.world).length;const k=prof==='base'?0:prof==='mid'?Math.floor(kmax/2):kmax;
  const upg={};for(const t of Object.keys(CAMP_BAL.UPP)){const b=CAMP_BAL.upB(t,k);upg[t]={hp:b.hp+(CAMP_DIFF.pbonus[d]||{hp:0}).hp,atk:b.atk+(CAMP_DIFF.pbonus[d]||{atk:0}).atk,lv:k+1}}
  let pl=strength==='buono'?{noise:.1,skip:0,rec:1}:{noise:2.2,skip:.35,rec:.5};
  if(mode==='immobile')pl={noise:2.2,skip:1,rec:0};
  let w=0,rs=0,mine=0,lost=0;
  for(let i=0;i<N;i++){
    const r=Isole.simLevel(def,{upg,allow:l.allow||null},pl,500);
    if(r.over===0)w++;rs+=r.round;mine+=r.mine;lost+=r.lost;
  }
  return {win:w/N,round:rs/N,mine:mine/N,lost:lost/N,rounds:def.rounds||24,goal:gt}
}"""

def work(args):
    ids, a = args
    out = {}
    pre = open(a.pre).read() if a.pre else ''
    with sync_playwright() as p:
        b = p.chromium.launch(executable_path='/usr/bin/google-chrome', args=['--no-sandbox'])
        pg = b.new_page()
        pg.on('pageerror', lambda e: print('ERR', e, flush=True))
        pg.goto(URL); pg.wait_for_timeout(1200)
        if pre: pg.evaluate(pre)
        info = {i[0]: i for i in pg.evaluate("CAMP_LEVELS.map(l=>[l.id,l.name,l.world,(l.goal&&l.goal.t)||'stations'])")}
        for id_ in ids:
            _, name, world, goal = info[id_]
            row = {'name': name, 'world': world, 'goal': goal}
            modes = ['fermo', 'att', 'immobile'] if goal == 'survive' else ['att']
            for d in a.diffs:
                for prof in a.profs:
                    for st in a.str:
                        for m in modes:
                            row[f'{d}|{prof}|{st}|{m}'] = pg.evaluate(JS, [id_, d, prof, st, a.n, m])
            out[id_] = row
        b.close()
    return out

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--n', type=int, default=12)
    ap.add_argument('--ids', default='all')
    ap.add_argument('--diffs', default='0,1,2')
    ap.add_argument('--profs', default='base,pot')
    ap.add_argument('--str', default='medio,buono')
    ap.add_argument('--pre', default='')
    ap.add_argument('--out', default='/tmp/bal/r.json')
    ap.add_argument('--jobs', type=int, default=2)
    a = ap.parse_args()
    a.diffs = [int(x) for x in a.diffs.split(',')]; a.profs = a.profs.split(','); a.str = a.str.split(',')
    t0 = time.time()
    if a.ids == 'all':
        with sync_playwright() as p:
            b = p.chromium.launch(executable_path='/usr/bin/google-chrome', args=['--no-sandbox'])
            pg = b.new_page(); pg.goto(URL); pg.wait_for_timeout(1000)
            ids = pg.evaluate("CAMP_LEVELS.map(l=>l.id)"); b.close()
    else:
        ids = a.ids.split(',')
    chunks = [ids[i::a.jobs] for i in range(a.jobs)]
    with Pool(a.jobs) as pool:
        parts = pool.map(work, [(c, a) for c in chunks])
    res = {}
    for pt in parts: res.update(pt)
    res = {i: res[i] for i in ids}
    json.dump(res, open(a.out, 'w'), ensure_ascii=False)
    print('fatto', round(time.time() - t0), 's ->', a.out)

if __name__ == '__main__':
    main()
