const {JSDOM}=require('jsdom'),fs=require('node:fs'),assert=require('node:assert/strict');
const html=fs.readFileSync(__dirname+'/../site/index.html','utf8');
async function load(profile,source=html){
 const dom=new JSDOM(source,{url:'https://test.invalid/',runScripts:'dangerously',beforeParse(w){
  Object.assign(w,{TextDecoder,TextEncoder,WebAssembly,Blob,Response,DecompressionStream});
  w.HTMLMediaElement.prototype.play=()=>Promise.resolve();
  w.HTMLMediaElement.prototype.pause=()=>{};
  w.HTMLDialogElement.prototype.close=function(){this.open=false};
  w.HTMLDialogElement.prototype.showModal=function(){this.open=true};
  if(profile)w.localStorage.setItem('pazaak.web.v2',profile);
 }});
 const w=dom.window,d=w.document;
 for(let n=0;n<300&&!d.querySelector('.home');n++)await new Promise(r=>setTimeout(r,20));
 assert.ok(d.querySelector('.home'),d.querySelector('#notice').textContent);
 assert.ok(d.styleSheets[0]?.cssRules.length>20,'stylesheet failed to load');
 const click=key=>{
  let b=d.querySelector('[data-do="'+key+'"]');assert.ok(b,key);b.click();
  assert.equal(d.querySelector('#notice').textContent,'')
 };
 const save=()=>w.localStorage.getItem('pazaak.web.v2');
 return {w,d,click,save,p:()=>JSON.parse(save()).profile}
}
(async()=>{
 const {w,d,click,save,p}=await load();
 function portraits(doc,selector,count){
   const images=doc.querySelectorAll(selector+' .avatar');
   assert.equal(images.length,count,selector);
   for(const img of images)assert.match(img.src,/^data:image\/png;base64,/);
 }
 assert.equal(d.querySelectorAll('.choices .mode').length,4);
 const text=()=>d.querySelector('main').textContent;
 assert.match(text(),/Quick play/);
 assert.equal(d.querySelector('footer a').getAttribute('href'),'pazaak-v1/index.html');
 const classic=await load(null,fs.readFileSync(__dirname+'/../site/pazaak-v1/index.html','utf8'));
 assert.equal(classic.d.querySelector('footer a'),null);
 const nav=()=>classic.d.querySelector('nav').firstElementChild;
 assert.equal(nav().getAttribute('href'),'../index.html');
 for(const action of ['mode:0','mode:1','stats','deck']){
   classic.click(action);
   assert.equal(nav().tagName,'BUTTON');
   nav().click();
   assert.ok(classic.d.querySelector('.home'));
   assert.equal(nav().getAttribute('href'),'../index.html');
 }
 classic.w.close();
 const warned=()=>!w.dispatchEvent(new w.Event('beforeunload',{cancelable:true}));
 assert.equal(warned(),false);
 assert.ok(d.getElementById('install').hidden);
 let prompted=false;
 const offer=new w.Event('beforeinstallprompt',{cancelable:true});
 offer.prompt=async()=>{prompted=true};
 w.dispatchEvent(offer);
 assert.ok(!d.getElementById('install').hidden);
 click('install');
 assert.ok(prompted && d.getElementById('install').hidden);
 const remix=fs.readFileSync(__dirname+"/assets/Smuggler's Moon.mp3").toString('base64');
 assert.ok(html.includes(remix) && !fs.readFileSync(__dirname+'/../site/pazaak-v1/index.html','utf8').includes(remix));
 assert.doesNotMatch(html,/data-do="about"|Special thanks to Revan|Ревану|About\.txt/);
 assert.equal(d.querySelector('[data-do="about"]'),null);
 click('rules');assert.match(d.querySelector('#modal').textContent,/How to play/);click('close');
 click('lang');assert.match(text(),/Чемпионат/);
 assert.equal(d.querySelector('[data-do="about"]'),null);
 click('rules');click('close');click('music');click('sound');click('deck');click('clear');
 for(let j=13;j<=22;j++)click('pick:'+j);
 click('use');click('mode:0');
 assert.equal(warned(),true);
 const start=p();click('lang');assert.deepEqual(p(),start);
 assert.doesNotMatch(text(),/[а-яё]/i);
 assert.equal(d.querySelectorAll('.board .card').length,5);
 assert.equal(d.querySelectorAll('.board .back').length,4);
 for(const art of ['BG_GAME','CARD_BACK','CARD_GEN','CARD_POS','CARD_NEG','CARD_DBLPOS','CARD_DBLNEG','CARD_GOLD','ROT_PN','ROT_NOM','WIN']){
   assert.ok(d.documentElement.style.getPropertyValue('--'+art).includes('data:image/png'),art);
 }
 click('home');assert.equal(warned(),false);click('mode:0');assert.equal(warned(),true);assert.deepEqual(p(),start);
 click('play:0');if(d.querySelector('[data-do="pass"]'))click('pass');
 for(let j=0;j<80&&d.querySelector('.board');j++){
    assert.doesNotMatch(text(),/[а-яё]/i);
    click(d.querySelector('[data-do="pass"]')?'pass':'next')
 }
 assert.ok(d.querySelector('.home'));
 click('mode:1');portraits(d,'.rivals',15);click('rival:3');
 const input=d.querySelector('#stake');input.value='150';input.dispatchEvent(new w.Event('input',{bubbles:true}));
 click('enter');assert.equal(p().credits,850);assert.equal(p().runs['Партия'].order[1],3);
 portraits(d,'.board',2);
 click('next');click('home');click('mode:1');portraits(d,'.pair',2);
 click('home');click('mode:2');portraits(d,'.roster',16);
 click('enter');portraits(d,'.columns',16);click('start');portraits(d,'.board',2);
 click('next');click('lang');
 const saved=save();w.close();
 const l=await load(saved);assert.deepEqual(l.p(),JSON.parse(saved).profile);assert.equal(l.d.documentElement.lang,'ru');
 l.click('mode:2');portraits(l.d,'.columns',16);l.click('start');l.click('home');l.click('mode:3');assert.ok(!l.d.querySelector('[data-do="enter"]'));
 const rich=JSON.parse(saved);rich.profile.credits=5000;l.w.close();
 const t=await load(JSON.stringify(rich));t.click('mode:3');portraits(t.d,'.roster',16);t.click('enter');portraits(t.d,'.tree',16);assert.equal(t.p().credits,0);t.click('start');portraits(t.d,'.board',2);t.click('pass');t.click('home');t.click('stats');t.w.close();
 console.log('V2 OK: both languages, credits, audio assets, classic links, deck, match, wager, league, reload, cup, stats');
})().catch(e=>{console.error(e);process.exitCode=1})
