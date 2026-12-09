/* Editor interfaccia di «Isole al Vento»: si attiva da Impostazioni con password.
   Tocchi un elemento (titolo, pulsante, riquadro…) e puoi cambiarne la scritta, spostarlo, ingrandirlo o nasconderlo.
   Le modifiche restano sul telefono (localStorage) e con «Copia modifiche» le mandi a Claude, che le mette nel gioco per tutti
   (file ui-overrides.json, letto all'avvio). */
(function(){
'use strict';
const LS='iav-ui',LSON='iav-ui-ok',HASH=(t=>{let h=5381;for(let i=0;i<t.length;i++)h=((h<<5)+h+t.charCodeAt(i))|0;return h});
const PW=HASH('golf5');
let base={},mine={},hist=[],mode='off',sel=null,pos='b';
const $=id=>document.getElementById(id);
try{mine=JSON.parse(localStorage.getItem(LS)||'{}')||{}}catch(e){mine={}}
const all=()=>Object.assign({},base,mine);
const save=()=>{try{localStorage.setItem(LS,JSON.stringify(mine))}catch(e){}};

/* chiave stabile di un elemento: id più vicino + percorso tag:nth-child */
function keyOf(el){
  const p=[];let e=el;
  while(e&&e!==document.body){
    if(e.id){p.unshift('#'+CSS.escape(e.id));return p.join('>')}
    const par=e.parentElement;if(!par)break;
    p.unshift(e.tagName.toLowerCase()+':nth-child('+(Array.prototype.indexOf.call(par.children,e)+1)+')');
    e=par;
  }
  return 'body>'+p.join('>');
}
function find(k){try{return document.querySelector(k)}catch(e){return null}}
const textNode=el=>{for(const n of el.childNodes)if(n.nodeType===3&&n.nodeValue.trim())return n;return null};
const isEditorUI=el=>el&&el.closest&&el.closest('#iavEd,#iavEdLogin');

/* applica una modifica a un elemento */
function put(el,o){
  if(o.t!=null){const n=textNode(el);if(n){if(n.nodeValue!==o.t)n.nodeValue=o.t}else if(!el.children.length&&el.textContent!==o.t)el.textContent=o.t}
  const tr=(o.x||o.y)?(o.x||0)+'px '+(o.y||0)+'px':'';
  if(el.style.translate!==tr)el.style.translate=tr;
  const sc=o.s&&o.s!==1?String(o.s):'';
  if(el.style.scale!==sc)el.style.scale=sc;
  if(o.h){if(el.style.display!=='none')el.style.setProperty('display','none','important')}
  else if(el.style.display==='none'&&el.dataset.iavH){el.style.removeProperty('display')}
  if(o.h)el.dataset.iavH='1';else delete el.dataset.iavH;
}
let busy=false,tmr=0;
function applyAll(){
  if(busy)return;busy=true;
  try{const a=all();for(const k in a){const el=find(k);if(el)put(el,a[k])}}catch(e){}
  busy=false;
}
function later(){clearTimeout(tmr);tmr=setTimeout(applyAll,60)}
new MutationObserver(m=>{if(!busy&&(Object.keys(all()).length))later()}).observe(document.documentElement,{childList:true,subtree:true,characterData:true});

/* ---- interfaccia dell'editor ---- */
const css=document.createElement('style');css.textContent=`
#iavEd{position:fixed;left:6px;right:6px;z-index:2147483000;background:rgba(18,32,48,.96);color:#fff;border:2px solid #ffd45a;border-radius:16px;padding:8px;font:600 14px system-ui,sans-serif;box-shadow:0 6px 24px rgba(0,0,0,.5);display:none}
#iavEd.on{display:block}#iavEd.b{bottom:max(6px,env(safe-area-inset-bottom))}#iavEd.t{top:max(6px,env(safe-area-inset-top))}
#iavEd .r{display:flex;gap:6px;flex-wrap:wrap;margin:4px 0;align-items:center}
#iavEd button{min-height:40px;padding:0 10px;border-radius:10px;border:2px solid rgba(255,255,255,.5);background:#2a6fa8;color:#fff;font:700 14px system-ui,sans-serif}
#iavEd button.on{background:#f4b83c;color:#3a2410;border-color:#fff3b0}#iavEd button.d{background:#8a2f2f}
#iavEd input[type=text]{flex:1;min-width:0;min-height:40px;border-radius:10px;border:2px solid #7ab;padding:0 8px;font:600 16px system-ui,sans-serif}
#iavEd small{opacity:.8;font-size:12px;word-break:break-all}
.iavSel{outline:3px dashed #ffd45a!important;outline-offset:2px}
body.iavM *{touch-action:none!important;-webkit-user-select:none;user-select:none}
#iavEdLogin{position:fixed;inset:0;z-index:2147483001;background:rgba(0,0,0,.6);display:flex;align-items:center;justify-content:center}
#iavEdLogin>div{background:#17324a;border:2px solid #ffd45a;border-radius:16px;padding:16px;width:min(86vw,320px);color:#fff;font:600 15px system-ui,sans-serif}
#iavEdLogin input{width:100%;box-sizing:border-box;min-height:44px;font-size:16px;border-radius:10px;border:2px solid #7ab;padding:0 10px;margin:10px 0}
#iavEdLogin button{min-height:44px;padding:0 14px;border-radius:10px;border:2px solid #fff;background:#2a6fa8;color:#fff;font:700 15px system-ui,sans-serif;margin-right:8px}
`;document.head.appendChild(css);

const bar=document.createElement('div');bar.id='iavEd';bar.className='b';
bar.innerHTML=`<div class="r"><b>Editor</b><button id="edM">Modifica: no</button><button id="edUp">Su ↑</button><button id="edPos">↕ barra</button><button id="edX" class="d">Chiudi</button></div>
<div id="edSelRow" hidden>
<div class="r"><input id="edT" type="text" placeholder="Scritta"><button id="edTok">OK</button></div>
<div class="r"><button id="edL">←</button><button id="edR">→</button><button id="edU">↑</button><button id="edD">↓</button><button id="edMin">−</button><button id="edPlus">+</button><button id="edH" class="d">Nascondi</button><button id="edRs">Reimposta</button></div>
<small id="edInfo"></small></div>
<div class="r"><button id="edUndo">Annulla</button><button id="edCopy">Copia modifiche</button><button id="edAll" class="d">Cancella tutto</button></div>
<small id="edMsg">Attiva «Modifica», tocca un elemento, poi trascinalo o usa i tasti.</small>`;
document.body.appendChild(bar);
const msg=t=>{$('edMsg').textContent=t};

function cur(){return Object.assign({},all()[sel.k]||{})}
function setCur(o,noHist){
  if(!noHist)hist.push(JSON.stringify(mine));
  const empty=!o.t&&!o.x&&!o.y&&(!o.s||o.s===1)&&!o.h;
  if(empty)delete mine[sel.k];else mine[sel.k]=o;
  if(empty&&base[sel.k])mine[sel.k]={x:0,y:0,s:1,t:undefined}; // annulla anche la modifica ufficiale
  save();
  if(empty&&sel.el){sel.el.style.translate='';sel.el.style.scale='';sel.el.style.removeProperty('display')}
  applyAll();
}
function choose(el){
  if(sel&&sel.el)sel.el.classList.remove('iavSel');
  if(!el||isEditorUI(el)||el===document.body||el===document.documentElement){sel=null;$('edSelRow').hidden=true;return}
  sel={el,k:keyOf(el)};el.classList.add('iavSel');
  $('edSelRow').hidden=false;
  const tn=textNode(el);$('edT').value=tn?tn.nodeValue.trim():(!el.children.length?el.textContent:'');
  $('edT').disabled=!(tn||!el.children.length);
  $('edInfo').textContent=sel.k.length>70?'…'+sel.k.slice(-70):sel.k;
}
function nudge(dx,dy){if(!sel)return;const o=cur();o.x=(o.x||0)+dx;o.y=(o.y||0)+dy;setCur(o)}
function setMode(m){
  mode=m;document.body.classList.toggle('iavM',m==='edit');
  $('edM').textContent='Modifica: '+(m==='edit'?'sì':'no');$('edM').classList.toggle('on',m==='edit');
  if(m!=='edit')choose(null);
  msg(m==='edit'?'Tocca un elemento per sceglierlo. Trascinalo col dito per spostarlo.':'Modalità «naviga»: usi il gioco normalmente per arrivare alla schermata da modificare.');
}
$('edM').onclick=()=>setMode(mode==='edit'?'nav':'edit');
$('edUp').onclick=()=>{if(sel&&sel.el.parentElement)choose(sel.el.parentElement)};
$('edPos').onclick=()=>{pos=pos==='b'?'t':'b';bar.className=(bar.className.includes(' on')?'on ':'')+pos;bar.classList.add('on')};
$('edX').onclick=()=>{setMode('off');bar.classList.remove('on')};
$('edTok').onclick=()=>{if(!sel)return;const o=cur();o.t=$('edT').value;setCur(o);msg('Scritta cambiata.')};
$('edL').onclick=()=>nudge(-4,0);$('edR').onclick=()=>nudge(4,0);$('edU').onclick=()=>nudge(0,-4);$('edD').onclick=()=>nudge(0,4);
$('edMin').onclick=()=>{if(!sel)return;const o=cur();o.s=Math.max(.3,+((o.s||1)-.05).toFixed(2));setCur(o)};
$('edPlus').onclick=()=>{if(!sel)return;const o=cur();o.s=Math.min(3,+((o.s||1)+.05).toFixed(2));setCur(o)};
$('edH').onclick=()=>{if(!sel)return;const o=cur();o.h=1;setCur(o);msg('Nascosto. Per recuperarlo: «Annulla».');choose(null)};
$('edRs').onclick=()=>{if(!sel)return;const el=sel.el;hist.push(JSON.stringify(mine));delete mine[sel.k];if(base[sel.k])mine[sel.k]={x:0,y:0,s:1};save();el.style.translate='';el.style.scale='';el.style.removeProperty('display');applyAll();msg('Elemento reimpostato (la scritta torna al prossimo cambio di schermata).')};
$('edUndo').onclick=()=>{const h=hist.pop();if(!h){msg('Niente da annullare.');return}const prev=JSON.parse(h);
  for(const k in mine){const el=find(k);if(el&&!prev[k]){el.style.translate='';el.style.scale='';el.style.removeProperty('display')}}
  mine=prev;save();document.querySelectorAll('[data-iav-h]').forEach(e=>{});applyAll();msg('Annullato.')};
let sure=0;$('edAll').onclick=()=>{if(!sure){sure=1;$('edAll').textContent='Sicuro? Tocca ancora';setTimeout(()=>{sure=0;$('edAll').textContent='Cancella tutto'},3000);return}hist.push(JSON.stringify(mine));mine={};save();location.reload()};
$('edCopy').onclick=async()=>{
  const out=JSON.stringify(all(),(k,v)=>v===undefined?undefined:v,1),n=Object.keys(all()).length;
  try{await navigator.clipboard.writeText(out);msg('Copiate '+n+' modifiche: incollale nella chat con Claude.')}
  catch(e){const ta=document.createElement('textarea');ta.value=out;ta.style.cssText='width:100%;height:90px;font-size:12px';bar.appendChild(ta);ta.select();try{document.execCommand('copy');msg('Copiate '+n+' modifiche.')}catch(_){msg('Seleziona e copia il testo qui sotto.')}}
};

/* tocchi in modalità «Modifica»: scelgono l'elemento e lo trascinano */
let drag=null;
function ev(e){return e.touches?e.touches[0]:e}
document.addEventListener('pointerdown',e=>{
  if(mode!=='edit'||isEditorUI(e.target))return;
  e.preventDefault();e.stopPropagation();
  let el=e.target;
  if(!(sel&&sel.el.contains(e.target)))choose(el);
  if(sel){const o=cur();drag={x0:e.clientX,y0:e.clientY,ox:o.x||0,oy:o.y||0,moved:false}}
},true);
document.addEventListener('pointermove',e=>{
  if(!drag||mode!=='edit')return;e.preventDefault();
  const dx=e.clientX-drag.x0,dy=e.clientY-drag.y0;
  if(!drag.moved&&Math.abs(dx)+Math.abs(dy)<6)return;
  if(!drag.moved){drag.moved=true;hist.push(JSON.stringify(mine))}
  const o=cur();o.x=Math.round(drag.ox+dx);o.y=Math.round(drag.oy+dy);
  mine[sel.k]=o;put(sel.el,o);
},true);
const end=e=>{if(drag&&drag.moved){save()}drag=null};
document.addEventListener('pointerup',end,true);document.addEventListener('pointercancel',end,true);
for(const t of ['click','mousedown','mouseup','touchstart','touchend'])
  document.addEventListener(t,e=>{if(mode==='edit'&&!isEditorUI(e.target)){e.preventDefault();e.stopPropagation()}},true);

/* ---- accesso dalle Impostazioni ---- */
function openEditor(){bar.classList.add('on');setMode('nav')}
function login(){
  if(localStorage.getItem(LSON)==='1'){openEditor();return}
  const d=document.createElement('div');d.id='iavEdLogin';
  d.innerHTML='<div><b>Editor interfaccia</b><input id="edPw" type="password" placeholder="Password" autocomplete="off"><div><button id="edGo">Entra</button><button id="edNo">Annulla</button></div><p id="edErr" style="color:#ff9a8a;min-height:18px;margin:8px 0 0"></p></div>';
  document.body.appendChild(d);
  const go=()=>{const v=$('edPw').value.trim();if(HASH(v)===PW&&v==='golf5'){try{localStorage.setItem(LSON,'1')}catch(e){}d.remove();openEditor()}else{$('edErr').textContent='Password sbagliata.';$('edPw').value=''}};
  $('edGo').onclick=go;$('edNo').onclick=()=>d.remove();$('edPw').onkeydown=e=>{if(e.key==='Enter')go()};$('edPw').focus();
}
function addBtn(){
  const ref=$('bCheat')||$('bBug');if(!ref||$('bEd'))return;
  const b=document.createElement('button');b.id='bEd';b.type='button';b.className='btn alt';b.style.minHeight='44px';b.textContent='Editor interfaccia (password)';
  b.onclick=login;ref.parentNode.insertBefore(b,ref);
}
addBtn();
/* modifiche ufficiali (messe nel gioco da Claude), poi le tue */
fetch('ui-overrides.json?'+Date.now(),{cache:'no-store'}).then(r=>r.ok?r.json():{}).then(j=>{
  base=j||{};
  /* _clear: {v:N, prefixes:[...]} toglie dalle modifiche locali quelle ormai messe nel gioco (una volta sola per versione N) */
  const c=base._clear;delete base._clear;
  if(c&&c.prefixes){let done=0;try{done=+localStorage.getItem('iav-ui-clr')||0}catch(x){}
    if(done<c.v){for(const k of Object.keys(mine))if(c.prefixes.some(p=>k.indexOf(p)===0))delete mine[k];save();try{localStorage.setItem('iav-ui-clr',String(c.v))}catch(x){}
      document.querySelectorAll('[style*="translate"],[style*="scale"]').forEach(el=>{if(!isEditorUI(el)){el.style.translate='';el.style.scale=''}})}}
  applyAll()}).catch(()=>{});
applyAll();
window.IAVEditor={open:openEditor,all,apply:applyAll};
})();
