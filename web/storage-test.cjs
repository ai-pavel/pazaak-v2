const {JSDOM}=require('jsdom');
const fs=require('node:fs'),assert=require('node:assert/strict');

async function verify(v){
 const key='pazaak.web.v'+v;
 const file=v===1?'pazaak-v1/index.html':'index.html';
 const html=fs.readFileSync(__dirname+'/../_site/'+file,'utf8');
 let saved;
 async function open(blocked=false){
  let attempts=0;
  const dom=new JSDOM(html,{url:'https://test.invalid/site/'+file,runScripts:'dangerously',beforeParse(w){
   Object.assign(w,{TextDecoder,TextEncoder,WebAssembly,Blob,Response,DecompressionStream});
   if(saved)w.localStorage.setItem(key,saved);
   w.HTMLMediaElement.prototype.play=function(){
    if(this.loop){
      attempts++;
      if(blocked && attempts===1)return Promise.reject(new w.DOMException('Autoplay','NotAllowedError'));
      this.dispatchEvent(new w.Event('playing'))
    }
    return Promise.resolve()
   };
   w.HTMLMediaElement.prototype.pause=function(){};
  }});
  const w=dom.window,d=w.document;
  for(let n=0;n<300&&!d.querySelector('.home');n++)await new Promise(r=>setTimeout(r,20));
  const get=id=>d.querySelector('[data-do="'+id+'"]');
  const click=id=>{assert.ok(get(id),id);get(id).click()};
  const profile=()=>JSON.parse(w.localStorage.getItem(key)).profile;
  const close=()=>{
   saved=w.localStorage.getItem(key);
   assert.equal(w.localStorage.length,1);
   w.close()
  };
  return {w,d,click,profile,close,attempts:()=>attempts}
 }
 const a=await open(true);
 assert.equal(a.attempts(),1);
 a.d.body.dispatchEvent(new a.w.Event('pointerdown',{bubbles:true}));
 assert.equal(a.attempts(),2);
 a.click('sound');
 if(v===2){
   a.click('lang');
   const vol=a.d.querySelector('#volume');
   vol.value=22;vol.dispatchEvent(new a.w.Event('input',{bubbles:true}));
 }
 a.click('mode:0');a.click('next');
 const quick=a.profile().runs['Быстрая игра'].game;
 a.close();
 const b=await open();
 assert.equal(b.attempts(),1);
 assert.equal(b.d.querySelector('[data-do="sound"]').getAttribute('aria-pressed'),'false');
 if(v===2){
  assert.equal(b.d.querySelector('#volume').value,'22');
  assert.equal(b.d.documentElement.lang,'ru')
 }
 b.click('mode:0');assert.deepEqual(b.profile().runs['Быстрая игра'].game,quick);
 b.click('home');b.click('music');b.click('mode:1');b.click('enter');
 const stake=b.profile().runs['Партия'].stake;
 for(let n=0;n<100;n++){
   const g=b.profile().runs['Партия'].game;
   if(!g)break;
   b.click(g.result?'next':'pass')
 }
 const profile=b.profile();
 assert.equal(profile.bets.played,1);
 assert.equal(profile.credits,1000+(profile.bets.won?stake:-stake));
 b.close();
 const c=await open();
 assert.equal(c.attempts(),0);
 assert.deepEqual(c.profile(),profile);
 c.click('stats');assert.equal(c.attempts(),0);
 c.click('music');assert.equal(c.attempts(),1);
 c.close();
 console.log('V'+v+' OK: autoplay, retry, mute, preferences, quick resume, wager balance and stats after reload')
}
verify(1).then(()=>verify(2)).catch(e=>{console.error(e);process.exitCode=1})
