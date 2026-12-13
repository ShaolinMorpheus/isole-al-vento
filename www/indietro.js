/* Tasto / gesto «indietro» di Android (v0.25.6).
   Prima chiudeva l'app anche a metà partita. Ora: chiude la finestra aperta, in partita apre la pausa, dalla schermata Campagna torna al menu,
   e dal menu serve premere due volte per uscire. Funziona mettendo una voce in più nella cronologia della pagina e rimettendola a ogni pressione. */
(()=>{
const $=id=>document.getElementById(id);
const vis=id=>{const e=$(id);return !!e&&!e.hidden&&getComputedStyle(e).display!=='none'};
const press=sel=>{const b=document.querySelector(sel);if(b&&!b.disabled){b.click();return true}return false};
let toastEl=null,toastT=0;
function note(t){
  if(!toastEl){toastEl=document.createElement('div');toastEl.style.cssText='position:fixed;left:50%;bottom:calc(34px + env(safe-area-inset-bottom,0px));transform:translateX(-50%);z-index:99999;background:rgba(15,36,51,.92);color:#fff;font:600 14px system-ui,sans-serif;padding:10px 16px;border-radius:20px;pointer-events:none;opacity:0;transition:opacity .2s;white-space:nowrap';document.body.appendChild(toastEl)}
  toastEl.textContent=t;toastEl.style.opacity='1';clearTimeout(toastT);toastT=setTimeout(()=>{toastEl.style.opacity='0'},2200);
}
/* ritorna true se il «indietro» è stato usato dal gioco; false se si è nel menu principale */
function back(){
  // avvisi, spiegazioni e scelte obbligatorie: non si chiudono con indietro
  if(vis('ovWarn')||vis('ovHot')||vis('tutCard')||vis('storyOv')||vis('ovAd')||vis('ovSc2')||vis('ovRf'))return true;
  if(vis('upNo')&&press('#upNo'))return true;
  if(vis('ovAid')){const bs=$('ovAid').querySelectorAll('button');if(bs.length)bs[bs.length-1].click();else $('ovAid').hidden=true;return true}
  if(vis('ovCmSheet')){if(!press('#ovCmSheet #shX'))return true;return true}
  if(vis('ovLesson')){press('#lsSkip');return true}
  if(vis('ovInfo')){press('#bInfoClose');return true}
  if(vis('ovLog')){press('#bLogClose');return true}
  if(vis('ovRec')){press('#bRecClose');return true}
  if(vis('ovShare')){press('#shClose');return true}
  if(vis('ovPause')){press('#pBack');return true}
  if(vis('ovEnd')){press('#bMenu');return true}
  if(vis('ovCamp')){press('#cmBack');return true}
  if(vis('ovStart'))return false;
  // in partita: apre la pausa (da lì si riprende o si esce dal livello)
  return press('#bPause');
}
let timer=0;
const arm=()=>{try{history.pushState({iav:1},'')}catch(e){}};
arm();
addEventListener('popstate',()=>{
  if(back()){arm();return}
  note('Premi ancora indietro per uscire');
  clearTimeout(timer);timer=setTimeout(arm,2500);
});
window.IAVBack={back};
})();
