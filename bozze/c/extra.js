/* Bozza C: suoni piu' ricchi (file sintetizzati). Se un file manca, resta il suono di prima. */
(function(){
  var names=['tap','sel','turn','move','hit','kill','recruit','erupt','win','lose','draw','w_pioggia','w_vento','w_gelo','w_nebbia','w_sereno'];
  var B={},loading=false,VOL={tap:.9,sel:.8,turn:.7,move:.8,hit:1,kill:1,recruit:.8,erupt:1,win:.9,lose:.9,draw:.9,w_pioggia:.8,w_vento:.9,w_gelo:.8,w_nebbia:.9,w_sereno:.8};
  function load(){
    if(loading)return;var a=acx();if(!a)return;loading=true;
    names.forEach(function(n){fetch('assets/audio/'+n+'.mp3').then(function(r){return r.arrayBuffer()}).then(function(b){return new Promise(function(ok,ko){a.decodeAudioData(b,ok,ko)})}).then(function(d){B[n]=d}).catch(function(){})});
  }
  document.addEventListener('pointerdown',load,{passive:true});
  function play(n){var a=acx();if(!a||!B[n])return false;var s=a.createBufferSource(),g=a.createGain();s.buffer=B[n];g.gain.value=VOL[n]||1;s.connect(g);g.connect(a.destination);s.start();return true}
  var _sfx=sfx,_wx=weatherSfx;
  var T0=0;
  document.addEventListener('pointerdown',function(e){if(e.target.closest&&e.target.closest('#ovStart button'))T0=Date.now()},true);
  function quiet(){return Date.now()-T0<6000}
  sfx=function(k){
    if(k==='turn')return;
    if(quiet()&&k!=='sel')return;
    if(SND&&B[k]){var s=SND;SND=false;try{_sfx(k)}finally{SND=s}play(k);return}
    _sfx(k);
  };
  weatherSfx=function(w){
    if(quiet())return;
    if(!SND||!w)return _wx(w);
    var n='w_'+(['pioggia','vento','gelo','nebbia'].indexOf(w.t)>=0?w.t:'sereno');
    if(n==='w_sereno'||n==='w_gelo')return _wx(w); // i campioni con cinguettii e tintinnii acuti suonavano da allarme
    if(!B[n])return _wx(w);
    duck(5);play(n);
  };
})();

/* Bozza C: Arsenale con icone Blender (vita/attacco/passi/gittata) e foto ingrandibile al tocco. */
(function(){
  var IC={Vita:'vita',Attacco:'attacco',Passi:'passi',Gittata:'gittata'};
  function fix(){
    var l=document.querySelectorAll('.arRow .tx > span:not([data-ic])');
    for(var i=0;i<l.length;i++){
      var s=l[i],m=s.textContent.match(/^Vita (\d+) · Attacco (\d+) · Passi (\d+) · Gittata (\d+)/);
      s.setAttribute('data-ic','1');if(!m)continue;
      var h='',k=['Vita','Attacco','Passi','Gittata'];
      for(var j=0;j<4;j++)h+='<span class="stc" title="'+k[j]+'"><img src="assets/icone/'+IC[k[j]]+'.webp" alt="'+k[j]+'"><b>'+m[j+1]+'</b><small>'+k[j]+'</small></span>';
      s.innerHTML=h;s.className='stRow';
    }
  }
  new MutationObserver(fix).observe(document.documentElement,{childList:true,subtree:true});
  document.addEventListener('click',function(e){
    var im=e.target.closest&&e.target.closest('.arRow img.sp');
    if(!im)return;
    var nm=im.parentNode.querySelector('.tx b');
    var o=document.createElement('div');o.className='spZoom';
    o.innerHTML='<img src="'+im.src+'" alt=""><div>'+(nm?nm.textContent:'')+'</div>';
    o.onclick=function(){o.remove()};document.body.appendChild(o);
  });
})();

/* Bozza C: barra vita con cornice Blender; avversario nascosto finche' non si muove (poi su tutte); sempre dentro il campo. */
(function(){
  var _hp=hpBar,lastG=null,seen=false,FR=new Image();FR.src='assets/hp/ui_hp_barra.webp';
  hpBar=function(u,x,hy,hw){
    if(g!==lastG){lastG=g;seen=false}
    if(!seen&&(g.round>1||g.units.some(function(v){return v.o===1&&(v.moved||v.done)})))seen=true;
    if(u.o===1&&!seen)return;
    hy=Math.max(hy,5);
    if(!FR.complete||!FR.naturalWidth)return _hp(u,x,hy,hw);
    var cs=lay.cs,bh=Math.max(9,Math.round(cs*.22)),hx=x-hw/2,hv=Math.max(0,u.hv===undefined?u.hp:u.hv),f=hv/mhp(u);
    ctx.fillStyle='rgba(8,24,32,.92)';rr(hx,hy,hw,bh,bh/2);ctx.fill();
    ctx.save();rr(hx,hy,hw,bh,bh/2);ctx.clip();
    var gr=ctx.createLinearGradient(0,hy,0,hy+bh),c1=f>.55?'#7fe6cf':f>.28?'#ffd36b':'#ff8a7a',c2=f>.55?'#2fa58f':f>.28?'#d69220':'#c53a2c';
    gr.addColorStop(0,c1);gr.addColorStop(1,c2);ctx.fillStyle=gr;ctx.fillRect(hx,hy,Math.max(0,hw*f),bh);
    ctx.fillStyle='rgba(255,255,255,.28)';ctx.fillRect(hx,hy+1,Math.max(0,hw*f),bh*.32);ctx.restore();
    var fw=hw/.69,fh=bh/.76;ctx.drawImage(FR,x-fw/2,hy+bh/2-fh/2,fw,fh);
    ctx.font='800 '+Math.round(bh*.92)+'px Nunito, system-ui, sans-serif';ctx.textAlign='center';ctx.textBaseline='middle';
    ctx.lineWidth=2.2;ctx.strokeStyle='rgba(8,18,26,.9)';ctx.lineJoin='round';var tx=String(Math.ceil(hv-.001));ctx.strokeText(tx,x,hy+bh/2+.5);ctx.fillStyle='#fff';ctx.fillText(tx,x,hy+bh/2+.5);
    ctx.textBaseline='alphabetic';
    if(u.boss||u.vip){
      var R=bh*.82,bx=hx-R*.95-bh*.3,by=hy+bh/2;
      ctx.save();ctx.translate(bx,by);ctx.lineJoin='round';ctx.lineWidth=2;ctx.strokeStyle='rgba(8,18,26,.95)';
      ctx.fillStyle=u.boss?'#ef6a5a':'#6fd0ff';ctx.beginPath();
      if(u.boss){ctx.moveTo(-R,R*.7);ctx.lineTo(-R,-R*.4);ctx.lineTo(-R*.5,R*.1);ctx.lineTo(0,-R*.8);ctx.lineTo(R*.5,R*.1);ctx.lineTo(R,-R*.4);ctx.lineTo(R,R*.7);ctx.closePath()}
      else{for(var i=0;i<10;i++){var a=-Math.PI/2+i*Math.PI/5,r0=i%2?R*.45:R;ctx.lineTo(Math.cos(a)*r0,Math.sin(a)*r0)}ctx.closePath()}
      ctx.stroke();ctx.fill();ctx.restore();
    }
  };
})();

/* Bozza C: nebbia Blender, un solo velo morbido su tutto il terreno che ondeggia piano; vicino alle tue unita' si vede chiaro. */
(function(){
  var img=new Image();img.src='assets/effetti/eff_nebbia.webp';
  var oc=document.createElement('canvas'),oct=oc.getContext('2d'),mk=document.createElement('canvas'),mkt=mk.getContext('2d'),mkKey='';
  window.FOGFX=function(ctx,lay,seen,tick,W,H){
    if(!img.complete||!img.naturalWidth)return false;
    var d=lay.dpr||1,cw=ctx.canvas.width,ch=ctx.canvas.height;
    if(oc.width!==cw||oc.height!==ch){oc.width=cw;oc.height=ch}
    var X=lay.ox*d,Y=lay.oy*d,MW=lay.cs*W*d,MH=lay.fh*H*d;
    oct.setTransform(1,0,0,1,0,0);oct.globalCompositeOperation='source-over';oct.clearRect(0,0,cw,ch);
    oct.save();
    var T=Math.max(MW,MH)*1.05;
    function layer(sc,ox,oy,al){
      var pat=oct.createPattern(img,'repeat');if(!pat)return;
      var k=T*sc/img.naturalWidth;
      pat.setTransform(new DOMMatrix().translate(X+ox*d,Y+oy*d).scale(k));
      oct.globalAlpha=al;oct.fillStyle=pat;oct.fillRect(0,0,cw,ch)}
    var cs=lay.cs;
    layer(1,Math.sin(tick*.22)*cs*1.6,Math.sin(tick*.13+1)*cs*.25,.95);
    layer(.72,-Math.sin(tick*.17+2)*cs*1.3+cs*2,cs*3+Math.sin(tick*.1)*cs*.2,.7);
    oct.globalAlpha=1;oct.restore();
    // maschera morbida: caselle viste
    var key=W+'x'+H+':'+Array.from(seen).sort().join('|'),R=8;
    if(key!==mkKey){mkKey=key;mk.width=W*R;mk.height=H*R;mkt.clearRect(0,0,mk.width,mk.height);
      mkt.filter='blur('+(R*.4)+'px)';mkt.fillStyle='#fff';
      seen.forEach(function(k){var p=k.split(',');var x=+p[0],y=+p[1];if(x<0||y<0||x>=W||y>=H)return;mkt.fillRect(x*R,y*R,R,R)});
      mkt.filter='none';
      seen.forEach(function(k){var p=k.split(',');var x=+p[0],y=+p[1];if(x<0||y<0||x>=W||y>=H)return;mkt.fillRect(x*R-2,y*R-2,R+4,R+4)})}
    oct.globalCompositeOperation='destination-out';oct.globalAlpha=1;oct.imageSmoothingQuality='high';oct.drawImage(mk,X,Y,MW,MH);
    oct.globalCompositeOperation='source-over';oct.globalAlpha=1;
    ctx.save();ctx.setTransform(1,0,0,1,0,0);ctx.drawImage(oc,0,0);ctx.restore();
    return true};
})();

/* Bozza C: terreno Blender «Alba» (fiori di campo, trifogli, rive di sabbia, ninfee) nei livelli del mondo 1. */
(function(){
  var NAMES=['prato_a','prato_b','stazione_a','stazione_b','bosco_a','bosco_b','lago_a','lago_b','monte_a','monte_b','base_oro','base_blu'];
  var alba={},orig={},cur='std';
  NAMES.forEach(function(n){var im=new Image();im.onload=function(){alba[n]=gpMips(im)};im.src='assets/terreno-alba/terreno_'+n+'.png'});
  function theme(){
    try{
      var w=(g&&g.camp&&started)?String(g.camp.id).split('-')[0]:'0';
      var want=(w==='1'&&NAMES.every(function(n){return alba[n]&&GP.mips[n]}))?'alba':'std';
      if(want===cur)return;
      if(want==='alba')NAMES.forEach(function(n){if(!orig[n])orig[n]=GP.mips[n];GP.mips[n]=alba[n]});
      else NAMES.forEach(function(n){if(orig[n])GP.mips[n]=orig[n]});
      cur=want;GCACHE.clear();GOFF=null;GOFFK='';
    }catch(e){}
  }
  setInterval(theme,250);
})();

/* Bozza C: storia di apertura del mondo, 4 scene illustrate (Blender) con testo. Compare PRIMA del primo livello di ogni mondo che ha le scene
   (ora solo il mondo 1), una volta sola; si rivede da Impostazioni → «Rivedi la storia del mondo 1». */
(function(){
  var STORY={
    1:{n:"Arcipelago dell’Alba",sc:[{"t": "L’alba sulle isole", "x": "Ogni alba il sole risveglia la Rosa dei Venti, l’antica bussola che tiene in equilibrio il meteo di tutte le isole. Chi la sa leggere non teme né la fame né il mare."}, {"t": "Cento isole, un solo vento", "x": "Prati, boschi e piccoli laghi tra i canali. Sulle isole vegliano le stazioni meteo, i fari della Rosa: chi le tiene guida il vento."}, {"t": "Vele nere all’orizzonte", "x": "Ma stamattina la Rosa si è spezzata in dieci schegge e il cielo è impazzito. Il Capitano Burrasca ha rubato la prima e ora vuole anche le stazioni."}, {"t": "La tua isola", "x": "Tu guidi la Compagnia dell’Alba, e Mira, la cartografa, porta la bussola rotta. Raduna i tuoi e riprendi le schegge una a una: si parte da qui."}]},
    2:{n:"Monti della Nebbia",sc:[{"t": "Salita nella nebbia", "x": "Salendo ai monti la mappa di Mira si cancella: la nebbia mangia i sentieri e la lancetta della bussola non sa più dove puntare."}, {"t": "Gli esploratori del posto", "x": "Gli abitanti dei monti non si fidano di nessuno, ma conoscono ogni passaggio. Le loro lanterne sono l’unica luce tra la nebbia."}, {"t": "La Signora della Nebbia", "x": "Su un lago che nessuno ritrova due volte, la Signora della Nebbia custodisce la seconda scheggia e nasconde i monti ai suoi nemici."}, {"t": "Vedere poco, pensare molto", "x": "Per riprenderla dovrai vedere poco e pensare molto: la Compagnia dell’Alba si fida dei suoi esploratori."}]},
    3:{n:"Terre di Fuoco",sc:[{"t": "Il cielo rosso", "x": "Ai piedi del vulcano il cielo diventa rosso e la terra è nera e ancora calda. Il vento porta cenere."}, {"t": "La fucina perduta", "x": "I fabbri del villaggio forgiavano armi con il magma, ma il Re del Vulcano si è preso la loro fucina."}, {"t": "Il Re del Vulcano", "x": "Il Re ha la terza scheggia e vuole far eruttare il vulcano quando decide lui. Sopra la sua testa vola un drago, legato al richiamo della scheggia."}, {"t": "Il fuoco contro il fuoco", "x": "Usa le eruzioni contro di lui e raggiungi il cratere prima che esploda. Il drago, ferito, fuggirà: non è lui il vero nemico."}]},
    4:{n:"Golfo delle Tempeste",sc:[{"t": "La flotta ferma in porto", "x": "La flotta del golfo è ferma: nessuno osa uscire con questo vento."}, {"t": "La vecchia nostromo", "x": "Una vecchia nostromo ti insegna a sfruttare le raffiche per spingere le truppe: il vento non si subisce, si usa."}, {"t": "L’Ammiraglio Fulmine", "x": "L’Ammiraglio Fulmine ha la quarta scheggia e la usa per chiamare i temporali sulle navi nemiche e sulle tue."}, {"t": "Il vento contro di lui", "x": "Per raggiungerlo devi mandare il vento contro di lui."}]},
    5:{n:"Foresta dei Sussurri",sc:[{"t": "Gli alberi che sussurrano", "x": "Nella foresta gli alberi ripetono le tue parole un attimo dopo di te. Mira abbassa la voce e chiude la mappa."}, {"t": "Il Cacciatore", "x": "Il Cacciatore conosce la scorciatoia tra i sentieri, ma ti guida solo finché resti in silenzio."}, {"t": "Il Druido Antico", "x": "Il Druido Antico ha fatto crescere la foresta intorno alla quinta scheggia, e ora il bosco è il suo esercito."}, {"t": "Il bosco ascolta", "x": "Muoviti piano, scegli tu dove combattere e non farti circondare."}]},
    6:{n:"Altopiani del Gelo",sc:[{"t": "La bussola ghiacciata", "x": "La tormenta copre gli altopiani e la bussola di Mira si ghiaccia a metà."}, {"t": "Il Pattinatore", "x": "Il Pattinatore ti mostra come camminare sull’acqua gelata, finché dura."}, {"t": "La Regina del Gelo", "x": "La Regina del Gelo vuole fermare il tempo e tiene la sesta scheggia sotto il ghiaccio."}, {"t": "Quando il gelo finisce", "x": "Quando il gelo finisce i laghi si riaprono: non farti trovare sul ghiaccio."}]},
    7:{n:"Valle dei Tuoni",sc:[{"t": "La valle sotto la pioggia", "x": "Una lunga valle sotto la pioggia: ogni passo affonda nel fango."}, {"t": "I balestrieri della valle", "x": "I balestrieri della valle ti avvisano: i temporali nascondono chi si muove."}, {"t": "Il Signore dei Tuoni", "x": "Il Signore dei Tuoni ha legato la settima scheggia a un menhir che chiama i fulmini. Nel cielo ricompare il drago, richiamato dalla scheggia."}, {"t": "Spegni i menhir", "x": "Devi attraversare la valle e spegnere i menhir uno alla volta."}]},
    8:{n:"Arcipelago Spezzato",sc:[{"t": "L’arcipelago si è spezzato", "x": "L’arcipelago si è spezzato in tante isole: ogni canale è ormai un confine."}, {"t": "I traghettatori", "x": "I traghettatori vendono il passaggio, ma solo a chi sa leggere la marea."}, {"t": "Il Re delle Maree", "x": "Il Re delle Maree usa l’ottava scheggia per alzare e abbassare i canali quando vuole."}, {"t": "Chi tiene i passaggi", "x": "Chi controlla i passaggi controlla tutto: devi tenerli e poi raggiungere il re."}]},
    9:{n:"Cratere Antico",sc:[{"t": "L’aria che brucia", "x": "Il cratere è enorme ed erutta sempre più spesso: l’aria brucia."}, {"t": "Le incisioni dei custodi", "x": "Gli antichi custodi hanno lasciato incisioni che spiegano come incanalare il fuoco."}, {"t": "Il Titano di Magma", "x": "Il Titano di Magma è nato dalla nona scheggia: senza di lei si spegne."}, {"t": "Il fuoco contro di lui", "x": "Il fuoco ferisce tutti: usalo contro di lui."}]},
    10:{n:"Occhio del Ciclone",sc:[{"t": "L’occhio della tempesta", "x": "Al centro di tutte le tempeste c’è un isolotto sospeso, calmo e silenzioso. Qui custodiscono la scheggia più grande."}, {"t": "Tutti insieme", "x": "Qui tornano tutti gli alleati che hai incontrato, per l’ultima battaglia."}, {"t": "Il Signore dei Venti", "x": "Il Signore dei Venti non vuole il potere: ha preso la scheggia più grande per non far sparire il vento. Il drago ferito lo segue ancora."}, {"t": "La Rosa intera", "x": "Rimetti insieme la Rosa: le tempeste restano, ma ora sai leggerle e le isole possono vivere con il vento."}]}
  },SC=[];
  /* scene animate del mondo 1 (Muse): livelli sovrapposti con piccoli movimenti */
  var AN='assets/storia/anim/',ANIM={1:{flags:{1:[378,689],3:[140,786],4:[433,656]},ship:{3:[291,512,1.1,200,316]}}},ptm=[];
  function stopAnim(){ptm.forEach(clearInterval);ptm=[]}
  function stage(w,n,box){
    var cfg=ANIM[w],st=document.createElement('div');st.className='stg';
    var bw=box.clientWidth||412,bh=box.clientHeight||600,sc=Math.max(bw/840,bh/1200);
    st.style.cssText='position:absolute;width:840px;height:1200px;transform-origin:0 0;transform:scale('+sc+');left:'+((bw-840*sc)/2)+'px;top:'+((bh-1200*sc)*0.6)+'px';
    var L=[['cielo',''],['nuvole','drift'],['mare','swell'],['lontano','bob1'],['vicino','bob2']],lay={};
    L.forEach(function(a,k){
      var d=document.createElement('div');d.className='lay '+a[1];d.style.backgroundImage='url('+AN+'s'+n+'_'+a[0]+'.webp)';st.appendChild(d);lay[a[0]]=d;
    });
    var fp=cfg.flags[n];
    if(fp){var fl=document.createElement('div');fl.className='flg';fl.style.cssText='left:'+fp[0]+'px;top:'+fp[1]+'px';lay.vicino.appendChild(fl);
      var fi=0;function nf(){fl.style.backgroundImage='url('+AN+'flag_'+(fi%6+1)+'.webp)';fi++}nf();ptm.push(setInterval(nf,120))}
    var sp=cfg.ship[n];
    if(sp){var sh=document.createElement('div');sh.className='shp';var sz=400*sp[2];sh.style.cssText='left:'+sp[0]+'px;top:'+sp[1]+'px;width:'+sz+'px;height:'+sz+'px';lay.lontano.appendChild(sh);
      var si=0;function ns(){sh.style.backgroundImage='url('+AN+'nave_'+(si%8+1)+'.webp)';si++}ns();ptm.push(setInterval(ns,170))}
    return st;
  }
  /* musica di sottofondo del mondo, in dissolvenza; rispetta «Suoni: spenti» */
  var mus=null,mfade=0;
  function musicStart(w){
    musicStop(true);
    try{if(typeof SND!=='undefined'&&!SND)return;
      var a=new Audio('assets/musica/mondo'+w+'.mp3');a.loop=true;a.volume=0;mus=a;var p=a.play();if(p&&p.catch)p.catch(function(){});
      clearInterval(mfade);mfade=setInterval(function(){if(!mus){clearInterval(mfade);return}mus.volume=Math.min(.55,mus.volume+.03);if(mus.volume>=.55)clearInterval(mfade)},120)}catch(e){}
  }
  function musicStop(now){
    clearInterval(mfade);var a=mus;mus=null;if(!a)return;
    if(now){try{a.pause()}catch(e){}return}
    mfade=setInterval(function(){try{a.volume=Math.max(0,a.volume-.06);if(a.volume<=0){clearInterval(mfade);a.pause()}}catch(e){clearInterval(mfade)}},90);
  }
  var ov=null,i=0,tmr=0,onEnd=null,W=1;
  function build(){
    ov=document.createElement('div');ov.id='storyOv';
    ov.innerHTML='<div class="simg"><div class="sbg a"></div><div class="sbg b"></div></div><div class="scard"><div class="sw">Mondo 1 · Arcipelago dell’Alba</div><div class="st"></div><div class="sx"></div><div class="srow"><div class="sdots"></div><div><button class="sskip" type="button">Salta</button><button class="snext" type="button">Avanti</button></div></div></div>';
    document.body.appendChild(ov);
    ov.querySelector('.snext').onclick=function(){show(i+1)};
    ov.querySelector('.sskip').onclick=close;
  }
  function show(n){
    if(n>=SC.length){close();return}
    i=n;var s=SC[n],bgs=ov.querySelectorAll('.sbg'),cur=bgs[n%2],old=bgs[(n+1)%2];
    stopAnim();cur.innerHTML='';
    if(ANIM[W]){cur.style.backgroundImage='none';cur.appendChild(stage(W,n+1,cur))}
    else cur.style.backgroundImage='url(assets/storia/mondo'+W+'_'+(n+1)+'.webp)';
    cur.classList.remove('on');void cur.offsetWidth;cur.classList.add('on');old.classList.remove('on');
    var x=ov.querySelector('.sx');x.style.opacity=0;
    var o2=ov;setTimeout(function(){if(!o2)return;o2.querySelector('.st').textContent=s.t;x.textContent=s.x;x.style.opacity=1},220);
    ov.querySelectorAll('.sdots i').forEach(function(d,k){d.classList.toggle('on',k===n)});
    ov.querySelector('.snext').textContent=n===SC.length-1?'Inizia':'Avanti';
  }
  function close(){
    try{localStorage.setItem('isole-story-'+W,'1')}catch(e){}
    stopAnim();musicStop();if(!ov)return;ov.classList.remove('on');var o=ov,cb=onEnd;ov=null;onEnd=null;setTimeout(function(){o.remove()},500);
    if(cb)try{cb()}catch(e){}
  }
  window.StoryW1=function(w,cb){
    if(ov)return;W=w||1;onEnd=cb||null;build();SC=STORY[W].sc;ov.querySelector('.sw').textContent='Mondo '+W+' · '+STORY[W].n;musicStart(W);requestAnimationFrame(function(){ov.classList.add('on')});ov.querySelector('.sdots').innerHTML=SC.map(function(){return'<i></i>'}).join('');show(0);
  };
  // prima del primo livello di un mondo con storia: mostra le scene, poi parte il livello
  (function hook(){
    var I=window.IAV;if(!I||!I.startLevel){setTimeout(hook,300);return}
    var orig=I.startLevel;
    I.startLevel=function(def,opt){
      try{
        var m=/^(\d+)-1$/.exec(def&&def.id||''),w=m&&+m[1],seen=false;
        try{seen=localStorage.getItem('isole-story-'+w)==='1'}catch(e){}
        if(m&&STORY[w]&&!seen&&!ov){var self=this,a=arguments;window.StoryW1(w,function(){orig.apply(self,a)});return}
      }catch(e){}
      return orig.apply(this,arguments);
    };
  })();
  // tasto nelle Impostazioni
  function addBtn(){
    var box=null;document.querySelectorAll('details.dt').forEach(function(d){var m=d.querySelector('summary');if(m&&/Impostazioni/.test(m.textContent))box=d.querySelector('.dtb')});if(!box||document.getElementById('bStory'))return;
    var w=document.createElement('div');w.id='bStory';w.style.cssText='margin:8px 0';w.innerHTML='<div style="font:700 13px system-ui;margin-bottom:6px">Rivedi la storia del mondo</div>';
    var r=document.createElement('div');r.style.cssText='display:flex;flex-wrap:wrap;gap:6px';
    for(var k=1;k<=10;k++)(function(k){var b=document.createElement('button');b.className='btn alt';b.type='button';b.style.cssText='min-height:44px;min-width:44px;padding:0 10px';b.textContent=k;b.onclick=function(){window.StoryW1(k)};r.appendChild(b)})(k);
    w.appendChild(r);box.appendChild(w);
  }
  setTimeout(addBtn,1500);
})();

/* Bozza C: HUD compatto, minimappa che salta, frecce per nemici e stazioni fuori vista, tasti zoom sopra la mappa. */
(function(){
  document.body.classList.add('bzc');
  function init(){
    var st=document.getElementById('stage'),zb=document.getElementById('zoomBox');
    if(!st||!zb||document.getElementById('mmx'))return setTimeout(init,500);
    zb.classList.add('inmap');st.appendChild(zb);
    var ov=document.createElement('canvas');ov.id='mmx';st.appendChild(ov);
    var mm=document.createElement('canvas');mm.id='mmap';st.appendChild(mm);
    var o=ov.getContext('2d'),m=mm.getContext('2d'),MS=84;
    function jump(e){
      var r=mm.getBoundingClientRect(),p=e.touches?e.touches[0]:e,k=r.width/W;
      var x=(p.clientX-r.left)/k,y=(p.clientY-r.top)/k,cs=lay.cs;
      cam.ox=lay.cw/2-x*cs;cam.oy=lay.ch/2-y*cs;camClamp();camLayout();e.preventDefault();e.stopPropagation();
    }
    var dn=false;
    mm.addEventListener('pointerdown',function(e){dn=true;mm.setPointerCapture(e.pointerId);jump(e)});
    mm.addEventListener('pointermove',function(e){if(dn)jump(e)});
    mm.addEventListener('pointerup',function(){dn=false});
    function arrow(x,y,a,col){o.save();o.translate(x,y);o.rotate(a);o.fillStyle=col;o.strokeStyle='rgba(0,0,0,.6)';o.lineWidth=2;
      o.beginPath();o.moveTo(10,0);o.lineTo(-7,-8);o.lineTo(-7,8);o.closePath();o.stroke();o.fill();o.restore()}
    function loop(){
      try{
        var show=cam.z>1.02&&typeof g!=='undefined'&&g&&g.units&&st.offsetParent!==null;
        mm.style.display=show?'block':'none';
        var d=lay.dpr||1,w=lay.cw,h=lay.ch;
        if(ov.width!==Math.round(w*d)){ov.width=Math.round(w*d);ov.height=Math.round(h*d)}
        o.setTransform(d,0,0,d,0,0);o.clearRect(0,0,w,h);
        if(show){
          var cs=lay.cs,k=MS/Math.max(W,H),mw=Math.round(W*k),mh=Math.round(H*k);
          if(mm.width!==mw*2){mm.width=mw*2;mm.height=mh*2;mm.style.width=mw+'px';mm.style.height=mh+'px'}
          m.setTransform(2,0,0,2,0,0);m.clearRect(0,0,mw,mh);
          m.fillStyle='rgba(60,120,90,.35)';m.fillRect(0,0,mw,mh);
          var dot=function(x,y,c,r){m.fillStyle=c;m.beginPath();m.arc((x+.5)*k,(y+.5)*k,r,0,7);m.fill()};
          STATIONS.forEach(function(s){dot(s.x,s.y,'#f5c542',2.6)});
          g.units.forEach(function(u){if(u.o===0)dot(u.x,u.y,'#4aa3ff',2.2);else if(sees(g,0,u))dot(u.x,u.y,'#ff5a4f',2.2)});
          m.strokeStyle='#fff';m.lineWidth=1.2;
          m.strokeRect(-lay.ox/cs*k,-lay.oy/cs*k,w/cs*k,h/cs*k);
          var out=function(x,y,col){
            var px=lay.ox+(x+.5)*cs,py=lay.oy+(y+.5)*cs,M=16;
            if(px>=M&&px<=w-M&&py>=M&&py<=h-M)return;
            var cx=w/2,cy=h/2,dx=px-cx,dy=py-cy,s=Math.min((w/2-M)/Math.abs(dx||1e-6),(h/2-M)/Math.abs(dy||1e-6));
            arrow(cx+dx*s,cy+dy*s,Math.atan2(dy,dx),col)};
          STATIONS.forEach(function(s){out(s.x,s.y,'#f5c542')});
          g.units.forEach(function(u){if(u.o===1&&sees(g,0,u))out(u.x,u.y,'#ff5a4f')});
        }
      }catch(e){}
      setTimeout(loop,120);
    }
    window.dispatchEvent(new Event('resize'));
    loop();
  }
  setTimeout(init,800);
})();

/* Bozza C: laghi e fiumi che si uniscono (16 tessere di Muse: terreno_lago_m00..15). Attivo solo se le tessere esistono. */
(function(){var im=new Image();im.onload=function(){window.LAGO16=true};im.src='assets/terreno-v2/terreno_lago_m15.png'})();

/* Bozza C: terreno continuo (niente solchi tra le caselle) con griglia sottile ma ben leggibile. */
window.ORGON=true;try{window.GRIDX=true;if(LS.get('isole-look')===null)LOOK=5}catch(e){} // acqua organica di Muse (laghi e fiumi di forma libera)
