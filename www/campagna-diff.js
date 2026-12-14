/* Isole al Vento - difficoltà della campagna: Facile, Medio, Alta (e Insane, per ora bloccata).
   Parte dalla difficoltà «disegnata» del livello e la sposta: niente stravolge la mappa, cambia solo l'avversario e un po' di aiuti. */
(()=>{
'use strict';
const ORD=['facile','normale','difficile'];

const NAMES=['Facile','Medio','Alta','Insane'];
const MULT=[0.6,1,1.5];            // moltiplicatore delle perle di ricompensa
// Avversario: Medio = un po' distratto (salta spesso il turno); Alta = preciso. Tarati con strumenti/bilanciamento.
const AI_M={noise:2.5,skip:0.4,rec:0.5},AI_MS={noise:1.8,skip:0.1,rec:0.6},AI_A={noise:0.8,skip:0.05,rec:1};
const PBONUS=[{hp:1,atk:0},{hp:0,atk:0},{hp:0,atk:0}]; // bonus a tutte le tue unità
// Mappe del Laboratorio dove Alta non aggiunge guarnigione e rinforzi (il campo e' gia' pieno di insidie: rapide, correnti, ponti).
const NOGARR=['5-5','3-5','4-5','5-1','6-1'];
const clone=o=>JSON.parse(JSON.stringify(o));
function apply(def,d){
  const o=clone(def);d=(d===0||d===1||d===2)?d:1;o.diff=d;
  const base=Math.max(0,ORD.indexOf(def.lvl||'normale'));
  // Facile: avversario «facile» (piu' lento e distratto, non recluta), +3 monete, 2 round in piu', nemici un po' piu' fragili, tue unita' +1 vita.
  // Medio: avversario tra «facile» e «normale», +2 monete. Alta: avversario «normale» ma preciso e con +1 vita (mai il «difficile»).
  // Un livello nato «facile» (i primi) resta facile in Medio e diventa «normale» in Alta.
  if(d===0)o.lvl='facile';
  else if(d===1){if(base===0)o.lvl='facile';else{o.lvl='normale';o.aiOv=Object.assign({},o.aiOv,(def.goal&&def.goal.t==='survive')?AI_MS:AI_M)}}
  else{o.lvl='normale';o.aiOv=Object.assign({},o.aiOv,AI_A);
    // Alta: avversario preciso (non salta quasi mai il turno, recluta sempre) e ogni suo soldato ha 1 vita in piu' (i boss no)
    // In Stazioni e Sterminio il bonus cresce con i mondi (come i potenziamenti che hai tu); altrove resta +1 vita.
    const gt0=(o.goal&&o.goal.t)||'stations',wi=Math.max(0,Math.min(9,(o.world||1)-1)),sc=['stations','elim'].includes(gt0);
    const ABH=sc?[1,1,2,2,2,3,3,3,4,4][wi]+(o.aBoost||0):1,ABA=sc?[0,0,0,1,1,1,1,2,2,2][wi]+Math.ceil((o.aBoost||0)/2):0;
    for(const u of o.e||[]){const ex=u[3]=u[3]||{};if(!ex.boss){ex.bh=(ex.bh||0)+ABH;if(ABA)ex.ba=(ex.ba||0)+ABA}}
    for(const w of o.waves||[])for(const u of w.u){const ex=u[1]=u[1]||{};ex.bh=(ex.bh||0)+ABH;if(ABA)ex.ba=(ex.ba||0)+ABA}
    // Alta: il nemico chiama rinforzi (solo Stazioni e Sterminio: non nei Resisti, nei boss e nelle missioni di scorta)
    const gt=(o.goal&&o.goal.t)||'stations';
    // Niente guarnigione e rinforzi nei primi due mondi e nei livelli con bestie selvatiche (es. 1-5): li' Alta resta «preciso + piu' vita» e basta.
    if(['stations','elim'].includes(gt)&&(o.e||[]).length>=2&&!(o.waves||[]).length&&(o.rounds||24)>=14&&!(o.rules&&o.rules.wild)&&(o.world||1)>=3&&!NOGARR.includes(o.id)){
      const pool=(o.e||[]).filter(u=>!(u[3]&&(u[3].boss||u[3].vip)));
      if(pool.length>=2){
        // una guarnigione in piu' fin dall'inizio (round 1) e due arrivi di rinforzi a un quarto e a meta' partita
        const R=o.rounds||24,w=o.world||1,n=w>=5?2:1,g0=w>=4?2:1,mk=(r,t,k)=>({r,u:Array.from({length:k},()=>[t,{bh:1}])});
        o.waves=[mk(1,pool[0][0],g0),mk(Math.max(3,Math.round(R*.25)),pool[0][0],n),mk(Math.round(R*.5),pool[pool.length-1][0],n)];
      }
    }}
  // Missioni «raggiungi» a settori (mappe lunghe, solo lab35 per ora: gli altri livelli «raggiungi» restano come tarati): nessuna stazione né rinforzi, quindi la difficoltà passa dalla forza dei nemici.
  // Facile: nemici più deboli (-1 attacco) e uno in meno; Alta: più vita (+2), +1 attacco, si svegliano da più lontano e c'è meno tempo.
  if(o.goal&&o.goal.t==='reach'&&o.sectors){
    const tw=(u,fn)=>{if(!(u[3]&&(u[3].boss||u[3].vip)))fn(u[3]=u[3]||{})};
    if(d===0){for(const u of o.e||[])tw(u,ex=>{ex.ba=(ex.ba||0)-1});if((o.e||[]).length>4)o.e=o.e.filter((u,i)=>i!==0)} // Facile: un nemico in meno, il più vicino alla partenza
    if(d===2){
      for(const u of o.e||[])tw(u,ex=>{ex.bh=(ex.bh||0)+2;ex.ba=(ex.ba||0)+1;if(ex.wake)ex.wake+=2});
      if(o.rounds)o.rounds=Math.max(10,o.rounds-4);
    }
  }
  // Boss «allo scoperto»: in 4-7 e 10-5 l'avversario preciso (Alta) fa uscire il boss, che muore prima del tempo, e Alta risultava piu' facile di Medio.
  // Li' il boss in Alta ha piu' vita e attacco; in Medio un po' meno vita; in Facile -1 attacco. Gli altri boss restano com'erano.
  const BOSSD={'4-7':[1.6,2],'10-5':[1.6,2]}[o.id];
  if(BOSSD&&o.goal&&o.goal.t==='boss'){
    for(const u of o.e||[]){const ex=u[3];if(ex&&ex.boss){if(d===2){ex.bh=Math.round((ex.bh||0)*BOSSD[0]);ex.ba=(ex.ba||0)+BOSSD[1]}else if(d===0)ex.ba=(ex.ba||0)-1;else ex.bh=Math.round((ex.bh||0)*0.85)}}
  }
  if(d===1&&o.coins)o.coins[0]+=2;
  if(d===0){
    if(o.coins)o.coins[0]+=3;
    if(o.goal&&o.goal.t!=='survive'&&o.rounds)o.rounds+=2;
    for(const u of o.e||[]){const ex=u[3]=u[3]||{};if(ex.boss)ex.bh=Math.round((ex.bh||0)*0.75);else ex.bh=(ex.bh||0)-1}
    for(const w of o.waves||[])for(const u of w.u){const ex=u[1]=u[1]||{};ex.bh=(ex.bh||0)-1}
  }
  return o;
}
window.CAMP_DIFF={names:NAMES,mult:MULT,pbonus:PBONUS,apply};
})();
