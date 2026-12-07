/* Isole al Vento - statistiche anonime (opzionali).
   Raccolgono solo eventi di gioco (livello iniziato/finito, round, stelle...), mai dati personali, e solo se il giocatore dice di sì.
   Restano spente finché in stats-config.js non c'è un ID di misurazione di Google Analytics (GA4): senza ID non parte niente e la domanda non compare. */
(()=>{
'use strict';
const CFG=window.IAV_STATS||{},ID=/^G-[A-Z0-9]{4,}$/.test(CFG.ga||'')?CFG.ga:'',KEY='isole-stats';
const get=()=>{try{return localStorage.getItem(KEY)||''}catch(e){return ''}};
const set=v=>{try{localStorage.setItem(KEY,v)}catch(e){}};
let loaded=false;
function load(){
  if(loaded||!ID)return;loaded=true;
  window.dataLayer=window.dataLayer||[];
  window.gtag=function(){window.dataLayer.push(arguments)};
  gtag('consent','default',{analytics_storage:'granted',ad_storage:'denied',ad_user_data:'denied',ad_personalization:'denied'});
  gtag('js',new Date());
  gtag('config',ID,{send_page_view:false,anonymize_ip:true,allow_google_signals:false,allow_ad_personalization_signals:false});
  const s=document.createElement('script');s.async=true;s.src='https://www.googletagmanager.com/gtag/js?id='+encodeURIComponent(ID);document.head.appendChild(s);
}
const enabled=()=>!!ID&&get()==='on';
function track(name,p){
  if(!enabled())return;
  try{load();const q={};if(p)for(const k of Object.keys(p)){const v=p[k];q[k]=typeof v==='number'||typeof v==='string'?v:(v?1:0)}
    q.ver=(window.IAV&&IAV.ver&&IAV.ver())||0;gtag('event',name,q)}catch(e){}
}
function setOn(on){set(on?'on':'off');if(on){load();track('stats_on')}}
/* domanda una volta sola, con parole chiare */
function ask(done){
  if(!ID||get()!==''){done&&done();return}
  const o=document.createElement('div');o.id='ovSc2';
  o.innerHTML='<div class="sc2Card cmP"><h3>Aiutaci a migliorare</h3><p class="sc2Q" style="font-style:normal">Vuoi condividere statistiche anonime di gioco (per esempio quali livelli sono troppo difficili)? Non raccogliamo nome, contatti o altri dati personali. Puoi cambiare idea nelle impostazioni.</p><button type="button" class="cmBtn sc2B" id="stYes">Sì, volentieri</button><button type="button" class="cmBtn alt sc2B" id="stNo" style="margin-top:4px">No, grazie</button></div>';
  document.body.appendChild(o);
  const fin=on=>{setOn(on);o.remove();done&&done()};
  o.querySelector('#stYes').onclick=()=>fin(true);o.querySelector('#stNo').onclick=()=>fin(false);
}
window.IAVStats={track,ask,setOn,enabled,available:()=>!!ID,state:get};
})();
