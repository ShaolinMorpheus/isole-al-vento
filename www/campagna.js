/* Isole al Vento - campagna: progressi, mappa dei mondi, scheda livello, Arsenale, Imprese, Sfida del giorno, aiuti, risultati e pubblicità.
   Il motore di gioco resta in index.html: qui si parla con lui solo tramite window.IAV. I livelli arrivano da campagna-livelli.js (mappe logiche). */
(()=>{
'use strict';
const IAV=window.IAV,LV=window.CAMP_LEVELS||[],WORLDS=window.CAMP_WORLDS||[],DF=window.CAMP_DIFF;
if(!IAV||!LV.length||!WORLDS.length||!DF)return;
const $=id=>document.getElementById(id);
const el=(t,c,h)=>{const e=document.createElement(t);if(c)e.className=c;if(h!==undefined)e.innerHTML=h;return e};
const UT=IAV.UT,UN={G:'guerriero',A:'arciere',E:'esploratore',K:'cavaliere',W:'sciamano',L:'lanciere',H:'guaritore',B:'balestriere',R:'alfiere'};
const byId={};for(const l of LV)byId[l.id]=l;
const wLv=w=>LV.filter(l=>l.world===w);
const KEY='isole-camp';

/* ------------------------------------------------ progressi (salvati sul telefono) */
const STAT0={lossRun:0,wins:0,plays:0,kills:0,lost:0,perfect:0,boss:0,erupt:0,fast:0,aids:0,daily:0,upg:0,wx:{}};
function defState(){return {v:1,skin:'oro',skins:{},fails:{},lv:{},perle:0,boost:{sereno:2,cura:2,rinforzo:1},up:{},ach:{},diff:1,diffSet:0,adDiff:0,stats:Object.assign({},STAT0,{wx:{}}),daily:{last:'',streak:0,done:'',gift:'',graceWk:''},dm:null,notif:null,free:{best:0,day:'',n:0,wins:0,plays:0},week:null,tower:{best:0,run:null},wd:{},ads:0,tu:{}}}
function load(){
  let o=null;try{o=JSON.parse(localStorage.getItem(KEY)||'null')}catch(e){}
  const d=defState();if(!o||typeof o!=='object')return d;
  const s=Object.assign(d,o);s.stats=Object.assign({},STAT0,o.stats||{});s.stats.wx=Object.assign({},(o.stats||{}).wx||{});
  s.boost=Object.assign({sereno:0,cura:0,rinforzo:0},o.boost||{});if(![0,1,2].includes(s.diff))s.diff=1;s.daily=Object.assign({last:'',streak:0,done:'',gift:'',graceWk:''},o.daily||{});s.free=Object.assign({best:0,day:'',n:0,wins:0,plays:0},o.free||{});s.week=o.week||null;s.tower=Object.assign({best:0,run:null},o.tower||{});
  if(!s.fails||typeof s.fails!=='object')s.fails={};
  return s;
}
let S=load();
function save(){try{localStorage.setItem(KEY,JSON.stringify(S))}catch(e){}}
const done=id=>!!(S.lv[id]&&S.lv[id].done);
const starsOf=id=>(S.lv[id]&&S.lv[id].s)||0;
const starsTotal=()=>LV.reduce((a,l)=>a+starsOf(l.id),0);
const worldStars=w=>wLv(w).reduce((a,l)=>a+starsOf(l.id),0);
const doneCount=()=>LV.filter(l=>done(l.id)).length;
const worldDone=w=>wLv(w).every(l=>done(l.id));
function worldOpen(w){const W=WORLDS.find(x=>x.id===w);if(!W)return false;if(S.cheat)return true;return w===1||(worldDone(w-1)&&starsTotal()>=W.need)}
function unlocked(l){if(!worldOpen(l.world))return false;if(S.cheat)return true;const ws=wLv(l.world),i=ws.findIndex(x=>x.id===l.id);return i===0||done(ws[i-1].id)}
const currentLevel=()=>LV.find(l=>unlocked(l)&&!done(l.id))||null;
const topIn=(n,root)=>{let y=0;while(n&&n!==root){y+=n.offsetTop;n=n.offsetParent}return y};
const nextOf=l=>{const i=LV.indexOf(l);return LV[i+1]||null};
const firstLevelOf=t=>LV.find(l=>(l.allow||[]).includes(t));
const unitOpen=t=>'GAE'.includes(t)||(firstLevelOf(t)&&done(firstLevelOf(t).id));
const upgCount=()=>Object.values(S.up).reduce((a,b)=>a+b,0);
// Potenziamenti dell'Arsenale: 6 livelli per unità, cumulativi (vita e attacco in più). Valgono solo nella campagna.
// Costi crescenti e ogni livello si apre con l'avanzare dei mondi: si arriva al massimo verso il mondo 10, non subito.
/* Potenziamenti: sei gradini per unità, ognuno +1 vita (h) oppure +1 attacco (a). Le unità deboli non diventano mostri: tutte crescono di circa 2-3 volte. */
const UPP={G:'hahhah',L:'hhahha',K:'hahahh',A:'hhahah',E:'hhahha',W:'hahhah',H:'hhhhha',R:'hhahhh',B:'hahahh'},UPC=[30,70,115,170,250,345],UPW=[1,2,3,5,7,9],UPN=6;
const upB=(t,k)=>{const p=(UPP[t]||'').slice(0,k);return {hp:p.split('h').length-1,atk:p.split('a').length-1}};
/* Nemici che crescono con la campagna: dal mondo 2 ricevono una parte (FOE) di quello che il giocatore può avere al massimo in quel mondo. */
let FOE=0.25;
function foeScale(def,w){
  const k=UPW.filter(x=>x<=w).length;if(w<2||!k)return def;
  const sc=(t,o)=>{const b=upB(UPP[t]?t:'G',k),h=Math.floor(FOE*b.hp),a=Math.floor(FOE*b.atk);if(!h&&!a)return o;return Object.assign({},o||{},{bh:((o&&o.bh)||0)+h,ba:((o&&o.ba)||0)+a})};
  return Object.assign({},def,{e:(def.e||[]).map(u=>[u[0],u[1],u[2],sc(u[0],u[3])]),waves:(def.waves||[]).map(w2=>Object.assign({},w2,{u:(w2.u||[]).map(u=>[u[0],sc(u[0],u[1])])}))});
}

const upGate=k=>k>=UPN?0:(UPW[k]||1); // mondo da aver raggiunto per comprare il livello k+1
const upOk=k=>k<UPN&&(S.cheat||worldOpen(upGate(k)));
const upCan=t=>{const k=S.up[t]||0;return unitOpen(t)&&k<UPN&&upOk(k)&&S.perle>=UPC[k]};
window.CAMP_BAL={upB,foeScale,UPP,UPW,UPC,setFoe:v=>{FOE=v}}; // per le prove di bilanciamento
function upgMap(d){const m={},pb=DF.pbonus[d===undefined?1:d]||{hp:0,atk:0};for(const t of Object.keys(UN)){const k=S.up[t]||0,b=upB(t,k),rb=rankB(t),hp=b.hp+pb.hp+rb.hp,atk=b.atk+pb.atk+rb.atk;m[t]={hp,atk,lv:k+1}}return m}
const DN=DF.names,dOf=rec=>rec&&rec.done?(rec.d===undefined?1:rec.d):-1;

/* messaggio breve sopra a tutte le schermate della campagna (il «toast» del gioco sta sotto e qui non si vedrebbe) */
let noteT=0;
function note(msg,ms){
  let n=$('cmNote');if(!n){n=el('div');n.id='cmNote';n.setAttribute('role','status');document.body.appendChild(n)}
  n.textContent=msg;n.classList.add('on');clearTimeout(noteT);noteT=setTimeout(()=>n.classList.remove('on'),ms||1800);
}
/* ------------------------------------------------ icone */
const star=on=>`<svg viewBox="0 0 24 24"><path d="M12 2.5l2.9 6.1 6.6.8-4.9 4.6 1.3 6.6L12 17.3 6.1 20.6l1.3-6.6L2.5 9.4l6.6-.8z" fill="${on?'#ffd24a':'#35596b'}" stroke="${on?'#a8741f':'#9fb6c0'}" stroke-width="1.5" stroke-linejoin="round"/></svg>`;
const pearl='<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9" fill="#d9eeff" stroke="#5a8bb0" stroke-width="1.6"/><ellipse cx="9" cy="8.5" rx="3.2" ry="2" fill="#fff" opacity=".9"/><circle cx="14.5" cy="14.5" r="3" fill="#b9d8f2" opacity=".8"/></svg>';
const lockI='<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><rect x="5" y="11" width="14" height="9.5" rx="2.4" fill="currentColor" fill-opacity=".25"/><path d="M8 11V8.2a4 4 0 0 1 8 0V11"/></svg>';
const crown='<svg class="crown" viewBox="0 0 34 24"><path d="M3 21L1.5 6l8 7L17 2l7.5 11 8-7L31 21z" fill="#ffd24a" stroke="#a8741f" stroke-width="2" stroke-linejoin="round"/><circle cx="17" cy="2.8" r="2" fill="#ef6a5a"/></svg>';
const tick='<svg viewBox="0 0 24 24" fill="none" stroke="#8fe39a" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"><path d="M4.5 12.5l5 5 10-11"/></svg>';
const cross='<svg viewBox="0 0 24 24" fill="none" stroke="#c9d8de" stroke-width="3" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg>';
const IC={
  flag:'<path d="M6 21V3M6 4h11l-2.5 4L17 12H6"/>',sword:'<path d="M5 19l10-10M14 5h5v5L9 20M4 20l2-2"/>',shield:'<path d="M12 3l7.5 3v5.5c0 4.6-3.2 7.9-7.5 9.5-4.3-1.6-7.5-4.9-7.5-9.5V6z"/>',
  crown:'<path d="M3 18L2 7l5.5 4.5L12 4l4.5 7.5L22 7l-1 11z"/>',cloud:'<path d="M7 18a4 4 0 0 1 .3-8 5 5 0 0 1 9.4 1.2A3.4 3.4 0 0 1 17 18z"/>',flame:'<path d="M12 3c1 4 5 5.5 5 10a5 5 0 0 1-10 0c0-2 1-3 2-4 .2 1.2.8 2 1.6 2.3C10 8 11 5 12 3z"/>',
  hammer:'<path d="M14 4l6 6-3 3-6-6zM12.5 11L4 19.5 6.5 22l8.5-8.5"/>',cal:'<rect x="3.5" y="5" width="17" height="15.5" rx="3"/><path d="M3.5 10h17M8 3v4M16 3v4"/>',bolt:'<path d="M13 2L5 13.5h6L10 22l8-11.5h-6z"/>',star:'<path d="M12 2.5l2.9 6.1 6.6.8-4.9 4.6 1.3 6.6L12 17.3 6.1 20.6l1.3-6.6L2.5 9.4l6.6-.8z"/>',
  trophy:'<path d="M7 4h10v5a5 5 0 0 1-10 0zM7 6H4v2a3 3 0 0 0 3 3M17 6h3v2a3 3 0 0 1-3 3M12 14v4M8.5 20h7"/>',pearl:'<circle cx="12" cy="12" r="8"/><path d="M8.5 9.5a4 4 0 0 1 3-2"/>'
};
const FL='fill="currentColor" fill-opacity=".28"',SPK='M12 3c.7 4.6 1.4 5.3 6 6-4.6.7-5.3 1.4-6 6-.7-4.6-1.4-5.3-6-6 4.6-.7 5.3-1.4 6-6z';
Object.assign(IC,{
  chev1:'<path d="M5 16l7-7 7 7"/>',chev2:'<path d="M5 11l7-7 7 7M5 19l7-7 7 7"/>',chev3:'<path d="M5 8l7-6 7 6M5 14l7-6 7 6M5 20l7-6 7 6"/>',
  helmet:`<path d="M4 16a8 8 0 0 1 16 0v3H4z" ${FL}/><path d="M12 8v7M4 16h16M8 19v2M16 19v2"/>`,
  map:`<path d="M3 6l6-2.5 6 2.5 6-2.5v14.5l-6 2.5-6-2.5-6 2.5z" ${FL}/><path d="M9 3.5V18M15 6v14.5"/>`,
  crownF:`<path d="M3 18L2 7l5.5 4.5L12 4l4.5 7.5L22 7l-1 11z" ${FL}/><path d="M3.5 21.5h17"/>`,
  star1:`<path d="M12 2.5l2.9 6.1 6.6.8-4.9 4.6 1.3 6.6L12 17.3 6.1 20.6l1.3-6.6L2.5 9.4l6.6-.8z" ${FL}/>`,
  stars3:`<g transform="translate(-3 3) scale(.85)"><path d="${'M12 3c.7 4.6 1.4 5.3 6 6-4.6.7-5.3 1.4-6 6-.7-4.6-1.4-5.3-6-6 4.6-.7 5.3-1.4 6-6z'}" ${FL}/></g><path d="M18 3v5M15.5 5.5h5M17 15v4M15 17h4"/>`,
  moon:`<path d="M20 14.5A8.2 8.2 0 1 1 9.5 4a6.6 6.6 0 0 0 10.5 10.5z" ${FL}/><path d="M18 3.5v4M16 5.5h4"/>`,
  galaxy:'<circle cx="12" cy="12" r="1.6" fill="currentColor"/><path d="M12 12c0-2.6 2.6-3.6 4.4-2.2 2 1.6 1.4 5-1.4 6.6-3.2 1.8-7.8.4-9-3.4C5 8.5 8.6 4 13 4c4.4 0 8 3.4 8 7.4"/>',
  comet:`<circle cx="16.5" cy="7.5" r="3.6" ${FL}/><path d="M13.8 10.2L3.5 20.5M11.5 7.5L4 12M16.5 12.5L12 20"/>`,
  sparkles:`<path d="${'M12 3c.7 4.6 1.4 5.3 6 6-4.6.7-5.3 1.4-6 6-.7-4.6-1.4-5.3-6-6 4.6-.7 5.3-1.4 6-6z'}" ${FL}/><path d="M19 15v6M16 18h6M4.5 15v4M2.5 17h4"/>`,
  swords:'<path d="M4 4l11 11M12.5 15.5l3-3M15 15l4 4M20 4L9 15M11.5 15.5l-3-3M9 15l-4 4"/>',
  axe:`<path d="M6 21L16.5 6.5"/><path d="M11 6.5c1.2-3.2 6.2-4 9-2-.6 4.4-3.6 6.6-8 6.6z" ${FL}/>`,
  skull:`<path d="M12 3a8 8 0 0 0-5 14.2V20h10v-2.8A8 8 0 0 0 12 3z" ${FL}/><circle cx="9" cy="11.5" r="1.7"/><circle cx="15" cy="11.5" r="1.7"/><path d="M10 20v-3M14 20v-3M12 14.5l-.9 1.8h1.8z"/>`,
  blades:'<path d="M12 3c4.2 0 7.2 3.2 6 6.6M21 12c0 4.2-3.2 7.2-6.6 6M12 21c-4.2 0-7.2-3.2-6-6.6M3 12c0-4.2 3.2-7.2 6.6-6"/><path d="M18.4 6.6l1.4 3.6-3.6-.8M17.4 18.4l-3.6 1.4.8-3.6M5.6 17.4l-1.4-3.6 3.6.8M6.6 5.6l3.6-1.4-.8 3.6"/>',
  tornado:'<path d="M3.5 5h17M5.5 9h13M8 13h8M10 17h4M12 21v0"/>',
  shieldF:`<path d="M12 3l7.5 3v5.5c0 4.6-3.2 7.9-7.5 9.5-4.3-1.6-7.5-4.9-7.5-9.5V6z" ${FL}/>`,
  shieldOk:`<path d="M12 3l7.5 3v5.5c0 4.6-3.2 7.9-7.5 9.5-4.3-1.6-7.5-4.9-7.5-9.5V6z" ${FL}/><path d="M8.5 12l2.5 2.6 4.6-5"/>`,
  shieldStar:`<path d="M12 3l7.5 3v5.5c0 4.6-3.2 7.9-7.5 9.5-4.3-1.6-7.5-4.9-7.5-9.5V6z" ${FL}/><path d="M12 8.2l1.2 2.5 2.7.3-2 1.9.5 2.7-2.4-1.3-2.4 1.3.5-2.7-2-1.9 2.7-.3z"/>`,
  horns:`<path d="M5 3c0 5.5 2 8.5 4.5 10M19 3c0 5.5-2 8.5-4.5 10"/><path d="M8 12h8v4.5a4 4 0 0 1-8 0z" ${FL}/><path d="M10.5 15.5v1M13.5 15.5v1"/>`,
  trophyF:`<path d="M7 4h10v5a5 5 0 0 1-10 0z" ${FL}/><path d="M7 6H4v2a3 3 0 0 0 3 3M17 6h3v2a3 3 0 0 1-3 3M12 14v4M8.5 20h7"/>`,
  crownGem:`<path d="M3 17L2 7l5.5 4.5L12 4l4.5 7.5L22 7l-1 10z" ${FL}/><path d="M3.5 21h17"/><circle cx="12" cy="13" r="1.7"/>`,
  rain:`<path d="M7 14a4 4 0 0 1 .3-8 5 5 0 0 1 9.4 1.2A3.4 3.4 0 0 1 17 14z" ${FL}/><path d="M8 17l-1 3.2M12 17l-1 3.2M16 17l-1 3.2"/>`,
  fog:`<path d="M7 12a3.6 3.6 0 0 1 .3-7.2 4.6 4.6 0 0 1 8.7 1.1A3.2 3.2 0 0 1 16.5 12z" ${FL}/><path d="M3 15.5h18M5.5 19h13"/>`,
  snow:'<path d="M12 2.5v19M3.8 7.2l16.4 9.6M3.8 16.8L20.2 7.2M9.5 4L12 6.5 14.5 4M9.5 20L12 17.5 14.5 20"/>',
  wind:'<path d="M3 9h11a3 3 0 1 0-3-3M3 14h16a3 3 0 1 1-3 3M3 19h7"/>',
  volcano:`<path d="M3 21l6-11h6l6 11z" ${FL}/><path d="M9 7.5L8 4M12 6.5V2.5M15 7.5L16 4"/>`,
  flameF:`<path d="M12 3c1 4 5 5.5 5 10a5 5 0 0 1-10 0c0-2 1-3 2-4 .2 1.2.8 2 1.6 2.3C10 8 11 5 12 3z" ${FL}/>`,
  stopw:`<circle cx="12" cy="13.5" r="7.5" ${FL}/><path d="M12 9.5v4l2.6 1.6M9.5 3h5M12 3v3"/>`,
  mountain:`<path d="M2 20L9 6.5l4 7 3-4.5 6 11z" ${FL}/><path d="M7 10.5l2 1.5 2-1.5"/>`,
  mountainF:`<path d="M2 21L9 8l4 7 3-4.5 6 10.5z" ${FL}/><path d="M17 10.5V3M17 3l4 1.5-4 1.5"/>`,
  rose:`<circle cx="12" cy="12" r="9"/><path d="M12 5.5l2.3 6.5L12 18.5 9.7 12z" ${FL}/><path d="M5.5 12H9.7M14.3 12h4.2"/>`,
  buoy:'<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="3.6"/><path d="M5.6 5.6l3.9 3.9M18.4 5.6l-3.9 3.9M5.6 18.4l3.9-3.9M18.4 18.4l-3.9-3.9"/>',
  hammerF:`<path d="M13 3.5l7.5 7.5-3 3-7.5-7.5z" ${FL}/><path d="M11.5 11.5L4 19l2.5 2.5L14 14"/>`,
  anvil:`<path d="M3.5 8h14c0 3.4-2.4 4.4-4.5 4.4v2.6h3.2V19H7.8v-4h3.2v-2.6C7 12.4 4 11.4 3.5 8z" ${FL}/><path d="M17.5 8h3"/>`,
  gear:`<circle cx="12" cy="12" r="6.2" ${FL}/><circle cx="12" cy="12" r="2.4"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5.3 5.3l2.1 2.1M16.6 16.6l2.1 2.1M18.7 5.3l-2.1 2.1M7.4 16.6l-2.1 2.1"/>`,
  chest:`<path d="M3 10a9 6 0 0 1 18 0v9.5H3z" ${FL}/><path d="M3 13.5h18M12 12v4"/>`,
  calOk:`<rect x="3.5" y="5" width="17" height="15.5" rx="3" ${FL}/><path d="M3.5 10h17M8 3v4M16 3v4M8.8 15l2.2 2.2 4.2-4.4"/>`,
  calStar:`<rect x="3.5" y="5" width="17" height="15.5" rx="3" ${FL}/><path d="M3.5 10h17M8 3v4M16 3v4M12 12.2l1 2 2.2.3-1.6 1.5.4 2.2-2-1.1-2 1.1.4-2.2-1.6-1.5 2.2-.3z"/>`,
  sun:`<circle cx="12" cy="12" r="4.2" ${FL}/><path d="M12 2.5v2.6M12 18.9v2.6M2.5 12h2.6M18.9 12h2.6M5.3 5.3l1.8 1.8M16.9 16.9l1.8 1.8M18.7 5.3l-1.8 1.8M7.1 16.9l-1.8 1.8"/>`,
  clock:`<circle cx="12" cy="12" r="9" ${FL}/><path d="M12 6.5V12l3.5 2"/>`,
  tower:`<path d="M7 21V9.5H5V4h3.4v2.2H10V4h4v2.2h1.6V4H19v5.5h-2V21z" ${FL}/><path d="M10 21v-4.5a2 2 0 0 1 4 0V21M5 9.5h14"/>`,
  castle:`<path d="M3 21V8h3V5h2v3h2V5h4v3h2V5h2v3h3v13z" ${FL}/><path d="M9.5 21v-5a2.5 2.5 0 0 1 5 0v5"/>`,
  infinity:'<path d="M12 12c-2-3-3.5-4-5.5-4a4 4 0 0 0 0 8c2 0 3.5-1 5.5-4zm0 0c2 3 3.5 4 5.5 4a4 4 0 0 0 0-8c-2 0-3.5 1-5.5 4z"/>',
  sunrise:`<path d="M6 17a6 6 0 0 1 12 0z" ${FL}/><path d="M2.5 20.5h19M12 5v3M4.5 9.5L6.6 11.6M19.5 9.5l-2.1 2.1"/>`,
  lighthouse:`<path d="M9 21l1.4-12h3.2L15 21z" ${FL}/><path d="M10.4 9l.6-3h2l.6 3M12 6V3M4 6l4 1.5M20 6l-4 1.5M7 21h10M10.8 14h2.4"/>`,
  drop:`<path d="M12 3c4 5 6 8 6 11a6 6 0 0 1-12 0c0-3 2-6 6-11z" ${FL}/><path d="M9 14.5a3 3 0 0 0 3 3"/>`,
  rainbow:'<path d="M3 19a9 9 0 0 1 18 0M6.5 19a5.5 5.5 0 0 1 11 0M10 19a2 2 0 0 1 4 0"/>',
  tree:`<path d="M12 21.5V16"/><path d="M12 16.5c-5.2 0-7.2-4.2-4.2-7.2-2.2-3.1.8-6.3 4.2-6.3s6.4 3.2 4.2 6.3c3 3 1 7.2-4.2 7.2z" ${FL}/>`,
  gem:`<path d="M6 3.5h12L22 9.5 12 21 2 9.5z" ${FL}/><path d="M2 9.5h20M9 3.5L7.5 9.5 12 21l4.5-11.5L15 3.5"/>`,
  stormbolt:`<path d="M7 13.5a4 4 0 0 1 .3-8 5 5 0 0 1 9.4 1.2A3.4 3.4 0 0 1 17 13.5z" ${FL}/><path d="M12.8 11l-3 5h3.4l-1.8 5.2 4.6-6.4h-3.4l1.4-3.8"/>`,
  palm:`<path d="M2.5 21c3.5-2.2 15.5-2.2 19 0"/><path d="M12 19V9.5M12 9.5C9 8 6.500 8.8 5 11M12 9.5c3-1.5 5.5-.7 7 1.5M12 9.5C11 6.500 8.500 5 6 5M12 9.5c1-3 3.5-4.500 6-4.500"/>`,
  crater:`<path d="M3 12h18l-3 9H6z" ${FL}/><ellipse cx="12" cy="12" rx="9" ry="2.8" fill="currentColor" fill-opacity=".45"/><path d="M8 4l1 3M12 2.5v4M16 4l-1 3"/>`,
  eye:`<path d="M1.5 12S5.5 5 12 5s10.5 7 10.5 7-4 7-10.5 7S1.5 12 1.5 12z" ${FL}/><circle cx="12" cy="12" r="3.2"/>`
});
const ICT={sword:'rs',chev1:'bl',chev2:'bl',chev3:'bl',helmet:'bl',map:'bl',crownF:'au',star1:'au',stars3:'au',moon:'au',galaxy:'vi',comet:'au',sparkles:'au',swords:'rs',axe:'rs',skull:'rs',blades:'rs',tornado:'ci',shieldF:'st',shieldOk:'st',shieldStar:'st',horns:'vi',trophyF:'vi',crownGem:'vi',rain:'ci',fog:'ci',snow:'ci',wind:'ci',volcano:'ar',flameF:'ar',stopw:'au',mountain:'ar',mountainF:'ar',rose:'rs',buoy:'ci',hammerF:'st',anvil:'st',gear:'st',chest:'au',calOk:'vd',calStar:'vd',sun:'au',clock:'vd',tower:'vi',castle:'vi',infinity:'vi',sunrise:'ar',lighthouse:'bl',drop:'ci',rainbow:'vi',tree:'vd',gem:'ci',stormbolt:'vi',palm:'vd',crater:'ar',eye:'bl'};
const ico=k=>`<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round">${IC[k]||IC.star}</svg>`;

/* ------------------------------------------------ testi dei livelli */
function goalText(l){
  const r=goalText0(l),v=(l.p||[]).find(u=>u[3]&&u[3].vip);
  if(v&&l.goal.t!=='reach')r[1]+=' '+(v[3].name||'Il protetto')+' non deve cadere: se cade, perdi.';
  return r;
}
function goalText0(l){
  const G=l.goal||{t:'stations'};
  if(l.mk==='faro')return ['Difendi il Faro fino al round '+l.rounds,'Il Faro non si muove. Se cade, perdi. Il nemico arriva a ondate.'];
  if(l.mk==='marea')return ['Resisti fino al round '+l.rounds+' mentre sale la marea','Ogni 3 round una riga di campo finisce sott’acqua (−2 vita). Risali e difendi la tua posizione.'];
  if(l.mk==='contrabbando')return ['Porta le '+(G.n||2)+' casse alla tua base','Una alla volta: chi porta una cassa fa un passo in meno. La seconda compare dopo la prima consegna.'];
  if(l.mk==='ostaggio')return ['Libera il prigioniero e portalo alla base','Avvicinati al prigioniero per liberarlo, poi scortalo alla casella dorata vicino alla tua base. Se cade, perdi.'];
  if(l.mk==='silenzio')return ['Raggiungi la meta senza farti vedere','Se una tua unità arriva a '+((l.rules&&l.rules.stealth)||2)+' caselle da una guardia, scatta l’allarme e perdi.'];
  if(l.mk==='tesoro')return ['Trova i '+(G.cells||[]).length+' forzieri nascosti','I forzieri compaiono quando una tua unità è a 2 caselle. Raccoglili tutti, in qualunque ordine.'];
  if(G.t==='elim')return ['Elimina tutti i nemici','Non servono le stazioni: basta eliminare ogni unità nemica.'];
  if(G.t==='survive')return ['Resisti fino alla fine del round '+l.rounds,'Il nemico arriva a ondate. Se resta un nemico sulla tua base a fine round, perdi.'];
  if(G.t==='carry')return ['Porta il Cristallo della Tempesta alla tua base','Il cristallo è sulla riva nemica (casella luminosa). Chi lo porta fa un passo in meno; se cade, lo può riprendere un compagno.']
  if(G.t==='reach'&&G.all){const v=(l.p||[]).find(u=>u[3]&&u[3].vip);return ['Porta '+((v&&v[3].name)||'il protetto')+' su tutte le bandierine','Ogni bandierina dorata è una tappa, in qualunque ordine. Se il protetto cade, perdi.']}
  if(G.t==='reach'){const v=(l.p||[]).find(u=>u[3]&&u[3].vip);return G.vip&&v?['Porta '+(v[3].name||'il messaggero')+' alla meta','La meta è la casella con la bandiera dorata. Se cade, perdi.']:['Raggiungi la meta con una tua unità','La meta è la casella con la bandiera dorata. Hai '+l.rounds+' round.']}
  if(G.t==='boss'){const b=(l.e||[]).find(u=>u[3]&&u[3].boss);return ['Sconfiggi '+(b&&b[3].name||'il boss'),'Il boss ha il segno rosso accanto alla vita. Le guardie lo proteggono.']}
  return ['Tieni le stazioni meteo per '+(G.hold||3)+' round di fila','Devi occupare tutte le stazioni (bandierine) alla fine di ogni round.'];
}
const wxIcon=t=>`<img src="assets/interfaccia/icona_meteo_${t}.webp" alt="${t}">`;
const WXN={sereno:'Sereno',vento:'Vento',pioggia:'Pioggia',nebbia:'Nebbia',gelo:'Gelo'};
function levelReward(l){const b=(l.reward&&l.reward.bonus)||0;return 20+30+b}

/* ------------------------------------------------ pubblicità: spenta di base. «Prova» mostra una striscia e un finto video, per vedere dove andranno.
   Quando si collegherà un servizio vero (es. AdMob) basta cambiare qui dentro banner() e rewarded(): il resto del gioco non cambia. */
const ST=(n,p)=>{try{window.IAVStats&&IAVStats.track(n,p)}catch(e){}};
const ADS={
  mode:(()=>{try{return localStorage.getItem('isole-ads')==='prova'?'prova':'off'}catch(e){return 'off'}})(),
  on(){return this.mode!=='off'},
  set(m){this.mode=m;try{localStorage.setItem('isole-ads',m)}catch(e){}this.refresh()},
  refresh(){document.body.classList.toggle('adson',this.on());document.querySelectorAll('.adBan').forEach(b=>{b.hidden=!this.on()||!!S.noads});renderAll()},
  last:0,n:0,
  due(){ // a schermo intero solo tra un livello e l'altro: ogni 4 passaggi e mai prima di 3 minuti dall'ultimo
    if(!this.on()||S.noads)return false;this.n++;
    if(this.n%4!==0||Date.now()-this.last<180000)return false;return true},
  interstitial(done){ // annuncio a schermo intero di prova: 5 secondi, poi si può chiudere
    const ov=$('ovAd'),num=ov.querySelector('.adVid'),msg=ov.querySelector('p'),bt=$('adClose');
    this.last=Date.now();ov.hidden=false;bt.hidden=true;let n=5;num.textContent=n;msg.textContent='Annuncio a schermo intero di prova. Nel gioco vero comparirà solo tra un livello e l\u2019altro, mai durante la partita.';bt.textContent='Chiudi';
    const iv=setInterval(()=>{n--;if(n>0){num.textContent=n;return}clearInterval(iv);num.textContent='✓';bt.hidden=false;bt.onclick=()=>{ov.hidden=true;bt.textContent='Prendi la ricompensa';done&&done()}},1000)},
  rewarded(why,cb0){ // chiede un video e chiama cb(true) solo se è stato visto fino in fondo
    const cb=ok=>{ST('ad_rewarded',{why,ok:ok?1:0});cb0(ok)};
    if(!this.on()){cb(false);return}
    const ov=$('ovAd'),num=ov.querySelector('.adVid'),msg=ov.querySelector('p'),bt=$('adClose');
    ov.hidden=false;bt.hidden=true;let n=4;num.textContent=n;msg.textContent='Annuncio di prova ('+why+'). Il video vero arriverà più avanti.';
    const iv=setInterval(()=>{n--;if(n>0){num.textContent=n;return}clearInterval(iv);num.textContent='✓';msg.textContent='Ricompensa pronta!';bt.hidden=false;bt.onclick=()=>{ov.hidden=true;ADS.n=(ADS.n||0)+1;cb(true)}},1000);
  }
};

/* ------------------------------------------------ struttura delle schermate */
const root=el('div');root.id='ovCamp';root.hidden=true;
root.innerHTML=`<div class="cmTop"><button type="button" class="cmBack" id="cmBack" aria-label="Indietro"><svg viewBox="0 0 24 24"><path d="M15 5l-7 7 7 7"/></svg></button><div class="cmTt" id="cmTt">Campagna</div><div class="cmChip" id="cmStars"></div><div class="cmChip" id="cmPearls"></div></div>
<div class="adBan" hidden>Spazio pubblicitario (prova)</div><div class="cmBody" id="cmBody"></div>
<div class="cmTabs" role="tablist">
<button type="button" class="cmTab" role="tab" data-t="map">${ico('flag')}Campagna<i hidden id="mpBadge">1</i></button>
<button type="button" class="cmTab" role="tab" data-t="daily">${ico('cal')}Sfida<i hidden id="dyBadge">1</i></button>
<button type="button" class="cmTab" role="tab" data-t="arsenal">${ico('shield')}Arsenale</button>
<button type="button" class="cmTab" role="tab" data-t="goals">${ico('trophy')}Imprese<i hidden id="acBadge">1</i></button></div>
`;
document.body.appendChild(root);
const sheet=el('div','ov');sheet.id='ovCmSheet';sheet.hidden=true;document.body.appendChild(sheet);
const aid=el('div','ov');aid.id='ovAid';aid.hidden=true;document.body.appendChild(aid);
IAV.onTame=t=>{S.pets=(S.pets||[]);S.pets.push(t);if(S.pets.length>2)S.pets.shift();S.stats.tamed=(S.stats.tamed||0)+1;save();note('Creatura domata: dal prossimo livello combatte con te',2600)};
IAV.onUsed=k=>{S.boost[k]--;S.stats.aids++;save();renderAll()};
const adOv=el('div','ov');adOv.id='ovAd';adOv.hidden=true;adOv.innerHTML='<div class="adBox"><div class="adVid">4</div><p></p><button type="button" class="cmBtn" id="adClose" hidden>Prendi la ricompensa</button></div>';document.body.appendChild(adOv);
{const b=el('div','adBan','Spazio pubblicitario (prova)');b.hidden=true;$('ovStart').appendChild(b)}
{const pr=el('button','btn alt','');pr.id='pRew';pr.type='button';pr.style.minHeight='44px';pr.hidden=true;$('pBack').after(pr);
 $('bPause').addEventListener('click',()=>{const ok=ADS.on()&&IAV.rewindOk&&IAV.rewindOk()&&RW<3;pr.hidden=!ok;if(ok)pr.textContent='▶ Guarda un video: annulla questo turno ('+(3-RW)+' rimasti)'});
 pr.onclick=()=>ADS.rewarded('annulla il turno',ok=>{if(!ok)return;if(IAV.rewindTurn()){RW++;$('ovPause').hidden=true}})}
let tab='map',focusId=null;

function setTop(){
  $('cmStars').innerHTML=star(true)+starsTotal();$('cmPearls').innerHTML=pearl+S.perle;
  const n=goalsReady();const ab=$('acBadge');ab.textContent=n;ab.hidden=!n;
  const db=$('dyBadge'),dbn=dailyBadgeN();db.textContent=dbn;db.hidden=!dbn;chBadge();
  root.querySelectorAll('.cmTab').forEach(b=>b.setAttribute('aria-selected',String(b.dataset.t===tab)));
  $('cmTt').textContent={map:'Campagna',daily:'Sfide',arsenal:'Arsenale',goals:'Imprese'}[tab];
}
/* ------------------------------------------------ l'Esploratore avvisa delle notifiche */
let scoutT=0,scoutOpenDone=false;
function scoutSay(target,txt){
  const old=document.getElementById('scout');if(old)old.remove();clearTimeout(scoutT);
  if(!target||!target.getBoundingClientRect)return;
  const r=target.getBoundingClientRect();if(!r.width)return;
  const d=el('div');d.id='scout';
  const below=r.top<innerHeight*.55;
  d.innerHTML='<i class="scRing"></i><div class="scCard"><img src="assets/pedine/esploratore_oro_normale.webp" alt=""><p>'+txt+'</p></div>';
  document.body.appendChild(d);
  const ring=d.firstChild,card=d.lastChild;
  ring.style.cssText='left:'+(r.left+r.width/2)+'px;top:'+(r.top+r.height/2)+'px';
  card.classList.add(below?'scBelow':'scAbove');
  card.style.top=below?Math.min(innerHeight-130,r.bottom+16)+'px':'';
  card.style.bottom=below?'':Math.max(8,innerHeight-r.top+16)+'px';
  const ax=Math.max(30,Math.min(innerWidth-30,r.left+r.width/2));
  card.style.setProperty('--ax',(ax-parseFloat(getComputedStyle(card).left||0))+'px');
  const hide=()=>{d.classList.add('out');setTimeout(()=>d.remove(),300);clearTimeout(scoutT)};
  d.onclick=hide;scoutT=setTimeout(hide,6500);
  const away=()=>{document.removeEventListener('pointerdown',away,true);setTimeout(hide,150)};document.addEventListener('pointerdown',away,true);
  try{IAV.sfx&&IAV.sfx('sel')}catch(e){}
}
function scoutCamp(){
  if(scoutOpenDone)return;scoutOpenDone=true;
  const b=$('acBadge');if(!b||b.hidden)return;
  const t=b.closest('.cmTab');
  setTimeout(()=>{if(!root.hidden)scoutSay(t,'Ehi capo! Nelle Imprese c\'è qualcosa da ritirare.')},700);
}
function renderAll(){
  refreshHome();
  if(root.hidden)return;
  setTop();const b=$('cmBody'),keep=tab==='map'?b.scrollTop:0;
  b.innerHTML='';b.onscroll=null;
  ({map:renderMap,daily:renderDaily,arsenal:renderArsenal,goals:renderGoals})[tab](b);
  if(tab==='map'){if(focusId){const n=b.querySelector('[data-id="'+focusId+'"]');if(n){b.scrollTop=Math.max(0,topIn(n,b)-b.clientHeight/2+30)}focusId=null}else b.scrollTop=keep;if(b.onscroll)b.onscroll()}
}
function openCamp(t,fid){
  tab=t||'map';focusId=fid||null;
  if(tab==='map'&&!fid){const c=currentLevel()||[...LV].reverse().find(l=>done(l.id));focusId=c?c.id:null}
  $('ovStart').hidden=true;$('ovEnd').hidden=true;sheet.hidden=true;root.hidden=false;renderAll();scoutCamp();
  try{IAV.bgm&&IAV.bgm('menu',.45)}catch(e){}
}
function closeCamp(){scoutOpenDone=false;{const o=document.getElementById('scout');if(o)o.remove()}root.hidden=true;sheet.hidden=true;IAV.showStart();refreshHome();try{IAV.bgm&&IAV.bgm('menu',.45)}catch(e){}}
$('cmBack').onclick=closeCamp;
root.querySelectorAll('.cmTab').forEach(b=>{b.onclick=()=>{tab=b.dataset.t;renderAll();$('cmBody').scrollTop=0}});
root.addEventListener('click',e=>{if(e.target.closest('button'))IAV.sfx('tap')},true);
sheet.addEventListener('click',e=>{if(e.target.closest('button'))IAV.sfx('tap')},true);

/* ------------------------------------------------ battute: boss (a inizio e fine livello-boss) e Ginevra (primo livello di ogni mondo) */
const BOSSQ={1:['«La Rosa è mia, ragazzo. Le isole le comando io, e il vento con loro!»','«Ahi… tieniti la scheggia. Il vento mi ha voltato le spalle.»'],
2:['«Chi entra nella nebbia non esce. Io la scheggia non la mollo.»','«Ora vedi anche tu quanto è fredda la solitudine… prendila.»'],
3:['«Il vulcano erutterà quando lo dico io. E nessuno mi ferma!»','«Il fuoco non obbedisce più a nessuno… la scheggia è tua.»'],
4:['«Ogni tempesta è un mio ordine. Vediamo se il vento ti ascolta!»','«Il vento si è girato… avevi ragione tu. Prendi la scheggia.»'],
5:['«Il bosco è il mio esercito. Ogni albero ti ascolta… e ti giudica.»','«La foresta si è calmata. La scheggia torni al suo posto.»'],
6:['«Fermerò il tempo, e nessuno invecchierà più. Perché dovrei lasciarti la scheggia?»','«Il ghiaccio si scioglie… forse il tempo doveva scorrere davvero.»'],
7:['«Il tuono parla per me. Un passo ancora e il fulmine ti trova.»','«Il menhir tace. Prendi la scheggia, e libera il drago.»'],
8:['«I canali sono i miei confini. Nessuno passa senza il mio permesso.»','«La marea cala… i passaggi sono tuoi. Va’, la scheggia ti aspetta.»'],
9:['«Dal cratere nascono i titani. Senza la scheggia mi spengo: non la darò!»','«Il fuoco… si spegne. Eri più forte della lava.»'],
10:['«Non voglio il potere: ho preso la scheggia per non far sparire il vento. Ma tu non puoi capire.»','«Allora è vero: il vento può vivere libero. Prendi la scheggia, e libera il drago.»']};
const MIRAQ={1:['«La mia bussola è rotta, ma i tuoi occhi vedono lontano. Guidami tu!»','«Una scheggia alla volta: la Rosa si ricomporrà.»'],
2:['«La nebbia ha cancellato la mia mappa… ora disegno a memoria.»','«Se vedi una lanterna, seguila: è un amico.»'],
3:['«Quel drago è legato alla scheggia, lo sento. Non è lui il nemico.»','«La cenere è calda: guarda dove metti i piedi!»'],
4:['«Il vento cambia ogni minuto. Per fortuna so segnarmelo sulla mappa.»','«I cerchi tratteggiati ti dicono dove soffierà: fidati di loro.»'],
5:['«Shh… gli alberi ripetono tutto. Parla piano.»','«Qui conviene scegliere dove combattere, non farsi trovare.»'],
6:['«La mia bussola si è ghiacciata a metà. Sembra indicare… il nulla.»','«Quando il gelo finisce i laghi si riaprono: occhio al ghiaccio!»'],
7:['«Questa valle è piena di fulmini. Resta in movimento!»','«Ho visto il drago nel cielo, prigioniero della scheggia.»'],
8:['«Ogni canale è un confine, ormai. Teniamo i passaggi!»','«La mappa è tutta da rifare… ma noi andiamo avanti.»'],
9:['«Il cratere erutta sempre più spesso. Controlla il ritmo delle eruzioni.»','«Il fuoco ferisce tutti, anche noi: usalo con giudizio.»'],
10:['«Siamo arrivati all’occhio del ciclone. Manca solo l’ultima scheggia.»','«Qualunque cosa accada, sono fiera di averti accompagnato.»']};
/* ------------------------------------------------ Rosa dei Venti: una scheggia per ogni mondo vinto */
function rosaN(){let k=0;while(k<WORLDS.length&&worldDone(k+1))k++;return k}
function openRosa(){
  const k=rosaN(),card=el('div','card menu shCard');
  const rows=WORLDS.map((W,i)=>`<div class="rsRow${i<k?' on':''}"><i style="background:${i<k?W.accent:'transparent'};border-color:${W.accent}"></i><span>${W.id} · ${W.name}</span><em>${i<k?'✓ '+W.boss:'?'}</em></div>`).join('');
  card.innerHTML=`<div class="shHead"><div class="shTt"><h2>La Rosa dei Venti</h2><small>${k}/10 schegge recuperate</small></div><button type="button" class="shClose" id="shX" aria-label="Chiudi">×</button></div>
  <div class="sc shBody" style="align-items:center"><div class="rsBox"><img id="rsOld" src="assets/rosa/rosa_${String(Math.max(0,k-1)).padStart(2,'0')}.webp" alt=""><img id="rsNew" src="assets/rosa/rosa_${String(k).padStart(2,'0')}.webp" alt=""></div>
  <p class="shDesc" style="text-align:center">${k<10?'Ogni boss sconfitto restituisce una scheggia. Prossima: <b>'+WORLDS[k].name+'</b> · '+WORLDS[k].boss+'.':'Hai ricomposto la Rosa dei Venti!'}</p><div class="rsList">${rows}</div></div>`;
  sheet.innerHTML='';sheet.appendChild(card);sheet.hidden=false;
  card.querySelector('#shX').onclick=()=>{sheet.hidden=true};
  const nw=card.querySelector('#rsNew');if(k>0&&S.rosaSeen!==k){nw.style.opacity=0;setTimeout(()=>{nw.style.transition='opacity 1.4s';nw.style.opacity=1},250);S.rosaSeen=k;save()}
}
/* ------------------------------------------------ mappa dei mondi */
const PX=[34,66,38,70,32,64,40,58];
const DEC={1:['pino_a','boschetto_a','pino_b','montagna_b','pino_c','boschetto_b','pino_a','pino_b'],2:['montagna_a','pino_b','montagna_b','pino_c','montagna_a','pino_a','montagna_b','pino_b'],3:['terreno_vulcano_arde','montagna_a','montagna_b','terreno_vulcano_calmo','montagna_a','pino_c','montagna_b','terreno_vulcano_arde'],
4:['boschetto_a','pino_a','montagna_b','boschetto_b','pino_c','montagna_a','pino_b','boschetto_a'],
5:['pino_a','pino_b','boschetto_a','pino_c','boschetto_b','pino_a','pino_b','boschetto_a'],
6:['montagna_a','pino_c','montagna_b','montagna_a','pino_b','montagna_b','pino_c','montagna_a','montagna_b'],
7:['pino_b','montagna_a','boschetto_b','pino_a','montagna_b','pino_c','boschetto_a','montagna_a'],
8:['boschetto_a','pino_a','boschetto_b','pino_b','boschetto_a','pino_c','boschetto_b','pino_a','boschetto_a'],
9:['terreno_vulcano_arde','montagna_a','terreno_vulcano_eruttato','montagna_b','terreno_vulcano_calmo','montagna_a','terreno_vulcano_arde','montagna_b'],
10:['montagna_b','pino_b','terreno_vulcano_calmo','montagna_a','pino_c','boschetto_a','montagna_b','terreno_vulcano_arde','pino_a','montagna_a']};
const S1_NAME='Stagione 1';
/* vita sulla mappa: nuvole con la loro ombra, uccelli, lucciole e (nei mondi di fuoco) braci (solo animazione CSS, ferma con «riduci animazioni») */
function ambient(id,H){
  const a=el('div','cmAmb');a.setAttribute('aria-hidden','true');
  const r=n=>{const x=Math.sin(id*977+n*131)*10000;return x-Math.floor(x)};
  const vul=id===3||id===9||id===10;
  let h='';
  const nC=Math.max(2,Math.round(H/330));
  for(let i=0;i<nC;i++)h+=`<i class="cmCl" style="top:${Math.round(r(i)*(H-80))}px;--w:${90+Math.round(r(i+9)*80)}px;animation-duration:${70+Math.round(r(i+3)*60)}s;animation-delay:-${Math.round(r(i+5)*120)}s"></i><i class="cmCs" style="top:${Math.round(r(i)*(H-80))+70}px;--w:${90+Math.round(r(i+9)*80)}px;animation-duration:${70+Math.round(r(i+3)*60)}s;animation-delay:-${Math.round(r(i+5)*120)+3}s"></i>`;
  const nB=Math.max(1,Math.round(H/520));
  for(let i=0;i<nB;i++)h+=`<svg class="cmBird" viewBox="0 0 22 10" style="top:${Math.round(r(i+20)*(H-60))}px;animation-duration:${34+Math.round(r(i+21)*22)}s;animation-delay:-${Math.round(r(i+22)*40)}s"><path d="M1 8 Q6 0 11 6 Q16 0 21 8" fill="none" stroke="#2b3a55" stroke-width="1.8" stroke-linecap="round"/></svg>`;
  const nG=vul?0:Math.max(5,Math.round(H/110));
  for(let i=0;i<nG;i++)h+=`<i class="cmGl" style="left:${Math.round(r(i+60)*92)}%;top:${Math.round(r(i+80)*H)}px;animation-delay:-${(r(i+99)*6).toFixed(1)}s,-${(r(i+98)*5).toFixed(1)}s;animation-duration:${(4+r(i+7)*3).toFixed(1)}s,${(7+r(i+9)*5).toFixed(1)}s"></i>`;
  if(vul)for(let i=0;i<6;i++)h+=`<i class="cmEm" style="left:${Math.round(r(i+120)*94)}%;animation-delay:-${(r(i+130)*8).toFixed(1)}s;animation-duration:${(6+r(i+140)*5).toFixed(1)}s"></i>`;
  a.innerHTML=h;return a;
}

/* Pallini dei livelli: scostamento dal punto della linea tratteggiata, cosi' stelle e nome non stanno sopra i puntini.
   Mondo 1: valori scelti a mano da Davide con l'editor; altri mondi: stessa logica (in basso e di lato, lontano dalla direzione in cui prosegue la linea). */
const NODE_OFF1=[[-18,5],[10,28],[0,29],[5,20],[-5,20],[-2,32],[-15,30],[2,46]];
function nodeOff(w,i,pts,boss){
  if(w===1&&NODE_OFF1[i])return NODE_OFF1[i];
  if(boss||i===pts.length-1)return [2,46];
  const dir=Math.sign(pts[i+1].x-pts[i].x)||1;
  return [-dir*(i===0?16:9),i===0?6:26];
}
const CKI='<i class="ck"><svg viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.5l4.5 4.5L19 7"/></svg></i>';
const em=p=>`<svg class="em" viewBox="0 0 24 24" fill="currentColor" stroke="currentColor" stroke-width="1.4" stroke-linejoin="round" stroke-linecap="round">${p}</svg>`;
const WEM={
  1:em('<path d="M2 15c3-4 5-4 8 0s5 4 8 0l4-1v8H2z" stroke="none"/><path d="M12 3v9M12 3l5 7h-5" />'),
  2:em('<path d="M7 18a4 4 0 0 1 .3-8 5 5 0 0 1 9.4 1.2A3.4 3.4 0 0 1 17 18z"/>'),
  3:em('<path d="M12 3c1 4 5 5.5 5 10a5 5 0 0 1-10 0c0-2 1-3 2-4 .2 1.2.8 2 1.6 2.3C10 8 11 5 12 3z"/>'),
  4:em('<path d="M13 2L5 13.5h6L10 22l8-11.5h-6z"/>'),
  5:em('<path d="M5 19C5 9 11 4 20 4c0 9-5 15-15 15z"/>'),
  6:em('<path d="M12 2.5v19M4 7l16 10M4 17L20 7" fill="none" stroke-width="2"/>'),
  7:em('<path d="M7 14a4 4 0 0 1 .3-8 5 5 0 0 1 9.4 1.2A3.4 3.4 0 0 1 17 14z"/><path d="M12.8 12l-3 5h3.4l-1.8 5 4.6-6.4h-3.4l1.4-3.6z" stroke="none"/>'),
  8:em('<path d="M3 11l7-2 2 6-6 4zM13 7l8 1-1 7-6-1z"/>'),
  9:em('<path d="M3 21l6-12h6l6 12z"/>'),
  10:em('<path d="M12 12c0-2 3-2 3 0s-3 4-5 2-1-6 3-7 8 1 8 6" fill="none" stroke-width="2.2"/>')
};
function renderMap(b){
  const tailF=document.createDocumentFragment();
  tailF.appendChild(chestStrip());
  // un solo riquadro: partita in corso, avanzamento della stagione, Rosa dei Venti e difficolta' (v0.17.7)
  {const dn=doneCount(),all=dn===LV.length,rk=rosaN(),sv2=IAV.saveInfo(),hub=el('div','cmP cmHub');
    hub.innerHTML=(sv2&&byId[sv2.id]?`<button type="button" class="cmBtn hbRes" id="hbRes"><span>▶ Riprendi</span><small>${byId[sv2.id].id} · ${byId[sv2.id].name} · round ${sv2.round}</small></button>`:'')+
    `<div class="hbTop"><img src="assets/rosa/rosa_${String(rk).padStart(2,'0')}.webp" alt="" width="64" height="64"><div class="hbTx"><h3>${S1_NAME}${all?' · completata!':''}</h3><p>${dn} di ${LV.length} livelli · ⭐ ${starsTotal()}/${LV.length*3}</p><div class="acBar"><i style="width:${Math.round(dn/LV.length*100)}%"></i></div></div></div>
    <button type="button" class="hbRow" id="hbRosa"><span>Rosa dei Venti</span><b>${rk}/10 schegge${rk<10?'':' ✓'}</b><i>›</i></button>
    <button type="button" class="hbRow" id="hbDiff"><span>Difficoltà</span><b>${DN[S.diff]}</b><i>Cambia ›</i></button>`;
    const r=hub.querySelector('#hbRes');if(r)r.onclick=()=>{root.hidden=true;IAV.resume()};
    hub.querySelector('#hbRosa').onclick=openRosa;
    hub.querySelector('#hbDiff').onclick=()=>diffDialog(false,null,null);
    tailF.appendChild(hub)}
  b.appendChild(tailF);
  const jump=el('div','cmJump');jump.setAttribute('role','navigation');jump.setAttribute('aria-label','Vai al mondo');
  const secs={};
  for(const W of WORLDS){const j=el('button','cmJ'+(worldOpen(W.id)?'':' lock'),worldOpen(W.id)?String(W.id):W.id+lockI);j.type='button';j.dataset.w=W.id;j.setAttribute('aria-label','Mondo '+W.id+': '+W.name);
    j.onclick=()=>{const t=secs[W.id];if(t)b.scrollTo({top:Math.max(0,topIn(t,b)-jump.offsetHeight-8),behavior:'auto'})};jump.appendChild(j)}
  b.appendChild(jump);
  for(const W of WORLDS){
    const ws=wLv(W.id),open=worldOpen(W.id),H=ws.length*104+64;
    const sec=el('section','cmW w'+W.id);sec.dataset.w=W.id;if(W.wf)sec.style.setProperty('--wf',W.wf);if(W.wg)sec.style.setProperty('--wg',W.wg);
    const hd=el('div','cmP cmWH',`<h3>Mondo ${W.id} · ${W.name}</h3><p>${W.sub}</p><div class="cmWS">${star(true)}${worldStars(W.id)}/${ws.length*3}</div>`);
    const path=el('div','cmPath');path.style.height=H+'px';
    const pts=ws.map((l,i)=>({x:i===ws.length-1?50:PX[i%PX.length],y:48+i*104}));
    let d='M'+pts[0].x+' '+pts[0].y;for(let i=1;i<pts.length;i++){const a=pts[i-1],c=pts[i],my=(a.y+c.y)/2;d+=' C'+a.x+' '+my+' '+c.x+' '+my+' '+c.x+' '+c.y}
    path.innerHTML=`<svg class="cmLine" viewBox="0 0 100 ${H}" preserveAspectRatio="none"><path d="${d}" fill="none" stroke="rgba(255,255,255,.75)" stroke-width="5" stroke-dasharray="1 11" stroke-linecap="round" vector-effect="non-scaling-stroke"/></svg>`;
    path.insertBefore(ambient(W.id,H),path.firstChild);
    (DEC[W.id]||DEC[1]).forEach((n,i)=>{if(i>=ws.length)return;const left=i%2===0,im=el('img','cmDec');im.src='assets/oggetti/'+n+'.webp';im.alt='';const sz=n.startsWith('terreno')?96:n.startsWith('montagna')?84:60;im.style.width=sz+'px';im.style[left?'left':'right']='0px';im.style.top=(40+i*104-sz/3)+'px';im.style.opacity=.95;path.appendChild(im)});
    ws.forEach((l,i)=>{
      const un=open&&unlocked(l),dn=done(l.id),cur=un&&!dn,boss=l.goal.t==='boss';
      const n=el('button','cmNode'+(dn?' done':'')+(un?'':' lock')+(cur?' cur':'')+(boss?' boss':''));n.type='button';n.dataset.id=l.id;
      const of=nodeOff(W.id,i,pts,boss);
      n.style.left='calc('+pts[i].x+'% + '+of[0]+'px)';n.style.top=(pts[i].y+of[1])+'px';
      n.innerHTML=(boss?crown:'')+`<div class="md">${un?(WEM[W.id]||'')+'<span class="nn">'+l.n+'</span>'+(dn?CKI:''):lockI}</div>`+(un?`<div class="st">${[1,2,3].map(k=>star(k<=starsOf(l.id))).join('')}</div>`:'')+(un||boss?`<div class="nm">${l.name}</div>`:'');
      n.onclick=()=>{if(!open){note(gateText(W),2200);return}if(!un){note('Completa prima il livello '+(i?ws[i-1].id:'precedente'),1800);return}openSheet(l)};
      path.appendChild(n);
    });
    sec.appendChild(hd);sec.appendChild(path);
    if(!open){const g=el('div','cmGate');g.innerHTML=`<div class="cmP"><h3>${lockI.replace('<svg','<svg style="width:28px;height:28px;vertical-align:-6px;margin-right:4px"')}Mondo bloccato</h3><p>${gateText(W)}</p></div>`;sec.appendChild(g)}
    b.appendChild(sec);secs[W.id]=sec;
  }
  // in fondo alla mappa: la prossima stagione, ancora chiusa
  {const s2=el('section','cmW s2');s2.style.setProperty('--wf','grayscale(.75) brightness(.5)');s2.style.setProperty('--wg','linear-gradient(rgba(10,16,34,.5),rgba(10,16,34,.35))');
  const pp=el('div','cmPath');pp.style.height='170px';[[28,40],[52,92],[74,50]].forEach(q=>{const n=el('div','cmNode lock');n.style.left=q[0]+'%';n.style.top=q[1]+'px';n.innerHTML='<div class="md">?</div>';pp.appendChild(n)});s2.appendChild(pp);
  const c2=el('div','cmP cmS2');c2.innerHTML=`${lockI.replace('<svg','<svg class="lk"')}<h3>Stagione 2</h3><p>Nuovi mondi, nuovi nemici e nuove sfide.</p><span class="soon">Arriverà prossimamente</span>`;s2.appendChild(c2);b.appendChild(s2)}
  const sy=()=>{const y=b.scrollTop+jump.offsetHeight+30;let cur=WORLDS[0].id,bt=-1e9;for(const W of WORLDS){const t=topIn(secs[W.id],b);if(t<=y&&t>bt){bt=t;cur=W.id}}
    jump.querySelectorAll('.cmJ').forEach(j=>{const on=+j.dataset.w===cur;j.classList.toggle('on',on);if(on&&!j._seen){}});
    const a=jump.querySelector('.cmJ.on');if(a){const l=a.offsetLeft-jump.clientWidth/2+a.offsetWidth/2;if(Math.abs(jump.scrollLeft-l)>6)jump.scrollLeft=l}};
  b.onscroll=sy;
}
function gateText(W){
  const p=WORLDS.find(x=>x.id===W.id-1);
  if(!worldDone(W.id-1))return 'Completa il boss del mondo «'+p.name+'».';
  return 'Servono '+W.need+' stelle in tutto: ne hai '+starsTotal()+'.';
}

/* ------------------------------------------------ scheda livello */
function drawMini(cv,l){
  const rows=l.map,w=rows[0].length,h=rows.length,cs=Math.max(7,Math.floor(Math.min(124/w,164/h)));
  cv.width=w*cs;cv.height=h*cs;cv.style.width=w*cs+'px';cv.style.height=h*cs+'px';
  const c=cv.getContext('2d');
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){
    const ch=rows[y][x],X=x*cs,Y=y*cs;
    c.fillStyle=(x+y)%2?'#9bd06a':'#a6d874';
    if(ch==='L')c.fillStyle='#55b3d8';else if(ch==='M')c.fillStyle='#8f9099';else if(ch==='V')c.fillStyle='#4a3b38';
    c.fillRect(X,Y,cs,cs);
    if(ch==='F'){c.fillStyle='#3f8f4d';c.beginPath();c.arc(X+cs/2,Y+cs/2,cs*.36,0,7);c.fill()}
    if(ch==='M'){c.fillStyle='#cfd1d8';c.beginPath();c.moveTo(X+cs*.15,Y+cs*.85);c.lineTo(X+cs*.5,Y+cs*.15);c.lineTo(X+cs*.85,Y+cs*.85);c.fill()}
    if(ch==='V'){c.fillStyle='#ff7a3d';c.beginPath();c.arc(X+cs/2,Y+cs/2,cs*.3,0,7);c.fill()}
    if(ch==='S'){c.fillStyle='#ffd24a';c.fillRect(X+cs*.3,Y+cs*.15,cs*.12,cs*.7);c.fillRect(X+cs*.3,Y+cs*.15,cs*.45,cs*.3)}
    if(ch==='T'){c.strokeStyle='#ffe9a6';c.lineWidth=Math.max(2,cs*.14);c.strokeRect(X+cs*.15,Y+cs*.15,cs*.7,cs*.7)}
    if(ch==='1'||ch==='2'){c.fillStyle=ch==='1'?'#f2b84b':'#6f9fe0';c.fillRect(X+cs*.18,Y+cs*.18,cs*.64,cs*.64)}
  }
  for(const [side,col] of [['p','#f2b84b'],['e','#6f9fe0']])for(const u of l[side]||[]){
    const boss=u[3]&&u[3].boss,vip=u[3]&&u[3].vip;
    c.fillStyle=boss?'#ef4a3a':vip?'#6fd0ff':col;c.strokeStyle='#1a1424';c.lineWidth=1.4;c.beginPath();c.arc(u[1]*cs+cs/2,u[2]*cs+cs/2,cs*(boss?.42:.3),0,7);c.fill();c.stroke();
  }
}
function shQuote(l,boss){
  if(boss&&BOSSQ[l.world]){const e=(l.e||[]).find(u=>u[3]&&u[3].boss);return `<div class="shQuote boss"><b>${e&&e[3].name||'Il boss'}</b>${BOSSQ[l.world][0]}</div>`}
  if(l.n===1&&MIRAQ[l.world])return `<div class="shQuote"><b>Ginevra</b>${MIRAQ[l.world][0]}<br>${MIRAQ[l.world][1]}</div>`;
  return '';
}
function openSheet(l){
  const W=WORLDS.find(x=>x.id===l.world),rec=S.lv[l.id]||{s:0},g=goalText(l),boss=l.goal.t==='boss';
  const sv=IAV.saveInfo(),same=sv&&sv.id===l.id;
  const wx=[...new Set((l.weather&&l.weather.pool)||['sereno','vento','pioggia','nebbia','gelo'])];
  const en=(l.e||[]).length,wv=(l.waves||[]).reduce((a,w)=>a+w.u.length,0);
  const d=S.diff,best=dOf(rec),mult=DF.mult[d];
  const card=el('div','card menu shCard');
  const starRows=[['Vinci il livello']].concat((l.stars||[]).map(x=>[x.txt])).map((x,i)=>`<div class="shStar${i<rec.s?'':' off'}">${star(i<rec.s)}<span>${x[0]}</span></div>`).join('');
  card.innerHTML=`<div class="shHead"><div class="shNum${boss?' boss':''}">${l.id}</div><div class="shTt"><h2>${l.name}</h2><small>Mondo ${W.id} · ${W.name}</small></div><button type="button" class="shClose" id="shX" aria-label="Chiudi">×</button></div>
  <div class="sc shBody">
  <p class="shDesc">${l.desc}</p>
  ${shQuote(l,boss)}
  <div class="shDiffRow"><span>Difficoltà: <b>${DN[d]}</b></span><button type="button" class="shChg" id="shChg">Cambia</button></div>
  <div class="shMid"><canvas class="shMap" id="shMap"></canvas><div class="shSide"><div class="shGoalT">${ico('flag').replace('<svg','<svg style="width:18px;height:18px;flex:none"')}<b>${g[0]}</b></div><div class="shStars">${starRows}</div></div></div>
  <div class="shNote">${g[1]} Limite: ${l.rounds} round · campo ${l.map[0].length}×${l.map.length}.</div>
  <div class="shChips"><span class="shChip">${en?en+' nemici':'Solo ondate'}${en&&wv?' + '+wv+' a ondate':wv?' · '+wv+' unità':''}</span>${best>=0?`<span class="shChip ok">✓ Vinto in ${DN[best]}</span>`:''}${wx.map(t=>`<span class="shChip" title="${WXN[t]}">${wxIcon(t)}${WXN[t]}</span>`).join('')}</div>
  <div class="shUnR"><span class="shSave">Unità:</span><div class="shUn">${(l.allow||[]).map(t=>`<img src="${IAV.unitImg(t)}" alt="${UT[t].n}" title="${UT[t].n}">`).join('')}</div></div>
  <div class="shSave">Primo successo: fino a ${Math.max(1,Math.round(levelReward(l)*mult))} perle${l.reward&&l.reward.bonus?' (compreso il bonus boss)':''}${mult!==1?' · ricompensa ×'+mult:''}.</div>
  ${(sv&&!same)?`<div class="shSave shWarn">Hai una partita in corso (${sv.id}): iniziare questo livello la cancella.</div>`:''}
  </div>
  <div class="cmRow shFoot">${same?'<button type="button" class="cmBtn" id="shRes">Riprendi</button><button type="button" class="cmBtn alt" id="shGo">Ricomincia</button>':'<button type="button" class="cmBtn" id="shGo">Inizia</button>'}</div>`;
  sheet.innerHTML='';sheet.appendChild(card);sheet.hidden=false;
  drawMini(card.querySelector('#shMap'),l);
  card.querySelector('#shX').onclick=()=>{sheet.hidden=true};
  let xtra=null,soc=false;
  card.querySelector('#shGo').onclick=()=>{sheet.hidden=true;startLevel(l,undefined,xtra,soc)};
  if(!same&&socLevel(l.id)){const sl=socLevel(l.id),n=S.fails[l.id];const v=el('button','cmBtn alt','Ti serve una mano? Attiva il soccorso');v.type='button';v.style.cssText='width:100%;margin-top:8px';
    const nt=el('div','shNote','Hai perso questo livello '+n+(n===1?' volta':' volte')+'. Con il soccorso le tue unità partono con '+SOC[sl].t+' solo in questa partita.');nt.style.marginTop='8px';
    v.onclick=()=>{soc=!soc;v.textContent=soc?'✓ Soccorso attivo (tocca per toglierlo)':'Ti serve una mano? Attiva il soccorso';v.classList.toggle('alt',!soc)};
    card.querySelector('.shBody').appendChild(nt);card.querySelector('.shBody').appendChild(v)}
  if(ADS.on()&&l.id!=='1-1'&&!same){const v=el('button','cmBtn alt','▶ Guarda un video: +1 unità in questo livello');v.type='button';v.style.cssText='width:100%;margin-top:8px';
    v.onclick=()=>ADS.rewarded('unità in più',ok=>{if(!ok)return;xtra=[extraU(l)];v.disabled=true;v.textContent='✓ Unità in più pronta: parte con te'});
    card.querySelector('.shBody').appendChild(v)}
  card.querySelector('#shChg').onclick=()=>diffDialog(false,()=>openSheet(l),()=>openSheet(l));
  const r=card.querySelector('#shRes');if(r)r.onclick=()=>{sheet.hidden=true;root.hidden=true;IAV.resume()};
}

/* ------------------------------------------------ difficolta' della campagna (v0.17.7): si sceglie all'inizio, poi si cambia dal menu (con un video: una volta, poi libero per un'ora) */
const DIFF_FREE_MIN=60;
const DIFF_TXT=['Il nemico sbaglia di più e ti mostra le mosse che farà. Per imparare con calma.','La sfida di base: il nemico è attento ma non perfetto.','Nemici più forti, rinforzi e nessun errore. Per chi vuole davvero sfidarsi.'];
function diffDialog(first,done,back){
  const card=el('div','card menu shCard dfCard');
  const left=Math.max(0,Math.ceil(((S.adDiff||0)-Date.now())/60000));
  const apply=d=>{S.diff=d;S.diffSet=1;save();sheet.hidden=true;ST('diff_set',{d,first:first?1:0});renderAll();if(!first)note('Difficoltà: '+DN[d],1800);done&&done()};
  const close=()=>{sheet.hidden=true;back&&back()};
  const list=()=>{
    card.innerHTML=`<div class="shHead"><div class="shTt"><h2>${first?'Scegli la difficoltà':'Cambia difficoltà'}</h2><small>${first?'Vale per tutta la campagna. Potrai cambiarla dal menu.':'Vale per tutta la campagna'}</small></div>${first?'':'<button type="button" class="shClose" id="dfX" aria-label="Chiudi">×</button>'}</div>
    <div class="sc shBody dfList">${[0,1,2].map(i=>`<button type="button" class="dfOpt" data-d="${i}" aria-pressed="${!first&&i===S.diff}"><b>${DN[i]}</b><span>${DIFF_TXT[i]}</span><small>Perle ×${DF.mult[i]}</small></button>`).join('')}<div class="dfOpt lock">${lockI}<b>Insane</b><span>Arriverà più avanti</span></div>${!first&&left>0?`<div class="shNote">Puoi cambiare liberamente ancora per ${left>=60?Math.round(left/60)+' h':left+' min'}.</div>`:''}</div>`;
    const x=card.querySelector('#dfX');if(x)x.onclick=close;
    card.querySelectorAll('.dfOpt[data-d]').forEach(b=>{b.onclick=()=>{
      const d=+b.dataset.d;
      if(first||d===S.diff||Date.now()<(S.adDiff||0)||!ADS.on()){if(d===S.diff&&!first){close();return}apply(d);return}
      ask(d)}});
  };
  const ask=d=>{
    card.innerHTML=`<div class="shHead"><div class="shTt"><h2>Passa a ${DN[d]}</h2><small>Un breve video, poi cambi</small></div></div>
    <div class="sc shBody"><p class="shDesc">Per cambiare difficoltà guarda un breve video. Dopo, per ${DIFF_FREE_MIN>=60?DIFF_FREE_MIN/60+' ora':DIFF_FREE_MIN+' minuti'} puoi cambiare quante volte vuoi senza altri video.</p></div>
    <div class="cmRow shFoot"><button type="button" class="cmBtn alt" id="dfNo">Indietro</button><button type="button" class="cmBtn" id="dfYes">▶ Guarda il video</button></div>`;
    card.querySelector('#dfNo').onclick=list;
    card.querySelector('#dfYes').onclick=()=>ADS.rewarded('cambio difficoltà',ok=>{if(!ok)return;S.adDiff=Date.now()+DIFF_FREE_MIN*60000;apply(d)});
  };
  list();sheet.innerHTML='';sheet.appendChild(card);sheet.hidden=false;
}
let RW=0;
function extraU(l){const a=(l.allow&&l.allow.length)?l.allow:['G'];return a.includes('G')?'G':a[0]}
/* Soccorso (v0.14.3): dopo 3 sconfitte di fila nello stesso livello il gioco offre una mano gratis; dopo 5 un po' di più */
const SOC=[null,{hp:2,atk:0,t:'+2 vita'},{hp:3,atk:1,t:'+3 vita e +1 attacco'}];
function socLevel(id){const n=(S.fails&&S.fails[id])||0;return n>=5?2:n>=3?1:0}
function startLevel(l,dArg,extra,soc){
  root.hidden=true;sheet.hidden=true;RW=0;
  bsSee(l);bsSeeSp(l);skinApply();
  const sl=soc?Math.max(socLevel(l.id),1):0;
  let d=dArg===undefined?S.diff:dArg; // la scelta della difficolta' puo' arrivare dopo (primo livello)
  const um=()=>{const m=upgMap(d);if(sl){const b=SOC[sl];for(const t of Object.keys(m)){m[t].hp+=b.hp;m[t].atk+=b.atk}}return m};
  const go=()=>{if(dArg===undefined)d=S.diff;ST('level_start',{level:l.id,diff:d,soc:sl});IAV.startLevel(foeScale(DF.apply(l,d),l.world),{upg:um(),allow:l.allow||null,pets:(S.pets||[]).slice(0,2),extra:extra||null});setTimeout(()=>gdStart(l),1400);if(sl)setTimeout(()=>IAV.toast('Soccorso attivo: le tue unità partono con '+SOC[sl].t,3600),900)};
  S.tu=S.tu||{};
  if(l.id==='1-1'&&!S.tu.intro&&IAV.practiceIntro){ // primo livello: prima il campo di prova guidato su tutte le truppe
    S.tu.intro=1;['G','A','E'].forEach(t=>S.tu[t]=1);save();
    const prova=()=>{window.__noStory=1;const tut=()=>IAV.practiceIntro(go);if(S.diffSet)tut();else diffDialog(true,tut,null)}; // prima la storia, poi la scelta della difficolta', poi il campo di prova, poi il livello
    if(window.StoryW1)window.StoryW1(1,prova);else prova();
    return;
  }
  const pend=(S.tu.pend||[]).filter(t=>IAV.practiceUnit);
  if(pend.length){ // personaggi appena sbloccati: mini campo di prova solo su di loro, uno alla volta
    S.tu.pend=[];save();
    const next=()=>{const t=pend.shift();if(t)IAV.practiceUnit(t,next);else go()};next();
    return;
  }
  if(l.goal&&l.goal.t==='boss'&&BOSSQ[l.world]){
    S.tu.bq=S.tu.bq||{};
    if(!S.tu.bq[l.id]){S.tu.bq[l.id]=1;save();const nm=bossOf(l);
      showCards([{kind:'sc2Boss',img:IAV.bossImg(nm,false),tag:'Il boss del mondo '+l.world,title:nm,text:BOSSQ[l.world][0],foot:l.tip?'Obiettivo: '+l.tip:'',btn:'Combatti!'}],go);
      return}
  }
  go();
}

/* ------------------------------------------------ scene di storia (v0.14.5): confronto col boss, boss sconfitto, fine del mondo */
const EPI={
1:['La prima scheggia torna alla Rosa dei Venti e l’ago ricomincia a tremare. Per la prima volta il vento soffia dove vuoi tu.','«Una scheggia alla volta, la Rosa si ricomporrà. Oltre l’orizzonte ci aspettano i Monti della Nebbia.»'],
2:['La nebbia si dirada piano, come un sipario. Tra le rocce ora si vede la strada, e la seconda scheggia brilla nella Rosa.','«Ho ritrovato un pezzo della mia mappa! Davanti a noi c’è il fuoco: le Terre di Fuoco.»'],
3:['Il vulcano si assopisce e la cenere smette di salire. La terza scheggia scalda la Rosa come un piccolo sole.','«Hai le mani sporche di cenere, ma il passo leggero. Ora il Golfo delle Tempeste: tieni saldo il timone.»'],
4:['Le onde si calmano e il vento si fa gentile. Con la quarta scheggia la Rosa gira più decisa, come se ricordasse la strada.','«Fidati dei cerchi tratteggiati, sempre. Adesso la Foresta dei Sussurri: parla piano.»'],
5:['Gli alberi smettono di sussurrare e lasciano passare un raggio di luce. Con la quinta scheggia la Rosa è a metà.','«Metà della Rosa è con noi! Ma l’aria si fa fredda: sono gli Altopiani del Gelo.»'],
6:['Il ghiaccio si scioglie con un lungo scricchiolio e sotto compare l’acqua limpida. La sesta scheggia porta la Rosa oltre la metà.','«La mia bussola non è più congelata: indica avanti! Dopo il gelo, la Valle dei Tuoni.»'],
7:['Il tuono si allontana e la pioggia lava via la polvere. Con la settima scheggia la Rosa luccica anche sotto le nuvole.','«Sento ancora l’eco, ma ormai è lontana. Ci aspetta l’Arcipelago Spezzato: ogni isola è una piccola guerra.»'],
8:['I canali sono di nuovo liberi e le isole si salutano da una riva all’altra. Con l’ottava scheggia ne mancano solo due.','«Ne mancano due! Il Cratere Antico è vicino: lo senti, il calore?»'],
9:['Il cratere si spegne con un lungo respiro e la lava si fa roccia. Con la nona scheggia la Rosa è quasi intera.','«Ultima tappa: l’Occhio del Ciclone. Dopo, la Rosa sarà completa.»'],
10:['Il ciclone si apre e al centro c’è il silenzio. La decima scheggia chiude la Rosa dei Venti: il vento torna libero, e con lui le isole.','«Ce l’hai fatta. La Stagione 1 è finita… ma il vento ha ancora strade da mostrarci.»']};
const sc2=document.createElement('div');sc2.id='ovSc2';sc2.hidden=true;document.body.appendChild(sc2);
let pendCards=[];
function showCards(cards,done){
  let i=0;
  const next=()=>{
    if(i>=cards.length){sc2.hidden=true;sc2.innerHTML='';done&&done();return}
    const c=cards[i++],last=i>=cards.length;
    sc2.innerHTML=`<div class="sc2Card cmP${c.kind?' '+c.kind:''}">${c.img?`<img class="sc2Img" src="${c.img}" alt="">`:''}<div class="sc2Tag">${c.tag}</div><h3>${c.title}</h3><p class="sc2Q">${c.text}</p>${c.text2?`<p class="sc2M">${c.text2}</p>`:''}${c.foot?`<div class="sc2F">${c.foot}</div>`:''}<button type="button" class="cmBtn sc2B">${c.btn||(last?'Continua':'Avanti')}</button></div>`;
    sc2.hidden=false;sc2.querySelector('.sc2B').onclick=()=>{IAV.sfx('tap');next()};
  };
  next();
}
function bossOf(l){const e=(l.e||[]).find(u=>u[3]&&u[3].boss);return e&&e[3]&&e[3].name||'Il boss'}
IAV.preEnd=(o,cb)=>{if(!pendCards.length)return false;const c=pendCards;pendCards=[];showCards(c,cb);return true};

/* ------------------------------------------------ Brezza, la guida: battute a inizio e a fine livello (v0.16.3) */
const GD_N='Brezza';
const GDL={
 stations:['«Occupa le stazioni e tienile: il vento lavora per chi ha pazienza.»','«Due stazioni valgono più di una carica a testa bassa.»','«Guarda dove sono le stazioni prima di muovere: la mappa parla.»'],
 elim:['«Qui si vince alla vecchia maniera. Non farti circondare!»','«Colpisci in gruppo: un nemico isolato è mezzo battuto.»','«Meno unità perdi, più stelle porti a casa.»'],
 survive:['«Non devi vincere: devi durare. Fatti forte dove ti conviene.»','«Resistere è un’arte. Stringiti attorno alla base.»'],
 reach:['«La strada è lunga, ma il tempo non è infinito. Avanti, senza fermarti!»','«Guarda la meta e pensa ai passi, non ai nemici.»'],
 carry:['«Chi porta il messaggio non deve combattere: proteggilo!»','«Tienilo dietro le tue unità. Se cade, è finita.»'],
 boss:['«Questo è un boss: ha più vita e colpisce duro. Usa le abilità!»','«Aspetta il momento giusto e usa Carica o Raffica quando serve.»'],
 retry:['«Ci riproviamo: stavolta cambia strategia, non coraggio.»','«Ogni sconfitta ti insegna dove mettere le unità. Riprova!»','«Prova a usare un’abilità in più: fanno la differenza.»'],
 win3:['«Perfetto! Nemmeno un graffio alla tua reputazione.»','«Tre stelle! La Rosa dei Venti ti ringrazia.»','«Così si fa. Il vento è dalla tua parte.»'],
 win:['«Bella vittoria! Con più calma ora puoi prenderti anche la terza stella.»','«Ottimo lavoro. Rigiocalo per le stelle mancanti?»','«Un passo avanti verso la Rosa. Ma sei capace di fare meglio.»'],
 lose:['«Non è finita: il vento cambia sempre.»','«Respira. Poi guarda dove hai perso più unità.»','«Capita ai migliori. Riprova con una mossa diversa.»']
};
const gdPick=(k,seed)=>{const a=GDL[k]||GDL.stations;let h=0;for(const c of String(seed))h=(h*31+c.charCodeAt(0))>>>0;return a[h%a.length]};
function gdImg(){return IAV.unitImg('E')}
function gdBubble(txt){
  try{
    let b=$('gdBub');if(!b){b=el('div','');b.id='gdBub';document.body.appendChild(b)}
    b.innerHTML=`<img src="${gdImg()}" alt=""><div><b>${GD_N}</b><span>${txt}</span></div>`;
    b.classList.remove('off');b.hidden=false;clearTimeout(b._t);
    const hide=()=>{b.classList.add('off');setTimeout(()=>{b.hidden=true},400)};
    b.onclick=hide;b._t=setTimeout(hide,6500);
  }catch(e){}
}
function gdStart(l){
  if(l.id==='1-1')return;
  const f=(S.fails&&S.fails[l.id])||0,pr=S.lv[l.id]||{};
  if(f>0)return gdBubble(gdPick('retry',l.id+f));
  if(pr.done)return;
  const k=l.goal&&GDL[l.goal.t]?l.goal.t:'stations';
  gdBubble(gdPick(k,l.id));
}
const gdNote=(win,s,l,f)=>`<div class="ceNote ceGd"><img src="${gdImg()}" alt=""><span><b>${GD_N}:</b> ${gdPick(win?(s>=3?'win3':'win'):'lose',l.id+f+s)}</span></div>`;

/* ------------------------------------------------ Arsenale: unità, potenziamenti e scorte di aiuti */
const BOOST={
  sereno:{n:'Cielo sereno',d:'Azzera il meteo di questo round: niente vento, pioggia, nebbia o gelo.',img:'assets/interfaccia/icona_meteo_sereno.webp'},
  cura:{n:'Cura',d:'Le tue unità ferite recuperano fino a 3 punti vita ciascuna.',img:'assets/interfaccia/icona_cuore.webp'},
  rinforzo:{n:'Rinforzo',d:'Un Guerriero in più compare subito sulla tua base.',img:null}
};
const boostTotal=()=>S.boost.sereno+S.boost.cura+S.boost.rinforzo;
IAV.boostCount=boostTotal;

// Conferma del potenziamento: mostra cosa cambia (es. Attacco 7 → 8) prima di spendere le perle.
function askUpgrade(t){
  const k=S.up[t]||0,T=UT[t],bn=upB(t,k),nx=upB(t,k+1);if(k>=UPN||!upCan(t))return;
  let o=$('ovUp');if(!o){o=el('div','ov');o.id='ovUp';document.body.appendChild(o)}
  const line=(n,a,b)=>b!==a?`<div class="upRow"><span>${n}</span><b>${a} <i>→</i> <em>${b}</em></b></div>`:`<div class="upRow"><span>${n}</span><b>${a}</b></div>`;
  o.innerHTML=`<div class="card upCard"><img class="sp" src="${IAV.unitImg(t)}" alt=""><h3>Potenzia ${T.n}</h3><p>Liv. ${k+1} → Liv. ${k+2} (massimo ${UPN+1})</p>`+
    line('Vita',T.hp+bn.hp,T.hp+nx.hp)+line('Attacco',T.atk+bn.atk,T.atk+nx.atk)+
    `<div class="ceBtns"><button type="button" class="cmBtn" id="upYes">${pearl.replace('<svg','<svg style="width:18px;height:18px"')}${UPC[k]} · Potenzia</button><button type="button" class="cmBtn alt" id="upNo">Annulla</button></div></div>`;
  o.hidden=false;
  $('upNo').onclick=()=>{o.hidden=true};
  $('upYes').onclick=()=>{o.hidden=true;if(!upCan(t))return;ST('upgrade',{unit:t,lv:k+1});S.perle-=UPC[k];S.up[t]=k+1;if(S.tu&&S.tu.ars===1)S.tu.ars=2;S.stats.upg=upgCount();dmAdd('upg',1);save();IAV.sfx('recruit');note(T.n+' potenziato',1400);renderAll()};
}
/* Guida alla prima visita dell'Arsenale (dopo la prima vittoria): dice dove premere e cosa fa */
function coachArs(b){
  const old=root.querySelector('.coach');if(old)old.remove();
  if(S.tu&&S.tu.ars===1&&tab==='arsenal'){
    const bt=[...b.querySelectorAll('.arRow:not(.arLock) button.cmBtn:not([disabled])')][0];
    if(bt){bt.classList.add('coachRing');setTimeout(()=>{try{bt.scrollIntoView({block:'center',behavior:'smooth'})}catch(e){}},250)}
    const c=el('div','coach');
    c.innerHTML='<b>L’Arsenale: qui diventi più forte</b><span>Le perle (la moneta azzurra in alto) le guadagni vincendo i livelli. Sotto ogni unità c’è un pulsante con il prezzo: toccalo per potenziarla, +1 vita o +1 attacco. Ogni potenziamento costa un po’ di più, e il livello massimo sale man mano che avanzi nella campagna. <u>Prova ora</u> con il pulsante che lampeggia.</span><button type="button" class="cmBtn alt">Ho capito</button>';
    c.querySelector('button').onclick=()=>{S.tu.ars=2;save();c.remove();b.querySelectorAll('.coachRing').forEach(x=>x.classList.remove('coachRing'))};
    root.appendChild(c);
  }
}
function renderArsenal(b){
  if(shopOk)renderShop(b);
  const bx=el('div','cmP');bx.innerHTML='<h3>Scorte di aiuti</h3><p>Li usi durante un livello con il tasto a sinistra, sotto il menu. Ognuno una volta per livello.</p>';
  for(const k of Object.keys(BOOST)){
    const r=el('div','arBoost');r.style.marginTop='9px';
    r.innerHTML=(BOOST[k].img?`<img src="${BOOST[k].img}" alt="">`:`<img src="${IAV.unitImg('G')}" alt="">`)+`<div class="tx"><b>${BOOST[k].n}</b><span>${BOOST[k].d}</span></div><div class="n">×${S.boost[k]}</div>`;
    bx.appendChild(r);
  }
  if(ADS.on()){const v=el('button','cmBtn alt','▶ Guarda un video: +1 aiuto');v.type='button';v.style.marginTop='9px';v.style.width='100%';v.onclick=()=>ADS.rewarded('aiuto in regalo',ok=>{if(!ok)return;const k=['sereno','cura','rinforzo'][Math.floor(Math.random()*3)];S.boost[k]++;save();note('Hai ricevuto: '+BOOST[k].n,1800);renderAll()});bx.appendChild(v)}
  b.appendChild(bx);
  const hd=el('div','cmP cmUp','<h3>Potenziamenti</h3><p>Spendi le perle per rendere le unità più forti. Valgono solo in campagna.</p>');b.appendChild(hd); // un solo riquadro: titolo + tutte le unità
  for(const t of Object.keys(UN)){
    const open=unitOpen(t),k=S.up[t]||0,T=UT[t],bn=upB(t,k),nx=k<UPN?upB(t,k+1):null;
    const row=el('div','arRow arIn'+(open?'':' arLock'));
    const first=firstLevelOf(t);
    if(!open){row.innerHTML=`<img class="sp" src="${IAV.unitImg(t)}" alt=""><div class="tx"><b>???</b><span>Si sblocca completando il livello ${first.id}</span></div>`;}else
    row.innerHTML=`<i class="arLv${k>=UPN?' max':''}">${open?'Liv. '+(k+1)+(k>=UPN?' · MAX':''):''}</i><img class="sp" src="${IAV.unitImg(t)}" alt=""><div class="tx"><b>${T.n}</b><span>Vita ${T.hp+bn.hp} · Attacco ${T.atk+bn.atk} · Passi ${T.mv} · Gittata ${T.rg}</span><div class="arPips">${[1,2,3,4,5,6].map(i=>`<i class="${i<=k?'on':''}"></i>`).join('')}</div>${open?`<span class="arRank">${rankOf(t)?'★'.repeat(rankOf(t))+' Grado '+RKN[rankOf(t)]:'Nessun grado'}${rankOf(t)<5?' · '+((S.xp&&S.xp[t])||0)+'/'+RKT[rankOf(t)]+' uccisioni':' · MAX'}</span>`:''}<span>${open?(nx?(upOk(k)?'Prossimo: ':'Dal mondo '+upGate(k)+' · ')+(nx.hp-bn.hp?'+'+(nx.hp-bn.hp)+' vita ':'')+(nx.atk-bn.atk?'+'+(nx.atk-bn.atk)+' attacco':''):'Potenziata al massimo'):'Si sblocca completando il livello '+first.id}</span></div>`;
    if(open&&nx){const gate=upOk(k);const bt=el('button','cmBtn'+(gate?'':' alt'),gate?`${pearl.replace('<svg','<svg style="width:18px;height:18px"')}${UPC[k]}`:'Mondo '+upGate(k));bt.type='button';bt.disabled=!gate||S.perle<UPC[k];
      bt.onclick=()=>askUpgrade(t);row.appendChild(bt)}
    hd.appendChild(row);
  }
  if(SKINS_ON)renderSkins(b);
  coachArs(b);
}

/* ------------------------------------------------ Veterania: ogni classe sale di grado con le uccisioni */
const RKT=[15,50,120,250,500]; // uccisioni per Grado I..V
const RKB=[null,{},{hp:1},{},{atk:1},{hp:1}]; // bonus ottenuti a ogni grado
const rankOf=t=>{const x=(S.xp&&S.xp[t])||0;let r=0;for(const q of RKT)if(x>=q)r++;return r};
const rankB=t=>{const r=rankOf(t),b={hp:0,atk:0};for(let i=1;i<=r;i++){const q=RKB[i]||{};b.hp+=q.hp||0;b.atk+=q.atk||0}return b};
IAV.rank=rankOf;
const RKN=['','I','II','III','IV','V'];
/* ------------------------------------------------ Forzieri (4 posti, aprono dopo un tempo o subito con le perle) */
const CHT={ // tipo: [nome, minuti, colore legno, colore fasce, perle min-max, aiuti sicuri, probabilità aiuto, probabilità stendardo]
  legno:{n:'Forziere di legno',min:5,w:'#9b6a36',b:'#d9b56a',p:[15,30],aid:0,pa:.25,ps:0},
  argento:{n:'Forziere d’argento',min:30,w:'#7e8794',b:'#dfe6ee',p:[35,60],aid:0,pa:.5,ps:0},
  oro:{n:'Forziere d’oro',min:120,w:'#b67a1c',b:'#ffd45a',p:[80,140],aid:1,pa:0,ps:.2},
  magico:{n:'Forziere magico',min:240,w:'#5b35b0',b:'#c9a6ff',p:[200,320],aid:2,pa:0,ps:.5}
};
const CHN=4;
function chestSVG(t,open){
  const d=CHT[t];
  return `<svg class="chSvg" viewBox="0 0 64 56" aria-hidden="true"><g class="chLid" style="transform-origin:8px 24px;${open?'transform:rotate(-38deg)':''}"><path d="M6 24 Q6 8 32 8 Q58 8 58 24 Z" fill="${d.w}" stroke="#2e1a08" stroke-width="2.4" stroke-linejoin="round"/><rect x="28" y="8" width="8" height="16" fill="${d.b}" stroke="#2e1a08" stroke-width="1.6"/></g><rect x="6" y="24" width="52" height="26" rx="3" fill="${d.w}" stroke="#2e1a08" stroke-width="2.4"/><rect x="6" y="30" width="52" height="5" fill="${d.b}" opacity=".9"/><rect x="27" y="26" width="10" height="13" rx="2" fill="${d.b}" stroke="#2e1a08" stroke-width="1.6"/><circle cx="32" cy="32" r="2" fill="#2e1a08"/>${t==='magico'?'<path d="M32 -1 l2 5 5 .5 -4 3 1.5 5 -4.5 -3 -4.5 3 1.5 -5 -4 -3 5 -.5z" fill="#fff3b0" stroke="#7a52c8" stroke-width="1"/>':''}</svg>`;
}
function chBadge(){const b=$('mpBadge');if(!b)return;const n=(S.ch||[]).filter(c=>c&&c.rt<=Date.now()).length;b.textContent=n;b.hidden=!n}
setInterval(chBadge,10000);
const chLeft=c=>Math.max(0,c.rt-Date.now());
const chFmt=ms=>{const s=Math.ceil(ms/1000),h=Math.floor(s/3600),m=Math.floor(s%3600/60),r=s%60;return h?`${h} h ${String(m).padStart(2,'0')} min`:m?`${m} min ${String(r).padStart(2,'0')} s`:`${r} s`};
const chCost=c=>Math.max(1,Math.ceil(chLeft(c)/60000/4)); // circa 1 perla ogni 4 minuti rimasti
function chestGive(t){
  S.ch=S.ch||[];while(S.ch.length<CHN)S.ch.push(null);
  const i=S.ch.indexOf(null);if(i<0)return false;
  S.ch[i]={t,rt:Date.now()+CHT[t].min*60000};save();try{scheduleNotifs()}catch(e){}return true;
}
function chestRoll(t){
  const d=CHT[t],rw={perle:d.p[0]+Math.floor(Math.random()*(d.p[1]-d.p[0]+1)),aids:[],skin:null};
  let na=d.aid+(Math.random()<d.pa?1:0);
  for(let i=0;i<na;i++)rw.aids.push(['sereno','cura','rinforzo'][Math.floor(Math.random()*3)]);
  if(Math.random()<d.ps){const un=SKINS.filter(s=>s[2]>0&&!skinOwn(s[0])&&(t==='magico'||s[2]<=120));if(un.length)rw.skin=un[Math.floor(Math.random()*un.length)]}
  if(!rw.skin&&d.ps&&t==='magico')rw.perle+=100;
  return rw;
}
function chestOpen(i){
  const c=S.ch&&S.ch[i];if(!c||chLeft(c)>0)return;
  const rw=chestRoll(c.t);S.ch[i]=null;
  S.perle+=rw.perle;for(const k of rw.aids)S.boost[k]++;
  if(rw.skin){S.skins=S.skins||{};S.skins[rw.skin[0]]=1}
  S.stats.chests=(S.stats.chests||0)+1;save();
  const o=el('div','ov chOv');o.style.zIndex=9100;
  const rows=[`<div class="chRow">${pearl}<b>+${rw.perle}</b> perle</div>`].concat(rw.aids.map(k=>`<div class="chRow"><img src="${BOOST[k].img||IAV.unitImg('G')}" alt=""><b>${BOOST[k].n}</b></div>`),rw.skin?[`<div class="chRow chRare"><img src="assets/oggetti/icona_${rw.skin[0]}.webp" alt=""><b>Stendardo ${rw.skin[1]}!</b></div>`]:[]);
  o.innerHTML=`<div class="chBox"><h3>${CHT[c.t].n}</h3><div class="chStage"><div class="chShake">${chestSVG(c.t,false)}</div></div><div class="chRows"></div><button type="button" class="cmBtn" hidden>Fantastico!</button></div>`;
  document.body.appendChild(o);
  const st=o.querySelector('.chStage'),rr=o.querySelector('.chRows'),bt=o.querySelector('.cmBtn');
  try{IAV.sfxX('tick')}catch(e){}
  setTimeout(()=>{st.innerHTML='<div class="chBurst"></div>'+chestSVG(c.t,true);try{IAV.sfxX('bossdown')}catch(e){}try{IAV.buzz&&IAV.buzz([30,40,60])}catch(e){}},900);
  rows.forEach((r,n)=>setTimeout(()=>{rr.insertAdjacentHTML('beforeend',r);try{IAV.sfxX(n?'star':'coin',0)}catch(e){}},1500+n*550));
  setTimeout(()=>{bt.hidden=false},1500+rows.length*550);
  bt.onclick=()=>{o.remove();renderAll()};
}
function chestStrip(){
  const p=el('div','cmP cmCh');p.innerHTML='<h3>Forzieri</h3>';
  const g=el('div','chGrid');S.ch=S.ch||[];while(S.ch.length<CHN)S.ch.push(null);
  S.ch.forEach((c,i)=>{
    const s=el('div','chSlot'+(c?'':' empty'));
    if(!c){s.innerHTML='<span>Vuoto</span><small>Vinci un livello</small>';g.appendChild(s);return}
    const left=chLeft(c),d=CHT[c.t];
    s.dataset.i=i;
    s.innerHTML=chestSVG(c.t,false)+`<b>${d.n.replace('Forziere ','').replace(/^di /,'').replace(/^d’/,'')}</b>`;
    const tm=el('small','chT','');s.appendChild(tm);
    const bt=el('button','cmBtn');bt.type='button';s.appendChild(bt);
    const upd=()=>{const l=chLeft(c);if(l<=0){s.classList.add('rdy');tm.textContent='Pronto!';bt.textContent='Apri';bt.className='cmBtn';bt.disabled=false;bt.onclick=()=>chestOpen(i)}
      else{tm.textContent=chFmt(l);const cs=chCost(c);bt.className='cmBtn alt';bt.innerHTML=pearl.replace('<svg','<svg style="width:15px;height:15px"')+cs;bt.disabled=S.perle<cs;bt.onclick=()=>{if(S.perle<cs)return;S.perle-=cs;c.rt=Date.now();save();chestOpen(i)}}};
    upd();s._u=upd;g.appendChild(s);
  });
  p.appendChild(g);
  if(!p._t)p._t=setInterval(()=>{if(!p.isConnected){clearInterval(p._t);return}g.querySelectorAll('.chSlot').forEach(s=>{if(s._u){const was=s.classList.contains('rdy');s._u();if(!was&&s.classList.contains('rdy')){try{IAV.sfxX('tick')}catch(e){}}}})},1000);
  return p;
}

/* ------------------------------------------------ Stendardi della base (cosmetico, si comprano con le perle) */
const SKINS_ON=true; // disegni di Muse arrivati l'8 dic 2026
function LS_get(k){try{return localStorage.getItem(k)}catch(e){return null}}
const SKINS=[['oro','Oro',0],['onda','Onda',40],['bosco','Bosco',40],['fuoco','Fuoco',60],['gelo','Gelo',60],['tempesta','Tempesta',90],['rosa','Rosa dei Venti',120],['corona','Corona del Signore dei Venti',200]];
const skinOwn=k=>k==='oro'||!!(S.skins&&S.skins[k]);
function skinApply(){window.__skin=(SKINS_ON&&skinOwn(S.skin))?S.skin:'oro'}
function renderSkins(b){
  skinApply();
  const bx=el('div','cmP');bx.innerHTML='<h3>Stendardi della base</h3><p>Cambia la bandiera che sventola sulla tua base. Solo estetica: non cambia il gioco.</p>';
  const g=el('div','skGrid');
  for(const [k,n,pr] of SKINS){
    const own=skinOwn(k),use=(S.skin||'oro')===k,c=el('div','skCard'+(use?' use':''));
    c.innerHTML=`<img src="assets/oggetti/icona_${k}.webp" alt="" loading="lazy" onerror="this.style.visibility='hidden'"><b>${n}</b>`;
    const bt=el('button','cmBtn'+(own?' alt':''),use?'In uso':own?'Usa':`${pearl.replace('<svg','<svg style="width:16px;height:16px"')}${pr}`);bt.type='button';bt.disabled=use||(!own&&S.perle<pr);
    bt.onclick=()=>{
      if(!own){if(S.perle<pr)return;S.perle-=pr;S.skins=S.skins||{};S.skins[k]=1;IAV.sfxX('coin');note(n+' sbloccato!',2200)}
      S.skin=k;save();skinApply();renderAll()};
    c.appendChild(bt);g.appendChild(c)}
  bx.appendChild(g);b.appendChild(bx);
}

/* ------------------------------------------------ Imprese (obiettivi con ricompensa) */
const ACH=[
  ['first','Prima vittoria','Vinci un livello della campagna',()=>S.stats.wins,1,10,'swords'],
  ['lv5','Cadetto','Completa 5 livelli',doneCount,5,20,'chev1'],
  ['lv12','Veterano','Completa 12 livelli',doneCount,12,40,'chev2'],
  ['lv24','Maresciallo','Completa 24 livelli',doneCount,24,60,'chev3'],
  ['lv40','Condottiero','Completa 40 livelli',doneCount,40,70,'helmet'],
  ['lv60','Stratega','Completa 60 livelli',doneCount,60,100,'map'],
  ['lvAll','Leggenda','Completa tutti i livelli della Stagione 1',doneCount,LV.length,250,'crownF'],
  ['st10','Cacciatore di stelle','Raccogli 10 stelle',starsTotal,10,20,'star1'],
  ['st30','Costellazione','Raccogli 30 stelle',starsTotal,30,50,'stars3'],
  ['st60','Cielo stellato','Raccogli 60 stelle',starsTotal,60,100,'moon'],
  ['st120','Via Lattea','Raccogli 120 stelle',starsTotal,120,150,'galaxy'],
  ['st180','Notte di stelle','Raccogli 180 stelle',starsTotal,180,200,'comet'],
  ['stAll','Tre stelle ovunque','Raccogli tutte le stelle',starsTotal,LV.length*3,400,'sparkles'],
  ['k25','Spada e scudo','Sconfiggi 25 nemici',()=>S.stats.kills,25,15,'sword'],
  ['k100','Mietitore','Sconfiggi 100 nemici',()=>S.stats.kills,100,30,'axe'],
  ['k300','Flagello dei mari','Sconfiggi 300 nemici',()=>S.stats.kills,300,80,'skull'],
  ['k600','Tempesta di spade','Sconfiggi 600 nemici',()=>S.stats.kills,600,120,'blades'],
  ['k1000','Leggenda del vento','Sconfiggi 1000 nemici',()=>S.stats.kills,1000,200,'tornado'],
  ['perf1','Senza un graffio','Vinci un livello senza perdere unità',()=>S.stats.perfect,1,15,'shieldF'],
  ['perf8','Imbattibile','Vinci 8 livelli senza perdere unità',()=>S.stats.perfect,8,60,'shieldOk'],
  ['perf25','Intoccabile','Vinci 25 livelli senza perdere unità',()=>S.stats.perfect,25,150,'shieldStar'],
  ['boss1','Cacciatore di boss','Sconfiggi un boss',()=>S.stats.boss,1,30,'horns'],
  ['boss5','Domatore di boss','Sconfiggi 5 boss',()=>S.stats.boss,5,60,'trophyF'],
  ['boss3','Sovrano dei boss','Sconfiggi tutti i boss',()=>S.stats.boss,WORLDS.length,200,'crownGem'],
  ['rain','Sotto la pioggia','Vinci un livello mentre piove',()=>S.stats.wx.pioggia||0,1,15,'rain'],
  ['fog','Nella nebbia','Vinci un livello con la nebbia',()=>S.stats.wx.nebbia||0,1,15,'fog'],
  ['ice','Sul ghiaccio','Vinci un livello durante il gelo',()=>S.stats.wx.gelo||0,1,15,'snow'],
  ['wind','Contro vento','Vinci un livello con il vento',()=>S.stats.wx.vento||0,1,15,'wind'],
  ['er10','Amico del vulcano','Assisti a 10 eruzioni',()=>S.stats.erupt,10,25,'volcano'],
  ['er30','Signore del fuoco','Assisti a 30 eruzioni',()=>S.stats.erupt,30,50,'flameF'],
  ['fast','Lampo','Vinci un livello in 6 round o meno',()=>S.stats.fast,1,20,'stopw'],
  ['alta1','Sfida accettata','Vinci un livello in difficoltà Alta',()=>LV.filter(l=>dOf(S.lv[l.id])===2).length,1,20,'mountain'],
  ['alta20','Sfidante','Vinci 20 livelli in difficoltà Alta',()=>LV.filter(l=>dOf(S.lv[l.id])===2).length,20,80,'mountainF'],
  ['alta24','Maestro del vento','Vinci tutti i livelli in difficoltà Alta',()=>LV.filter(l=>dOf(S.lv[l.id])===2).length,LV.length,400,'rose'],
  ['aid5','Un aiutino','Usa 5 aiuti',()=>S.stats.aids,5,10,'buoy'],
  ['up3','Fabbro','Compra 3 potenziamenti',upgCount,3,15,'hammerF'],
  ['up10','Armaiolo','Compra 10 potenziamenti',upgCount,10,40,'anvil'],
  ['up30','Maestro d\u2019armi','Compra 30 potenziamenti',upgCount,30,80,'gear'],
  ['up54','Arsenale completo','Compra tutti i potenziamenti',upgCount,54,200,'chest'],
  ['wk1','Settimana perfetta','Completa le 3 prove di una settimana',()=>S.stats.weeks||0,1,50,'calOk'],
  ['wk5','Costanza settimanale','Completa 5 settimane di prove',()=>S.stats.weeks||0,5,150,'calStar'],
  ['tw5','Scalatore','Raggiungi il piano 5 della Torre',()=>(S.tower&&S.tower.best)||0,5,40,'tower'],
  ['inf30','Inarrestabile','Arriva al round 30 nella Sopravvivenza infinita',()=>(S.inf&&S.inf.bestR)||0,30,100,'infinity'],
  ['tw10','Signore della Torre','Conquista la Torre delle Prove',()=>(S.tower&&S.tower.best)||0,10,150,'castle'],
  ['d3','Costanza','Completa 3 sfide del giorno',()=>S.stats.daily,3,20,'sun'],
  ['d10','Abitudinario','Completa 10 sfide del giorno',()=>S.stats.daily,10,60,'clock'],
  ['w1','Alba conquistata','Completa il Mondo 1',()=>worldDone(1)?1:0,1,50,'sunrise'],
  ['w2','Oltre la nebbia','Completa il Mondo 2',()=>worldDone(2)?1:0,1,50,'lighthouse'],
  ['w3','Fuoco domato','Completa il Mondo 3',()=>worldDone(3)?1:0,1,80,'drop'],
  ['w4','Dopo la tempesta','Completa il Mondo 4',()=>worldDone(4)?1:0,1,90,'rainbow'],
  ['w5','Voce del bosco','Completa il Mondo 5',()=>worldDone(5)?1:0,1,100,'tree'],
  ['w6','Cuore di ghiaccio','Completa il Mondo 6',()=>worldDone(6)?1:0,1,110,'gem'],
  ['w7','Domatore di fulmini','Completa il Mondo 7',()=>worldDone(7)?1:0,1,120,'stormbolt'],
  ['w8','Signore dell’arcipelago','Completa il Mondo 8',()=>worldDone(8)?1:0,1,130,'palm'],
  ['w9','Cratere domato','Completa il Mondo 9',()=>worldDone(9)?1:0,1,150,'crater'],
  ['w10','Occhio del ciclone','Completa il Mondo 10',()=>worldDone(10)?1:0,1,250,'eye']
].map(a=>({id:a[0],n:a[1],d:a[2],val:a[3],goal:a[4],rew:a[5],ic:a[6]}));
const achReady=()=>ACH.filter(a=>!S.ach[a.id]&&a.val()>=a.goal).length;
let acF='all';
function renderDiary(b){
  {const t=S.stats,mondi=WORLDS.filter(w=>worldDone(w.id)).length,mx=LV.length*3;
   const row=(k,v)=>`<div style="display:flex;justify-content:space-between;padding:3px 0;border-bottom:1px solid rgba(255,255,255,.12)"><span>${k}</span><b>${v}</b></div>`;
   const dr=el('div','cmP','<h3>Diario della Rosa dei Venti</h3>'+row('Titolo',curTitle().n)+row('Livelli completati',doneCount()+' / '+LV.length)+row('Stelle',starsTotal()+' / '+mx)+row('Mondi completati',mondi+' / '+WORLDS.length)+row('Partite giocate',t.plays||0)+row('Vittorie',t.wins||0)+row('Nemici sconfitti',t.kills||0)+row('Unità perse',t.lost||0)+row('Boss sconfitti',t.boss||0)+row('Creature domate',t.tamed||0)+row('Sfide del giorno',t.daily||0)+row('Settimane completate',t.weeks||0)+row('Torre delle Prove','piano '+((S.tower&&S.tower.best)||0)));b.appendChild(dr)}
}
function renderImprese(b){
  const head=el('div','cmP acBox','<p class="acIntro">Completale per ricevere perle. Sono sempre a portata di mano: gioca come ti piace.</p>');
  b.appendChild(head);
  const list=ACH.slice().sort((a,c)=>{const ra=!S.ach[a.id]&&a.val()>=a.goal,rc=!S.ach[c.id]&&c.val()>=c.goal;if(ra!==rc)return ra?-1:1;if(!!S.ach[a.id]!==!!S.ach[c.id])return S.ach[a.id]?1:-1;return 0});
  {const nd=ACH.filter(x=>S.ach[x.id]).length,nr=achReady(),fl=el('div','acFlt');
   for(const [k,t] of [['all','Tutte'],['todo','Da fare'+(nr?' · '+nr+' pronte':'')],['done','Completate · '+nd]]){
     const bt=el('button','acFb'+(acF===k?' on':''),t);bt.type='button';bt.onclick=()=>{acF=k;renderAll()};fl.appendChild(bt)}
   head.appendChild(fl);
   if(acF==='done'&&!nd)head.appendChild(el('p','acNone','Nessuna impresa completata, per ora. Ritira le ricompense dalle imprese pronte e le troverai qui.'));}
  for(const a of list){
    if(acF==='done'&&!S.ach[a.id])continue;if(acF==='todo'&&S.ach[a.id])continue;
    const v=Math.min(a.val(),a.goal),got=!!S.ach[a.id],rdy=!got&&v>=a.goal;
    const row=el('div','acRow'+(got?' done':''));
    row.innerHTML=`<div class="ic t-${ICT[a.ic]||'au'}">${ico(a.ic)}</div><div class="tx"><b>${a.n}</b><span>${a.d}</span><div class="acBar"><i style="width:${Math.round(v/a.goal*100)}%"></i></div><span>${v}/${a.goal}</span></div>`;
    if(rdy){const bt=el('button','cmBtn',`${pearl.replace('<svg','<svg style="width:18px;height:18px"')}+${a.rew}`);bt.type='button';bt.onclick=()=>{S.ach[a.id]=1;S.perle+=a.rew;save();IAV.sfxX('coin');note('Impresa completata: +'+a.rew+' perle',1600);renderAll()};row.appendChild(bt)}
    else row.appendChild(el('div','acRew',got?'✓':pearl+a.rew));
    head.appendChild(row);
  }
}

/* ------------------------------------------------ Bestiario e titoli del giocatore */
let gsub='imprese';
const BSL={ // tipo: [slug, famiglia, frase]
  O:['orso','Selvatici','Quando è ferito non scappa: si arrabbia.'],
  U:['lupo','Selvatici','Da solo è un’ombra. In branco è un problema.'],
  Z:['goblin','Selvatici','Piccoli, rumorosi, tanti. Non contarli: spazzali via.'],
  T:['troll','Selvatici','Le ferite si richiudono da sole. Chi lo colpisce deve fare in fretta.'],
  Q:['golem','Selvatici','Roccia che cammina. Il fuoco non lo scalda, il vento non lo sposta.'],
  D:['drago','Selvatici','Vola sopra ogni ostacolo e scalda l’aria prima del soffio. Non farti trovare sulla striscia.'],
  G:['guerriero','Truppe nemiche','Scudo alto e passo fermo: non ha mai fatto un passo indietro per scelta.'],
  E:['esploratore','Truppe nemiche','Corre dove gli altri esitano. Piccolo, svelto, sempre il primo a vedere il pericolo.'],
  A:['arciere','Truppe nemiche','Sceglie il bersaglio con calma. Il vento lo conosce meglio di chiunque.'],
  L:['lanciere','Truppe nemiche','Aspetta che ti avvicini. Poi ti ricorda perché non dovevi.'],
  K:['cavaliere','Truppe nemiche','Veloce come una burrasca, ma il bosco gli toglie il fiato.'],
  W:['sciamano','Truppe nemiche','Parla con le correnti. A volte le correnti rispondono con una spinta.'],
  H:['guaritore','Truppe nemiche','Cura chi gli sta vicino, e perdona più di quanto dovrebbe.'],
  B:['balestriere','Truppe nemiche','Un colpo, da lontano e preciso. Si muove poco perché non ne ha bisogno.'],
  R:['alfiere','Truppe nemiche','Non combatte per sé: porta la bandiera e il coraggio degli altri.']
};
const BSW={O:1,U:1,Z:1,T:1,Q:1,D:1};
const BSB={ // nome boss: [slug, livello, frase propria (se manca si usa quella del mondo)]
  'Capitano Burrasca':['burrasca','1-8'],'Signora della Nebbia':['nebbia','2-8'],'Il Gigante di cenere':['gigante','3-6','«Io sono la cenere che resta quando tutto brucia. Non si torna indietro.»'],
  'Re del Vulcano':['vulcano','3-8'],'Ammiraglio Fulmine':['fulmine','4-7'],'Druido Antico':['druido','5-8'],'Regina del Gelo':['gelo','6-9'],
  'Signore dei Tuoni':['tuoni','7-8'],'Re delle Maree':['maree','8-9'],'Titano di Magma':['titano','9-8'],
  'Generale Bora':['bora','10-5','«La Bora non chiede il permesso: passa e porta via tutto. Vediamo se resti in piedi.»'],'Signore dei Venti':['venti','10-10']};
/* Personaggi speciali (v0.23.2): disegnati da Muse, compaiono solo nei campi del Laboratorio; si scoprono giocandoli. [nome, frase] */
const BSS={
  pescatore:['Il Pescatore','Conosce ogni corrente e ogni secca. Se lo porti al faro, ti ricorderà il tuo nome per sempre.'],
  mercante:['Il Mercante','Ha visto più porti che tramonti. Non combatte: conta chi lo difende.'],
  ladro:['Ladro','Sparisce dove la luce non arriva. Se lo senti, è già troppo tardi.'],
  sentinella:['Sentinella','Non dorme mai. Se ti vede, suona l’allarme e tutta l’isola lo sa.'],
  cinghiale:['Cinghiale','Corre dritto, senza chiedersi cosa c’è in mezzo.'],
  lupo_alfa:['Il Lupo Alfa','Il branco non lo sceglie: lo segue. Quando ulula, nessuno resta indietro.'],
  troll_ponte:['Il Troll del ponte','Il ponte è suo. Chi passa paga, e lui le ferite le ripaga con gli interessi.'],
  re_orso:['Il Re Orso','Non porta corona: gli basta il ruggito. Quando si arrabbia, trema anche il ponte.'],
  granchio:['Granchio','Cammina di lato ma colpisce di fronte. La marea è la sua alleata.'],
  serpente_mare:['Serpente di mare','Vive dove l’acqua è più scura. Lo vedi solo quando è troppo vicino.'],
  spirito_nebbia:['Spirito della nebbia','Non ha un volto: ha una nebbia. Chi lo insegue, si perde.']
};
const BSSN={'Il Pescatore':'pescatore','Il Mercante':'mercante','Il Troll del ponte':'troll_ponte','Il Re Orso':'re_orso','Il Lupo Alfa':'lupo_alfa'};
const bsSlug=u=>(u&&u[3]&&(BSSN[u[3].name]||(BSS[u[3].spr]&&u[3].spr)))||null;
function bsSeeSp(l){try{S.bs=S.bs||{};for(const u of [].concat(l.p||[],l.e||[],...(l.waves||[]).map(w=>w.u||[]))){const s=bsSlug(u);if(s)S.bs['s:'+s]=1}save()}catch(e){}}
const bsSeenS=k=>!!(S.bs&&S.bs['s:'+k]);
function bsLab(k){for(const id in LABS){const l=LABS[id];if([].concat(l.p||[],l.e||[],...(l.waves||[]).map(w=>w.u||[])).some(u=>bsSlug(u)===k))return l}return null}
function bsSee(l){
  try{S.bs=S.bs||{};for(const u of [].concat(l.e||[],...(l.waves||[]).map(w=>w.u||[]))){if(!u||!u[0])continue;S.bs[u[0]]=1;if(u[3]&&u[3].boss&&BSB[u[3].name])S.bs['b:'+BSB[u[3].name][0]]=1}save()}catch(e){}
}
const lvHas=(l,t)=>[].concat(l.e||[],...(l.waves||[]).map(w=>w.u||[])).some(u=>u&&u[0]===t);
const bsSeenT=t=>!!(S.bs&&S.bs[t])||LV.some(l=>done(l.id)&&lvHas(l,t));
const bsSeenB=n=>{const b=BSB[n];return !!(S.bs&&S.bs['b:'+b[0]])||done(b[1])};
const bsFirst=t=>LV.find(l=>lvHas(l,t));
function bsCount(){return [Object.keys(BSL).filter(bsSeenT).length+Object.keys(BSB).filter(bsSeenB).length+Object.keys(BSS).filter(bsSeenS).length,Object.keys(BSL).length+Object.keys(BSB).length+Object.keys(BSS).length]}
function bsPic(src,seen,cls){if(!seen)src=src.replace(/(boss_[a-z]+)_normale\.webp$/,(m,a)=>Object.values(BSB).some(b=>'boss_'+b[0]===a)?a+'_sil.webp':m);return `<img class="${cls||'bsImg'}${seen?'':' dark'}" src="${src}" alt="" loading="lazy">`}
function bsOpen(kind,key){
  const card=el('div','card menu shCard');let h='';
  if(kind==='t'){
    const [slug,fam,lore]=BSL[key],u=UT[key],seen=bsSeenT(key),f=bsFirst(key),W=f&&WORLDS.find(w=>w.id===f.world);
    h=`<div class="shHead"><div class="shTt"><h2>${seen?u.n:'???'}</h2><small>${fam}</small></div><button type="button" class="shClose" id="shX" aria-label="Chiudi">×</button></div><div class="sc shBody">`+
      `<div class="bsBig">${bsPic('assets/pedine/'+slug+'_'+(BSW[key]?'selvatico':'blu')+'_normale.webp',seen,'bsImgBig')}</div>`+
      (seen?`<div class="bsStats"><span>Vita <b>${u.hp}</b></span><span>Attacco <b>${u.atk}</b></span><span>Passi <b>${u.mv}</b></span><span>Gittata <b>${u.rg}</b></span></div><p class="shDesc">${u.d}</p><p class="bsLore">${lore}</p>`+(f?`<p class="shNote">Lo incontri per la prima volta nel livello ${f.id} (${W?W.name:''}).</p>`:''):
        `<p class="shDesc">Non l’hai ancora incontrato.${W?' Continua la campagna: ti aspetta nel Mondo '+W.id+'.':''}</p>`)+`</div>`;
  }else if(kind==='s'){
    const [nm,lore]=BSS[key],seen=bsSeenS(key),lb=bsLab(key);
    h=`<div class="shHead"><div class="shTt"><h2>${seen?nm:'???'}</h2><small>Personaggio del Laboratorio</small></div><button type="button" class="shClose" id="shX" aria-label="Chiudi">×</button></div><div class="sc shBody">`+
      `<div class="bsBig">${bsPic('assets/pedine/boss_'+key+'_normale.webp',seen,'bsImgBig')}</div>`+
      (seen?`<p class="bsLore">${lore}</p>`+(lb?`<p class="shNote">Lo trovi nel Laboratorio: ${lb.name}.</p>`:''):`<p class="shDesc">Non l’hai ancora incontrato. Cercalo tra i campi del Laboratorio.</p>`)+`</div>`;
  }else{
    const b=BSB[key],seen=bsSeenB(key),lv=byId[b[1]],W=WORLDS.find(w=>w.id===lv.world),dn=done(b[1]),q=b[2]||(BSOSSQ()[lv.world]||[''])[0];
    h=`<div class="shHead"><div class="shTt"><h2>${seen?key:'???'}</h2><small>Boss · Mondo ${W.id} ${W.name}</small></div><button type="button" class="shClose" id="shX" aria-label="Chiudi">×</button></div><div class="sc shBody">`+
      `<div class="bsBig">${bsPic('assets/pedine/boss_'+b[0]+'_normale.webp',seen,'bsImgBig')}</div>`+
      (seen?`<p class="bsLore">${q}</p><p class="shNote">${dn?'✓ Sconfitto nel livello '+b[1]+'.':'Ancora in libertà: lo affronti nel livello '+b[1]+'.'}</p>`:`<p class="shDesc">Non l’hai ancora incontrato. Lo troverai nel Mondo ${W.id}.</p>`)+`</div>`;
  }
  card.innerHTML=h;sheet.innerHTML='';sheet.appendChild(card);sheet.hidden=false;card.querySelector('#shX').onclick=()=>{sheet.hidden=true};
}
const BSOSSQ=()=>BOSSQ;
/* Premi collezione (v0.16.8): traguardi di bestiario e titoli, da ritirare */
const colTiers=m=>[[5,30],[10,60],[15,100],[m,150,'magico']].filter((x,i,a)=>x[0]<=m&&!(i===3&&a[2]&&a[2][0]>=m));
function colReady(kind){ // premi della collezione pronti da ritirare (bestiario o titoli)
  S.col=S.col||{};let n,m;
  if(kind==='b')[n,m]=bsCount();else{n=titlesOn().length;m=TITLES.length}
  return colTiers(m).filter(x=>!S.col[kind+x[0]]&&n>=x[0]).length;
}
const goalsReady=()=>achReady()+colReady('b')+colReady('t');
function colRewards(b,kind,n,m){
  S.col=S.col||{};
  const T=colTiers(m);
  const p=el('div','cmP','<h3>Premi della collezione</h3><p>Più ne scopri, più ricevi.</p>');
  for(const [need,pl,ch] of T){
    const key=kind+need,got=!!S.col[key],ok=n>=need;
    const r=el('div','arBoost');r.style.marginTop='8px';
    r.innerHTML=`<div class="tx"><b>${need===m?'Collezione completa':need+' '+(kind==='b'?'schede':'titoli')}</b><span>${pl} perle${ch?' e un '+CHT[ch].n.toLowerCase():''} · ${Math.min(n,need)}/${need}</span></div>`;
    if(got){r.appendChild(el('div','acRew','Ritirato'))}
    else{const bt=el('button','cmBtn'+(ok?'':' alt'),ok?'Ritira':'Bloccato');bt.type='button';bt.disabled=!ok;bt.style.minWidth='84px';
      bt.onclick=()=>{S.col[key]=1;S.perle+=pl;let t='+'+pl+' perle';if(ch){t+=chestGive(ch)?' e un '+CHT[ch].n.toLowerCase():' (forzieri pieni: niente forziere)'}save();IAV.sfx('recruit');note(t,2200);renderAll()};r.appendChild(bt)}
    p.appendChild(r);
  }
  b.appendChild(p);
}
function renderBestiary(b){
  const [n,m]=bsCount();
  b.appendChild(el('div','cmP',`<h3>Bestiario</h3><p>Creature e boss che hai incontrato nelle tue avventure: ${n} di ${m}. Tocca una scheda per scoprire di più.</p><div class="acBar"><i style="width:${Math.round(n/m*100)}%"></i></div>`));
  colRewards(b,'b',n,m);
  const sec=(tt,items)=>{
    const p=el('div','cmP bsSec','<h3>'+tt+'</h3>');const g=el('div','bsGrid');
    for(const it of items){const c=el('button','bsCard'+(it.seen?'':' lock'));c.type='button';
      c.innerHTML=bsPic(it.src,it.seen)+`<span>${it.seen?it.n:'???'}</span>${it.badge&&it.seen?'<i class="bsOk">✓</i>':''}`;c.onclick=()=>bsOpen(it.k,it.key);g.appendChild(c)}
    p.appendChild(g);b.appendChild(p)};
  const grp=f=>Object.keys(BSL).filter(t=>BSL[t][1]===f).map(t=>({k:'t',key:t,n:UT[t].n,seen:bsSeenT(t),src:'assets/pedine/'+BSL[t][0]+'_'+(BSW[t]?'selvatico':'blu')+'_normale.webp'}));
  sec('Creature selvatiche',grp('Selvatici'));sec('Truppe nemiche',grp('Truppe nemiche'));
  sec('Personaggi del Laboratorio',Object.keys(BSS).map(k=>({k:'s',key:k,n:BSS[k][0],seen:bsSeenS(k),src:'assets/pedine/boss_'+k+'_normale.webp'})));
  sec('Boss',Object.keys(BSB).map(nm=>({k:'b',key:nm,n:nm,seen:bsSeenB(nm),badge:done(BSB[nm][1]),src:'assets/pedine/boss_'+BSB[nm][0]+'_normale.webp'})));
}
const TITLES=[ // dal più semplice al più prestigioso: [id, nome, come si ottiene, condizione]
  ['mozzo','Mozzo','Ci sei dentro dal primo giorno',()=>true],
  ['nav','Navigatore','Completa 10 livelli',()=>doneCount()>=10],
  ['dom','Domatore di creature','Doma 5 creature selvatiche',()=>(S.stats.tamed||0)>=5],
  ['stella','Cacciatore di stelle','Raccogli 30 stelle',()=>starsTotal()>=30],
  ['lampo','Lampo','Vinci un livello in 6 round o meno',()=>(S.stats.fast||0)>=1],
  ['mieti','Mietitore','Sconfiggi 100 nemici',()=>(S.stats.kills||0)>=100],
  ['tempo','Domatore di tempeste','Vinci almeno un livello con pioggia, nebbia, gelo e vento',()=>['pioggia','nebbia','gelo','vento'].every(k=>(S.stats.wx[k]||0)>=1)],
  ['boss','Cacciatore di boss','Sconfiggi un boss',()=>(S.stats.boss||0)>=1],
  ['vulc','Amico del vulcano','Assisti a 10 eruzioni',()=>(S.stats.erupt||0)>=10],
  ['scudo','Scudo di ferro','Vinci 8 livelli senza perdere unità',()=>(S.stats.perfect||0)>=8],
  ['arma','Armaiolo','Compra 10 potenziamenti',()=>upgCount()>=10],
  ['cond','Condottiero','Completa 40 livelli',()=>doneCount()>=40],
  ['costa','Abitudinario','Completa 10 sfide del giorno',()=>(S.stats.daily||0)>=10],
  ['torre','Signore della Torre','Conquista la Torre delle Prove',()=>((S.tower&&S.tower.best)||0)>=10],
  ['sovr','Sovrano dei boss','Sconfiggi tutti i boss',()=>(S.stats.boss||0)>=WORLDS.length],
  ['rosa','Custode della Rosa','Recupera tutte le 10 schegge',()=>rosaN()>=10],
  ['alta','Maestro del vento','Vinci tutti i livelli in difficoltà Alta',()=>LV.filter(l=>dOf(S.lv[l.id])===2).length>=LV.length],
  ['stAll','Stella polare','Raccogli tutte le stelle',()=>starsTotal()>=LV.length*3],
  ['leg','Leggenda dei Venti','Completa tutti i livelli della Stagione 1',()=>doneCount()>=LV.length]
].map(t=>({id:t[0],n:t[1],d:t[2],ok:t[3]}));
const titlesOn=()=>TITLES.filter(t=>{try{return t.ok()}catch(e){return false}});
function curTitle(){const on=titlesOn(),pick=on.find(t=>t.id===S.title);return pick||on[on.length-1]||TITLES[0]}
function titleCheck(){ // titoli nuovi dall'ultima volta: restituisce i loro nomi
  const on=titlesOn().map(t=>t.id);
  if(!S.tseen){S.tseen=on;save();return []}
  const nw=TITLES.filter(t=>on.includes(t.id)&&!S.tseen.includes(t.id));
  if(nw.length){S.tseen=on;save()}
  return nw.map(t=>t.n);
}
function renderTitles(b){
  const on=titlesOn(),cur=curTitle();titleCheck();
  b.appendChild(el('div','cmP ttNow',`<h3>Il tuo titolo</h3><div class="ttBig">${cur.n}</div><p>Compare nel Diario e quando condividi un risultato. ${on.length} su ${TITLES.length} sbloccati: tocca un titolo per sceglierlo.</p>`));
  renderDiary(b);
  colRewards(b,'t',on.length,TITLES.length);
  for(const t of TITLES){
    const got=on.includes(t),use=cur===t;
    const r=el('div','cmP ttRow'+(got?'':' lock')+(use?' use':''));
    r.innerHTML=`<div class="ic">${ico(got?'crown':'flag')}</div><div class="tx"><b>${got?t.n:'???'}</b><span>${t.d}</span></div>`+(use?'<div class="acRew">In uso</div>':got?'':'<div class="acRew">'+lockI+'</div>');
    if(got&&!use){const bt=el('button','cmBtn alt','Usa');bt.type='button';bt.onclick=()=>{S.title=t.id;save();renderAll()};r.appendChild(bt)}
    b.appendChild(r);
  }
}
function renderGoals(b){
  const seg=el('div','gsSeg');seg.setAttribute('role','tablist');
  for(const [k,t] of [['imprese','Imprese'],['titoli','Titoli'],['bestiario','Bestiario']]){
    const bt=el('button','gsB'+(gsub===k?' on':''),t+((k==='imprese'?achReady():k==='titoli'?colReady('t'):colReady('b'))?'<i class="gsN">'+(k==='imprese'?achReady():k==='titoli'?colReady('t'):colReady('b'))+'</i>':''));bt.type='button';bt.setAttribute('role','tab');bt.setAttribute('aria-selected',String(gsub===k));
    bt.onclick=()=>{gsub=k;renderAll();$('cmBody').scrollTop=0};seg.appendChild(bt)}
  b.appendChild(seg);
  ({imprese:renderImprese,titoli:renderTitles,bestiario:renderBestiary})[gsub](b);
}

/* ------------------------------------------------ Sfida del giorno: stesso giorno = stesso campo per tutti. Premio una volta al giorno. */
const pad=n=>String(n).padStart(2,'0');
const dstr=d=>d.getFullYear()+'-'+pad(d.getMonth()+1)+'-'+pad(d.getDate());
const todayStr=()=>dstr(new Date());
const yesterStr=()=>{const d=new Date();d.setDate(d.getDate()-1);return dstr(d)};
const DAYK=[
  {n:'Domenica di vento',d:'Il vento soffia quasi sempre: sfrutta i boschi che riparano.',wx:['vento','vento','vento','sereno'],goal:{t:'stations',hold:3}},
  {n:'Lunedì di pioggia',d:'Passi ridotti e archi più deboli. Tieni le stazioni.',wx:['pioggia','pioggia','pioggia','sereno'],goal:{t:'stations',hold:3}},
  {n:'Martedì di nebbia',d:'Vedi poco e non sai cosa arriva. Attenzione alle stazioni.',wx:['nebbia','nebbia','nebbia','sereno'],goal:{t:'stations',hold:3}},
  {n:'Mercoledì di gelo',d:'I laghi si aprono e si richiudono. Non farti sorprendere sul ghiaccio.',wx:['gelo','gelo','sereno','vento'],goal:{t:'stations',hold:3}},
  {n:'Giovedì di fuoco',d:'Il vulcano erutta ogni 2 round! Tieni le stazioni lontano dal cratere.',wx:['sereno','vento','pioggia'],goal:{t:'stations',hold:3},erupt:2},
  {n:'Venerdì di duello',d:'Cinque contro cinque, nessun rinforzo. Elimina tutti i nemici.',wx:['sereno','vento','pioggia','nebbia'],goal:{t:'elim'},duel:true},
  {n:'Sabato d’assedio',d:'Il nemico arriva a ondate. Resisti fino al round 9.',wx:['sereno','vento','pioggia'],goal:{t:'survive'},siege:true}
];
function hashStr(s){let h=2166136261;for(const c of s){h^=c.charCodeAt(0);h=Math.imul(h,16777619)}return (h>>>0)%900000000+1000}
function dailyDef(ds){
  const dt=new Date(ds+'T12:00:00'),K=DAYK[dt.getDay()],seed=hashStr(ds);
  const rows=IAV.boardRows(seed),h=rows.length,w=rows[0].length;
  const def={id:'daily',world:0,n:0,name:K.n,desc:K.d,tip:'',map:rows,seed,p:[['G',4,11],['A',3,12],['E',5,12]],e:[],coins:[3,0],rounds:K.siege?9:24,maxu:8,erupt:K.erupt||4,
    goal:K.goal,rules:{},ai:{mode:'stations'},lvl:K.siege?'difficile':'normale',weather:{pool:K.wx},allow:['G','A','E','L','W','K','H','B','R'],stars:[],reward:{}};
  // le unità partono accanto alle basi, trovate sul campo vero
  const b0=rows.map((r,y)=>[r.indexOf('1'),y]).find(p=>p[0]>=0),b1=rows.map((r,y)=>[r.indexOf('2'),y]).find(p=>p[0]>=0);
  const near=(b,k)=>{const out=[];for(let r=1;r<5&&out.length<k;r++)for(let dy=-r;dy<=r;dy++)for(let dx=-r;dx<=r;dx++){if(Math.abs(dx)+Math.abs(dy)!==r)continue;const x=b[0]+dx,y=b[1]+dy;if(x<0||y<0||x>=w||y>=h)continue;if('.F'.includes(rows[y][x])&&!out.some(p=>p[0]===x&&p[1]===y)&&out.length<k)out.push([x,y])}return out};
  const mk=(types,b)=>{const c=near(b,types.length);return types.map((t,i)=>[t,c[i][0],c[i][1]])};
  def.p=mk(['G','A','E'],b0);
  if(K.siege){def.e=[];def.coins=[7,0];def.rules={eNoRec:true,eNoRf:true,baseFall:true};def.ai={mode:'hunt'};
    def.waves=[{r:2,u:[['G',{}],['E',{}]],at:[[b1[0],Math.min(h-1,b1[1]+3)]]},{r:4,u:[['G',{}],['A',{}],['L',{}]],at:[[Math.max(0,b1[0]-3),b1[1]+3],[Math.min(w-1,b1[0]+3),b1[1]+3]]},{r:6,u:[['K',{}],['G',{}],['A',{}],['W',{}]],at:[[b1[0],b1[1]+3]]},{r:8,u:[['L',{}],['G',{}],['K',{}]],at:[[b1[0],b1[1]+3]]}]}
  else if(K.duel){def.e=mk(['G','G','A','A','E'],b1);def.p=mk(['G','G','A','A','E'],b0);def.rules={eNoRec:true,eNoRf:true,norec:true,norf:true};def.coins=[0,0];def.ai={mode:'hunt'}}
  else def.e=mk(['G','A','E'],b1);
  return def;
}
/* ---- serie di giorni (con un giorno saltato perdonato a settimana), regalo di accesso, missioni, conti alla rovescia ---- */
const dayDiff=(a,b)=>{const pa=a.split('-').map(Number),pb=b.split('-').map(Number);return Math.round((Date.UTC(pb[0],pb[1]-1,pb[2])-Date.UTC(pa[0],pa[1]-1,pa[2]))/864e5)};
function streakInfo(){
  const ds=todayStr(),D=S.daily,gap=D.last?dayDiff(D.last,ds):99;
  if(gap<=1)return {n:D.streak,state:'ok'};
  if(gap===2&&D.graceWk!==weekId()&&D.streak>0)return {n:D.streak,state:'grace'};
  return {n:0,state:'broken'};
}
function touchStreak(){ // conta oggi nella serie (regalo o sfida): una sola volta al giorno
  const ds=todayStr(),D=S.daily;if(D.last===ds)return {n:D.streak,saved:false};
  const si=streakInfo();let saved=false,n=1;
  if(si.state!=='broken'){n=D.streak+1;if(si.state==='grace'){saved=true;D.graceWk=weekId()}}
  D.last=ds;D.streak=n;return {n,saved};
}
const chalOpen=()=>!!(S.cheat||done('1-4')); // sfida del giorno, settimana e Torre si aprono dopo il livello 1-4
const GIFT=[5,5,6,8,8,10,15];
const dailyGift=n=>GIFT[((n-1)%7)];
const giftReady=()=>S.daily.gift!==todayStr();
function claimGift(){
  if(!giftReady())return;
  const t=touchStreak(),r=dailyGift(t.n);ST('gift_claim',{day:t.n});
  S.perle+=r;S.daily.gift=todayStr();save();IAV.sfxX('coin');
  note('Regalo ritirato: +'+r+' perle · serie di '+t.n+(t.n===1?' giorno':' giorni')+(t.saved?' (giorno saltato perdonato!)':''),2600);
  renderAll();
  if(!S.notif)askNotif();else scheduleNotifs();
}
/* missioni del giorno: tre, scelte in base alla data (una facile, una media, una un po' più impegnativa) */
const MPOOL=[
  {id:'p3',k:'plays',t:3,r:4,x:'Gioca 3 partite',g:0},
  {id:'k12',k:'kills',t:12,r:4,x:'Sconfiggi 12 nemici',g:0},
  {id:'w2',k:'wins',t:2,r:5,x:'Vinci 2 livelli della campagna',g:1},
  {id:'pf',k:'perfect',t:1,r:6,x:'Vinci un livello senza perdere unità',g:1},
  {id:'dc',k:'daily',t:1,r:6,x:'Completa la sfida del giorno',g:2},
  {id:'up',k:'upg',t:1,r:6,x:'Potenzia un’unità nell’Arsenale',g:2},
  {id:'w3',k:'wins',t:3,r:6,x:'Vinci 3 livelli della campagna',g:2}
];
const MBONUS=5;
function dmEnsure(){
  const ds=todayStr();
  if(S.dm&&S.dm.day===ds)return S.dm;
  let h=0;for(let i=0;i<ds.length;i++)h=(h*31+ds.charCodeAt(i)*(i+7))>>>0;
  const ids=[0,1,2].map(g=>{
    let c=MPOOL.filter(m=>m.g===g);
    if(g===2)c=c.filter(m=>m.id==='dc'?chalOpen():m.id==='up'?Object.keys(UN).some(upCan):true);
    return c[(h>>g)%c.length].id;
  });
  S.dm={day:ds,ids,p:{},c:[0,0,0],b:0};save();return S.dm;
}
function dmAdd(k,n){if(!n)return;const d=dmEnsure();d.p[k]=(d.p[k]||0)+n}
const dmDef=i=>MPOOL.find(m=>m.id===dmEnsure().ids[i]);
const dmReady=i=>{const d=dmEnsure(),m=dmDef(i);return !d.c[i]&&(d.p[m.k]||0)>=m.t};
const dmClaimable=()=>[0,1,2].filter(dmReady).length;
function dmClaim(i){
  const d=dmEnsure(),m=dmDef(i);if(!dmReady(i))return;ST('mission_claim',{k:m.k});
  d.c[i]=1;let r=m.r,msg='Missione completata: +'+r+' perle';
  if(d.c.every(Boolean)&&!d.b){d.b=1;r+=MBONUS;msg='Tutte e tre le missioni! +'+r+' perle (bonus compreso)'}
  S.perle+=r;save();IAV.sfxX('coin');note(msg,2400);renderAll();
}
const dailyBadgeN=()=>(giftReady()?1:0)+dmClaimable()+(chalOpen()&&S.daily.done!==todayStr()?1:0);
/* conti alla rovescia */
function msToMidnight(){const n=new Date(),m=new Date(n.getFullYear(),n.getMonth(),n.getDate()+1);return m-n}
function msToMonday(){const n=new Date(),dow=n.getDay()||7,m=new Date(n.getFullYear(),n.getMonth(),n.getDate()+(8-dow));return m-n}
function fmtMs(ms){const m=Math.max(1,Math.ceil(ms/6e4)),d=Math.floor(m/1440),h=Math.floor((m%1440)/60),mm=m%60;return d?d+(d===1?' giorno':' giorni')+(h?' e '+h+' h':''):h?h+' h '+pad(mm)+' min':mm+' min'}
const cd=(k)=>`<span class="cd" data-k="${k}">${fmtMs(k==='week'?msToMonday():msToMidnight())}</span>`;
setInterval(()=>{document.querySelectorAll('.cd').forEach(e=>{e.textContent=fmtMs(e.dataset.k==='week'?msToMonday():msToMidnight())});if(!root.hidden){setTop();}},30000);
/* ---- promemoria (notifiche locali, solo nell'app Android): regalo/sfida del giorno e serie a rischio ---- */
const LN=()=>{const C=window.Capacitor,P=C&&C.Plugins&&C.Plugins.LocalNotifications;return P&&(!C.isPluginAvailable||C.isPluginAvailable('LocalNotifications'))?P:null};
async function notifPerm(ask){
  const P=LN();if(!P)return false;
  try{let r=await P.checkPermissions();if(r.display==='granted')return true;if(!ask)return false;r=await P.requestPermissions();return r.display==='granted'}catch(e){return false}
}
async function notifClear(){const P=LN();if(!P)return;try{const q=await P.getPending();if(q&&q.notifications&&q.notifications.length)await P.cancel({notifications:q.notifications.map(n=>({id:n.id}))})}catch(e){}}
const NMSG=['Il regalo di oggi ti aspetta: passa a ritirarlo e tieni viva la serie.','La sfida del giorno è pronta: un campo nuovo, uguale per tutti.','Le missioni di oggi ti aspettano: poche mosse e qualche perla in più.','Il vento è cambiato: torna a guidare i Custodi della Rosa.'];
async function scheduleNotifs(){
  const P=LN();if(!P||!S.notif||!S.notif.on)return;
  try{
    if(!(await notifPerm(false)))return;
    await notifClear();
    const now=new Date(),claimed=S.daily.gift===todayStr()||S.daily.done===todayStr(),si=streakInfo(),list=[];
    for(let d=0;d<7;d++){
      const day=new Date(now.getFullYear(),now.getMonth(),now.getDate()+d);
      if(d===0&&claimed)continue;
      const at=new Date(day);at.setHours(19,0,0,0);
      if(at>now)list.push({id:2000+d,title:'Isole al Vento',body:NMSG[(day.getDate()+d)%NMSG.length],schedule:{at,allowWhileIdle:true},smallIcon:'ic_stat_isole',iconColor:'#F5B52E'});
      const n=si.state==='broken'?0:S.daily.streak;
      if(n>=2&&(d===0||(d===1&&claimed))){const a2=new Date(day);a2.setHours(21,30,0,0);if(a2>now)list.push({id:2100+d,title:'La tua serie è a rischio',body:'Hai una serie di '+n+' giorni: ritira il regalo di oggi per non perderla!',schedule:{at:a2,allowWhileIdle:true},smallIcon:'ic_stat_isole',iconColor:'#F5B52E'})}
    }
    (S.ch||[]).forEach((x,i)=>{if(x&&x.rt>Date.now())list.push({id:3000+i,title:'Isole al Vento',body:'Il tuo '+CHT[x.t].n.toLowerCase()+' è pronto da aprire!',schedule:{at:new Date(x.rt),allowWhileIdle:true},smallIcon:'ic_stat_isole',iconColor:'#F5B52E'})});
    if(list.length)await P.schedule({notifications:list});
  }catch(e){}
}
function askNotif(){
  const P=LN();if(!P||S.notif){return}
  const card=el('div','card menu shCard');
  card.innerHTML='<div class="shHead"><div class="shTt"><h2>Vuoi un promemoria?</h2></div></div><div class="sc shBody"><p class="shDesc">Ti avviso una volta al giorno, la sera, quando il regalo e la sfida ti aspettano, e se la tua serie sta per finire. Puoi spegnerlo quando vuoi dalle impostazioni.</p></div><div class="cmRow shFoot"><button type="button" class="cmBtn" id="nfYes">Sì, avvisami</button><button type="button" class="cmBtn alt" id="nfNo">No, grazie</button></div>';
  sheet.innerHTML='';sheet.appendChild(card);sheet.hidden=false;
  card.querySelector('#nfNo').onclick=()=>{S.notif={on:false,asked:1};save();sheet.hidden=true};
  card.querySelector('#nfYes').onclick=async()=>{sheet.hidden=true;const ok=await notifPerm(true);S.notif={on:ok,asked:1};save();if(ok){note('Promemoria acceso',1800);scheduleNotifs()}else note('Notifiche non permesse: puoi attivarle dalle impostazioni di Android',3200);refreshHome()};
}
async function toggleNotif(){
  if(!LN()){note('I promemoria funzionano solo nell’app Android',2400);return}
  const on=!(S.notif&&S.notif.on);
  if(on){const ok=await notifPerm(true);if(!ok){note('Notifiche non permesse: attivale dalle impostazioni di Android',3200);S.notif={on:false,asked:1};save();refreshHome();return}S.notif={on:true,asked:1};save();scheduleNotifs()}
  else{S.notif={on:false,asked:1};save();notifClear()}
  refreshHome();
}
setTimeout(scheduleNotifs,3000);
document.addEventListener('visibilitychange',()=>{if(!document.hidden)scheduleNotifs()});

/* v0.14.1: fine livello con più soddisfazione: suono per ogni stella e perle che salgono con un ticchettio */
/* impresa sbloccata: compare a schermo mentre giochi (e a fine livello), poi la ritiri dal menu */
const apQ=[];let apBusy=false;
function achPop(){
  try{
    const rd=ACH.filter(a=>!S.ach[a.id]&&a.val()>=a.goal);
    if(!S.apop){S.apop=rd.map(a=>a.id);save();return}
    for(const a of rd)if(!S.apop.includes(a.id)){S.apop.push(a.id);apQ.push(a)}
    if(apQ.length)save();apNext();
  }catch(e){}
}
function apNext(){
  if(apBusy||!apQ.length)return;apBusy=true;
  const a=apQ.shift(),d=document.createElement('div');d.className='apPop';
  d.innerHTML=`<div class="apIc">${ico(a.ic||'trophy')}</div><div class="apTx"><small>Impresa sbloccata!</small><b>${a.n}</b><span>Ritira ${a.rew} perle in Imprese</span></div>`;
  document.body.appendChild(d);try{IAV.sfxX('star',0)}catch(e){}
  setTimeout(()=>d.classList.add('out'),3300);setTimeout(()=>{d.remove();apBusy=false;apNext()},3800);
}
IAV.onEndShown=function(o){
  setTimeout(achPop,900);
  try{
    const box=$('campEnd');if(!box||o!==0)return;
    const st=[...box.querySelectorAll('.ceStars svg.pop')];let tEnd=0;
    st.forEach((sv,i)=>{const dl=parseFloat(sv.style.animationDelay)||0.15;tEnd=Math.max(tEnd,dl);setTimeout(()=>IAV.sfxX('star',i+1),dl*1000)});
    const r=box.querySelector('.ceRew');if(!r||!r.lastChild||r.lastChild.nodeType!==3)return;
    const tn=r.lastChild,fin=tn.nodeValue,N=parseInt(fin.replace(/\D/g,''),10);if(!(N>0))return;
    const t0=(tEnd||0)*1000+(st.length?450:300),steps=Math.min(N,18);tn.nodeValue='+0';
    for(let i=1;i<=steps;i++)setTimeout(()=>{if(r.lastChild!==tn)return;tn.nodeValue='+'+Math.round(N*i/steps);if(i<steps)IAV.sfxX('tick',i);else IAV.sfxX('coin')},t0+i*(650/steps));
  }catch(e){console.error(e)}
};
const dyMk=(st,t)=>'<span class="dyM '+(st?'ok':'td')+'">'+(st?'✓':'1')+'</span>';
function renderDaily(b){
  const ds=todayStr(),K=DAYK[new Date().getDay()],dn=S.daily.done===ds,si=streakInfo(),gr=giftReady();
  const streak=si.n,claimedToday=S.daily.last===ds,nextDay=claimedToday?streak:streak+1;
  const pos=streak>0?(!claimedToday&&streak%7===0?0:((streak-1)%7)+1):0,curD=((nextDay-1)%7)+1;
  // 1) regalo di accesso
  const g=el('div','cmP');
  g.innerHTML=`<h3>Regalo di oggi${dyMk(!gr)}</h3><p>Ritira il regalo ogni giorno, anche senza giocare: la serie sale e il premio cresce. Il settimo giorno è il più ricco.</p>
  <div class="dyDays">${[1,2,3,4,5,6,7].map(i=>`<div class="dyD${i<=pos?' on':''}${i===curD&&gr?' cur':''}">Giorno<b>${i}</b><em>+${GIFT[i-1]}</em></div>`).join('')}</div>`;
  const gb=el('button','cmBtn',gr?'Ritira il regalo · +'+dailyGift(nextDay)+' perle':'Ritirato · torna tra');
  gb.type='button';gb.disabled=!gr;gb.style.width='100%';gb.onclick=claimGift;
  if(!gr)gb.innerHTML='Ritirato · prossimo tra '+cd('day');
  g.appendChild(gb);
  let note1='';
  if(si.state==='grace'&&gr)note1='Ieri hai saltato il regalo: ritiralo oggi e il giorno perso viene perdonato (succede una volta a settimana).';
  else if(si.state==='broken'&&S.daily.streak>0&&!claimedToday)note1='La serie si è interrotta: si riparte dal giorno 1.';
  else if(streak>0)note1='Serie attuale: <b>'+streak+(streak===1?' giorno':' giorni')+'</b>.';
  if(note1){const p=el('p','',note1);p.style.marginTop='8px';g.appendChild(p)}
  b.appendChild(g);
  // 2) missioni
  const m=el('div','cmP'),d=dmEnsure();
  m.innerHTML=`<h3>Missioni di oggi</h3><p>Tre piccole missioni, nuove ogni giorno. Completa tutte e tre per un bonus di <b>${MBONUS} perle</b>. Nuove tra ${cd('day')}.</p>`;
  [0,1,2].forEach(i=>{
    const df=dmDef(i),pv=Math.min(df.t,d.p[df.k]||0),ok=pv>=df.t,row=el('div','dmRow'+(d.c[i]?' off':''));
    row.innerHTML=`<div class="dmT"><b>${df.x}${dyMk(!!d.c[i])}</b><span>${pv}/${df.t}</span></div><div class="dmBar"><i style="width:${Math.round(pv/df.t*100)}%"></i></div>`;
    const bt=el('button','cmBtn'+(d.c[i]?' alt':''),d.c[i]?'✓ Ritirata':ok?'Ritira +'+df.r+' perle':'+'+df.r+' perle');bt.type='button';bt.disabled=!!d.c[i]||!ok;bt.onclick=()=>dmClaim(i);
    bt.style.cssText='width:100%;margin-top:6px;min-height:40px;font-size:14px';row.appendChild(bt);m.appendChild(row);
  });
  b.appendChild(m);
  // 3) sfida del giorno, settimana, Torre (dopo il livello 1-4)
  if(!chalOpen()){
    const lk=el('div','cmP','<h3>'+lockI.replace('<svg','<svg style="width:18px;height:18px;vertical-align:-3px;margin-right:6px"')+'Sfida del giorno, prove e Torre</h3><p>Si aprono quando completi il livello <b>1-4</b> della campagna. Intanto ritira il regalo e fai le missioni.</p>');
    b.appendChild(lk);return;
  }
  const c=el('div','cmP');
  const rew=dailyReward(Math.max(1,nextDay));
  c.innerHTML=`<h3>${K.n}${dyMk(dn)}</h3><p>${K.d}</p><p style="margin-top:6px">Un campo nuovo ogni giorno, uguale per tutti. Vinci per ricevere <b>${rew.perle} perle</b>${rew.boost?' e un aiuto di ogni tipo':''}. ${dn?'Nuova sfida tra '+cd('day')+'.':'Scade tra '+cd('day')+'.'}</p>`;
  const bt=el('button','cmBtn',dn?'Completata · torna domani':'Gioca la sfida');bt.type='button';bt.disabled=dn;bt.style.width='100%';bt.onclick=()=>startDaily();c.appendChild(bt);
  if(dn){const p=el('p','','Puoi comunque rigiocarla per allenarti: non dà altre ricompense.');p.style.marginTop='8px';c.appendChild(p);const r=el('button','cmBtn alt','Rigioca per allenarti');r.type='button';r.style.cssText='width:100%;margin-top:8px';r.onclick=()=>startDaily();c.appendChild(r)}
  b.appendChild(c);
  renderWeek(b);renderTower(b);renderInf(b);renderSec(b);renderLab(b);renderCC(b);
}
/* ------------------------------------------------ Sfide libere: missione a sorpresa e sopravvivenza, con modificatori */
const FMODS={fog:['Nebbia di guerra','Vedi solo a 3 caselle'],tough:['Nemici coriacei','+2 vita a ogni nemico'],norec:['Niente reclute','Non puoi reclutare'],cur:['Correnti','Correnti sul campo'],storm:['Meteo impazzito','Il meteo cambia di colpo']};
let freeMods=new Set(),lastFree=null;
const FMISS=['elim','stations','tesoro','silenzio','ostaggio'];
function freeDef(kind,mods,o){
  o=o||{};const rnd=o.rnd||Math.random,seed=o.seed||(rnd()*8e8|0)+1000,rows=IAV.boardRows(seed),h=rows.length,w=rows[0].length;
  const WALKF='.FS12T',walk=(x,y)=>x>=0&&y>=0&&x<w&&y<h&&WALKF.includes(rows[y][x]);
  const find=c=>{for(let y=0;y<h;y++){const x=rows[y].indexOf(c);if(x>=0)return[x,y]}};
  const b0=find('1'),b1=find('2');
  const near=(b,k)=>{const out=[];for(let r=1;r<6&&out.length<k;r++)for(let dy=-r;dy<=r;dy++)for(let dx=-r;dx<=r;dx++){if(Math.abs(dx)+Math.abs(dy)!==r)continue;const x=b[0]+dx,y=b[1]+dy;if(x<0||y<0||x>=w||y>=h)continue;if('.F'.includes(rows[y][x])&&!out.some(q=>q[0]===x&&q[1]===y)&&out.length<k)out.push([x,y])}return out};
  const mk=(types,b,ex)=>{const c=near(b,types.length);return types.map((t,i)=>[t,c[i][0],c[i][1],ex||{}])};
  const bfs=(st,bad)=>{const seen=new Set([st+'']),q=[st];while(q.length){const [x,y]=q.shift();for(const [dx,dy] of[[1,0],[-1,0],[0,1],[0,-1]]){const nx=x+dx,ny=y+dy;if(!walk(nx,ny)||seen.has(nx+','+ny)||(bad&&bad(nx,ny)))continue;seen.add(nx+','+ny);q.push([nx,ny])}}return [...seen].map(k=>k.split(',').map(Number))};
  const def={id:o.id||'free',world:0,n:0,name:'',desc:'',tip:'',map:rows,seed,p:mk(['G','A','E'],b0),e:[],coins:[3,0],rounds:24,maxu:8,erupt:4,goal:{t:'elim'},rules:{},ai:{mode:'hunt'},lvl:'normale',weather:{pool:['sereno','vento','pioggia']},allow:['G','A','E','L','W','K','H','B','R'],stars:[],reward:{},mk:''};
  if(o.army){const c=near(b0,o.army.length);def.p=o.army.map((a,i)=>[a[0],c[i][0],c[i][1],{hp:a[1],bh:a[2]||0,ba:a[3]||0}])}
  let miss=kind==='inf'?'inf':kind==='surv'?'surv':(o.miss||FMISS[(rnd()*FMISS.length)|0]);
  const wavePos=()=>[[b1[0],Math.min(h-1,b1[1]+3)],[Math.max(0,b1[0]-3),Math.min(h-1,b1[1]+3)],[Math.min(w-1,b1[0]+3),Math.min(h-1,b1[1]+3)]].filter(q=>walk(q[0],q[1]));
  if(miss==='inf'){
    def.name='Sopravvivenza infinita';def.desc='Ondate sempre più forti, senza fine. Resisti più a lungo che puoi: il punteggio conta round e nemici sconfitti.';def.rounds=60;def.coins=[7,0];def.goal={t:'survive'};def.rules={eNoRec:true,eNoRf:true,baseFall:true};def.lvl='difficile';
    const at=wavePos(),ws=[];
    for(let i=0;i<29;i++){const n=Math.min(8,2+(i/2|0)),pool=i<2?['G','E']:i<4?['G','A','E']:i<7?['G','A','L','K']:['G','A','L','K','W','B'],bh=(i/3|0);
      ws.push({r:2+i*2,u:Array.from({length:n},(_,j)=>[pool[(i*3+j)%pool.length],{bh}]),at:at.slice(0,Math.min(at.length,1+(i/4|0)))})}
    def.waves=ws;
  }else if(miss==='surv'){
    def.name='Sopravvivenza';def.desc='Ondate sempre più forti, fino al round 20. Resisti il più a lungo possibile: il tuo record viene salvato.';def.rounds=20;def.coins=[7,0];def.goal={t:'survive'};def.rules={eNoRec:true,eNoRf:true,baseFall:true};def.lvl='difficile';
    const C=[['G','E'],['G','A'],['G','A','L'],['K','G','A'],['L','G','K','W'],['K','K','A','A'],['G','L','K','W'],['K','G','A','L','W'],['K','K','G','A','W']],at=wavePos();
    def.waves=C.map((u,i)=>({r:2+i*2,u:u.map(t=>[t,{}]),at:at.slice(0,i<3?1:i<6?2:3)}));
  }else if(miss==='stations'){
    def.name='Missione a sorpresa';def.desc='Tieni le stazioni meteo per 3 round di fila.';def.goal={t:'stations',hold:3};def.ai={mode:'stations'};def.e=mk(['G','A','E'],b1);
  }else if(miss==='tesoro'){
    const reach=bfs(b0).filter(c=>c[1]>=h*.15&&c[1]<=h*.75&&Math.abs(c[0]-b0[0])+Math.abs(c[1]-b0[1])>=4&&Math.abs(c[0]-b1[0])+Math.abs(c[1]-b1[1])>=4&&!def.p.some(q=>q[1]===c[0]&&q[2]===c[1])).sort(()=>rnd()-.5),pick=[];
    for(const c of reach){if(pick.every(q=>Math.abs(q[0]-c[0])+Math.abs(q[1]-c[1])>=4))pick.push(c);if(pick.length===3)break}
    if(pick.length<3){miss='elim'}else{def.name='Caccia al tesoro';def.desc='Tre forzieri nascosti: avvicinati a 2 caselle per vederli e raccoglili tutti. I nemici ti danno la caccia.';def.goal={t:'reach',all:true,hidden:true,cells:pick};def.mk='tesoro';def.rounds=22;def.e=mk(['E','E','G'],b1)}
  }
  if(miss==='silenzio'){
    const e=mk(['G','A'],b1,{});def.e=e;const R=2,near2=(x,y)=>e.some(q=>Math.abs(q[1]-x)+Math.abs(q[2]-y)<=R);
    const reach=bfs(b0,near2).filter(c=>c[1]<=h*.45&&!near2(c[0],c[1])).sort((a,b)=>a[1]-b[1]||rnd()-.5);
    if(!reach.length){miss='elim'}else{def.name='Silenzio';def.desc='Le guardie dormono. Raggiungi la meta senza avvicinarti a '+R+' caselle da una guardia.';def.goal={t:'reach',cells:[reach[0]]};def.rules={stealth:R};def.ai={mode:'guard',wake:1};def.mk='silenzio';def.rounds=22}
  }
  if(miss==='ostaggio'){
    const reach=bfs(b0).filter(c=>c[1]<=h*.45&&Math.abs(c[0]-b1[0])+Math.abs(c[1]-b1[1])>=3).sort(()=>rnd()-.5);
    const ring=[[0,-1],[-1,0],[1,0],[0,-2],[-1,-1],[1,-1]].map(d=>[b0[0]+d[0],b0[1]+d[1]]).find(c=>walk(c[0],c[1])&&rows[c[1]][c[0]]==='.'&&!def.p.some(q=>q[1]===c[0]&&q[2]===c[1]));
    if(!reach.length||!ring){miss='elim'}else{def.name='Ostaggio';def.desc='Libera il prigioniero avvicinandoti con una tua unità, poi riportalo alla casella dorata vicino alla tua base. Se cade, perdi.';def.p.push(['E',reach[0][0],reach[0][1],{vip:true,capt:true,name:'Il prigioniero',bh:2}]);def.goal={t:'reach',vip:true,cells:[ring]};def.mk='ostaggio';def.rounds=26;def.e=mk(['G','A','E'],b1)}
  }
  if(miss==='elim'){def.name='Missione a sorpresa';def.desc='Elimina tutti i nemici.';def.goal={t:'elim'};def.e=mk(['G','G','A','E'],b1);def.rules={eNoRec:true,eNoRf:true}}
  // modificatori
  const ms=[...mods];if(ms.includes('fog'))def.rules.fog=3;
  if(ms.includes('norec')){def.rules.norec=true;def.rules.norf=true;def.coins=[0,0]}
  if(ms.includes('tough')){for(const u of def.e){u[3]=Object.assign({},u[3],{bh:(u[3]&&u[3].bh||0)+2})}for(const wv of def.waves||[])for(const u of wv.u)u[1]=Object.assign({},u[1],{bh:2})}
  if(ms.includes('cur')){const mid=bfs(b0).filter(c=>c[1]>=h*.3&&c[1]<=h*.7&&rows[c[1]][c[0]]==='.'&&!def.p.some(q=>q[1]===c[0]&&q[2]===c[1])&&!(def.goal.cells||[]).some(q=>q[0]===c[0]&&q[1]===c[1]));const sp=[];let m=0;
    for(const c of mid.sort(()=>rnd()-.5)){const seg=[0,1,2].map(i=>[c[0]+i,c[1]]);if(seg.every(q=>mid.some(r=>r[0]===q[0]&&r[1]===q[1]))&&!seg.some(q=>sp.some(r=>r[0]===q[0]&&r[1]===q[1]))){seg.forEach(q=>sp.push([q[0],q[1],'cur',m?'O':'E']));if(++m>=2)break}}
    if(sp.length)def.sp=sp}
  if(ms.includes('storm'))def.events=[{r:6,wx:'pioggia',msg:'Tempesta improvvisa!'},{r:12,wx:'nebbia',msg:'La nebbia cala di colpo!'}];
  if(ms.length)def.desc+=' Modificatori: '+ms.map(k=>FMODS[k][0]).join(', ')+'.';
  if(o.bh){for(const u of def.e)u[3]=Object.assign({},u[3],{bh:(u[3]&&u[3].bh||0)+o.bh});for(const wv of def.waves||[])for(const u of wv.u)u[1]=Object.assign({},u[1],{bh:(u[1]&&u[1].bh||0)+o.bh})}
  if(o.name)def.name=o.name;
  def.fm=ms;def.fk=kind;def.wk=o.wk;def.fl=o.fl;
  return def;
}

function srng(seed){let a=(seed>>>0)||1;return()=>{a|=0;a=a+0x6D2B79F5|0;let t=Math.imul(a^a>>>15,1|a);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}}
const MODK=Object.keys(FMODS);
/* ---- Settimana di prove: 3 prove uguali per tutti, nuove ogni lunedì ---- */
function weekId(){const d=new Date(),t=new Date(Date.UTC(d.getFullYear(),d.getMonth(),d.getDate())),n=t.getUTCDay()||7;t.setUTCDate(t.getUTCDate()+4-n);const y=t.getUTCFullYear(),w=Math.ceil(((t-Date.UTC(y,0,1))/864e5+1)/7);return y+'-W'+pad(w)}
function weekTrials(id){
  const r=srng(hashStr(id)),pickM=n=>{const a=MODK.slice().sort(()=>r()-.5);return a.slice(0,n)},ms=['elim','tesoro','silenzio','ostaggio','stations'].sort(()=>r()-.5);
  return [{miss:ms[0],mods:pickM(1),rew:25},{miss:ms[1],mods:pickM(2),rew:35},{kind:'surv',mods:pickM(1),rew:50}].map((t,i)=>Object.assign(t,{i,seed:hashStr(id+'#'+i)}));
}
function weekState(){const id=weekId();if(!S.week||S.week.id!==id)S.week={id,done:[0,0,0],bonus:0};return S.week}
function startWeek(i){const id=weekId(),T=weekTrials(id)[i];root.hidden=true;IAV.startLevel(freeDef(T.kind||'sorpresa',new Set(T.mods),{seed:T.seed,rnd:srng(T.seed+7),miss:T.miss,wk:i,id:'week',name:'Prova '+(i+1)}),{upg:upgMap(1),allow:null})}
function renderWeek(b){
  const st=weekState(),T=weekTrials(st.id),c=el('div','cmP'),nd=st.done.filter(Boolean).length;
  c.innerHTML=`<h3>Settimana di prove</h3><p>Tre prove nuove ogni settimana, uguali per tutti. Ogni prova dà perle una sola volta; completale tutte e tre per un bonus di <b>40 perle</b>. Completate: <b>${nd}/3</b>. Nuove prove tra ${cd('week')}.</p>`;
  T.forEach((t,i)=>{
    const nm=t.kind==='surv'?'Sopravvivenza':({elim:'Elimina i nemici',tesoro:'Caccia al tesoro',silenzio:'Silenzio',ostaggio:'Ostaggio',stations:'Tieni le stazioni'})[t.miss];
    const bt=el('button','cmBtn'+(st.done[i]?' alt':''),(st.done[i]?'✓ ':'')+'Prova '+(i+1)+' · '+nm+' · +'+t.rew);bt.type='button';bt.insertAdjacentHTML('beforeend',dyMk(st.done[i]));bt.style.cssText='width:100%;margin-top:8px;min-height:44px;font-size:14px';bt.onclick=()=>startWeek(i);c.appendChild(bt);
    const p=el('p','',t.mods.map(k=>FMODS[k][0]).join(' · '));p.style.cssText='margin:2px 0 0;font-size:13px;opacity:.85';c.appendChild(p);
  });
  b.appendChild(c);
}
function finishWeek(g,win,box){
  const i=g.camp.wk,st=weekState(),surv=g.camp.fk==='surv',T=weekTrials(st.id)[i];let h='',perle=0,bonus=0;
  S.stats.plays++;dmAdd('plays',1);const sx=g.st||{};S.stats.kills+=sx.kills||0;dmAdd('kills',sx.kills||0);S.stats.lost+=sx.lost||0;
  const rd=Math.min(g.round,20);if(surv&&rd>S.free.best)S.free.best=rd;
  const ok=surv?(win||rd>=12):win;
  if(ok&&!st.done[i]){st.done[i]=1;perle=T.rew;S.perle+=perle;if(st.done.every(Boolean)&&!st.bonus){st.bonus=1;bonus=40;S.perle+=bonus;S.stats.weeks=(S.stats.weeks||0)+1}}
  save();
  h+=ok?`<div class="ceStars">${star(true).replace('<svg','<svg class="pop"')}</div>`:'<div class="ceNote">Non è andata: puoi riprovare quante volte vuoi.</div>';
  if(surv)h+=`<div class="ceNote">Round raggiunto: ${rd}. La prova si supera arrivando al round 12.</div>`;
  if(perle)h+=`<div class="ceRew">${pearl}+${perle+bonus}</div>`+(bonus?'<div class="ceNote">Settimana completata: bonus incluso!</div>':'');
  h+='<div class="ceBtns"></div>';box.innerHTML=h;
  const bs=box.querySelector('.ceBtns'),add=(t,alt,fn)=>{const b=el('button','cmBtn'+(alt?' alt':''),t);b.type='button';b.onclick=()=>adGate(fn);bs.appendChild(b)};
  if(!ok)add('Riprova',false,()=>{$('ovEnd').hidden=true;startWeek(i)});
  add('Torna alle sfide',ok,()=>{$('ovEnd').hidden=true;openCamp('daily')});
  renderAll();
}
/* ---- Negozio e recensione (v0.16.10): acquisti nell'app (solo nella versione per Google Play) ---- */
const IAP={
  ids:{noads:'togli_pubblicita',perle:'perle_500'},
  P(){try{const C=window.Capacitor;return C&&C.Plugins&&C.Plugins.NativePurchases&&(!C.isPluginAvailable||C.isPluginAvailable('NativePurchases'))?C.Plugins.NativePurchases:null}catch(e){return null}},
  prices:{},
  async load(){const P=this.P();if(!P)return false;try{const r=await P.isBillingSupported();if(!(r&&r.isBillingSupported))return false;
      const q=await P.getProducts({productIdentifiers:Object.values(this.ids),productType:'inapp'});for(const p of (q&&q.products)||[])this.prices[p.identifier||p.productIdentifier]=p.priceString;return true}catch(e){return false}},
  async restore(){const P=this.P();if(!P)return 0;let n=0;try{await P.restorePurchases&&P.restorePurchases();const r=await P.getPurchases({productType:'inapp'});
      for(const p of (r&&r.purchases)||[])if((p.productIdentifier||p.productId)===this.ids.noads){if(!S.noads){S.noads=1;n++}}}catch(e){}
    if(n){save();ADS.refresh()}return n},
  async buy(k){const P=this.P();if(!P)return false;
    try{const r=await P.purchaseProduct({productIdentifier:this.ids[k],productType:'inapp',quantity:1});
      if(k==='perle'){S.perle+=500;try{if(P.consumePurchase&&r&&r.purchaseToken)await P.consumePurchase({purchaseToken:r.purchaseToken})}catch(e){}}
      else{S.noads=1;ADS.refresh()}
      ST('purchase',{item:k});save();return true}catch(e){return false}}
};
function renderShop(b){
  const c=el('div','cmP');c.innerHTML='<h3>Negozio</h3><p>Se ti piace il gioco, puoi sostenerlo. Non serve per giocare: tutto si sblocca anche senza acquistare.</p>';
  const row=(n,d,k)=>{const r=el('div','arBoost');r.style.marginTop='9px';r.innerHTML=`<div class="tx"><b>${n}</b><span>${d}</span></div>`;
    const bt=el('button','cmBtn',IAP.prices[IAP.ids[k]]||'Acquista');bt.type='button';bt.style.minWidth='90px';
    bt.onclick=async()=>{bt.disabled=true;const ok=await IAP.buy(k);note(ok?(k==='perle'?'+500 perle: grazie!':'Pubblicità tolta: grazie!'):'Acquisto non completato',2200);renderAll()};r.appendChild(bt);c.appendChild(r)};
  row('Pacchetto perle','500 perle per potenziare le unità','perle');
  if(ADS.on()&&!S.noads)row('Togli pubblicità','Niente più video e annunci, per sempre','noads');
  const rs=el('button','cmBtn alt','Ripristina acquisti');rs.type='button';rs.style.cssText='width:100%;margin-top:9px';rs.onclick=async()=>{const n=await IAP.restore();note(n?'Acquisti ripristinati':'Nessun acquisto da ripristinare',2000);renderAll()};c.appendChild(rs);
  b.appendChild(c);
}
var shopOk=false;IAP.load().then(ok=>{shopOk=ok;if(ok){IAP.restore();try{renderAll()}catch(e){}}});
/* Richiesta di recensione: dopo una bella vittoria, al massimo 3 volte e una al mese (solo con il plugin di Google Play) */
function reviewMaybe(win,stars){
  try{const C=window.Capacitor,P=C&&C.Plugins&&C.Plugins.InAppReview;if(!P||!win||stars<3||(S.stats.wins||0)<6)return;
    S.rev=S.rev||{n:0,last:0};if(S.rev.n>=3||Date.now()-S.rev.last<30*864e5)return;
    S.rev.n++;S.rev.last=Date.now();save();setTimeout(()=>{try{P.requestReview()}catch(e){}},3500)}catch(e){}
}
/* ---- Livelli segreti (v0.16.7): si sbloccano con un'impresa, premio la prima volta ---- */
const SEC=[
 {id:'sec1',n:'Isola del Tesoro',miss:'tesoro',seed:4711,hint:'Raccogli 30 stelle',ok:()=>starsTotal()>=30,rew:{perle:80,chest:'argento'}},
 {id:'sec2',n:'Sentiero Silenzioso',miss:'silenzio',seed:2203,hint:'Vinci 5 livelli senza perdere unità',ok:()=>(S.stats.perfect||0)>=5,rew:{perle:80,chest:'argento'}},
 {id:'sec3',n:'Ostaggio del Cratere',miss:'ostaggio',seed:3090,hint:'Completa il mondo 3',ok:()=>!!(S.wd&&S.wd[3]),rew:{perle:100,chest:'oro'}},
 {id:'sec4',n:'Assedio Segreto',kind:'surv',seed:9001,hint:'Sconfiggi 4 boss',ok:()=>(S.stats.boss||0)>=4,rew:{perle:120,chest:'magico'}},
 {id:'sec5',n:'Arena dei Venti',miss:'elim',mods:['tough'],seed:777,hint:'Completa il mondo 10',ok:()=>!!(S.wd&&S.wd[10]),rew:{perle:200,chest:'magico'}}];
const secDef=sc=>freeDef(sc.kind||'sorpresa',new Set(sc.mods||[]),{id:sc.id,name:sc.n,seed:sc.seed,rnd:srng(sc.seed),miss:sc.miss});
function startSec(sc){root.hidden=true;IAV.startLevel(secDef(sc),{upg:upgMap(1),allow:null})}
function renderSec(b){
  S.sec=S.sec||{};const c=el('div','cmP');
  c.innerHTML=`<h3>Livelli segreti</h3><p>Cinque campi nascosti. Si aprono con un’impresa e la prima vittoria dà un premio speciale. Aperti: <b>${SEC.filter(x=>x.ok()).length}/${SEC.length}</b></p>`;
  for(const sc of SEC){
    const open=sc.ok(),done=!!S.sec[sc.id],r=el('div','arBoost');r.style.marginTop='9px';
    r.innerHTML=`<div class="tx"><b>${open?sc.n:'Livello segreto'}</b><span>${open?(done?'Completato · puoi rigiocarlo per allenarti':'Premio: '+sc.rew.perle+' perle e un '+CHT[sc.rew.chest].n.toLowerCase()):'Si apre così: '+sc.hint}</span></div>`;
    if(open){const bt=el('button','cmBtn'+(done?' alt':''),done?'Rigioca':'Gioca');bt.type='button';bt.style.minWidth='84px';bt.onclick=()=>startSec(sc);r.appendChild(bt)}
    else r.style.opacity='.7';
    c.appendChild(r);
  }
  b.appendChild(c);
}
function finishSec(g,win,box){
  const sc=SEC.find(x=>x.id===g.camp.id),fs=g.camp.fk==='surv';S.sec=S.sec||{};
  const sx=g.st||{};S.stats.plays++;dmAdd('plays',1);S.stats.kills+=sx.kills||0;dmAdd('kills',sx.kills||0);S.stats.lost+=sx.lost||0;
  const ok=win||(fs&&g.round>=12);let h='',perle=0,chk=null;
  if(ok&&!S.sec[sc.id]){S.sec[sc.id]=1;perle=sc.rew.perle;S.perle+=perle;chk=chestGive(sc.rew.chest)?sc.rew.chest:'pieni'}
  save();
  h+=ok?`<div class="ceStars">${star(true).replace('<svg','<svg class="pop"')}</div><div class="ceNote"><b>${sc.n}</b> superato!</div>`:'<div class="ceNote">Non è andata: puoi riprovare quante volte vuoi.</div>';
  if(perle)h+=`<div class="ceRew">${pearl}+${perle}</div>`;
  if(chk&&chk!=='pieni')h+=`<div class="ceNote ceCh">${chestSVG(chk,false)}<span><b>${CHT[chk].n}</b> ricevuto! Lo trovi nella mappa.</span></div>`;
  else if(chk==='pieni')h+='<div class="ceNote">Posti forzieri pieni: apri un forziere e rigioca per riceverne uno.</div>';
  if(ok&&!perle)h+='<div class="ceNote">Premio già ritirato: questa era solo allenamento.</div>';
  h+='<div class="ceBtns"></div>';box.innerHTML=h;
  const bs=box.querySelector('.ceBtns'),add=(x,alt,fn)=>{const b=el('button','cmBtn'+(alt?' alt':''),x);b.type='button';b.onclick=()=>adGate(fn);bs.appendChild(b)};
  if(!ok)add('Riprova',false,()=>{$('ovEnd').hidden=true;startSec(sc)});
  add('Torna alle sfide',ok,()=>{$('ovEnd').hidden=true;openCamp('daily')});
  renderAll();
}
/* ---- Laboratorio (v0.21.1): campi di prova con regole nuove, senza premi e senza statistiche ---- */
const LAB_MAP=[
 'L...F2F...L','L.........L','LL..F.F..LL','LLL.....LLL','LLL=LLL=LLL','LLL=LLL=LLL','LL.......LL',
 'LS...F...SL',
 'LL.......LL','LLL=LLL=LLL','LLL=LLL=LLL','LLL.....LLL','LL..F.F..LL','L.........L','L...F1F...L'];
const LAB_MAP2=[
 'LLL..2..LLL','LL.F...F.LL','L.........L','LL.......LL','LLLLL=LLLLL','LLLLL=LLLLL','LLLLL=LLLLL',
 'LS===.===SL',
 'LLLLL=LLLLL','LLLLL=LLLLL','LLLLL=LLLLL','LL.......LL','L.........L','LL.F...F.LL','LLL..1..LLL'];
const LAB_MAP3=[
 'L...F2F...L','L.........L','LL.......LL','LLLL=L=LLLL','LLLL...LLLL','LLL.F.F.LLL','LL.......LL',
 'LS..MVM..SL',
 'LL.......LL','LLL.F.F.LLL','LLLL...LLLL','LLLL=L=LLLL','LL.......LL','L.........L','L...F1F...L'];
const LAB_MAP4=[
 'L...F2F...L','L.........L','LL.......LL','LL=LL=LL=LL','LL=LL=LL=LL',
 'L.........L','LL..F.F..LL','LL.S...S.LL','LL..F.F..LL','L.........L',
 'LL=LL=LL=LL','LL=LL=LL=LL','LL.......LL','L.........L','L...F1F...L'];
const LAB_MAP5=[
 'L...F2F...L','L.........L','LL.......LL','L...F.F...L','L.........L',
 'L.........L','LL.......LL','LL.S...S.LL','LL.......LL','L.........L',
 'L.........L','L...F.F...L','LL.......LL','L.........L','L...F1F...L'];
const LAB_MAP6=[
 'LLLL.2.LLLL','LLLa...aLLL','LLab...baLL','LLbb...bbLL','LabcF.FcbaL',
 'Labc...cbaL','Lac.....caL','LbcS...ScbL','Lac.....caL','Labc...cbaL',
 'LabcF.FcbaL','LLbb...bbLL','LLab...baLL','LLLa...aLLL','LLLL.1.LLLL'];
const LAB_MAP7=[
 'L...F2F...L','L.........L','L.........L','LL.......LL','LLdLLeLLdLL',
 'LLdLLeLLdLL','LL.......LL','LL.S...S.LL','LL.......LL','LLdLLeLLdLL',
 'LLdLLeLLdLL','LL.......LL','L.........L','L.........L','L...F1F...L'];
const LAB_SP5=[];for(let x=1;x<=9;x++){LAB_SP5.push([x,5,'cur','E']);LAB_SP5.push([x,9,'cur','O'])}
const LABS={
 lab:{id:'lab',name:'Isole e ponti',desc:'Tre isole unite da ponti di legno, tutt’intorno il mare aperto.',
  tip:'Il vento e lo Sciamano possono spingere in mare. Il bosco ferma il vento. Le due stazioni sono in due calette sul mare.',
  map:LAB_MAP,seed:5150,
  p:[['G',3,13],['G',7,13],['A',5,13],['W',5,12],['E',5,11]],e:[['G',7,1],['G',3,1],['A',5,1],['W',5,2],['E',5,3]],
  seq:['sereno','vento:E','pioggia','vento:O','sereno','nebbia','vento:N','sereno','pioggia','sereno','vento:E','nebbia','sereno','pioggia','vento:O','sereno','sereno','pioggia'],
  blurb:'Tre isole, ponti stretti e mare aperto: chi finisce in acqua annega. Spingono il vento e lo Sciamano.'},
 lab2:{id:'lab2',name:'Scilla e Cariddi',desc:'Lo stretto maledetto: una sola lunga passerella tra due isole, e due scogli con le stazioni ai lati.',
  tip:'Si passa tutti dal ponte centrale. Il vento da est e da ovest butta in mare chi è sulla passerella: non restarci! Le stazioni stanno sui due scogli.',
  map:LAB_MAP2,seed:7711,
  p:[['G',4,13],['G',6,13],['A',5,12],['W',5,11],['E',3,12]],e:[['G',4,1],['G',6,1],['A',5,2],['W',5,3],['E',3,2]],
  seq:['sereno','vento:E','vento:O','pioggia','vento:E','sereno','nebbia','vento:O','vento:E','sereno','pioggia','vento:O','vento:E','nebbia','sereno','vento:O','pioggia','vento:E'],
  blurb:'Un solo ponte tra due isole e due scogli con le stazioni: il vento di lato è mortale.'},
 lab3:{id:'lab3',name:'Isola del Ciclope',desc:'Un’isola con un vulcano al centro, raggiunta da due ponti. Le stazioni sono ai lati del fuoco.',
  tip:'Il vulcano erutta: stai lontano dalla lava. Le stazioni sono ai due lati del vulcano, i rinforzi arrivano dai due ponti.',
  map:LAB_MAP3,seed:9034,
  p:[['G',3,13],['G',7,13],['A',5,13],['W',5,12],['E',4,12]],e:[['G',7,1],['G',3,1],['A',5,1],['W',5,2],['E',4,2]],
  seq:['sereno','pioggia','sereno','vento:N','nebbia','sereno','vento:S','pioggia','sereno','vento:E','sereno','nebbia','vento:O','sereno','pioggia','sereno','vento:N','sereno'],
  blurb:'Un’isola con vulcano e due ponti: le eruzioni cambiano la battaglia.'},
 lab4:{id:'lab4',name:'Ponti traballanti',desc:'Sei ponti di legno vecchi e marci tra tre isole: ogni passaggio li consuma.',
  tip:'Ogni ponte cede dopo 3 passaggi (tuoi o del nemico) e chi è sopra annega. Le crepe e il punto esclamativo rosso avvisano. Due stazioni sull’isola di mezzo.',
  map:LAB_MAP4,seed:3301,rules:{crack:3},
  p:[['G',3,13],['G',7,13],['A',5,13],['W',5,12],['E',4,12]],e:[['G',7,1],['G',3,1],['A',5,1],['W',5,2],['E',4,2]],
  seq:['sereno','pioggia','sereno','vento:E','sereno','nebbia','sereno','vento:O','pioggia','sereno','vento:N','sereno','nebbia','sereno','vento:E','sereno','pioggia','sereno'],
  blurb:'Ogni ponte cede dopo 3 passaggi: scegli bene dove passare. Due stazioni da tenere.'},
 lab5:{id:'lab5',name:'Correnti',desc:'Due rapide attraversano l’isola: una porta a est, l’altra a ovest, dritte verso il mare.',
  tip:'Le caselle con la freccia trascinano chi si ferma lì di un passo a fine round. Le frecce arancioni portano in mare: attraversale senza fermarti! Due stazioni al centro.',
  map:LAB_MAP5,seed:4417,sp:LAB_SP5,
  p:[['G',3,13],['G',7,13],['A',5,13],['W',5,12],['E',4,12]],e:[['G',7,1],['G',3,1],['A',5,1],['W',5,2],['E',4,2]],
  seq:['sereno','pioggia','sereno','nebbia','sereno','vento:N','sereno','pioggia','sereno','nebbia','sereno','vento:S','sereno','pioggia','sereno','nebbia','sereno','sereno'],
  blurb:'Due rapide con correnti verso il mare: attraversale in fretta. Due stazioni.'},
 lab6:{id:'lab6',name:'Marea montante',desc:'Un’isola a cuore stretto: la marea sale a ondate e si mangia le spiagge.',
  tip:'Le spiagge si allagano a ondate (round 4, 7 e 10): un avviso blu compare un round prima. Chi è lì in quel momento annega. Due stazioni al centro.',
  map:LAB_MAP6,seed:5528,rules:{tide:{from:4,every:3}},
  p:[['G',4,13],['G',6,13],['A',5,12],['W',5,11],['E',4,12]],e:[['G',4,1],['G',6,1],['A',5,2],['W',5,3],['E',4,2]],
  seq:['sereno','sereno','pioggia','sereno','vento:E','sereno','nebbia','sereno','vento:O','sereno','pioggia','sereno','vento:E','sereno','nebbia','sereno','vento:O','sereno'],
  blurb:'La marea sale a ondate e restringe l’isola: batti il nemico al centro. Due stazioni.'},
 lab7:{id:'lab7',name:'Ponte levatoio',desc:'Due canali, tre ponti levatoi in ciascuno: quelli ai lati e quello al centro si alzano a turno.',
  tip:'I ponti con i chiodi si abbassano e si alzano ogni round: quando due sono su, l’altro è giù. Il riquadro arancione avvisa che si alzerà: non restarci sopra! Due stazioni sull’isola di mezzo.',
  map:LAB_MAP7,seed:6639,rules:{draw:{every:1}},
  p:[['G',3,13],['G',7,13],['A',5,13],['W',5,12],['E',4,12]],e:[['G',7,1],['G',3,1],['A',5,1],['W',5,2],['E',4,2]],
  seq:['sereno','pioggia','sereno','nebbia','sereno','vento:N','sereno','pioggia','sereno','nebbia','sereno','vento:S','sereno','pioggia','sereno','nebbia','sereno','sereno'],
  blurb:'Ponti levatoi che si alzano a turni alterni: scegli il momento giusto. Due stazioni.'}
};
Object.assign(LABS,{
 lab8:{id:"lab8",
  name:"Il pescatore e il faro",
  desc:"Porta il Pescatore al faro in cima, attraverso due ponti marci: lupi e goblin escono dai boschi.",
  tip:"Il Pescatore non deve cadere. Ogni ponte regge 5 passaggi e poi cede: passate prima voi, poi nessuno torna indietro. Chi è sul ponte quando cede, annega.",
  blurb:"Scorta il Pescatore al faro: ponti che cedono, lupi e goblin.",
  map:["LL.T.2.LLLL","L.F....FLLL","L.F.....LLL","LL.....LLLL","LLLLL==LLLL","LLLLL==LLLL","LLLL.....LL","LLL..F....L","LLLL.....LL","LLLL==LLLLL","LLLL==LLLLL","LL......LLL","L..F.....LL","L.....F...L","LL...1...LL"],
  seed:8801,
  p:[["E",4,13,{"vip":true,"name":"Il Pescatore","bh":5}],["G",5,12],["A",4,12],["L",3,13],["G",5,13]],
  e:[],
  rules:{"eNoRec":true,"eNoRf":true,"wild":true,"crack":5},
  goal:{"t":"reach","vip":true},
  ai:{"mode":"hunt"},
  coins:[5,0],
  rounds:20,
  maxu:8,
  waves:[{"r":2,"u":[["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}]],"at":[[3,1],[6,1]]},{"r":5,"u":[["U",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}]],"at":[[3,1],[7,1]]},{"r":8,"u":[["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["U",{"bh":1,"ba":1}]],"at":[[2,2],[6,1]]},{"r":11,"u":[["U",{"bh":1,"ba":1}],["U",{"bh":1,"ba":1}]],"at":[[3,1],[6,2]]}],
  seq:["sereno","sereno","vento:E","sereno","pioggia","sereno","vento:O","sereno","nebbia","sereno","vento:E","sereno","sereno","pioggia","sereno","sereno"],
  allow:["G","A","E","L","W","K"]},
 lab9:{id:"lab9",
  name:"Ladri di cristalli",
  desc:"Due cristalli sull’isola dei guardiani, oltre un canale con due ponti levatoi che si alzano ogni due round.",
  tip:"Porta i cristalli alla tua base, uno alla volta. I ponti levatoi si alzano e si abbassano ogni 2 round: se sei sulla parte centrale quando si alza, annegli. Un riquadro arancione avvisa un round prima.",
  blurb:"Ruba i cristalli ai guardiani: ponti levatoi e guardie che dormono.",
  map:["LL..F.F..LL","L.T..2...TL","L.F.....F.L","LL.......LL","LL.......LL","LL=LLLL=LLL","LLdLLLLeLLL","LL=LLLL=LLL","LL.......LL","L....F....L","L..F...F..L","LL.......LL","L.........L","LL.......LL","LLL..1..LLL"],
  seed:9902,
  p:[["E",5,13],["E",4,13],["K",6,13],["G",3,12],["A",7,12]],
  e:[["G",3,3,{"spr":"ladro","mode":"guard","anchor":[3,3]}],["G",8,3,{"spr":"ladro","mode":"guard","anchor":[8,3]}],["A",5,3,{"mode":"guard","anchor":[5,3]}],["L",4,2,{"mode":"guard","anchor":[4,2]}],["W",7,2,{"mode":"guard","anchor":[7,2]}]],
  rules:{"eNoRec":true,"eNoRf":true,"draw":{"every":2}},
  goal:{"t":"carry","n":2},
  ai:{"mode":"guard","wake":3},
  coins:[4,0],
  rounds:36,
  maxu:8,
  seq:["sereno","nebbia","sereno","vento:N","sereno","pioggia","sereno","nebbia","sereno","vento:S","sereno","pioggia","sereno","nebbia","sereno","sereno"],
  allow:["G","A","E","K","W","L"]},
 lab10:{id:"lab10",
  name:"L’atollo",
  desc:"Un anello di sabbia attorno a una laguna: la marea si mangia la spiaggia dall’esterno.",
  tip:"La spiaggia si allaga a ondate (round 4, 7 e 10): il riquadro blu avvisa un round prima. Tieni le due stazioni, una a ovest e una a est, e resta sul terreno asciutto.",
  blurb:"Atollo con laguna: la marea restringe l’anello. Due stazioni.",
  map:["LLLLaaaLLLL","LLaab2baaLL","LLab..FbaLL","LaF.....baL","Lab.ccc.MaL","ab.cLLLc.ba","a..cLLLc..a","aS.cLLLc.Sa","a..cLLLc..a","ab.cLLLc.ba","LaM.ccc.baL","Lab.....FaL","LLabF..baLL","LLaab1baaLL","LLLLaaaLLLL"],
  seed:1010,
  p:[["G",4,12],["G",6,12],["A",5,12],["W",4,11],["E",6,11]],
  e:[["G",4,2],["G",6,2],["A",5,2],["W",4,3],["E",6,3]],
  rules:{"tide":{"from":4,"every":3}},
  ai:{"mode":"stations"},
  coins:[3,3],
  rounds:20,
  seq:["sereno","pioggia","sereno","nebbia","sereno","vento:E","sereno","pioggia","sereno","vento:O","sereno","nebbia","sereno","pioggia","sereno","sereno","sereno","nebbia","sereno","sereno"]},
 lab11:{id:"lab11",
  name:"Il troll del ponte",
  desc:"Un troll sbarra l’unico ponte lungo. C’è anche un guado nel fango, ma passa un uomo alla volta.",
  tip:"Il Troll rigenera 2 vita a ogni suo turno: colpiscilo con più unità nello stesso turno, o non ce la fai. Sconfiggilo per vincere.",
  blurb:"Sconfiggi il troll che guarda il ponte lungo.",
  map:["LL..F2F..LL","L.........L","L.F.....F.L","LL.......LL","L...M.M...L","LBLLL=LLLLL","LBLLL=LLLLL","LBLLL=LLLLL","LBLLL=LLLLL","L...M.M...L","LL.......LL","L...F.F...L","L.........L","LL.......LL","LLL..1..LLL"],
  seed:1111,
  p:[["G",5,13],["A",4,13],["A",6,13],["K",5,12],["L",4,12]],
  e:[["T",5,3,{"boss":true,"name":"Il Troll del ponte","bh":0,"ba":0,"mode":"guard","anchor":[5,3],"wake":3}],["Z",3,2,{"mode":"guard","anchor":[3,2]}],["Z",7,2,{"mode":"guard","anchor":[7,2]}],["U",2,3,{"mode":"guard","anchor":[2,3]}],["U",8,3,{"mode":"guard","anchor":[8,3]}]],
  rules:{"eNoRec":true,"eNoRf":true},
  goal:{"t":"boss"},
  ai:{"mode":"guard","wake":4},
  coins:[9,0],
  rounds:22,
  maxu:8,
  seq:["sereno","sereno","vento:E","pioggia","sereno","nebbia","sereno","vento:O","sereno","pioggia","sereno","sereno","nebbia","sereno","vento:E","sereno","pioggia","sereno","sereno","sereno","sereno","sereno"],
  allow:["G","A","E","L","W","K","H","B"]},
 lab12:{id:"lab12",
  name:"Marea di goblin",
  desc:"Un’isola che si restringe a ondate di marea, e dal bosco a nord arrivano goblin e lupi.",
  tip:"Resisti fino al round 12 e tieni la base. La marea si mangia le spiagge (round 3, 5, 7): arretra verso il centro e non farti circondare.",
  blurb:"Resisti ai goblin mentre la marea si prende l’isola.",
  map:["LLLLLLLLLLL","LLLaaaaaLLL","LLabb2bbaLL","LLabF.FbaLL","LabF...FbaL","Lab.....baL","Lab.....baL","LabM.B.MbaL","Labc...cbaL","Labc...cbaL","Labc...cbaL","LLabc1cbaLL","LLabbbbbaLL","LLLaaaaaLLL","LLLLLLLLLLL"],
  seed:1212,
  p:[["G",5,10],["G",4,10],["A",6,10],["L",5,9],["H",4,9]],
  e:[],
  rules:{"eNoRec":true,"eNoRf":true,"baseFall":true,"wild":true,"tide":{"from":3,"every":2}},
  goal:{"t":"survive"},
  ai:{"mode":"hunt"},
  coins:[9,0],
  rounds:12,
  maxu:8,
  waves:[{"r":1,"u":[["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}]],"at":[[4,3],[6,3],[3,3]]},{"r":3,"u":[["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}]],"at":[[4,3],[6,3]]},{"r":5,"u":[["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["U",{"bh":1,"ba":1}]],"at":[[3,3],[7,3],[5,2]]},{"r":7,"u":[["U",{"bh":1,"ba":1}],["U",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}]],"at":[[4,3],[6,3],[7,4]]},{"r":9,"u":[["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["U",{"bh":1,"ba":1}]],"at":[[3,3],[5,2],[7,3]]}],
  seq:["sereno","pioggia","sereno","nebbia","sereno","vento:E","sereno","pioggia","sereno","vento:O","sereno","sereno"],
  allow:["G","A","E","L","W","K","H"]},
 lab13:{id:"lab13",
  name:"Il drago dell’arcipelago",
  desc:"Cinque isole unite da ponti fragili, e un drago che sputa fuoco su una striscia ogni 2 round.",
  tip:"Resisti fino al round 12 contro goblin e lupi. Il drago prepara il soffio e segna la striscia: sgombrala prima di fine turno. I ponti cedono dopo 4 passaggi, usali con cautela.",
  blurb:"Sopravvivi al drago: isole, ponti fragili e soffi di fuoco.",
  map:["L.2.LLLLLLL",".F...LLLLLL",".F...LLL..L",".....==.F..","...F.LL..F.","L....LL....","LLL=LLLL...","LLL=LLLL=LL","LLL......LL","LL...F.F.LL","LLL.....LLL","LLL=LLL=LLL","LLL=LL....L","....LL..1F.","...LLLL...."],
  seed:1313,
  p:[["G",7,13],["A",9,13],["L",8,12],["H",8,14],["E",7,14]],
  e:[],
  rules:{"eNoRec":true,"eNoRf":true,"baseFall":true,"wild":true,"crack":4},
  goal:{"t":"survive"},
  ai:{"mode":"hunt"},
  coins:[7,0],
  rounds:12,
  maxu:8,
  waves:[{"r":1,"u":[["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}]],"at":[[1,1],[3,4]]},{"r":3,"u":[["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["U",{"bh":1,"ba":1}]],"at":[[8,3],[9,4]]},{"r":5,"u":[["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["U",{"bh":1,"ba":1}]],"at":[[1,2],[3,4]]},{"r":7,"u":[["U",{"bh":1,"ba":1}],["U",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}]],"at":[[8,3],[9,4]]},{"r":9,"u":[["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}]],"at":[[1,1],[1,2]]}],
  seq:["sereno","vento:E","sereno","pioggia","sereno","vento:O","sereno","nebbia","sereno","vento:N","sereno","sereno"],
  allow:["G","A","E","L","W","K","H","B"],
  dragon:{"every":2,"len":10,"dmg":3,"from":2}},
 lab14:{id:"lab14",
  name:"La ghiacciaia",
  desc:"Un lago con due isolotti: si raggiungono solo quando il gelo lo ricopre di ghiaccio.",
  tip:"Quando il meteo dice «gelo» il lago si può attraversare. Se il ghiaccio si scioglie mentre sei sopra, vieni riportato a riva. Sulle caselle di ghiaccio della riva si scivola. Tieni le due stazioni sugli isolotti.",
  blurb:"Il lago gela e si scioglie: raggiungi gli isolotti sul ghiaccio.",
  map:["LL..F2F..LL","L.........L","L...F.F...L","LL.......LL","LL.LLLLL.LL","L..LLLLL..L","L..LSLLL..L","L..L.L.L..L","L..LLLSL..L","L..LLLLL..L","LL.LLLLL.LL","LL.......LL","L...F.F...L","L.........L","LLL..1..LLL"],
  seed:1414,
  p:[["G",4,12],["G",6,12],["A",5,12],["E",5,13],["K",4,13]],
  e:[["G",4,2],["G",6,2],["A",5,2],["E",5,1],["K",6,1]],
  rules:{},
  ai:{"mode":"stations"},
  coins:[3,3],
  rounds:24,
  sp:[[3,3,"ice"],[4,3,"ice"],[6,3,"ice"],[7,3,"ice"],[3,11,"ice"],[4,11,"ice"],[6,11,"ice"],[7,11,"ice"]],
  seq:["sereno","gelo","gelo","sereno","pioggia","gelo","gelo","sereno","nebbia","gelo","gelo","sereno","pioggia","gelo","gelo","sereno","sereno","gelo","gelo","sereno","pioggia","gelo","gelo","sereno"]},
 lab15:{id:"lab15",
  name:"Vortici gemelli",
  desc:"Quattro isolotti agli angoli con vortici che si scambiano: entri in uno ed esci dall’altro, in diagonale.",
  tip:"I vortici viola a due a due ti portano dall’altra parte della mappa: usali per sorprendere il nemico, ma attento a chi esce dal tuo. Tieni le due stazioni al centro.",
  blurb:"Vortici che teletrasportano agli angoli opposti. Due stazioni.",
  map:["LLL..2..LLL","LL.......LL","LL..F.F..LL","..=.....=..","..L.....L..","LLL.....LLL","LL..M.M..LL","LL..S.S..LL","LL.......LL","LLL.....LLL","..=.....=..","..L.....L..","LL..F.F..LL","LL.......LL","LLL..1..LLL"],
  seed:1515,
  p:[["G",4,12],["G",6,12],["A",5,12],["E",5,13],["W",4,13]],
  e:[["G",4,2],["G",6,2],["A",5,2],["E",5,1],["W",6,1]],
  rules:{},
  ai:{"mode":"stations"},
  coins:[3,3],
  rounds:22,
  sp:[[0,4,"vor",1],[10,11,"vor",1],[10,4,"vor",2],[0,11,"vor",2]],
  seq:["sereno","vento:E","sereno","pioggia","sereno","vento:O","sereno","nebbia","sereno","vento:N","sereno","pioggia","sereno","vento:S","sereno","nebbia","sereno","sereno","sereno","pioggia","sereno","sereno"]},
 lab16:{id:"lab16",
  name:"Caccia al tesoro",
  desc:"Tre forzieri nascosti su un’isola che la marea si mangia piano piano, e i goblin sono sulle tue tracce.",
  tip:"I forzieri compaiono solo quando una tua unità è a 2 caselle. Sono sempre su terra ferma, ma le spiagge si allagano (round 6 e 10): non farti sorprendere sulla sabbia.",
  blurb:"Trova 3 forzieri nascosti prima che la marea e i goblin ti fermino.",
  map:["LLLLa2aLLLL","LLLabbbaaLL","LLab.F..baL","Lab..F..baL","Lab.M..F.aL","LLab...bbaL","LLLab.M.baL","LLab.F..baL","Lab..F..baL","Lab....F.aL","LLab.M..baL","LLabF...baL","LLLab..baLL","LLLLa.1.aLL","LLLLLaaLLLL"],
  seed:1616,
  p:[["G",5,12],["G",6,12],["A",5,11],["E",4,11],["L",6,11]],
  e:[["Z",4,2,{"bh":1}],["Z",6,3],["Z",7,2],["U",5,4]],
  rules:{"eNoRec":true,"eNoRf":true,"wild":true,"tide":{"from":6,"every":4}},
  goal:{"t":"reach","all":true,"hidden":true,"cells":[[3,3],[7,6],[3,9]]},
  ai:{"mode":"hunt"},
  coins:[5,0],
  rounds:22,
  maxu:7,
  waves:[{"r":4,"u":[["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}]],"at":[[4,3],[6,2]]},{"r":8,"u":[["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["U",{"bh":1,"ba":1}]],"at":[[4,3],[7,2]]},{"r":12,"u":[["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["U",{"bh":1,"ba":1}]],"at":[[4,3],[6,2]]},{"r":16,"u":[["Z",{"bh":1,"ba":1}],["Z",{"bh":1,"ba":1}],["U",{"bh":1,"ba":1}],["U",{"bh":1,"ba":1}]],"at":[[4,3],[7,2]]}],
  seq:["sereno","nebbia","sereno","pioggia","sereno","vento:E","sereno","nebbia","sereno","vento:O","sereno","pioggia","sereno","sereno","nebbia","sereno","sereno","pioggia","sereno","sereno","sereno","sereno"],
  allow:["G","A","E","K","W","L"],
  mk:"tesoro"},
 lab17:{id:"lab17",
  name:"Notte di nebbia",
  desc:"Le guardie dormono. Raggiungi la torre senza farti vedere: una nebbia fitta ti copre, ma copre anche loro.",
  tip:"Se una tua unità arriva a 2 caselle da una guardia, scatta l’allarme e hai perso. Muoviti piano: la nebbia ti fa vedere solo a 4 caselle. I ponti cedono dopo 3 passaggi.",
  blurb:"Furtività nella nebbia: raggiungi la torre senza farti vedere.",
  map:["L.T.F2F...L","L.........L","LL..M.M..LL","LL.......LL","LLL=LLL=LLL","LLL=LLL=LLL","L.........L","L..F...F..L","L....M....L","LL.......LL","LLLL=LLLLLL","LLLL=LLLLLL","LL.......LL","L...F.F...L","LL...1...LL"],
  seed:1717,
  p:[["E",5,12],["E",6,12],["G",4,12],["A",7,12],["L",5,13]],
  e:[["G",6,3,{"spr":"sentinella","mode":"guard","anchor":[6,3]}],["A",8,1,{"spr":"spirito_nebbia","mode":"guard","anchor":[8,1]}],["G",7,7,{"spr":"sentinella","mode":"guard","anchor":[7,7]}],["L",7,9,{"spr":"sentinella","mode":"guard","anchor":[7,9]}]],
  rules:{"eNoRec":true,"eNoRf":true,"stealth":2,"fog":4,"crack":4},
  goal:{"t":"reach","cells":[[2,0]]},
  ai:{"mode":"guard","wake":1},
  coins:[3,0],
  rounds:26,
  maxu:6,
  seq:["nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia","nebbia"],
  allow:["G","A","E","K","L"]},
 lab18:{id:"lab18",
  name:"Il gigante e il vulcano",
  desc:"Un gigante di cenere veglia sulla caldera: il vulcano erutta ogni 4 round e la lava non guarda in faccia nessuno.",
  tip:"Il gigante è lentissimo ma ogni colpo subito gli toglie 1 in meno. Colpiscilo da lontano e con tanti, e stai attento al vulcano: erutta ogni 4 round e brucia le caselle intorno.",
  blurb:"Abbatti il Gigante di cenere vicino al vulcano che erutta.",
  map:["LL..F2F..LL","L.........L","L..M...M..L","L.........L","LL.......LL","L.M.....M.L","L...MVM...L","L.........L","LL..F.F..LL","L....M....L","LL.......LL","L...F.F...L","L.........L","LL.......LL","LLL..1..LLL"],
  seed:1818,
  p:[["G",5,13],["A",4,13],["A",6,13],["W",5,12],["L",4,12]],
  e:[["Q",5,3,{"boss":true,"name":"Il Gigante di cenere","bh":3,"ba":1,"mode":"guard","anchor":[5,3],"wake":3}],["Z",3,3,{"mode":"guard","anchor":[3,3]}],["Z",7,3,{"mode":"guard","anchor":[7,3]}],["A",4,1,{"mode":"guard","anchor":[4,1]}],["A",6,1,{"mode":"guard","anchor":[6,1]}]],
  rules:{"eNoRec":true,"eNoRf":true},
  goal:{"t":"boss"},
  ai:{"mode":"guard","wake":4},
  coins:[8,0],
  rounds:24,
  maxu:8,
  seq:["sereno","sereno","vento:E","sereno","pioggia","sereno","vento:O","sereno","sereno","nebbia","sereno","pioggia","sereno","vento:N","sereno","sereno","nebbia","sereno","sereno","pioggia","sereno","sereno","sereno","sereno"],
  allow:["G","A","E","K","W","L","B"],
  erupt:4},
 lab19:{id:"lab19",
  name:"Rapide dell’orso",
  desc:"Tre isole unite da passerelle sulle rapide: la corrente butta in acqua chi si ferma sul tratto sbagliato. In cima c’è il Re Orso.",
  tip:"Sulle passerelle una delle due caselle ha la corrente: non fermartici, o finisci in mare. Passa con un solo passo prima, poi attraversa. Il Re Orso diventa furioso con metà vita: finiscilo in fretta.",
  blurb:"Attraversa le rapide e abbatti il Re Orso e i suoi lupi.",
  map:["LL.F.2.F.LL","L.........L","L...M.M...L","LL.......LL","LLL=LLL=LLL","LLL=LLL=LLL","LL.......LL","LL..F.F..LL","LL.......LL","LLLL=L=LLLL","LLLL=L=LLLL","LL.......LL","L....F....L","L.........L","LL...1...LL"],
  seed:1919,
  p:[["G",5,13],["A",4,13],["A",6,13],["L",5,12],["K",4,12]],
  e:[["O",5,2,{"boss":true,"name":"Il Re Orso","bh":4,"ba":0,"mode":"guard","anchor":[5,2],"wake":3}],["U",3,3,{"spr":"cinghiale","mode":"guard","anchor":[3,3]}],["U",7,3,{"mode":"guard","anchor":[7,3]}],["U",2,1,{"mode":"guard","anchor":[2,1]}],["Z",8,1,{"mode":"guard","anchor":[8,1]}]],
  rules:{"eNoRec":true,"eNoRf":true},
  goal:{"t":"boss"},
  ai:{"mode":"guard","wake":4},
  coins:[8,0],
  rounds:24,
  maxu:8,
  sp:[[3,5,"cur","O"],[7,5,"cur","E"],[4,9,"cur","O"],[6,9,"cur","E"]],
  seq:["sereno","pioggia","sereno","nebbia","sereno","vento:N","sereno","pioggia","sereno","nebbia","sereno","vento:S","sereno","pioggia","sereno","nebbia","sereno","sereno","sereno","pioggia","sereno","sereno","sereno","sereno"],
  allow:["G","A","E","K","W","L","B"]},
 lab20:{id:"lab20",
  name:"Il Re della marea",
  desc:"Il Re delle Maree comanda l’alta marea e un canale con il ponte levatoio: l’acqua sale, il ponte si alza, e la sua guardia ti aspetta.",
  tip:"Il canale ha un ponte levatoio che si alza ogni 2 round, e le spiagge si allagano a ondate (round 5, 9, 13). Passa quando il ponte è giù, e abbatti il Re prima che l’acqua ti isoli.",
  blurb:"Boss finale: marea, ponte levatoio e il Re delle Maree.",
  map:["LLLLa2aLLLL","LLabbbbbaLL","LabF...FbaL","Lab.....baL","LLab...baLL","LL=LLLL=LLL","LLdLLLLeLLL","LL=LLLL=LLL","LLab...baLL","Lab..F..baL","Lab.....baL","LabF...FbaL","LLabbbbbaLL","LLLaa1aaLLL","LLLLLLLLLLL"],
  seed:2020,
  p:[["G",4,10],["G",6,10],["A",5,11],["L",5,10],["K",4,9]],
  e:[["K",5,3,{"boss":true,"name":"Re delle Maree","bh":8,"ba":1,"mode":"guard","anchor":[5,3],"wake":3}],["A",3,3,{"mode":"guard","anchor":[3,3]}],["A",7,3,{"mode":"guard","anchor":[7,3]}],["L",4,2,{"spr":"granchio","mode":"guard","anchor":[4,2]}],["W",6,2,{"spr":"serpente_mare","mode":"guard","anchor":[6,2]}]],
  rules:{"eNoRec":true,"eNoRf":true,"tide":{"from":5,"every":4},"draw":{"every":2}},
  goal:{"t":"boss"},
  ai:{"mode":"guard","wake":4},
  coins:[9,0],
  rounds:26,
  maxu:8,
  seq:["sereno","pioggia","sereno","nebbia","sereno","vento:E","sereno","pioggia","sereno","vento:O","sereno","nebbia","sereno","pioggia","sereno","sereno","nebbia","sereno","sereno","pioggia","sereno","sereno","sereno","sereno","sereno","sereno"],
  allow:["G","A","E","K","W","L","B"]},
 lab21:{id:"lab21",
  name:"La pedana del ponte",
  desc:"Un canale con due ponti levatoi che si abbassano solo se qualcuno sta sulla pedana azzurra. Le stazioni sono sull’isola nemica.",
  tip:"Una pedina ferma sulla pedana azzurra tiene abbassati entrambi i ponti: le altre passano. Se la pedina lascia la pedana, i ponti si alzano (se qualcuno ci è sopra restano giù finché non scende). Anche il nemico può passare finché la pedana è premuta.",
  blurb:"Tieni premuta la pedana e passa il canale.",
  map:["LL.......LL", "L....2....L", "L..S...S..L", "L...F.F...L", "LL.......LL", "LL.......LL", "LLLqLLLqLLL", "LL.......LL", "L...F.F...L", "L.........L", "L.........L", "LL.......LL", "L...F.F...L", "L.........L", "LLL..1..LLL"],
  seed:9921,
  p:[["G", 5, 13], ["A", 4, 13], ["A", 6, 13], ["K", 5, 12], ["E", 4, 12]],
  e:[["G", 3, 3], ["L", 7, 3], ["A", 5, 3], ["A", 4, 4], ["W", 6, 4]],
  rules:{"eNoRec":true,"eNoRf":true},
  goal:{"t": "stations", "hold": 3},
  ai:{"mode": "stations"},
  coins:[5, 0],
  rounds:26,
  maxu:8,
  pads:[{"at": [5, 10], "fx": "bridge", "cells": [[3, 6], [7, 6]]}],
  seq:["sereno", "sereno", "pioggia", "sereno", "vento:E", "sereno", "nebbia", "sereno", "sereno", "vento:O", "sereno", "pioggia"],
  allow:["G", "A", "E", "K", "W", "L", "H"]},
 lab22:{id:"lab22",
  name:"Il cancello di fuoco",
  desc:"Il passaggio verso la meta brucia: tre caselle di fiamme che si spengono solo mentre qualcuno preme la pedana arancione.",
  tip:"Le fiamme bruciano 3 vita a chi è sopra a fine round. Una pedina sulla pedana le spegne: le altre passano. Esploratore e Cavaliere (4 passi) possono saltare il fuoco di corsa. Se spegni le fiamme, lupi e goblin possono scendere.",
  blurb:"Spegni le fiamme dalla pedana e raggiungi la meta.",
  map:["LL...T...LL", "L.F.....F.L", "L....2....L", "LL.......LL", "LLLLL.LLLLL", "LLLLL.LLLLL", "LLLLL.LLLLL", "LL.......LL", "L...F.F...L", "L.........L", "L..F...F..L", "L.........L", "LL.......LL", "L.........L", "LLL..1..LLL"],
  seed:9922,
  p:[["G", 5, 13], ["G", 4, 12], ["A", 6, 13], ["K", 5, 12], ["E", 4, 13]],
  e:[["U", 4, 2, {"spr": "lupo_alfa", "mode": "guard", "anchor": [4, 2]}], ["U", 6, 2, {"mode": "guard", "anchor": [6, 2]}], ["Z", 3, 1, {"mode": "guard", "anchor": [3, 1]}], ["Z", 7, 1, {"mode": "guard", "anchor": [7, 1]}]],
  rules:{"eNoRec":true,"eNoRf":true},
  goal:{"t": "reach"},
  ai:{"mode": "guard", "wake": 3},
  coins:[5, 0],
  rounds:20,
  maxu:8,
  pads:[{"at": [2, 7], "fx": "fire", "inv": true, "cells": [[5, 4], [5, 5], [5, 6]]}],
  seq:["sereno", "sereno", "pioggia", "sereno", "vento:E", "sereno", "nebbia", "sereno", "sereno", "vento:O", "sereno", "pioggia"],
  allow:["G", "A", "E", "K", "W", "L", "H"]},
 lab23:{id:"lab23",
  name:"Due pedane, due ponti",
  desc:"Ogni ponte levatoio ha la sua pedana, una per lato. Il Troll del ponte sta al sicuro oltre il canale.",
  tip:"Pedana a sinistra = ponte a sinistra, pedana a destra = ponte a destra. Servono due pedine ferme sulle pedane per far passare le altre: scegli quale ponte aprire e quando.",
  blurb:"Due pedane, due ponti: chi le tiene?",
  map:["LL.......LL", "L...F.F...L", "L....2....L", "L.........L", "LL.......LL", "LLLqLLLqLLL", "LL.......LL", "L...F.F...L", "L.........L", "L.........L", "L..F...F..L", "L.........L", "LL.......LL", "L.........L", "LLL..1..LLL"],
  seed:9923,
  p:[["G", 5, 13], ["G", 4, 12], ["A", 6, 13], ["K", 5, 12], ["L", 6, 12]],
  e:[["T", 5, 3, {"boss": true, "name": "Il Troll del ponte", "bh": 0, "ba": 0, "mode": "guard", "anchor": [5, 3], "wake": 3}], ["Z", 3, 3, {"mode": "guard", "anchor": [3, 3]}], ["Z", 7, 3, {"mode": "guard", "anchor": [7, 3]}], ["U", 4, 2, {"mode": "guard", "anchor": [4, 2]}], ["U", 6, 2, {"mode": "guard", "anchor": [6, 2]}]],
  rules:{"eNoRec":true,"eNoRf":true},
  goal:{"t": "boss"},
  ai:{"mode": "guard", "wake": 4},
  coins:[7, 0],
  rounds:24,
  maxu:8,
  pads:[{"at": [1, 9], "fx": "bridge", "cells": [[3, 5]]}, {"at": [9, 9], "fx": "bridge", "cells": [[7, 5]]}],
  seq:["sereno", "sereno", "pioggia", "sereno", "vento:E", "sereno", "nebbia", "sereno", "sereno", "vento:O", "sereno", "pioggia"],
  allow:["G", "A", "E", "K", "W", "L", "H", "B"]},
 lab24:{id:"lab24",
  name:"Il mercante e le due porte",
  desc:"Scorta il Mercante fino al faro: prima un ponte che si abbassa solo con la pedana azzurra, poi un cancello di fuoco che si spegne solo con la pedana arancio.",
  tip:"Servono due pedine ferme: una sulla pedana azzurra (ponte) in basso, una sulla pedana arancio (fiamme) oltre il fuoco, vicino ai ladri. Solo Cavaliere ed Esploratore (4 passi) possono attraversare le 3 caselle di fuoco in un turno e arrivarci. Il Mercante ha 3 passi: se si ferma nelle fiamme si brucia.",
  blurb:"Pedana per il ponte, pedana per il fuoco: porta il Mercante al faro.",
  map:["LL...T...LL", "L.F.....F.L", "L....2....L", "LL.......LL", "LLLLL.LLLLL", "LLLLL.LLLLL", "LLLLL.LLLLL", "LL.......LL", "L...F.F...L", "L.........L", "LL.......LL", "LLLLLqLLLLL", "LL.......LL", "L...F.F...L", "LLL..1..LLL"],
  seed:9924,
  p:[["H", 4, 13, {"vip": true, "name": "Il Mercante", "bh": 3}], ["G", 5, 13], ["A", 3, 13], ["K", 5, 12], ["E", 6, 13]],
  e:[["E", 4, 1, {"spr": "ladro", "mode": "guard", "anchor": [4, 1], "wake": 2}], ["E", 6, 1, {"spr": "ladro", "mode": "guard", "anchor": [6, 1], "wake": 2}], ["U", 8, 1, {"mode": "guard", "anchor": [8, 1], "wake": 2}]],
  rules:{"eNoRec": true, "eNoRf": true},
  goal:{"t": "reach", "vip": true},
  ai:{"mode": "guard", "wake": 2},
  coins:[5, 0],
  rounds:22,
  maxu:8,
  pads:[{"at": [2, 13], "fx": "bridge", "cells": [[5, 11]]}, {"at": [3, 3], "fx": "fire", "inv": true, "cells": [[5, 4], [5, 5], [5, 6]]}],
  seq:["sereno", "sereno", "pioggia", "sereno", "vento:E", "sereno", "nebbia", "sereno", "sereno", "vento:O", "sereno", "pioggia", "sereno", "sereno"],
  allow:["G", "A", "E", "K", "W", "L", "H"]},
 lab25:{id:"lab25",
  name:"Il ponte dei lupi",
  desc:"Il Lupo Alfa e il suo branco stanno oltre il canale. I ponti si abbassano solo se due pedane sono premute insieme: la tua e quella del guardiano.",
  tip:"Una pedina sulla tua pedana non basta: il guardiano sull’altra riva sale sulla sua pedana solo quando qualcuno si avvicina ai ponti. Quando si abbassano, passate voi, ma anche i lupi. Chi sta sulla pedana rimane fermo: scegli un tank.",
  blurb:"Due pedane per i ponti: attacca il Lupo Alfa quando si aprono.",
  map:["LL.......LL", "L...F.F...L", "L....2....L", "L.........L", "LL.......LL", "LLLqLLLqLLL", "LL.......LL", "L...F.F...L", "L.........L", "L.........L", "L..F...F..L", "L.........L", "LL.......LL", "L.........L", "LLL..1..LLL"],
  seed:9925,
  p:[["G", 5, 13], ["G", 4, 12], ["A", 6, 13], ["K", 5, 12], ["W", 3, 13]],
  e:[["U", 5, 3, {"boss": true, "name": "Il Lupo Alfa", "spr": "lupo_alfa", "bh": 6, "ba": 1, "mode": "guard", "anchor": [5, 3], "wake": 3}], ["G", 4, 2, {"spr": "sentinella", "pad": 1, "padWhen": "near", "anchor": [4, 2], "mode": "guard"}], ["U", 3, 3, {"mode": "guard", "anchor": [3, 3], "wake": 3}], ["U", 7, 3, {"mode": "guard", "anchor": [7, 3], "wake": 3}], ["Z", 2, 2, {"mode": "guard", "anchor": [2, 2]}]],
  rules:{"eNoRec": true, "eNoRf": true},
  goal:{"t": "boss"},
  ai:{"mode": "guard", "wake": 4},
  coins:[7, 0],
  rounds:24,
  maxu:8,
  pads:[{"at": [5, 9], "fx": "bridge", "cells": [[3, 5], [7, 5]]}, {"at": [5, 1], "fx": "bridge", "cells": [[3, 5], [7, 5]]}],
  seq:["sereno", "sereno", "pioggia", "sereno", "vento:E", "sereno", "nebbia", "sereno", "sereno", "vento:O", "sereno", "pioggia", "sereno", "sereno"],
  allow:["G", "A", "E", "K", "W", "L", "H", "B"]},
 lab26:{id:"lab26",
  name:"Il duello delle pedane",
  desc:"Un’isola con due stazioni, due canali, due pedane: una tua, una del nemico. Chi tiene la sua pedana apre il suo ponte.",
  tip:"I ponti in basso si abbassano solo se tieni la tua pedana azzurra; quelli in alto li tiene abbassati il Guardiano nemico sulla sua. Se lo elimini, i ponti nemici si alzano. Tieni entrambe le stazioni per 3 round.",
  blurb:"Duello di pedane: apri il tuo ponte, chiudi quello nemico.",
  map:["LLL.....LLL", "L....2....L", "L...F.F...L", "L.........L", "LLLqLLLqLLL", "LL.......LL", "L...F.F...L", "L..S...S..L", "L...F.F...L", "LL.......LL", "LLLqLLLqLLL", "L.........L", "L...F.F...L", "L....1....L", "LLL.....LLL"],
  seed:9926,
  p:[["G", 5, 12], ["A", 4, 13], ["A", 6, 13], ["K", 3, 12], ["E", 7, 12]],
  e:[["L", 8, 2, {"spr": "sentinella", "pad": 1, "padWhen": "always", "anchor": [8, 2], "mode": "guard"}], ["G", 5, 2], ["A", 4, 1], ["A", 6, 1], ["K", 3, 2], ["E", 7, 2, {"spr": "ladro"}], ["G", 4, 3], ["A", 6, 3]],
  rules:{"eNoRec": true, "eNoRf": true},
  goal:{"t": "stations", "hold": 3},
  ai:{"mode": "stations"},
  coins:[5, 0],
  rounds:28,
  maxu:8,
  pads:[{"at": [2, 12], "fx": "bridge", "cells": [[3, 10], [7, 10]]}, {"at": [8, 2], "fx": "bridge", "cells": [[3, 4], [7, 4]]}],
  seq:["sereno", "sereno", "pioggia", "sereno", "vento:E", "sereno", "nebbia", "sereno", "sereno", "vento:O", "sereno", "pioggia", "sereno", "sereno"],
  allow:["G", "A", "E", "K", "W", "L", "H"]},
 lab27:{id:"lab27",
  name:"Il cancello a due chiavi",
  desc:"Il Re Orso aspetta oltre un unico ponte levatoio. Si abbassa solo se due pedane lontane sono premute insieme.",
  tip:"Le due pedane sono ai lati opposti: servono due pedine ferme, una per lato, e il resto del gruppo deve passare in fretta. I cinghiali caricano appena il ponte si abbassa. Se una pedina lascia la pedana, il ponte si alza (se sei sopra, resta giù finché non scendi).",
  blurb:"Due chiavi, un cancello: tieni entrambe le pedane e abbatti il Re Orso.",
  map:["LLL.....LLL", "LL..F.F..LL", "L....2....L", "L.........L", "LL.......LL", "LLLLLqLLLLL", "LL.......LL", "L...F.F...L", "L.........L", "L.........L", "L..F...F..L", "L.........L", "LL.......LL", "L.........L", "LLL..1..LLL"],
  seed:9927,
  p:[["G", 5, 13], ["G", 4, 12], ["A", 6, 13], ["K", 5, 12], ["L", 6, 12]],
  e:[["O", 5, 2, {"boss": true, "name": "Il Re Orso", "bh": 3, "ba": 0, "mode": "guard", "anchor": [5, 2], "wake": 3}], ["U", 4, 3, {"spr": "cinghiale", "mode": "guard", "anchor": [4, 3], "wake": 3}], ["U", 6, 3, {"spr": "cinghiale", "mode": "guard", "anchor": [6, 3], "wake": 3}], ["Z", 3, 2, {"mode": "guard", "anchor": [3, 2]}]],
  rules:{"eNoRec": true, "eNoRf": true},
  goal:{"t": "boss"},
  ai:{"mode": "guard", "wake": 4},
  coins:[9, 0],
  rounds:24,
  maxu:8,
  pads:[{"at": [1, 9], "fx": "bridge", "cells": [[5, 5]]}, {"at": [9, 9], "fx": "bridge", "cells": [[5, 5]]}],
  seq:["sereno", "sereno", "pioggia", "sereno", "vento:E", "sereno", "nebbia", "sereno", "sereno", "vento:O", "sereno", "pioggia", "sereno", "sereno"],
  allow:["G", "A", "E", "K", "W", "L", "H", "B"]},
 lab28:{id:"lab28",
  name:"Il faro e le due fiamme",
  desc:"Porta il Pescatore al faro attraverso due cancelli di fuoco, uno dopo l’altro. Ogni cancello si spegne solo mentre una pedina preme la sua pedana.",
  tip:"La pedana azzurra spegne il primo cancello, quella arancio il secondo, ma è sull’isola oltre il primo: quindi una pedina resta ferma sulla prima, un’altra sulla seconda. Il Pescatore ha 3 passi e non attraversa 3 caselle di fuoco in un turno. Lupi e goblin scendono appena le fiamme si spengono.",
  blurb:"Due cancelli di fuoco, due pedane: porta il Pescatore al faro.",
  map:["LL...T...LL", "L.F.....F.L", "LL...2...LL", "LLLLL.LLLLL", "LLLLL.LLLLL", "LLLLL.LLLLL", "LL.......LL", "L...F.F...L", "LLLLL.LLLLL", "LLLLL.LLLLL", "LLLLL.LLLLL", "L.........L", "L...F.F...L", "L.........L", "LLL..1..LLL"],
  seed:9928,
  p:[["H", 4, 13, {"vip": true, "name": "Il Pescatore", "bh": 3}], ["G", 5, 13], ["A", 6, 13], ["K", 5, 12], ["E", 3, 12]],
  e:[["U", 4, 1, {"mode": "guard", "anchor": [4, 1], "wake": 3}], ["U", 6, 1, {"mode": "guard", "anchor": [6, 1], "wake": 3}], ["Z", 3, 2, {"mode": "guard", "anchor": [3, 2], "wake": 3}], ["Z", 7, 2, {"mode": "guard", "anchor": [7, 2], "wake": 3}], ["U", 4, 6, {"spr": "cinghiale", "mode": "guard", "anchor": [4, 6], "wake": 3}]],
  rules:{"eNoRec": true, "eNoRf": true, "wild": true},
  goal:{"t": "reach", "vip": true},
  ai:{"mode": "guard", "wake": 3},
  coins:[6, 0],
  rounds:24,
  maxu:8,
  pads:[{"at": [2, 12], "fx": "fire", "inv": true, "cells": [[5, 8], [5, 9], [5, 10]]}, {"at": [3, 6], "fx": "fire", "inv": true, "cells": [[5, 3], [5, 4], [5, 5]]}],
  seq:["sereno", "sereno", "pioggia", "sereno", "vento:E", "sereno", "nebbia", "sereno", "sereno", "vento:O", "sereno", "pioggia", "sereno", "sereno"],
  allow:["G", "A", "E", "K", "W", "L", "H"]},
 lab29:{id:"lab29",
  name:"La nebbia dei ponti incrociati",
  desc:"Nella nebbia, due cristalli oltre il canale. I due ponti sono collegati in croce: quello di sinistra si abbassa con la pedana di destra, e viceversa.",
  tip:"Guarda i colori sulle pedane e sui ponti: la pedana azzurra apre il ponte azzurro, quella arancio il ponte arancio, anche se sono dalla parte opposta. Nella nebbia non vedi le sentinelle e lo Spirito finché non ti avvicini. Porta i due cristalli alla base.",
  blurb:"Ponti incrociati nella nebbia: porta i due cristalli alla base.",
  map:["LL.......LL", "L...F.F...L", "L.T..2..T.L", "L.........L", "LL.......LL", "LLqLLLLLqLL", "LL.......LL", "L...F.F...L", "L.........L", "L.........L", "L..F...F..L", "L.........L", "LL.......LL", "L.........L", "LLL..1..LLL"],
  seed:9929,
  p:[["G", 5, 13], ["A", 4, 13], ["A", 6, 13], ["K", 5, 12], ["E", 4, 12]],
  e:[["G", 4, 3, {"spr": "sentinella", "mode": "guard", "anchor": [4, 3], "wake": 2}], ["G", 6, 3, {"spr": "sentinella", "mode": "guard", "anchor": [6, 3], "wake": 2}], ["W", 5, 3, {"spr": "spirito_nebbia", "mode": "guard", "anchor": [5, 3], "wake": 2}], ["E", 3, 1, {"spr": "ladro", "mode": "guard", "anchor": [3, 1], "wake": 2}]],
  rules:{"eNoRec": true, "eNoRf": true, "fog": 4},
  goal:{"t": "carry", "n": 2},
  ai:{"mode": "guard", "wake": 3},
  coins:[5, 0],
  rounds:34,
  maxu:8,
  pads:[{"at": [9, 9], "fx": "bridge", "cells": [[2, 5]]}, {"at": [1, 9], "fx": "bridge", "cells": [[8, 5]]}],
  seq:["nebbia", "nebbia", "sereno", "nebbia", "pioggia", "nebbia", "sereno", "nebbia"],
  allow:["G", "A", "E", "K", "W", "L", "H"]},
 lab30:{id:"lab30",
  name:"La carovana del mercante",
  desc:"Il Mercante non lo muovi tu: ti segue da solo, un passo dietro la tua pedina più avanzata. Apri la strada fino al faro: un cancello di fuoco e un ponte, ognuno con la sua pedana.",
  tip:"Il Mercante resta sempre vicino a te ma non si lancia tra i nemici: fai tu piazza pulita davanti. Una pedina deve restare sulla pedana arancio (spegne le fiamme) finché lui passa; la pedana azzurra, sull’isola oltre le fiamme, abbassa il ponte.",
  blurb:"Il Mercante ti segue da solo: apri la strada fino al faro.",
  map:["LL...T...LL", "L.F.....F.L", "L....2....L", "LL.......LL", "LLLLLqLLLLL", "LL.......LL", "L...F.F...L", "L.........L", "LL.......LL", "LLLLL.LLLLL", "LLLLL.LLLLL", "LLLLL.LLLLL", "L.........L", "L...F.F...L", "LLL..1..LLL"],
  seed:9930,
  p:[["H", 4, 13, {"vip": true, "follow": true, "name": "Il Mercante", "bh": 3}], ["G", 5, 13], ["A", 6, 13], ["K", 5, 12], ["E", 3, 12]],
  e:[["U", 3, 7, {"mode": "guard", "anchor": [3, 7], "wake": 3}], ["U", 7, 7, {"mode": "guard", "anchor": [7, 7], "wake": 3}], ["Z", 4, 2, {"mode": "guard", "anchor": [4, 2], "wake": 3}], ["Z", 6, 2, {"mode": "guard", "anchor": [6, 2], "wake": 3}], ["E", 5, 1, {"spr": "ladro", "mode": "guard", "anchor": [5, 1], "wake": 3}]],
  rules:{"eNoRec": true, "eNoRf": true},
  goal:{"t": "reach", "vip": true},
  ai:{"mode": "guard", "wake": 3},
  coins:[5, 0],
  rounds:26,
  maxu:8,
  pads:[{"at": [2, 12], "fx": "fire", "inv": true, "cells": [[5, 9], [5, 10], [5, 11]]}, {"at": [9, 7], "fx": "bridge", "cells": [[5, 4]]}],
  seq:["sereno", "sereno", "pioggia", "sereno", "vento:E", "sereno", "nebbia", "sereno", "sereno", "vento:O", "sereno", "pioggia", "sereno", "sereno"],
  allow:["G", "A", "E", "K", "W", "L", "H"]}
});
function labDef(id){
  const L=LABS[id||'lab']||LABS.lab;
  const d={id:L.id,world:0,n:0,name:L.name,desc:L.desc,tip:L.tip,map:L.map,seed:L.seed,p:L.p,e:L.e,
    coins:L.coins||[3,3],rounds:L.rounds||18,maxu:L.maxu||6,goal:L.goal||{t:'stations',hold:3},rules:Object.assign({sea:1},L.rules||{}),sp:L.sp||null,ai:L.ai||{mode:'stations'},lvl:'normale',
    weather:{seq:L.seq,pool:['sereno','pioggia','nebbia','vento']},allow:L.allow||['G','A','E','K','W','L'],diff:1};
  for(const k of ['waves','events','flood','dragon','erupt','mk','stars','pads'])if(L[k]!==undefined)d[k]=L[k];
  return d;
}
let labCur='lab';
function startLab(id){labCur=id||'lab';root.hidden=true;bsSeeSp(LABS[labCur]||{});IAV.startLevel(labDef(labCur),{upg:upgMap(1),allow:null})}
function renderLab(b){
  const c=el('div','cmP');
  c.innerHTML='<h3>Laboratorio</h3><p>Campi di prova con regole nuove. Niente premi: serve a capire se il gioco diventa più bello.</p>';
  for(const id in LABS){
    const L=LABS[id],r=el('div','arBoost');r.style.marginTop='9px';
    r.innerHTML='<div class="tx"><b></b><span></span></div>';r.querySelector('b').textContent=L.name;r.querySelector('span').textContent=L.blurb;
    const bt=el('button','cmBtn','Gioca');bt.type='button';bt.style.minWidth='84px';bt.onclick=()=>startLab(id);r.appendChild(bt);
    c.appendChild(r);
  }
  b.appendChild(c);
}
function finishLab(g,win,box){
  const ok=win===true||g.over===0;
  box.innerHTML=(ok?`<div class="ceStars">${star(true).replace('<svg','<svg class="pop"')}</div><div class="ceNote"><b>${LABS[labCur].name}</b> superato!</div>`:'<div class="ceNote">Non è andata: riprova, il campo è sempre lo stesso.</div>')
    +'<div class="ceNote">Campo di prova: nessun premio. Dimmi cosa ne pensi.</div><div class="ceBtns"></div>';
  const bs=box.querySelector('.ceBtns'),add=(x,alt,fn)=>{const q=el('button','cmBtn'+(alt?' alt':''),x);q.type='button';q.onclick=fn;bs.appendChild(q)};
  add(ok?'Rigioca':'Riprova',false,()=>{$('ovEnd').hidden=true;startLab(labCur)});
  add('Torna alle sfide',true,()=>{$('ovEnd').hidden=true;openCamp('daily')});
}
/* ---- Sfida con codice (v0.16.9): stesso codice = stesso campo e stessa missione, per sfidare un amico ---- */
function ccState(){if(!S.cc)S.cc={last:'',best:{},done:{}};return S.cc}
const ccSeed=c=>(parseInt(String(c).toUpperCase().replace(/[^0-9A-Z]/g,'').slice(0,6)||'0',36)%700000000)+1000;
const ccClean=c=>String(c||'').toUpperCase().replace(/[^0-9A-Z]/g,'').slice(0,6);
const ccRand=()=>{let c='';const A='ABCDEFGHJKLMNPQRSTUVWXYZ23456789';for(let i=0;i<5;i++)c+=A[Math.floor(Math.random()*A.length)];return c};
function ccDef(code){const sd=ccSeed(code),m=['elim','stations','tesoro','silenzio','ostaggio'][sd%5];return freeDef('sorpresa',new Set(),{id:'cc',name:'Sfida '+code,seed:sd,rnd:srng(sd),miss:m})}
function startCC(code){code=ccClean(code);if(code.length<3){note('Scrivi un codice di almeno 3 caratteri',1800);return}const t=ccState();t.last=code;save();root.hidden=true;IAV.startLevel(Object.assign(ccDef(code),{cc:code}),{upg:upgMap(1),allow:null})}
function renderCC(b){
  const t=ccState(),c=el('div','cmP');
  c.innerHTML=`<h3>Sfida con codice</h3><p>Ogni codice è un campo con una missione, uguale per tutti. Scegline uno, gioca e manda lo stesso codice a un amico: vince chi fa più punti.</p>`;
  const row=el('div','');row.style.cssText='display:flex;gap:8px;margin-top:10px';
  const inp=el('input','');inp.type='text';inp.maxLength=6;inp.placeholder='CODICE';inp.value=t.last||'';inp.setAttribute('autocapitalize','characters');inp.style.cssText='flex:1;min-width:0;height:44px;border-radius:12px;border:2px solid #ffd24a;background:#0e2638;color:#fff;font:800 20px system-ui,sans-serif;text-align:center;letter-spacing:.14em;text-transform:uppercase';
  inp.oninput=()=>{inp.value=ccClean(inp.value)};
  const go=el('button','cmBtn','Gioca');go.type='button';go.style.minWidth='90px';go.onclick=()=>startCC(inp.value);
  row.appendChild(inp);row.appendChild(go);c.appendChild(row);
  const rn=el('button','cmBtn alt','Codice a caso');rn.type='button';rn.style.cssText='width:100%;margin-top:8px';rn.onclick=()=>{inp.value=ccRand()};c.appendChild(rn);
  const best=t.best||{},ks=Object.keys(best).slice(-3).reverse();
  if(ks.length)c.appendChild(el('p','',`<span style="display:block;margin-top:8px">I tuoi migliori: ${ks.map(k=>`<b>${k}</b> ${best[k]} punti`).join(' · ')}</span>`));
  b.appendChild(c);
}
function finishCC(g,win,box){
  const t=ccState(),code=ccClean(g.camp.name.replace('Sfida ','')),sx=g.st||{};
  S.stats.plays++;dmAdd('plays',1);S.stats.kills+=sx.kills||0;dmAdd('kills',sx.kills||0);S.stats.lost+=sx.lost||0;
  const score=win?Math.max(50,400-g.round*10-(sx.lost||0)*20+(sx.kills||0)*5):Math.min(40,(sx.kills||0)*5);
  const rec=score>(t.best[code]||0);if(rec){t.best[code]=score;const ks=Object.keys(t.best);if(ks.length>12)delete t.best[ks[0]]}
  let perle=0;if(win&&!t.done[code]){t.done[code]=1;perle=15;S.perle+=perle}
  save();
  let h=`<h3 style="text-align:center;margin:10px 0">${win?'Sfida superata!':'Sfida non riuscita'}</h3><div class="ceNote">Codice <b>${code}</b> · <b>${score} punti</b>${rec&&win?' · nuovo record!':''}</div><div class="ceNote">Round: ${g.round} · nemici sconfitti: ${sx.kills||0} · unità perse: ${sx.lost||0}</div>`;
  if(perle)h+=`<div class="ceRew">${pearl}+${perle}</div>`;
  h+='<div class="ceBtns"></div>';box.innerHTML=h;
  const bs=box.querySelector('.ceBtns'),add=(x,alt,fn)=>{const b=el('button','cmBtn'+(alt?' alt':''),x);b.type='button';b.onclick=()=>adGate(fn);bs.appendChild(b)};
  add(win?'Rigioca':'Riprova',!win&&false,()=>{$('ovEnd').hidden=true;startCC(code)});
  if(IAV.share)add('Sfida un amico',true,()=>IAV.share('Ti sfido su Isole al Vento! Apri Sfida › Sfida con codice, scrivi «'+code+'» e prova a battere i miei '+score+' punti.'));
  add('Torna alle sfide',true,()=>{$('ovEnd').hidden=true;openCamp('daily')});
  renderAll();
}
/* ---- Sopravvivenza infinita (v0.16.6): ondate senza fine, punteggio e record ---- */
function infState(){if(!S.inf)S.inf={best:0,bestR:0,day:'',n:0,plays:0};return S.inf}
function infDef(){return freeDef('inf',new Set(),{id:'inf',name:'Sopravvivenza infinita'})}
function startInf(){root.hidden=true;IAV.startLevel(infDef(),{upg:upgMap(1),allow:null})}
function renderInf(b){
  const t=infState(),c=el('div','cmP');
  c.innerHTML=`<h3>Sopravvivenza infinita</h3><p>Un campo, la tua squadra e ondate di nemici sempre più forti, senza una fine. Ogni 4 round trovi una reliquia da scegliere tra tre. Tieni la base il più a lungo possibile: ogni round e ogni nemico sconfitto fa punti.</p><p style="margin-top:6px">Record: <b>${t.best||0} punti</b> · round più lontano: <b>${t.bestR||0}</b></p>`;
  const bt=el('button','cmBtn','Inizia a resistere');bt.type='button';bt.style.cssText='width:100%;margin-top:8px';bt.onclick=startInf;c.appendChild(bt);
  b.appendChild(c);
}
/* ---- Reliquie della Sopravvivenza infinita: ogni 4 round se ne sceglie una tra tre ---- */
const RELICS={hp:['Elmo del Capitano','+1 vita a tutte le tue unità, anche a quelle che recluterai'],atk:['Spada affilata','+1 attacco a tutte le tue unità'],mv:['Stivali di vento','+1 passo a tutte le tue unità'],gold:['Borsa piena','+6 monete subito'],heal:['Cuore antico','Cura del tutto le tue unità']};
IAV.onRelic=g=>{
  if(document.getElementById('relicBox'))return;
  const ks=Object.keys(RELICS).sort(()=>Math.random()-.5).slice(0,3);
  const o=el('div');o.id='relicBox';
  o.innerHTML='<div class="cmP rlCard"><h3>Reliquia antica!</h3><p>Round '+g.round+': scegline una, resta con te fino alla fine della partita.</p></div>';
  const card=o.firstChild;
  ks.forEach(k=>{const b=el('button','cmBtn','');b.type='button';b.innerHTML='<b>'+RELICS[k][0]+'</b><br><span style="font-weight:500;font-size:13px">'+RELICS[k][1]+'</span>';
    b.onclick=()=>{o.remove();try{IAV.relicApply(k)}catch(e){console.error(e)}};card.appendChild(b)});
  document.body.appendChild(o);
};
function finishInf(g,win,box){
  const t=infState(),sx=g.st||{},rd=Math.max(1,g.round),kills=sx.kills||0;
  S.stats.plays++;dmAdd('plays',1);S.stats.kills+=kills;dmAdd('kills',kills);S.stats.lost+=sx.lost||0;
  const score=(rd-1)*10+kills*3,newRec=score>(t.best||0);if(newRec)t.best=score;if(rd>(t.bestR||0))t.bestR=rd;t.plays=(t.plays||0)+1;
  const day=new Date().toISOString().slice(0,10);if(t.day!==day){t.day=day;t.n=0}
  let perle=0;if(t.n<3){t.n++;perle=Math.min(60,Math.floor(rd*1.2))+(newRec&&t.plays>1?15:0);S.perle+=perle}
  save();
  let h=`<h3 style="text-align:center;margin:10px 0">${score} punti</h3><div class="ceNote">Round raggiunto: <b>${rd}</b> · Nemici sconfitti: <b>${kills}</b></div>`;
  if(newRec)h+=`<div class="ceNote"><b>Nuovo record!</b></div>`;else h+=`<div class="ceNote">Record: ${t.best} punti.</div>`;
  if(perle)h+=`<div class="ceRew">${pearl}+${perle}</div>`;else h+=`<div class="ceNote">Oggi hai già incassato le perle di 3 partite: puoi giocare comunque per il record.</div>`;
  h+='<div class="ceBtns"></div>';box.innerHTML=h;
  const bs=box.querySelector('.ceBtns'),add=(x,alt,fn)=>{const b=el('button','cmBtn'+(alt?' alt':''),x);b.type='button';b.onclick=()=>adGate(fn);bs.appendChild(b)};
  add('Riprova',false,()=>{$('ovEnd').hidden=true;startInf()});
  if(IAV.share)add('Condividi il punteggio',true,()=>IAV.share('Ho fatto '+score+' punti nella Sopravvivenza infinita di Isole al Vento (round '+rd+')! Riesci a battermi?'));
  add('Torna alle sfide',true,()=>{$('ovEnd').hidden=true;openCamp('daily')});
  renderAll();
}
/* ---- Torre delle Prove: 10 piani di fila, l'esercito si porta dietro le ferite ---- */
const TW_MISS=['elim','stations','tesoro','silenzio','ostaggio','elim','stations','tesoro','silenzio','surv'];
function towerState(){if(!S.tower)S.tower={best:0,run:null};return S.tower}
function towerDef(run){
  const f=run.floor,r=srng(run.seed*31+f),nm=f>=10?3:f>=7?2:f>=4?1:0,mods=MODK.slice().sort(()=>r()-.5).slice(0,nm),m=TW_MISS[f-1];
  return freeDef(m==='surv'?'surv':'sorpresa',new Set(mods),{seed:run.seed+f*97,rnd:srng(run.seed*13+f),miss:m==='surv'?undefined:m,army:run.army,bh:f>>1,fl:f,id:'tower',name:'Piano '+f+' di 10'});
}
function startTower(){const t=towerState();root.hidden=true;IAV.startLevel(towerDef(t.run),{upg:upgMap(1),allow:null})}
function newRun(){const t=towerState();t.run={floor:1,seed:(Math.random()*1e6|0)+10,army:[['G',10],['G',10],['A',6],['E',6],['L',9]]};save();startTower()}
function renderTower(b){
  const t=towerState(),c=el('div','cmP');
  c.innerHTML=`<h3>Torre delle Prove</h3><p>Dieci piani di fila, uno più duro dell'altro. I tuoi soldati restano feriti da un piano all'altro (recuperano solo 3 vita) e quelli caduti non tornano. Se la squadra cade, la scalata finisce. Record: <b>piano ${t.best||0}</b>.</p>`;
  const go=(txt,alt,fn)=>{const bt=el('button','cmBtn'+(alt?' alt':''),txt);bt.type='button';bt.style.cssText='width:100%;margin-top:8px';bt.onclick=fn;c.appendChild(bt)};
  if(t.run){go('Continua dal piano '+t.run.floor+' · '+t.run.army.length+' soldati',false,startTower);go('Abbandona e ricomincia',true,newRun)}
  else go('Inizia la scalata',false,newRun);
  b.appendChild(c);
}
function finishTower(g,win,box){
  const t=towerState(),run=t.run,f=run?run.floor:(g.camp.fl||1);let h='',perle=0;
  S.stats.plays++;dmAdd('plays',1);const sx=g.st||{};S.stats.kills+=sx.kills||0;dmAdd('kills',sx.kills||0);S.stats.lost+=sx.lost||0;
  let next=false,done=false;
  if(win&&run){
    const prev=t.best;t.best=Math.max(t.best,f);if(f>prev)perle=f===10?150:10+f*2;
    if(f>=10){done=true;t.run=null;S.stats.tower=(S.stats.tower||0)+1}
    else{const army=g.units.filter(u=>u.o===0&&!u.capt&&!u.vip&&!u.pet).slice(0,8).map(u=>[u.t,Math.min(IAV.mhp(u),u.hp+3)]);run.floor=f+1;run.army=army;next=true}
  }else if(run){t.run=null}
  S.perle+=perle;save();
  h+=win?`<div class="ceStars">${star(true).replace('<svg','<svg class="pop"')}</div>`:'';
  h+=done?'<div class="ceNote">Hai conquistato la Torre delle Prove!</div>':next?`<div class="ceNote">Piano ${f} superato. Ti restano ${run.army.length} soldati.</div>`:`<div class="ceNote">La scalata finisce al piano ${f}. Record: piano ${t.best}.</div>`;
  if(perle)h+=`<div class="ceRew">${pearl}+${perle}</div>`;
  h+='<div class="ceBtns"></div>';box.innerHTML=h;
  const bs=box.querySelector('.ceBtns'),add=(tx,alt,fn)=>{const b=el('button','cmBtn'+(alt?' alt':''),tx);b.type='button';b.onclick=()=>adGate(fn);bs.appendChild(b)};
  if(next)add('Piano '+(f+1),false,()=>{$('ovEnd').hidden=true;startTower()});
  else add('Nuova scalata',false,()=>{$('ovEnd').hidden=true;newRun()});
  add('Torna alle sfide',true,()=>{$('ovEnd').hidden=true;openCamp('daily')});
  renderAll();
}

function dailyReward(n){const i=((n-1)%7)+1;return {perle:[15,20,25,30,35,40,60][i-1],boost:i===7}}
function startDaily(){root.hidden=true;IAV.startLevel(dailyDef(todayStr()),{upg:upgMap(1),allow:null})}

/* ------------------------------------------------ aiuti durante il livello */
IAV.onAid=()=>{
  const g=IAV.g;if(!g||!g.camp)return;
  const used=g.bu||{};
  const card=el('div','card menu');card.innerHTML='<h2>Aiuti</h2><div class="sc"><p>Ognuno si può usare una volta per livello. Con le stelle conta come «aiuto usato».</p></div>';const sc=card.querySelector('.sc');
  const list=el('div');list.style.cssText='display:flex;flex-direction:column;gap:8px';
  for(const k of Object.keys(BOOST)){
    const r=el('div','cmP arBoost');r.style.margin='0';
    r.innerHTML=(BOOST[k].img?`<img src="${BOOST[k].img}" alt="">`:`<img src="${IAV.unitImg('G')}" alt="">`)+`<div class="tx"><b>${BOOST[k].n}</b><span>${BOOST[k].d}</span></div>`;
    const bt=el('button','cmBtn',used[k]?'Usato':'Usa ×'+S.boost[k]);bt.type='button';bt.style.cssText='flex:none;min-width:84px';bt.disabled=!!used[k]||S.boost[k]<1;
    bt.onclick=()=>{const res=IAV.useBoost(k);if(res.ok&&res.pending){aid.hidden=true}else if(res.ok){S.boost[k]--;S.stats.aids++;save();aid.hidden=true;renderAll()}else note(res.msg,1700)};
    r.appendChild(bt);list.appendChild(r);
  }
  sc.appendChild(list);
  if(ADS.on()){const v=el('button','cmBtn alt','▶ Guarda un video: +1 aiuto');v.type='button';v.onclick=()=>ADS.rewarded('aiuto in regalo',ok=>{if(!ok)return;const k=['sereno','cura','rinforzo'][Math.floor(Math.random()*3)];S.boost[k]++;save();note('Hai ricevuto: '+BOOST[k].n,1600);aid.hidden=true;IAV.onAid()});sc.appendChild(v)}
  const x=el('button','cmBtn alt','Chiudi');x.type='button';x.onclick=()=>{aid.hidden=true};sc.appendChild(x);
  aid.innerHTML='';aid.appendChild(card);aid.hidden=false;
};

/* ------------------------------------------------ fine livello: stelle, ricompense, prossimi passi */
function evalStars(l,g,win){
  if(!win)return {s:0,ok:[]};
  const st=g.st||{lost:0,kills:0,erupt:0,burn:0},ok=[];
  for(const c of l.stars||[]){
    let r=false;
    if(c.t==='rounds')r=g.round<=c.v;else if(c.t==='lost')r=st.lost<=c.v;else if(c.t==='kills')r=st.kills>=c.v;
    else if(c.t==='norec')r=!(st.rec>0);else if(c.t==='erupt')r=!!g.erupted;else if(c.t==='vipclean')r=!st.vipHit&&!(st.lost>0);else if(c.t==='together')r=!!st.held;else if(c.t==='nothaw')r=!(st.thawed>0);else if(c.t==='noaid')r=!g.boostN;else if(c.t==='vipsafe')r=!st.vipHit;else if(c.t==='units')r=g.units.filter(u=>u.o===0).length>=c.v;
    ok.push(r);
  }
  return {s:1+ok.filter(Boolean).length,ok};
}
IAV.onFinish=(g,o)=>{
  const box=$('campEnd'),win=o===0,id=g.camp.id;
  if(id==='daily')return finishDaily(g,win,box);
  if(id==='week')return finishWeek(g,win,box);
  if(id==='tower')return finishTower(g,win,box);
  if(id==='inf')return finishInf(g,win,box);
  if(id==='cc')return finishCC(g,win,box);
  if(/^sec\d$/.test(id))return finishSec(g,win,box);
  if(/^lab\d*$/.test(id))return finishLab(g,win,box);
  const l=byId[id];if(!l)return;
  pendCards=[];
  const dd=g.camp.diff===undefined?1:g.camp.diff;
  const st=g.st||{lost:0,kills:0,erupt:0,burn:0},ev=evalStars(l,g,win),prev=S.lv[id]||{s:0,done:0};
  S.stats.plays++;dmAdd('plays',1);S.stats.kills+=st.kills||0;dmAdd('kills',st.kills||0);S.stats.lost+=st.lost||0;S.stats.erupt+=st.erupt||0;
  let perle=0,first=false,unlockedU=[],note=[],drop=null,chk=null;
  {const before={};for(const t of Object.keys(st.kt||{}))before[t]=rankOf(t);S.xp=S.xp||{};for(const [t,n] of Object.entries(st.kt||{}))S.xp[t]=(S.xp[t]||0)+n;for(const t of Object.keys(st.kt||{}))if(rankOf(t)>before[t]){const q=RKB[rankOf(t)]||{};note.push(`<b>${UT[t].n}</b> sale a Grado ${RKN[rankOf(t)]}${q.hp?': +1 vita per sempre':q.atk?': +1 attacco per sempre':'!'}`)}}
  if(win){const al=g.units.filter(u=>u.o===0&&u.pet).map(u=>u.t);S.pets=al.slice(0,2);
    first=!prev.done;const newS=Math.max(0,ev.s-prev.s);
    perle=newS*10+(first?20+((l.reward&&l.reward.bonus)||0):0)+((!first&&!newS)?3:0);
    perle=Math.max(1,Math.round(perle*DF.mult[dd]));
    S.lv[id]={s:Math.max(prev.s,ev.s),done:1,d:Math.max(prev.done?(prev.d===undefined?1:prev.d):0,dd),bestR:Math.min(prev.bestR||99,g.round),plays:(prev.plays||0)+1};
    S.stats.wins++;dmAdd('wins',1);if(!(st.lost>0)){S.stats.perfect++;dmAdd('perfect',1)}if(l.goal.t==='boss'&&first)S.stats.boss++;if(g.round<=6)S.stats.fast++;
    const wt=(g.wx[Math.min(g.round,g.wx.length)-1]||{}).t;if(wt)S.stats.wx[wt]=(S.stats.wx[wt]||0)+1;
    if(first)for(const t of Object.keys(UN))if(!'GAE'.includes(t)&&firstLevelOf(t)&&firstLevelOf(t).id===id)unlockedU.push(t);
    if(ev.s===3&&prev.s<3){const k=['sereno','cura','rinforzo'][Math.floor(Math.random()*3)];S.boost[k]++;drop=k}
    {const ct=(l.goal.t==='boss'&&first)?'magico':ev.s>=3?'oro':ev.s===2?'argento':(first||newS>0||Math.random()<.4)?'legno':null;
     if(ct){chk=chestGive(ct)?ct:'pieni'}}
    const wdNow=worldDone(l.world)&&!S.wd[l.world];
    if(wdNow){S.wd[l.world]=1;perle+=100;for(const k of Object.keys(S.boost))S.boost[k]++;note.push('Mondo completato! +100 perle e un aiuto di ogni tipo.')}
    if(first&&l.goal.t==='boss'&&BOSSQ[l.world]){const nm=bossOf(l);pendCards.push({kind:'sc2Boss',img:IAV.bossImg(nm,true),tag:'Boss sconfitto',title:nm,text:BOSSQ[l.world][1],btn:wdNow?'Avanti':'Continua'})}
    if(wdNow&&EPI[l.world]){const rk=rosaN();pendCards.push({kind:'sc2World',img:'assets/rosa/rosa_'+String(rk).padStart(2,'0')+'.webp',tag:'Mondo '+l.world+' completato · '+rk+'/10 schegge',title:WORLDS[l.world-1].name,text:EPI[l.world][0],text2:EPI[l.world][1],btn:'Continua'})}
    if(wdNow&&l.world===10){const tot=starsTotal();perle+=300;note.push('Stagione 1 completata! +300 perle di ringraziamento.');
      pendCards.push({kind:'sc2World',img:'assets/rosa/rosa_10.webp',tag:'Stagione 1 · Finale',title:'La Rosa dei Venti è completa',text:'Hai attraversato dieci mondi, sconfitto dieci boss e riportato il vento sulle isole.',text2:'«'+(GD_N)+': È stato un viaggio fantastico. Il vento ha ancora strade da mostrarci: la Stagione 2 ci aspetta!»',foot:'⭐ '+tot+'/'+LV.length*3+' · Nemici sconfitti: '+(S.stats.kills||0)+' · Vittorie: '+(S.stats.wins||0),btn:'Che viaggio!'})}
    S.perle+=perle;
    {const tn=titleCheck();if(tn.length)note.push('Nuovo titolo: <b>'+tn.join(', ')+'</b>. Lo trovi in Imprese › Titoli.')}
  }else{S.lv[id]=Object.assign({s:0,done:0},prev,{plays:(prev.plays||0)});}
  S.stats.lossRun=win?0:(S.stats.lossRun||0)+1;
  ST('level_end',{level:id,win:win?1:0,rounds:g.round,lost:st.lost||0,kills:st.kills||0,stars:win?ev.s:0,diff:dd,fails:S.fails[id]||0});
  if(win)delete S.fails[id];else S.fails[id]=(S.fails[id]||0)+1;
  if(win&&S.stats.wins===1)setTimeout(()=>{try{IAVStats.ask()}catch(e){}},5000);
  save();reviewMaybe(win,win?ev.s:0);
  const nx=nextOf(l),canNext=win&&nx&&unlocked(nx);
  let h='';
  if(win)h+=`<div class="ceStars">${[1,2,3].map(k=>star(k<=ev.s).replace('<svg','<svg class="'+(k<=ev.s?'pop':'')+'" style="animation-delay:'+(1.4+k*.35)+'s"')).join('')}</div>`;
  h+=`<div class="ceRows">`;
  if(win){h+=`<div class="ceRow">${tick}<span>Livello completato</span></div>`;(l.stars||[]).forEach((c,i)=>{h+=`<div class="ceRow${ev.ok[i]?'':' no'}">${ev.ok[i]?tick:cross}<span>${c.txt}</span></div>`})}
  else h+=`<div class="ceRow no">${cross}<span>Riprova: puoi cambiare strategia. Ogni livello ha un modo per vincere.</span></div>`;
  h+=`</div>`;
  if(win)h+=`<div class="ceRew">${pearl}+${perle}</div>`+(dd!==1?`<div class="ceNote">Difficoltà ${DN[dd]}: perle ×${DF.mult[dd]}</div>`:'');
  if(win&&first&&l.goal.t==='boss'&&BOSSQ[l.world])h+=`<div class="ceNote"><b>${((l.e||[]).find(u=>u[3]&&u[3].boss)||[0,0,0,{}])[3].name||'Il boss'}:</b> ${BOSSQ[l.world][1]}</div>`;
  for(const t of unlockedU)h+=`<div class="ceNote"><img src="${IAV.unitImg(t)}" alt="">Nuova unità: <b>${UT[t].n}</b> (ora anche nell’Arsenale)</div>`;
  if(drop)h+=`<div class="ceNote">Tre stelle! Ricevi un aiuto: <b>${BOOST[drop].n}</b></div>`;
  if(chk&&chk!=='pieni')h+=`<div class="ceNote ceCh">${chestSVG(chk,false)}<span><b>${CHT[chk].n}</b> ricevuto! Lo trovi nella mappa: si apre tra ${CHT[chk].min>=60?CHT[chk].min/60+' h':CHT[chk].min+' min'}.</span></div>`;
  else if(chk==='pieni')h+=`<div class="ceNote">Posti forzieri pieni: apri o sblocca un forziere per riceverne altri.</div>`;
  for(const n of note)h+=`<div class="ceNote">${n}</div>`;
  h+=gdNote(win,win?ev.s:0,l,S.fails[id]||0);
  const canUp=!win&&S.stats.lossRun>=2&&Object.keys(UN).some(upCan);
  const socL=!win?socLevel(id):0;
  if(socL)h+=`<div class="ceNote">Hai perso ${S.fails[id]} volte di fila: ti offro un <b>soccorso</b>, le tue unità partono con ${SOC[socL].t} (solo nella prossima partita).</div>`;
  if(canUp)h+=`<div class="ceNote">Hai <b>${S.perle}</b> perle e delle unità si possono ancora potenziare: con truppe più forti i nemici fanno meno paura.</div>`;
  h+=`<div class="ceBtns"></div>`;box.innerHTML=h;
  S.tu=S.tu||{};{const nw=unlockedU.filter(t=>!S.tu[t]);if(nw.length){nw.forEach(t=>S.tu[t]=1);S.tu.pend=(S.tu.pend||[]).concat(nw);save();for(const t of nw)box.querySelector('.ceBtns').insertAdjacentHTML('beforebegin',`<div class="ceNote">Alla prossima partita proverai <b>${UT[t].n}</b> su un campo di prova.</div>`)}}
  const bs=box.querySelector('.ceBtns'),add=(t,alt,fn)=>{const b=el('button','cmBtn'+(alt?' alt':''),t);b.type='button';b.onclick=()=>adGate(fn);bs.appendChild(b);return b};
  if(win&&ADS.on()&&perle>0){let dbl=add('▶ Raddoppia le perle (video)',true,()=>ADS.rewarded('perle doppie',ok=>{if(!ok)return;S.perle+=perle;save();dbl.disabled=true;dbl.textContent='Perle raddoppiate!';box.querySelector('.ceRew').innerHTML=pearl+'+'+perle*2;setTop()}))}
  S.tu=S.tu||{};
  if(win&&!S.tu.ars&&Object.keys(UN).some(upCan))add('Potenzia le tue unità',false,()=>{S.tu.ars=1;save();$('ovEnd').hidden=true;openCamp('arsenal')});
  if(win&&(ev.s===3||(first&&l.goal.t==='boss')||pendCards.some(c=>c.kind==='sc2World'))){
    const bn=l.goal.t==='boss'?bossOf(l):'';
    const txt=pendCards.some(c=>c.kind==='sc2World')?'Ho completato il mondo '+l.world+' «'+WORLDS[l.world-1].name+'» di Isole al Vento: '+rosaN()+'/10 schegge della Rosa dei Venti! 🌹':
      (bn&&first?'Ho sconfitto '+bn+' in Isole al Vento! ':'Ho completato «'+l.name+'» ('+l.id+') con '+'⭐'.repeat(ev.s)+' in Isole al Vento! ')+'Riesci a fare meglio? (Il mio titolo: '+curTitle().n+')';
    const sb=el('button','cmBtn alt','Condividi il risultato');sb.type='button';sb.onclick=()=>IAV.share&&IAV.share(txt);bs.appendChild(sb)}
  if(canNext)add('Prossimo livello',false,()=>{$('ovEnd').hidden=true;startLevel(nx)});
  if(canUp)add('Vai ai potenziamenti',false,()=>{$('ovEnd').hidden=true;openCamp('arsenal')});
  if(!win&&ADS.on()&&l.id!=='1-1'){const v=el('button','cmBtn','▶ Riprova con un\u2019unità in più (video)');v.type='button';
    v.onclick=()=>ADS.rewarded('unità in più',ok=>{if(!ok)return;$('ovEnd').hidden=true;startLevel(l,undefined,[extraU(l)])});bs.appendChild(v)}
  if(socL)add('Riprova con il soccorso',false,()=>{$('ovEnd').hidden=true;startLevel(l,undefined,null,true)});
  if(!win&&!socL&&ADS.on()&&l.id!=='1-1'){const v=el('button','cmBtn','▶ Riprova con il soccorso (video)');v.type='button';
    v.onclick=()=>ADS.rewarded('soccorso',ok=>{if(!ok)return;$('ovEnd').hidden=true;startLevel(l,undefined,null,true)});bs.appendChild(v)}
  add(win?'Rigioca il livello':'Riprova',!!canNext||canUp||!!socL,()=>{$('ovEnd').hidden=true;startLevel(l)});
  add('Torna alla mappa',true,()=>{$('ovEnd').hidden=true;openCamp('map',win&&nx&&unlocked(nx)?nx.id:l.id)});
  renderAll();
};
function finishDaily(g,win,box){
  const ds=todayStr();let h='',perle=0,boost=false,saved=false;
  S.stats.plays++;dmAdd('plays',1);const st=g.st||{};S.stats.kills+=st.kills||0;dmAdd('kills',st.kills||0);S.stats.lost+=st.lost||0;S.stats.erupt+=st.erupt||0;
  if(win&&S.daily.done!==ds){
    const tk=touchStreak(),streak=tk.n;saved=tk.saved;
    const r=dailyReward(streak);perle=r.perle;boost=r.boost;S.daily.done=ds;S.stats.daily++;dmAdd('daily',1);S.perle+=perle;if(boost)for(const k of Object.keys(S.boost))S.boost[k]++;
  }
  save();scheduleNotifs();
  if(win){h+=`<div class="ceStars">${star(true).replace('<svg','<svg class="pop"')}</div>`;h+=perle?`<div class="ceRew">${pearl}+${perle}</div><div class="ceNote">Serie: ${S.daily.streak} ${S.daily.streak===1?'giorno':'giorni'}${boost?' · ricevi un aiuto di ogni tipo':''}${saved?' · giorno saltato perdonato!':''}</div>`:'<div class="ceNote">Già completata oggi: nessuna altra ricompensa, ma ottimo allenamento.</div>'}
  else h+=`<div class="ceNote">Non è andata: puoi riprovare quante volte vuoi.</div>`;
  h+='<div class="ceBtns"></div>';box.innerHTML=h;
  const bs=box.querySelector('.ceBtns'),add=(t,alt,fn)=>{const b=el('button','cmBtn'+(alt?' alt':''),t);b.type='button';b.onclick=()=>adGate(fn);bs.appendChild(b)};
  if(win&&perle>0&&ADS.on()){const v=el('button','cmBtn alt','▶ Raddoppia il premio (video)');v.type='button';
    v.onclick=()=>ADS.rewarded('premio doppio',ok=>{if(!ok)return;S.perle+=perle;save();v.disabled=true;v.textContent='Premio raddoppiato!';const r=box.querySelector('.ceRew');if(r)r.innerHTML=pearl+'+'+perle*2;setTop()});bs.appendChild(v)}
  if(!win||perle===0)add('Riprova',false,()=>{$('ovEnd').hidden=true;startDaily()});
  add('Torna alla campagna',win&&perle>0?false:true,()=>{$('ovEnd').hidden=true;openCamp('daily')});
  renderAll();
}

/* ------------------------------------------------ menu principale: pulsante Campagna e impostazioni pubblicità */
function refreshHome(){
  const s=$('campSub');if(!s)return;
  const c=currentLevel(),n=doneCount();
  const gw=WORLDS.find(W=>!worldOpen(W.id));
  s.textContent=c?('Livello '+c.id+' · ⭐ '+starsTotal()+'/'+LV.length*3):(n===LV.length?('Stagione 1 completata! ⭐ '+starsTotal()+'/'+LV.length*3):(gw?('Mondo '+gw.id+': servono ⭐ '+gw.need+' · hai '+starsTotal()):'⭐ '+starsTotal()+'/'+LV.length*3));
  const bd=$('campBadge');if(bd){const k=goalsReady()+dailyBadgeN()+(S.ch||[]).filter(c=>c&&c.rt<=Date.now()).length;bd.textContent=k;bd.hidden=!k;}
  const ba=$('bAds');if(ba)ba.textContent='Pubblicità (prova): '+(ADS.on()?'accesa':'spenta');
  const bn=$('bNotif');if(bn)bn.textContent='Promemoria giornaliero: '+(S.notif&&S.notif.on?'acceso':'spento');
  {const bs=$('bStats'),ss=window.IAVStats;if(bs&&ss){bs.hidden=!ss.available();bs.textContent='Statistiche anonime: '+(ss.state()==='on'?'accese':'spente')}}
}
if($('bCamp'))$('bCamp').onclick=()=>openCamp('map');
if($('bNotif'))$('bNotif').onclick=toggleNotif;
if($('bStats'))$('bStats').onclick=()=>{const ss=window.IAVStats;if(!ss)return;ss.setOn(ss.state()!=='on');refreshHome()};
function cheatLabel(){const b=$('bCheat');if(b)b.textContent=S.cheat?'Tutti i livelli sbloccati (tocca per bloccare)':'Sblocca livelli (password)';
  let v=$('bAnimView');if(S.cheat&&!v&&b){v=document.createElement('button');v.id='bAnimView';v.type='button';v.className='btn alt';v.style.minHeight='44px';v.textContent='Visualizzatore animazioni mondi';v.onclick=()=>window.StoryView&&window.StoryView();b.insertAdjacentElement('afterend',v)}
  let w=$('bV34');if(S.cheat&&!w&&b){w=document.createElement('button');w.id='bV34';w.type='button';w.className='btn alt';w.style.minHeight='44px';w.textContent='Vista 3/4 (prova di Muse)';w.onclick=()=>View34();b.insertAdjacentElement('afterend',w)}
  let t=$('bV34t');if(S.cheat&&!t&&b){t=document.createElement('button');t.id='bV34t';t.type='button';t.className='btn alt';t.style.minHeight='44px';t.onclick=()=>{window.V34Toggle&&window.V34Toggle();cheatLabel()};b.insertAdjacentElement('afterend',t)}
  if(t)t.textContent='Campo in vista 3/4 – livelli 1-1, 1-2, 1-3 (prova): '+(window.V34State&&window.V34State()?'acceso':'spento');
  if(!S.cheat&&t)t.remove();
  if(!S.cheat&&w)w.remove();
  if(!S.cheat&&v)v.remove()}
/* Prova nuova grafica: i livelli 1-1, 1-2, 1-3 in vista 3/4 (immagini di Muse, solo da guardare) */
function View34(){
  if($('v34'))return;
  const D='assets/v34/',v=document.createElement('div');v.id='v34';
  v.style.cssText='position:fixed;inset:0;z-index:99999;background:#1b2a1f;display:flex;flex-direction:column';
  const box=document.createElement('div');box.style.cssText='flex:1;overflow:auto;-webkit-overflow-scrolling:touch;touch-action:pan-x pan-y pinch-zoom;text-align:center';
  const bar=document.createElement('div');bar.style.cssText='padding:8px 8px calc(8px + env(safe-area-inset-bottom));background:#0b1620;display:flex;flex-wrap:wrap;gap:6px;align-items:center';
  const lab=document.createElement('div');lab.style.cssText='color:#ffd36a;font:700 13px system-ui;min-width:100%';
  const btns={};let cur='1_1',big=false;
  const mk=(t,f)=>{const b=document.createElement('button');b.type='button';b.textContent=t;b.style.cssText='min-width:44px;min-height:44px;border-radius:10px;border:2px solid #3a566b;background:#14303f;color:#fff;font:700 14px system-ui;padding:0 10px';b.onclick=f;return b};
  const NAMES={'1_1':'1-1 Primi passi','1_2':'1-2 Vento di prua','1_3':'1-3 Lance e scudi',ped:'Pedine 3/4',pez:'Pezzi'};
  function go(k){
    cur=k;Object.keys(btns).forEach(q=>{btns[q].style.background=q===k?'#b8860b':'#14303f'});
    lab.textContent='Vista 3/4 · PROVA · '+NAMES[k]+(k[0]==='1'?' (pizzica per ingrandire)':'');
    box.innerHTML='';box.scrollTop=0;
    if(k==='ped'){
      box.style.background='#6f9a45 url('+D+'terreno_erba.webp)';box.style.backgroundSize='128px 96px';
      const g=document.createElement('div');g.style.cssText='display:flex;flex-wrap:wrap;gap:8px;justify-content:center;align-items:flex-end;padding:16px 8px';
      ['guerriero_oro','guerriero_blu','arciere_oro','arciere_blu','esploratore_oro','esploratore_blu','lanciere_blu'].forEach(n=>{const i=new Image();i.src=D+'pedina_'+n+'.webp';i.style.cssText='height:'+(n.startsWith('lanciere')?'210':'160')+'px;width:auto';g.appendChild(i)});
      box.appendChild(g);return;
    }
    box.style.background='#6f9a45';
    const i=new Image();i.src=D+(k==='pez'?'foglio_pezzi':'livello_'+k)+'.webp';
    i.style.cssText='display:block;margin:0 auto;width:'+(big?'200%':'100%')+';max-width:'+(big?'none':'900px')+';height:auto';
    box.appendChild(i);
  }
  Object.keys(NAMES).forEach(k=>{btns[k]=mk(k==='ped'?'Pedine':k==='pez'?'Pezzi':k.replace('_','-'),()=>go(k));bar.appendChild(btns[k])});
  bar.appendChild(mk('Zoom',()=>{big=!big;go(cur)}));
  bar.appendChild(mk('Chiudi',()=>v.remove()));
  bar.insertBefore(lab,bar.firstChild);v.appendChild(box);v.appendChild(bar);document.body.appendChild(v);go('1_1');
}
window.View34=View34;
if($('bCheat')){
  $('bCheat').onclick=()=>{
    if(S.cheat){S.cheat=0;save();cheatLabel();renderAll();refreshHome();return}
    const r=$('cheatRow');r.hidden=!r.hidden;if(!r.hidden)$('cheatIn').focus()};
  $('cheatOk').onclick=()=>{
    if($('cheatIn').value.trim().toLowerCase()==='golf'){S.cheat=1;save();$('cheatRow').hidden=true;$('cheatIn').value='';cheatLabel();renderAll();refreshHome()}
    else{$('cheatIn').value='';$('cheatIn').placeholder='Password sbagliata'}};
  cheatLabel();
}
if($('bAds'))$('bAds').onclick=()=>ADS.set(ADS.on()?'off':'prova');
IAV.openCamp=()=>openCamp('map');
IAV.onMenu=()=>{root.hidden=true;refreshHome()};
function adGate(fn){if(ADS.due())ADS.interstitial(fn);else fn()}
IAV.ADS=ADS;
skinApply();
window.IAVCamp={S:()=>S,reset:()=>{S=defState();save();renderAll()},open:openCamp,levels:LV,worlds:WORLDS,startLevel,dailyDef,evalStars,unlocked,done,give:o=>{Object.assign(S,o);save();renderAll()},finish:IAV.onFinish,labDef};
ADS.refresh();refreshHome();
})();
