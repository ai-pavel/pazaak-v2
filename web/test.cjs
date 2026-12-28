const {JSDOM}=require('jsdom'),fs=require('node:fs'),assert=require('node:assert/strict');
const html=fs.readFileSync(__dirname+'/../Pazaak.html','utf8');
async function load(profile){
 const dom=new JSDOM(html,{url:'https://test.invalid/',runScripts:'dangerously',beforeParse(w){
  Object.assign(w,{TextDecoder,TextEncoder,WebAssembly,Blob,Response,DecompressionStream});
  w.HTMLMediaElement.prototype.play=()=>Promise.resolve();
  w.HTMLMediaElement.prototype.pause=()=>{};
  w.HTMLDialogElement.prototype.showModal=function(){this.open=true};
  if(profile)w.localStorage.setItem('pazaak.web.v1',profile);
 }});
 const w=dom.window,d=w.document;
 for(let n=0;n<300&&!d.querySelector('.home');n++)await new Promise(r=>setTimeout(r,20));
 assert.ok(d.querySelector('.home'),d.querySelector('#notice').textContent);
 assert.ok(d.styleSheets[0]?.cssRules.length>20,'stylesheet failed to load');
 const click=key=>{
  let b=d.querySelector('[data-do="'+key+'"]');assert.ok(b,key);b.click();
  assert.equal(d.querySelector('#notice').textContent,'')
 };
 const save=()=>w.localStorage.getItem('pazaak.web.v1');
 return {w,d,click,save,p:()=>JSON.parse(save()).profile}
}
(async()=>{
 let {w,d,click,save,p}=await load();
 click('about');assert.match(d.getElementById('info').textContent,/Ревану/);d.getElementById('modal').open=false;
 click('music');click('sound');click('deck');click('clear');
 for(let j=13;j<=22;j++)click('pick:'+j);
 click('use');
 assert.equal(d.querySelectorAll('.table .card').length,9);
 click('play:0');if(d.querySelector('[data-do="pass"]'))click('pass');
 for(let j=0;j<80&&d.querySelector('.table');j++)click(d.querySelector('[data-do="pass"]')?'pass':'next');
 assert.ok(d.querySelector('.home'));
 click('mode:1');d.querySelector('#stake').value='150';click('enter');
 assert.equal(p().credits,850);click('next');click('home');click('mode:2');click('enter');click('start');click('next');
 const saved=save();w.close();
 const l=await load(saved);assert.deepEqual(l.p(),JSON.parse(saved).profile);
 l.click('mode:2');l.click('start');l.click('home');l.click('mode:3');assert.ok(!l.d.querySelector('[data-do="enter"]'));
 const rich=JSON.parse(saved);rich.profile.credits=5000;l.w.close();
 const t=await load(JSON.stringify(rich));t.click('mode:3');t.click('enter');assert.equal(t.p().credits,0);t.click('start');t.click('pass');t.click('home');t.click('stats');t.w.close();
 console.log('HTML OK: menu, About, sound switches, deck, full quick match, bet, league, save/reload, cup, stats');
})().catch(e=>{console.error(e);process.exitCode=1})
