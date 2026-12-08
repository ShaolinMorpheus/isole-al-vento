#!/usr/bin/env python3
"""Prova di bilanciamento automatica di «Isole al Vento».
Fa giocare il computer (al posto del giocatore) su tutti i livelli della campagna, senza disegno, e salva le percentuali di vittoria.
Uso:  cd www && python3 -m http.server 8124 &   poi   python3 strumenti/bilanciamento/prova.py [N] [uscita.json]
Il «giocatore» automatico NON usa abilità, aiuti, animali: è un giocatore prudente e un po' limitato, non un giocatore bravo.
Serve soprattutto a trovare i livelli estremi e a vedere la curva di difficoltà."""
import json, sys, time
from playwright.sync_api import sync_playwright

N = int(sys.argv[1]) if len(sys.argv) > 1 else 16
OUT = sys.argv[2] if len(sys.argv) > 2 else '/tmp/bal/risultati.json'
URL = 'http://localhost:8124/index.html'

JS = """([id,d,prof,strength,N])=>{
  const l=CAMP_LEVELS.find(x=>x.id===id);
  const gt=(l.goal&&l.goal.t)||'stations';
  let def=CAMP_BAL.foeScale(CAMP_DIFF.apply(l,d),l.world);
  // il giocatore automatico segue l'obiettivo del livello
  const cells=[];(def.map||[]).forEach((r,y)=>{for(let x=0;x<r.length;x++)if(r[x]==='T')cells.push([x,y])});
  def=JSON.parse(JSON.stringify(def));
  def.p=(def.p||[]).map(u=>{const ex=Object.assign({},u[3]||{});
    if(gt==='elim'||gt==='boss')ex.mode='hunt';
    else if(gt==='survive'){ex.mode='guard';ex.anchor=[u[1],u[2]];ex.wake=3}
    else if(gt==='reach'&&cells.length){ex.mode='guard';ex.anchor=cells[0];ex.wake=1}
    return [u[0],u[1],u[2],ex]});
  const k=prof==='base'?0:CAMP_BAL.UPW.filter(x=>x<=l.world).length;
  const upg={};for(const t of Object.keys(CAMP_BAL.UPP)){const b=CAMP_BAL.upB(t,k);upg[t]={hp:b.hp+(CAMP_DIFF.pbonus[d]||{hp:0}).hp,atk:b.atk+(CAMP_DIFF.pbonus[d]||{atk:0}).atk,lv:k+1}}
  const pl=strength==='buono'?{noise:.1,skip:0,rec:1}:{noise:2.2,skip:.35,rec:.5};
  let w=0,rs=0,mine=0,lost=0;
  for(let i=0;i<N;i++){
    const r=Isole.simLevel(def,{upg,allow:l.allow||null},pl,500);
    if(r.over===0)w++;rs+=r.round;mine+=r.mine;lost+=r.lost;
  }
  return {win:w/N,round:rs/N,mine:mine/N,lost:lost/N,rounds:def.rounds||24,goal:gt}
}"""

def main():
    t0 = time.time()
    res = {}
    with sync_playwright() as p:
        b = p.chromium.launch(executable_path='/usr/bin/google-chrome', args=['--no-sandbox'])
        pg = b.new_page()
        pg.on('pageerror', lambda e: print('ERR', e))
        pg.goto(URL); pg.wait_for_timeout(1500)
        ids = pg.evaluate("CAMP_LEVELS.map(l=>[l.id,l.name,l.world,(l.goal&&l.goal.t)||'stations'])")
        for id_, name, world, goal in ids:
            row = {'name': name, 'world': world, 'goal': goal}
            for d in (0, 1, 2):
                for prof in ('base', 'pot'):
                    for st in ('medio', 'buono'):
                        row[f'{d}|{prof}|{st}'] = pg.evaluate(JS, [id_, d, prof, st, N])
            res[id_] = row
            print(id_, 'ok', round(time.time() - t0), 's', flush=True)
        b.close()
    json.dump(res, open(OUT, 'w'), ensure_ascii=False)
    print('fatto', round(time.time() - t0), 's ->', OUT)

main()
