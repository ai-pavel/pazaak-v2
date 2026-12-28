const $=id=>document.getElementById(id);
const key='pazaak.web.v2', modes=['Быстрая игра','Партия','Чемпионат','Кубок'];
const starter=[13,14,15,16,17,18,19,20,21,23];
const musicTrack=new Audio(assets.music), clips={};
musicTrack.loop=true;
let call,state,p,mode=0,page='home',draft=[],rival=1,stake=100,saving=true;
const settings={lang:'en',sound:true,music:true,volume:35};
const t=(en,ru)=>settings.lang==='en'?en:ru;
const modeName=i=>t(['Quick play','Wager match','Championship','Cup'][i],modes[i]);
const run=()=>p.runs[modes[mode]];
const esc=s=>String(s).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;');
const nameOf=i=>i?esc(p.names[i]):t('You','Вы');
const fmt=n=>n.toLocaleString(settings.lang);
const cr=n=>fmt(n)+t(' cr',' кр.');
const score=s=>s.table.reduce((n,c)=>n+c.value,0);
function btn(action,label,cls='',extra=''){
  return '<button type="button" data-do="'+action+'" class="'+cls+'" '+extra+'>'+label+'</button>'
}
const link=(act,id,label)=>btn(act,icon(id)+label,'plain');
function tool(act,on,label){
  return btn(act,icon(act),'tool','title="'+label+'" aria-label="'+label+'" aria-pressed="'+on+'"')
}
function notify(text){$('notice').textContent=text;clearTimeout(notify.timer);notify.timer=setTimeout(()=>$('notice').textContent='',4500)}
let cupHistory={};
function update(cmd=0,a=0,b=0){
  const previous=p?.runs[modes[3]];
  state=call(cmd,mode,a,b);
  p=state.profile;
  const cup=p.runs[modes[3]];
  if(!cup||!previous)cupHistory={};
  else if(cup.stage>previous.stage){
    cupHistory[previous.stage]={order:previous.order,series:[2,previous.series[1]]}
  }
}
function save(){
  if(!saving)return;
  try{localStorage.setItem(key,JSON.stringify({profile:p,settings,cupHistory}))}
  catch{saving=false;notify(t('Browser storage unavailable. Progress is temporary.','Сохранения недоступны. Прогресс временный.'))}
}
function cue(name){
  if(!settings.sound)return;
  const clip=clips[name]??=new Audio(assets[name]);
  clip.volume=name==='Scroll'?.12:.62;clip.currentTime=0;
  clip.play().catch(()=>{})
}
const playMusic=musicController(musicTrack,()=>settings.music,()=>settings.volume/100,
  ()=>notify(t('Music playback failed.','Не удалось включить музыку.')));
function title(r,i=mode){
  if(!r)return modeName(i);
  if(r.finished)return t('Results','Итоги');
  if(i===1)return t('Wager ','Ставка ')+cr(r.stake);
  if(i===2)return t('Day ','День ')+r.stage+' / 15';
  if(i===3)return t(['Round of 16','Quarterfinal','Semifinal','Final'],['1/8 финала','Четвертьфинал','Полуфинал','Финал'])[r.stage-1]+' · '+r.series.join(' : ');
  return modeName(i)
}
function note(r){
  if(!r.note)return '';
  return esc(t(r.note.replace('Победа','Victory').replace('Поражение','Defeat').replace('Место','Place').replace('Кубок выигран!','Cup won!').replace('Выбывание из кубка','Eliminated from the cup').replace('Тур выигран','Round won').replaceAll('кр.','cr'),r.note))
}
function avatar(id){
  const asset=id?p.names[id].toUpperCase().replace(/[^A-Z0-9]/g,''):'PLAYER';
  return '<img class="avatar" alt="" src="'+assets[asset]+'">'
}
function warnBeforeUnload(event){
  event.preventDefault();
  event.returnValue=true;
}

let installRequest;
function showInstall(){
  const button=$('install');
  if(button)button.hidden=!installRequest||page!=='home';
}
window.addEventListener('beforeinstallprompt',event=>{
  event.preventDefault();
  installRequest=event;
  showInstall();
});
window.addEventListener('appinstalled',()=>{
  installRequest=null;
  showInstall();
});
async function installGame(){
  const request=installRequest;
  if(!request)return;
  installRequest=null;
  showInstall();
  try{await request.prompt()}
  catch{notify(t('Use the browser menu to install.','Установите игру через меню браузера.'))}
}
if(window.isSecureContext && location.protocol!=='file:' && 'serviceWorker' in navigator){
  navigator.serviceWorker.register('./sw.js').catch(error=>{
    console.warn('Pazaak offline cache:',error);
    notify(t('Offline mode unavailable.','Автономный режим недоступен.'));
  });
}
function bars(){
  const home=page==='home';
  $('top').innerHTML=(home?'<div class="brand">'+emblem+'<span>'+t('Remastered','Переиздание')+' · V2</span></div>':link('home','back',t('Main menu','Главное меню')))+
    '<div class="tools">'+btn('lang','EN <span>/</span> RU','language','aria-label="English / Русский"')+
    tool('sound',settings.sound,t('Sound effects','Звуковые эффекты'))+tool('music',settings.music,t('Music','Музыка'))+
    '<input type="range" id="volume" aria-label="'+t('Music volume','Громкость музыки')+'" min="0" max="100" value="'+settings.volume+'"></div>';
  $('top').querySelector('.language').innerHTML='<b class="'+t('on','')+'">EN</b> / <b class="'+t('','on')+'">RU</b>';
  $('foot').innerHTML='<div class="links">'+link('rules','rules',t('How to play','Правила'))+
    '<a href="pazaak-v1/index.html">'+icon('rewind')+t('Classic version','Классическая версия')+'</a></div>'+
    btn('install',t('Install game','Установить игру'),'','id="install" hidden')+
    '<div class="track">'+icon('audio')+'Smuggler’s Moon</div>'
  showInstall();
}
function home(){
  const hints=[t('Play the droid without a wager.','Сыграть с дроидом без ставки.'),
    t('Choose an opponent and a wager.','Выбрать соперника и сделать ставку.'),
    t('Face all 15 opponents.','Сыграть со всеми 15 соперниками.'),
    t('Enter the knockout tournament.','Пройти турнир на выбывание.')];
  const buttons=['quick','bet','league','cup'].map((id,i)=>{
    const r=p.runs[modes[i]],open=r&&!r.finished;
    const hint=open?t('Resume','Продолжить')+(i?' · '+title(r,i):''):hints[i];
    return btn('mode:'+i,modeArt(id)+'<span>'+modeName(i)+'</span>','mode'+(open?' active':''),'aria-description="'+esc(hint)+'"')
  }).join('');
  return '<section class="home"><h1>PAZAAK</h1><div class="subtitle">'+t('Smuggler’s Moon','Луна контрабандистов')+'</div>'+
    '<div class="wallet">'+icon('coin')+cr(p.credits)+'<span></span>'+icon('score')+t('Rating ','Рейтинг ')+fmt(state.rating)+'</div>'+
    '<div class="choices">'+buttons+'</div><div class="hint">'+t('Choose a card to play.','Выберите карту, чтобы начать игру.')+'</div>'+
    '<div class="extras">'+link('deck','deck',t('Side deck','Колода'))+link('stats','league',t('Statistics','Статистика'))+'</div></section>'
}
const participant=id=>'<span class="participant">'+avatar(id)+nameOf(id)+'</span>';
const panel=(heading,body)=>'<section class="panel"><h2>'+heading+'</h2>'+body+'</section>';
function stats(){
  return panel(t('Statistics','Статистика'),'<p>'+t('Rating','Рейтинг')+' <b>'+fmt(state.rating)+'</b> &nbsp; · &nbsp; '+cr(p.credits)+'</p>'+
    '<div class="stat line"><span>'+t('Mode','Режим')+'</span><span>'+t('Played','Сыграно')+'</span><span>'+t('Won','Побед')+'</span></div>'+
    [p.bets,p.leagues,p.cups].map((r,i)=>'<div class="stat line"><span>'+modeName(i+1)+'</span>'+r.played+'<b>'+r.won+'</b></div>').join('')+
    '<p>'+t('Quick play does not affect your record.','Быстрые игры не учитываются.')+'</p>')
}
// The engine pairs the first entry with the last and keeps winners in pair order.
function cupBracket(r){
  const rounds=t(['Round of 16','Quarterfinal','Semifinal','Final'],['1/8 финала','1/4 финала','1/2 финала','Финал']);
  function duel(stage,index){
    const round=stage===r.stage?r:cupHistory[stage];
    if(!round)return '<div class="duel empty" aria-hidden="true"><div>—</div><div>—</div></div>';
    const ids=[round.order[index],round.order.at(-1-index)];
    const next=stage+1===r.stage?r:cupHistory[stage+1];
    const winner=stage<r.stage?next?.order[index]:r.finished&&!index?ids[round.series.indexOf(2)]:undefined;
    const mine=!index&&stage===r.stage;
    return '<div class="duel'+(mine?' mine':'')+'">'+ids.map((id,i)=>{
      const result=index?(winner===id?'✓':'–'):round.series[i];
      return '<div class="'+(winner===id?'winner':winner!=null?'out':'')+'">'+participant(id)+'<b>'+result+'</b></div>'
    }).join('')+'</div>'
  }
  function wing(indices){
    return '<div class="wing">'+indices.map((pairs,i)=>
      '<div class="round'+(r.stage===i+1?' current':'')+'"><h3>'+rounds[i]+'</h3>'+
      pairs.map(index=>duel(i+1,index)).join('')+'</div>').join('')+'</div>'
  }
  const action=r.finished?btn('finish',t('Finish','Завершить'),'primary'):
    btn('start',(r.game?t('Resume','Продолжить'):t('Play','Играть'))+' →','primary');
  return '<section class="cup"><div class="heading"><h2>'+modeName(3)+'</h2><span>'+
    t('16 entrants · First to two wins per round','16 участников · До двух побед в каждом туре')+'</span><strong>'+icon('coin')+cr(50000)+'</strong></div>'+
    '<div class="bracket" tabindex="0" role="region" aria-label="'+t('Tournament bracket','Турнирная сетка')+'"><div class="tree">'+
    wing([[0,7,3,4],[0,3],[0]])+'<div class="final"><div class="trophy">'+icon('cup')+'</div><h3>'+rounds[3]+'</h3>'+duel(4,0)+'</div>'+
    wing([[1,6,2,5],[1,2],[1]])+'</div></div>'+
    '<div class="playbar"><div><small>'+(r.finished?note(r):t('Your match','Ваша пара')+' · '+rounds[r.stage-1])+'</small>'+
    '<div class="vs">'+participant(0)+'<b>'+r.series.join(' : ')+'</b>'+participant(r.order.at(-1))+'</div></div>'+
    (r.finished?'<strong>'+t('Balance','Баланс')+' · '+cr(p.credits)+'</strong>':r.note?'<strong>'+note(r)+'</strong>':'')+action+'</div></section>'
}
function setup(){
  const r=run(),balance='<p>'+t('Balance','Баланс')+' <b>'+cr(p.credits)+'</b></p>';
  if(!r){
    const roster='<div class="roster">'+p.names.map((_,id)=>participant(id)).join('')+'</div>';
    if(mode===1){
      const max=Math.min(p.credits,10000);
      if(max<1)return panel(modeName(1),balance+roster+t('You can enter the championship on credit.','Можно вступить в чемпионат в долг.'));
      return panel(modeName(1),balance+'<div class="rivals">'+p.names.slice(1).map((n,i)=>btn('rival:'+(i+1),avatar(i+1)+esc(n),'rival','aria-pressed="'+(rival===i+1)+'"')).join('')+'</div>'+
        '<div class="actions"><label>'+t('Wager','Ставка')+' <input id="stake" type="number" min="1" max="'+max+'" required value="'+esc(stake)+'"></label>'+btn('enter',t('Play','Играть'),'primary')+'</div>')
    }
    const league=mode===2;
    return panel(modeName(mode),balance+roster+'<p>'+(league?
      t('Face 15 opponents over 15 days. Each win pays 300 credits. First place earns an extra 3,000. You can enter on credit.','За 15 дней сыграйте с 15 соперниками. За каждую победу начисляется 300 кредитов, за первое место ещё 3 000. Можно участвовать в долг.'):
      t('Sixteen entrants. Four knockout rounds. Win two matches in each round to advance. The champion takes 50,000 credits.','16 участников. Четыре тура на вылет. Для выхода в следующий тур выиграйте две партии. Приз победителю — 50 000 кредитов.'))+'</p>'+
      (!league&&p.credits<5000?t('You still need ','Не хватает ')+cr(5000-p.credits):btn('enter',t('Enter for ','Вступить за ')+cr(league?1000:5000),'primary')))
  }
  if(mode===3)return cupBracket(r);
  let lines=mode===1?'<div class="line pair">'+participant(0)+'<b>VS</b>'+participant(r.order.at(-1))+'</div>':'';
  if(mode===2) lines='<div class="columns">'+state.ranks.map((id,i)=>'<div class="line '+(id?'':'me')+'"><span>'+(i+1)+'. </span>'+participant(id)+'<b>'+r.points[id]+'</b></div>').join('')+'</div>';
  return panel(modeName(mode)+' · '+title(r),'<strong>'+note(r)+'</strong>'+lines+
    (r.finished?balance+btn('finish',t('Finish','Завершить'),'primary'):(mode===1?'':'<p class="opponent">'+t('Opponent','Соперник')+' · '+participant(r.order.at(-1))+'</p>')+btn('start',r.game?t('Resume','Продолжить'):t('Play','Играть'),'primary')))
}
const reversible=id=>(id>=13&&id<=19)||id===23;
function explain(c){
  const special={
    19:t('Add or subtract 1 and win a tie','Прибавляет или вычитает 1 и даёт победу при ничьей'),
    20:t('Double the previous card','Удваивает предыдущую карту'),
    21:t('Turn your positive 2s and 4s negative','Меняет знак положительных двоек и четвёрок'),
    22:t('Turn your positive 3s and 6s negative','Меняет знак положительных троек и шестёрок'),
    23:t('Choose +1, −1, +2 or −2','Выбор между +1, −1, +2 и −2')
  };
  return special[c.id] || (reversible(c.id)?t('Choose the sign before playing','Выберите знак до розыгрыша'):
    (c.value<0?t('Subtract ','Вычесть '):t('Add ','Прибавить '))+Math.abs(c.value))
}
function card(c,act='',chosen=false){
  const {id,value:v}=c;
  const pick=act.startsWith('pick:');
  const art=id===0?'GEN':id>=19?'GOLD':(reversible(id)?'DBL':'')+(v<0?'NEG':'POS');
  let face=({20:'D',21:'2&4',22:'3&6'})[id]??((id&&v>0?'+':'')+v+(id===19?'T':''));
  if(pick&&reversible(id))face=id===23?'±1/2':'±'+face.slice(1);
  if(id===20&&v)face='D '+v;
  const inner=esc(face);
  const cls='card'+(chosen?' chosen':'');
  const hint='style="--art:var(--CARD_'+art+')" title="'+esc(explain(c))+'" ';
  return act?btn(act,inner,cls,hint+(pick?'aria-pressed="'+chosen+'"':'')):'<div class="'+cls+'" '+hint+'>'+inner+'</div>'
}
function deck(){
  let cards='';
  for(let id=1;id<=23;id++)cards+=card({id,value:id>=19?1:((id-1)%6+1)*(id>=7&&id<=12?-1:1)},'pick:'+id,draft.includes(id));
  return panel(t('Side deck','Колода')+' · '+draft.length+' / 10','<p>'+t('Pick ten cards. Four will be dealt to you for the entire match.','Выберите десять карт. Четыре из них выдаются на всю партию.')+'</p>'+
    '<div class="collection">'+cards+'</div><div class="actions">'+btn('clear',t('Clear','Очистить'))+btn('reset',t('Default','Стандартная'))+
    btn('use',t('Save deck','Сохранить'),'primary',draft.length===10?'':'disabled')+btn('fresh',t('New quick game','Новая быстрая игра'),'',draft.length===10?'':'disabled')+'</div>')
}
function table(){
  const r=run(),g=r.game,[you,them]=g.sides,over=g.wins.includes(3);
  const can=!g.result&&!you.used&&!you.passed;
  const status=g.result?t(({'Ничья':'Draw','Вы выиграли партию!':'You won the match!','Соперник выиграл партию':'Opponent won the match','Вы выиграли сет':'You won the set','Соперник выиграл сет':'Opponent won the set'})[g.result],g.result):
    score(you)>20?t('Over 20','Перебор'):you.used?t('Card played','Карта сыграна'):t('Your turn','Ваш ход');
  // Coordinates follow the original 734 × 550 board bitmap.
  let html='',mobile='';
  function place(x,y,w,h,content,cls='',action='',label=''){
    const style='style="left:'+x/7.34+'%;top:'+y/5.5+'%;width:'+w/7.34+'%;height:'+h/5.5+'%"';
    html+=action?btn(action,content,cls,style+(label?' aria-label="'+label+'" title="'+label+'"':'')):
      '<div class="'+cls+'" '+style+'>'+content+'</div>'
  }
  place(100,10,534,25,title(r));
  g.sides.forEach((s,i)=>{
    const id=i?r.order.at(-1):0;
    const droid=i&&!mode;
    const name=droid?t('Droid','Дроид'):nameOf(id);
    place(i?615:84,56,35,37,droid?'<img class="avatar" alt="" src="'+assets.PROTOCOLDROID+'">':avatar(id),'portrait');
    place(i?421:125,56,187,22,name+' · '+g.wins[i]);
    place(i?371:322,57,40,25,score(s),'score'+(score(s)>20?' danger':''));
    for(let j=0;j<g.wins[i];j++)place(i?630:86,124+28*j,19,25,'','win');
    s.table.forEach((c,j)=>place((i?[395,464,532]:[143,211,280])[j%3],92+78*Math.floor(j/3),60,74,card(c)));
    s.hand.forEach((c,j)=>{
      if(!c)return;
      const x=(i?[386,455,523,592]:[83,152,220,290])[j];
      if(i)return place(x,349,60,74,'','back');
      place(x,349,60,74,card(c,can?'play:'+j:''));
      if(can&&reversible(c.id)){
        const label=t('Flip sign','Сменить знак')+' '+(j+1);
        place(x+7,428,20,20,'','flip','flip:'+j,label);
        mobile+=btn('flip:'+j,'± '+t('card ','карта ')+(j+1));
      }
      if(can&&c.id===23){
        place(x+33,428,20,20,'','swap','swap:'+j,t('Switch value','Сменить номинал'));
        mobile+=btn('swap:'+j,'1 / 2');
      }
    })
  });
  place(83,325,266,19,'<span aria-live="polite">'+status+'</span>');
  place(385,325,267,19,t('Set ','Сет ')+g.round+' · '+(them.passed?t('Opponent stands','Соперник пасует'):t('First to 3','До трёх побед')));
  const next=g.result?(over?t('Results','Итоги'):t('Next set','Следующий сет')):t('End turn','Конец хода');
  const pass=t('Stand','Пас');
  place(386,454,g.result?265:128,21,next,'','next');
  if(!g.result)place(524,454,127,21,pass,'','pass');
  place(386,479,265,21,mode?t('Balance · ','Баланс · ')+cr(p.credits):t('Side deck','Колода'),'',mode?'':'deck');
  if(settings.lang==='en'){
    place(115,456,231,20,'Flip sign','legend');
    place(115,477,231,20,'Switch value','legend');
  }
  place(0,519,734,25,t('1–4   Play card      ·      Space   Continue      ·      P   Stand','1–4   Сыграть карту      ·      Пробел   Продолжить      ·      P   Пас'));
  return '<section class="board">'+html+'</section><div class="mobile"><b>'+status+' · '+score(you)+' : '+score(them)+'</b>'+
    mobile+btn('next',next,'primary')+(g.result?'':btn('pass',pass))+'</div>'
}
function rulesText(){
  return t('Get closer to 20 than your opponent without going over. Win three sets to take the match. A tie leads to another set. Nine cards at 20 or below automatically win the set.',
    'Наберите больше соперника, не превышая 20. Три выигранных сета приносят победу в партии. При ничьей играется ещё один сет. Девять карт без перебора дают автоматическую победу.')+
    t('\n\nEach turn starts with a draw. Play up to one card from your hand per turn. Your four cards must last the whole match. Use ± to flip a sign and 1/2 to switch value before playing.',
    '\n\nВ начале хода приходит карта. За ход можно сыграть ещё одну из руки. Четыре карты выдаются на всю партию. До розыгрыша нажмите ± для смены знака или 1/2 для смены номинала.')+
    t('\n\nEnd turn keeps you in play. Stand locks your score for this set. You stand automatically at 20. Press 1–4 to play a card, Space to continue or P to stand.',
    '\n\n«Конец хода» передаёт ход сопернику. «Пас» фиксирует ваш результат до конца сета. При 20 очках пас автоматический. Клавиши 1–4 разыгрывают карты, пробел завершает ход, P означает пас.')+
    t('\n\n±1T breaks a tie. D doubles the previous card. 2&4 and 3&6 turn matching positive cards on your side negative. ±1/2 can be +1, −1, +2 or −2.\n\nChoose Results after a match to settle your wager or advance the tournament.',
    '\n\n±1T даёт преимущество при ничьей. D удваивает последнюю карту. 2&4 и 3&6 меняют знак соответствующих положительных карт на вашей стороне. ±1/2 позволяет выбрать +1, −1, +2 или −2.\n\nПосле партии нажмите «Итоги» для расчёта результата.')
}
function render(){
  document.documentElement.lang=settings.lang;
  if(page==='table')window.addEventListener('beforeunload',warnBeforeUnload);
  else window.removeEventListener('beforeunload',warnBeforeUnload);
  document.body.dataset.page=page;
  bars();
  $('view').innerHTML=({home,stats,setup,table,deck})[page]();
  const bracket=document.querySelector('.bracket');
  if(bracket){
    const match=bracket.querySelector('.mine');
    const offset=match.getBoundingClientRect().left-bracket.getBoundingClientRect().left;
    bracket.scrollLeft=offset-(bracket.clientWidth-match.offsetWidth)/2;
  }
  save()
}
function act(action){
  if(!state)return;
  const [op,param]=action.split(':'),i=Number(param);
  if(op==='install')return installGame();
  if(op==='music'){settings.music=!settings.music;if(settings.music&&!settings.volume)settings.volume=35}
  if(op==='sound')settings.sound=!settings.sound;
  if(op==='music')playMusic();
  let effect='Click';
  try{
    switch(op){
      case 'lang':settings.lang=t('ru','en');break;
      case 'home':page='home';break;
      case 'sound':case 'music':bars();save();cue('Click');return;
      case 'close':$('modal').close();return;
      case 'rules':
        $('modal').innerHTML='<h2>'+t('How to play','Правила')+'</h2><div class="copy">'+esc(rulesText())+'</div>'+btn('close',t('Close','Закрыть'),'primary');
        $('modal').showModal();cue('Click');return;
      case 'stats':page='stats';break;
      case 'deck':draft=[...p.pool];page='deck';break;
      case 'pick':if(draft.includes(i))draft=draft.filter(n=>n!==i);else if(draft.length<10)draft.push(i);else {effect='Error';notify(t('Remove a card first.','Сначала уберите карту.'))}break;
      case 'reset':draft=[...starter];break;
      case 'clear':draft=[];break;
      case 'fresh':
        if(p.runs[modes[0]]&&!confirm(t('Replace your current quick game?','Заменить текущую быструю игру?')))return;
        mode=0;update(11,draft);update(2);update(3);page='table';effect='Newcard';break;
      case 'use':update(11,draft);page='home';break;
      case 'mode':
        mode=i;
        if(!mode){
          if(run()?.finished)update(10);
          if(!run())update(2);
          update(3);page='table';effect='Newcard'
        }else{page='setup';stake=Math.min(100,p.credits)}
        break;
      case 'rival':rival=i;break;
      case 'enter':
        if(mode===1){
          if(!$('stake').reportValidity())return;
          update(2,rival,Number(stake));update(3);page='table';effect='Newcard'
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
        else if(cmd<6)effect=score(g.sides[0])>20?'Over':'Nextplayer'
      }
    }
    cue(effect);render()
  }catch(e){notify(t('Action unavailable','Действие недоступно'));cue('Error');console.error(e)}
}
document.addEventListener('click',e=>{
  const button=e.target.closest('[data-do]');
  if(button&&!button.disabled)act(button.dataset.do)
});
document.addEventListener('input',e=>{
  if(e.target.id==='stake')stake=e.target.value;
  if(e.target.id==='volume'){settings.volume=Number(e.target.value);settings.music=settings.volume>0;
    document.querySelector('[data-do="music"]').setAttribute('aria-pressed',settings.music);
    playMusic();save()}
});
function modeHint(e){
  const button=e.target.closest('.mode');
  if(!button||button.contains(e.relatedTarget))return;
  const hint=document.querySelector('.hint');
  const active=e.type==='mouseover'||e.type==='focusin';
  hint.textContent=active?button.getAttribute('aria-description'):t('Choose a card to play.','Выберите карту, чтобы начать игру.');
  if(active&&!musicTrack.paused)cue('Scroll')
}
for(const event of ['mouseover','mouseout','focusin','focusout'])document.addEventListener(event,modeHint);
document.addEventListener('keydown',e=>{
  if(e.repeat||e.ctrlKey||e.altKey||e.metaKey||$('modal').open||!state)return;
  if(e.key==='Escape')return act('home');
  if(page!=='table'||e.target.matches('input,a,button'))return;
  if(/^Digit[1-4]$/.test(e.code))act('play:'+(Number(e.code.slice(-1))-1));
  if(e.code==='Space'||e.code==='Enter'){e.preventDefault();act('next')}
  if(e.code==='KeyP')act('pass')
});
async function boot(){
  let saved;
  try{
    saved=JSON.parse(localStorage.getItem(key));
    if(saved?.settings)Object.assign(settings,saved.settings)
  }catch{saving=false;notify(t('Browser storage unavailable. Progress is temporary.','Сохранение недоступно. Прогресс временный.'))}
  playMusic();
  for(const [key,url] of Object.entries(assets)){
    if(/^(BG_GAME|CARD_.*|ROT_.*|WIN)$/.test(key))document.documentElement.style.setProperty('--'+key,'url("'+url+'")')
  }
  document.querySelector('.scene').style.backgroundImage='url("'+assets.scene+'")';
  const raw=Uint8Array.from(atob(assets.wasm),x=>x.charCodeAt(0));
  const stream=new Blob([raw]).stream().pipeThrough(new DecompressionStream('gzip'));
  call=await engine(await new Response(stream).arrayBuffer());
  update();
  try{
    if(saved){
      update(1,saved.profile);
      const cup=p.runs[modes[3]];
      for(let i=1;i<cup?.stage;i++){
        const round=saved.cupHistory?.[i];
        if(round?.order?.length===(32>>i) && Array.isArray(round.order) &&
           round.order.every(id=>Number.isInteger(id)&&id>=0&&id<p.names.length) &&
           round.series?.[0]===2 && [0,1].includes(round.series[1]))cupHistory[i]=round
      }
    }
  }
  catch{saving=false;notify(t('Cannot load profile. Saving disabled.','Не удалось открыть профиль. Сохранение отключено.'))}
  render()
}
boot().catch(e=>{notify('Unable to start · Ошибка запуска');console.error(e)})
