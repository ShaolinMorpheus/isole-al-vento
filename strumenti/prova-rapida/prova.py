#!/usr/bin/env python3
"""Prova rapida prima di ogni rilascio (circa 2 minuti).

Avvia un piccolo server sulla cartella www, apre il gioco in un telefono virtuale e controlla:
  - nessun errore JavaScript
  - nessun file mancante (404)
  - menu, campagna (Campagna/Sfida/Arsenale/Imprese + schede) e Bestiario si aprono
  - tutti i livelli partono e reggono 3 turni
  - su schermi piccoli (360x640) la mappa di gioco non e' troppo piccola
Uso:  python3 strumenti/prova-rapida/prova.py [--chrome /usr/bin/google-chrome] [--porta 8124]
Esce con codice 1 se qualcosa non va.
"""
import argparse, subprocess, sys, time, os
from playwright.sync_api import sync_playwright

ap = argparse.ArgumentParser()
ap.add_argument('--chrome', default='/usr/bin/google-chrome')
ap.add_argument('--porta', type=int, default=8124)
ap.add_argument('--turni', type=int, default=3)
a = ap.parse_args()
WWW = os.path.join(os.path.dirname(__file__), '..', '..', 'www')
srv = subprocess.Popen([sys.executable, '-m', 'http.server', str(a.porta)], cwd=WWW, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
time.sleep(1)
URL = f'http://localhost:{a.porta}/index.html'
problemi = []

def vai(pg):
    pg.goto(URL)
    pg.wait_for_function('window.__bootDone===true', timeout=40000)
    pg.evaluate("()=>{const e=document.getElementById('poster');if(e)e.click()}")
    pg.wait_for_timeout(600)

try:
    with sync_playwright() as p:
        b = p.chromium.launch(executable_path=a.chrome, args=['--no-sandbox'])
        pg = b.new_context(viewport={'width': 411, 'height': 891}, service_workers='block').new_page()
        errs, miss = [], set()
        pg.on('pageerror', lambda e: errs.append(str(e)))
        pg.on('response', lambda r: miss.add(r.url.split(f':{a.porta}/')[-1]) if r.status >= 400 and 'localhost' in r.url else 0)
        pg.add_init_script('window.__noStory=1')
        vai(pg)
        pg.evaluate("()=>document.getElementById('bCamp').click()"); pg.wait_for_timeout(900)
        for t in ['daily', 'arsenal', 'goals', 'map']:
            pg.evaluate("t=>document.querySelector('.cmTab[data-t='+t+']').click()", t); pg.wait_for_timeout(500)
        pg.evaluate("()=>document.querySelector('.cmTab[data-t=goals]').click()")
        for k in range(3):
            pg.evaluate("k=>{const b=document.querySelectorAll('.gsB')[k];b&&b.click()}", k); pg.wait_for_timeout(900)
        n = pg.evaluate('()=>CAMP_LEVELS.length')
        print(f'{n} livelli: parto con ciascuno e gioco {a.turni} turni...')
        for i in range(n):
            r = pg.evaluate("""async ([i,t])=>{const l=CAMP_LEVELS[i];try{document.getElementById('ovCamp').hidden=true;IAV.startLevel(l,{upg:{},allow:null});
              await new Promise(r=>setTimeout(r,250));const u=(Isole.state().units||[]).length;Isole.setFast&&Isole.setFast(true);
              for(let k=0;k<t;k++){Isole.endTurn();await new Promise(r=>setTimeout(r,650))}return {id:l.id,u}}catch(e){return {id:l.id,err:String(e)}}}""", [i, a.turni])
            if 'err' in r or r.get('u', 9) < 2:
                problemi.append(f'livello {r}')
        pg.wait_for_timeout(1000)
        if errs: problemi.append('errori JS: ' + '; '.join(sorted(set(errs))[:5]))
        if miss: problemi.append('file mancanti: ' + ', '.join(sorted(miss)[:10]))
        # schermo piccolo: la mappa deve restare grande
        pg2 = b.new_context(viewport={'width': 360, 'height': 640}, service_workers='block').new_page()
        pg2.add_init_script('window.__noStory=1'); vai(pg2)
        pg2.evaluate("()=>{document.getElementById('ovCamp').hidden=true;IAV.startLevel(CAMP_LEVELS[0],{upg:{},allow:null})}"); pg2.wait_for_timeout(2000)
        h = pg2.evaluate("()=>document.getElementById('stage').getBoundingClientRect().height")
        print(f'altezza mappa su 360x640: {h:.0f}px')
        if h < 340: problemi.append(f'mappa troppo piccola su 360x640 ({h:.0f}px)')
        b.close()
finally:
    srv.terminate()

if problemi:
    print('\nPROBLEMI:'); [print(' -', x) for x in problemi]; sys.exit(1)
print('\nTutto ok.')
