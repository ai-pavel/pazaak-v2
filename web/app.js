'use strict';
const $=id=>document.getElementById(id);
const modes=['Быстрая игра','Партия','Чемпионат','Кубок'];
const key='pazaak.web.v1', starter=[13,14,15,16,17,18,19,20,21,23];
let call,state,p,mode=0,page='home',pool=[],saving=true,sound=true,music=true;
function notice(message){$('notice').textContent=message}
function save(){
  if(!saving)return;
  try{localStorage.setItem(key,JSON.stringify({profile:p,sound,music}))}
  catch{saving=false;notice('Браузер не разрешил сохранение. Прогресс останется до закрытия вкладки.')}
}
function update(cmd=0,a=0,b=0){
  state=call(cmd,mode,a,b);p=state.profile
}
const run=()=>p.runs[modes[mode]];
const track=new Audio(assets.music);track.loop=true;track.volume=.32;
const clips={};
function cue(name){
  if(!sound)return;
  const clip=clips[name]??=new Audio(assets[name]);
  clip.volume=name==='Scroll'?.16:.7;clip.currentTime=0;
  clip.play().catch(()=>notice('Браузер не смог воспроизвести эффект.'))
}
const syncMusic=musicController(track,()=>music,()=>.32,()=>notice('Не удалось включить музыку.'));
function audio(){
  for(const [id,on,title] of [['sound',sound,'Звук'],['music',music,'Музыка']]){
    $(id).textContent=title+(on?' вкл.':' выкл.');$(id).setAttribute('aria-pressed',on)
  }
  syncMusic()
}
function esc(s){return String(s).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;')}
const nameOf=i=>esc(p.names[i]);
const btn=(text,act,cls='',extra='')=>'<button class="'+cls+'" data-do="'+act+'" '+extra+'>'+esc(text)+'</button>';
const panel=(title,body)=>'<section class="panel"><h2>'+title+'</h2>'+body+'</section>';
function menu(){
  return '<section class="home"><div class="balance"><span>Кредиты <b>'+p.credits+'</b></span><span>Рейтинг <b>'+state.rating+'</b></span></div>'+
    modes.map((m,i)=>btn(m+(p.runs[m]&&!p.runs[m].finished?' · '+(i?state.titles[m]:'Продолжить'):i&&p.runs[m]?' · Итоги':''),'mode:'+i)).join('')+'</section>'
}
function stats(){
  return panel('Рейтинг · '+state.rating,'<p>Баланс <b>'+p.credits+' кр.</b></p>'+[p.bets,p.leagues,p.cups].map((r,i)=>'<div class="line">'+modes[i+1]+'<span>Побед '+r.won+' из '+r.played+'</span></div>').join('')+'<p>Быстрые игры не учитываются.</p>'+btn('В меню','home'))
}
function setup(){
  const r=run(),head=modes[mode];
  if(!r){
    const max=Math.min(p.credits,10000);
    if(mode===1)return panel(head,max<1?'<p>Нет кредитов для ставки. В чемпионат можно вступить в долг.</p>':
      '<p>Выберите соперника</p><select id="rival" aria-label="Соперник">'+p.names.slice(1).map((n,i)=>'<option value="'+(i+1)+'">'+esc(n)+'</option>').join('')+'</select>'+
      '<p>Ставка от 1 до '+max+' кр.</p><div class="row"><input aria-label="Ставка" id="stake" type="number" min="1" max="'+max+'" value="'+Math.min(100,max)+'" required>'+btn('Играть','enter','primary')+'</div>')
    const league=mode===2;
    return panel(head,'<p>На счету <b>'+p.credits+' кр.</b></p>'+(league?
      '<p>16 участников · 15 дней</p><p>По одной партии с каждым соперником.<br>За победу вы получите 300 кредитов, за первое место ещё 3 000.</p><p>Можно участвовать в долг.</p>':
      '<p>16 участников · 4 тура на вылет</p><p>В каждом туре выиграйте две партии из трёх.<br>Победитель кубка получит 50 000 кредитов.</p>')+
      (!league&&p.credits<5000?'<p>Для взноса не хватает '+(5000-p.credits)+' кр.</p>':btn(league?'Вступить за 1 000 кр.':'Вступить за 5 000 кр.','enter','primary')))
  }
  let lines='';
  if(mode===2)lines='<div class="cols">'+state.ranks.map((id,i)=>'<div class="line '+(id?'':'me')+'">'+(i+1)+'. '+nameOf(id)+'<b>'+r.points[id]+'</b></div>').join('')+'</div>';
  if(mode===3)lines=r.order.slice(0,r.order.length/2).map((id,i)=>'<div class="line '+(id?'':'me')+'">'+nameOf(id)+'<b>'+(i?'—':r.series.join(' : '))+'</b>'+nameOf(r.order.at(-1-i))+'</div>').join('');
  return panel(head+' · '+esc(state.titles[head]),'<i>'+esc(r.note)+'</i>'+lines+'<p>Соперник · '+nameOf(r.order.at(-1))+' &nbsp; Баланс · '+p.credits+' кр.</p>'+
    (r.finished?btn('Завершить','finish','primary'):btn(r.game?'Продолжить':'Играть','start','primary')))
}
const reversible=id=>(id>=13&&id<=19)||id===23;
function card(c,choice=false){
  const {id,value:v}=c;
  const art=id===0?'GEN':id>=19?'GOLD':(reversible(id)?'DBL':'')+(v<0?'NEG':'POS');
  let face=({20:'D',21:'2&4',22:'3&6'})[id]??((id&&v>0?'+':'')+v+(id===19?'T':''));
  if(choice&&reversible(id))face=id===23?'±1/2':'±'+face.slice(1);
  return [face,'CARD_'+art]
}
function deck(){
  let html='';
  for(let id=1;id<=23;id++){
    const [face,art]=card({id,value:id>=19?1:((id-1)%6+1)*(id>=7&&id<=12?-1:1)},true);
    html+=btn(face,'pick:'+id,'card'+(pool.includes(id)?' chosen':''),'aria-pressed="'+pool.includes(id)+'" style="--art:var(--'+art+')"')
  }
  return panel('Колода · '+pool.length+' из 10','<div class="cards">'+html+'</div><div class="row">'+btn('Очистить','clear')+btn('Стандартная','reset')+btn('Начать быструю игру','use','primary',pool.length===10?'':'disabled')+'</div><p>В новую партию попадут четыре случайные карты из выбранных.</p>')
}
function table(){
  const r=run(),g=r.game,[a,b]=g.sides,over=g.wins.includes(3);
  const score=s=>s.table.reduce((n,c)=>n+c.value,0);
  let html='<section class="table">',mobile='';
  function place(x,y,w,h,text,act='',cls='',art='',hint=''){
    const tag=act?'button':'span';
    const style='left:'+x/7.34+'%;top:'+y/5.5+'%;width:'+w/7.34+'%;height:'+h/5.5+'%;'+(art?'--art:var(--'+art+');background-image:var(--art);background-size:100% 100%;':'');
    html+='<'+tag+' class="'+cls+'" style="'+style+'" '+(act?'data-do="'+act+'"':'')+(hint?' title="'+hint+'" aria-label="'+hint+'"':'')+'>'+esc(text)+'</'+tag+'>'
  }
  place(100,10,534,25,state.titles[modes[mode]],'','title');
  g.sides.forEach((s,i)=>{
    place(i?421:125,56,187,22,i?(mode?p.names[r.order.at(-1)]:'Соперник'):'Вы');
    place(i?371:322,57,40,25,score(s),'','score'+(score(s)>20?' danger':''));
    place(i?615:84,56,34,37,g.wins[i],'','score');
    for(let j=0;j<g.wins[i];j++)place(i?630:86,124+28*j,19,25,'','','','WIN');
    s.table.forEach((c,j)=>{
      const [face,art]=card(c);
      place((i?[395,464,532]:[143,211,280])[j%3],92+78*Math.floor(j/3),60,74,c.id===20?'D '+c.value:face,'','card',art)
    });
    s.hand.forEach((c,j)=>{
      if(!c)return;
      const x=(i?[386,455,523,592]:[83,152,220,290])[j];
      if(i)return place(x,349,60,74,'','','card','CARD_BACK');
      const [face,art]=card(c),active=!g.result&&!s.used&&!s.passed;
      place(x,349,60,74,face,active?'play:'+j:'','card',art);
      if(active&&reversible(c.id)){
        place(x+7,428,20,20,'','flip:'+j,'flip','ROT_PN','Сменить знак карты '+(j+1));
        mobile+=btn('± карта '+(j+1),'flip:'+j)
      }
      if(active&&c.id===23){
        place(x+33,428,20,20,'','swap:'+j,'flip','ROT_NOM','Сменить номинал');
        mobile+=btn('1 / 2','swap:'+j)
      }
    })
  });
  const message=g.result||(score(a)>20?'Перебор':a.used?'Карта сыграна':'Ваш ход');
  place(83,325,266,19,message);
  place(385,325,267,19,'Сет '+g.round+' · '+(b.passed?'Соперник пасует':'До трёх побед'));
  const next=g.result?(over?'Итоги':'Следующий сет'):'Конец хода';
  place(386,454,g.result?265:128,21,next,'next');
  if(!g.result)place(524,454,127,21,'Пас','pass');
  place(386,479,265,21,mode?'Баланс · '+p.credits+' кр.':'Выбрать колоду',mode?'':'deck');
  place(0,519,734,25,'1–4   Сыграть карту      ·      Пробел   Продолжить      ·      P   Пас');
  return html+'</section><div class="mobile"><b>'+esc(message)+' · '+score(a)+' : '+score(b)+'</b>'+mobile+btn(next,'next')+(g.result?'':btn('Пас','pass'))+'</div>'
}
const rules='Наберите больше очков, чем соперник, не превышая 20. Три выигранных сета приносят победу в партии. При ничьей играется ещё один сет. Девять карт без перебора дают автоматическую победу.\n\nВ начале хода приходит одна карта. Можно добавить одну карту из руки. Четыре карты руки выдаются на всю партию. Нажмите на карту, чтобы сыграть её. Стрелки под картой меняют знак или номинал.\n\n«Конец хода» передаёт ход сопернику. «Пас» фиксирует ваш результат до конца сета. При 20 очках пас автоматический.\n\n±1T даёт преимущество при ничьей. D удваивает последнюю карту. 2&4 и 3&6 меняют знак соответствующих положительных карт на вашей стороне. ±1/2 позволяет выбрать +1, −1, +2 или −2.\n\nВ платных режимах после последнего сета нажмите «Итоги» для расчёта результата.';
function render(){
  const nav=document.querySelector('nav');
  if(nav.dataset.return){
    const back=page==='home';
    const control=document.createElement(back?'a':'button');
    control.textContent='‹ Меню';
    if(back)control.href=nav.dataset.return;
    else control.dataset.do='home';
    nav.firstElementChild.replaceWith(control);
  }
  $('view').innerHTML=({home:menu,stats,setup,table,deck})[page]();
  save()
}
function act(action){
  if(!state)return;
  const [op,param]=action.split(':'),i=Number(param);
  if(op==='music')music=!music;
  if(op==='sound')sound=!sound;
  if(op==='sound'||op==='music')audio();
  let effect='Click';
  try{
    switch(op){
      case 'home':page='home';break;
      case 'sound':case 'music':save();cue('Click');return;
      case 'rules':case 'about':
        $('heading').textContent=op==='rules'?'Правила':'О программе';
        $('info').textContent=op==='rules'?rules:assets.about+'\n\nВеб-версия · Swift / WebAssembly';
        $('modal').showModal();cue('Click');return;
      case 'stats':page='stats';break;
      case 'deck':pool=[...p.pool];page='deck';break;
      case 'pick':if(pool.includes(i))pool=pool.filter(n=>n!==i);else if(pool.length<10)pool.push(i);else effect='Error';break;
      case 'reset':pool=[...starter];break;
      case 'clear':pool=[];break;
      case 'use':update(11,pool);mode=0;update(2);update(3);page='table';effect='Newcard';break;
      case 'mode':
        mode=i;
        if(!mode){
          if(run()?.finished)update(10);
          if(!run())update(2);
          update(3);page='table';effect='Newcard'
        }
        else page='setup';
        break;
      case 'enter':
        if(mode===1){
          if(!$('stake').reportValidity())return;
          update(2,Number($('rival').value),Number($('stake').value));update(3);page='table';effect='Newcard'
        }else update(2);
        break;
      case 'start':update(3);page='table';effect='Newcard';break;
      case 'finish':update(10);page='home';break;
      default:{
        if(page!=='table')return;
        const old=run().game;
        const cmd={next:old.result?9:4,pass:5,play:6,flip:7,swap:8}[op];
        if(!cmd||old.result&&cmd!==9)return;
        update(cmd,i||0);
        if(run().game==null){if(!mode)update(10);page=mode?'setup':'home';break}
        const g=run().game;
        if(g.result){
          const won=g.wins[0]>old.wins[0];
          effect=g.result==='Ничья'?'Nextplayer':(won?'Win':'Lose')+(g.wins.includes(3)?'match':'set')
        }else if(cmd===6)effect='Playcard';
        else if(cmd===9)effect='Newcard';
        else if(cmd<6)effect=g.sides[0].table.reduce((sum,c)=>sum+c.value,0)>20?'Over':'Nextplayer'
      }
    }
    cue(effect);render()
  }catch(e){notice(e.message);cue('Error');console.error(e)}
}
document.addEventListener('click',e=>{
  const button=e.target.closest('[data-do]');
  if(button&&!button.disabled)act(button.dataset.do)
});
document.addEventListener('mouseover',e=>{
  if(page==='home'&&e.target.closest('.home button')&&!track.paused)cue('Scroll')
});
document.addEventListener('keydown',e=>{
  if(e.repeat||e.ctrlKey||e.altKey||e.metaKey||$('modal').open)return;
  if(e.key==='Escape')return act('home');
  if(page!=='table')return;
  if(/^Digit[1-4]$/.test(e.code))act('play:'+(Number(e.code.slice(-1))-1));
  if(e.code==='Space'||e.code==='Enter'){e.preventDefault();act('next')}
  if(e.code==='KeyP')act('pass')
});
async function boot(){
  let saved;
  try{
    saved=JSON.parse(localStorage.getItem(key));
    sound=saved?.sound??true;
    music=saved?.music??true
  }catch{saving=false;notice('Сохранение недоступно. Игра работает до закрытия вкладки.')}
  audio();
  for(const [key,data] of Object.entries(assets))if(data.startsWith('data:image/'))document.documentElement.style.setProperty('--'+key,'url("'+data+'")');
  const raw=Uint8Array.from(atob(assets.wasm),x=>x.charCodeAt(0));
  const stream=new Blob([raw]).stream().pipeThrough(new DecompressionStream('gzip'));
  call=await engine(await new Response(stream).arrayBuffer());
  update();
  try{if(saved)update(1,saved.profile)}
  catch{saving=false;notice('Не удалось открыть профиль. Сохранение отключено.')}
  render()
}
boot().catch(e=>{notice('Не удалось запустить игру. Откройте файл в современном браузере. '+e.message);console.error(e)})
