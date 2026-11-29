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
      mkt.filter='blur('+(R*.55)+'px)';mkt.fillStyle='#fff';
      seen.forEach(function(k){var p=k.split(',');var x=+p[0],y=+p[1];if(x<0||y<0||x>=W||y>=H)return;mkt.fillRect(x*R+1,y*R+1,R-2,R-2)});
      mkt.filter='none'}
    oct.globalCompositeOperation='destination-out';oct.globalAlpha=.97;oct.imageSmoothingQuality='high';oct.drawImage(mk,X,Y,MW,MH);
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
  var STORY={1:'Arcipelago dell’Alba'},SC=[
    {t:'L’alba sulle isole',x:'Ogni alba il sole risveglia la Rosa dei Venti, l’antica bussola che tiene in equilibrio il meteo di tutte le isole. Chi la sa leggere non teme né la fame né il mare.'},
    {t:'Cento isole, un solo vento',x:'Prati, boschi e piccoli laghi tra i canali. Sulle isole vegliano le stazioni meteo, i fari della Rosa: chi le tiene guida il vento.'},
    {t:'Vele nere all’orizzonte',x:'Ma stamattina la Rosa si è spezzata in dieci schegge e il cielo è impazzito. Il Capitano Burrasca ha rubato la prima e ora vuole anche le stazioni.'},
    {t:'La tua isola',x:'Tu guidi la Compagnia dell’Alba, e Mira, la cartografa, porta la bussola rotta. Raduna i tuoi e riprendi le schegge una a una: si parte da qui.'}
  ];
  var ov=null,i=0,tmr=0,onEnd=null,W=1;
  function build(){
    ov=document.createElement('div');ov.id='storyOv';
    ov.innerHTML='<div class="simg"><div class="sbg a"></div><div class="sbg b"></div></div><div class="scard"><div class="sw">Mondo 1 · Arcipelago dell’Alba</div><div class="st"></div><div class="sx"></div><div class="srow"><div class="sdots"></div><div><button class="sskip" type="button">Salta</button><button class="snext" type="button">Avanti</button></div></div></div>';
    document.body.appendChild(ov);
    ov.querySelector('.sdots').innerHTML=SC.map(function(){return'<i></i>'}).join('');
    ov.querySelector('.snext').onclick=function(){show(i+1)};
    ov.querySelector('.sskip').onclick=close;
  }
  function show(n){
    if(n>=SC.length){close();return}
    i=n;var s=SC[n],bgs=ov.querySelectorAll('.sbg'),cur=bgs[n%2],old=bgs[(n+1)%2];
    cur.style.backgroundImage='url(assets/storia/mondo'+W+'_'+(n+1)+'.webp)';
    cur.classList.remove('on');void cur.offsetWidth;cur.classList.add('on');old.classList.remove('on');
    var x=ov.querySelector('.sx');x.style.opacity=0;
    var o2=ov;setTimeout(function(){if(!o2)return;o2.querySelector('.st').textContent=s.t;x.textContent=s.x;x.style.opacity=1},220);
    ov.querySelectorAll('.sdots i').forEach(function(d,k){d.classList.toggle('on',k===n)});
    ov.querySelector('.snext').textContent=n===SC.length-1?'Inizia':'Avanti';
  }
  function close(){
    try{localStorage.setItem('isole-story-'+W,'1')}catch(e){}
    if(!ov)return;ov.classList.remove('on');var o=ov,cb=onEnd;ov=null;onEnd=null;setTimeout(function(){o.remove()},500);
    if(cb)try{cb()}catch(e){}
  }
  window.StoryW1=function(w,cb){
    if(ov)return;W=w||1;onEnd=cb||null;build();ov.querySelector('.sw').textContent='Mondo '+W+' · '+STORY[W];requestAnimationFrame(function(){ov.classList.add('on')});show(0);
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
    var b=document.createElement('button');b.className='btn alt';b.id='bStory';b.type='button';b.style.minHeight='44px';b.textContent='Rivedi la storia del mondo 1';
    b.onclick=function(){window.StoryW1(1)};box.appendChild(b);
  }
  setTimeout(addBtn,1500);
})();
