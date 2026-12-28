const assert=require('node:assert/strict'),fs=require('node:fs'),vm=require('node:vm');
const read=file=>fs.readFileSync(__dirname+'/../_site/'+file);
const manifest=JSON.parse(read('manifest.webmanifest'));
assert.equal(manifest.display,'standalone');
for(const icon of manifest.icons){
 const png=read(icon.src);
 assert.equal(png.readUInt32BE(16)+'x'+png.readUInt32BE(20),icon.sizes);
}
const scope='https://test.invalid/pazaak/',events={},stored=new Map();
const cache={
 async addAll(list){
  for(const req of list)stored.set(req.url,read(req.url.slice(scope.length)))
 },
 async match(key){return stored.get(key)}
};
let active;
const caches={async open(key){active=key;return cache},async keys(){return [active,'other']},async delete(){assert.fail('Foreign cache')}};
const self={registration:{scope},clients:{claim(){}},addEventListener(k,f){events[k]=f}};
vm.runInNewContext(read('sw.js').toString(),{URL,Request,self,caches,fetch:()=>assert.fail('Offline fetch')});
(async()=>{
 let promise;
 const waitUntil=p=>{promise=p};
 events.install({waitUntil});await promise;
 events.activate({waitUntil});await promise;
 assert.ok(!active.includes('__REVISION__'));
 for(const rel of ['','?utm_source=browser',manifest.start_url,'icon-180.png','manifest.webmanifest','pazaak-v1/index.html']){
  let result;
  events.fetch({request:new Request(new URL(rel,scope)),respondWith(p){result=p}});
  if(rel.startsWith('pazaak-v1'))assert.equal(result,undefined);
  else assert.deepEqual(await result,read(rel.startsWith('icon')||rel.startsWith('manifest')?rel:'index.html'))
 }
 console.log('PWA OK: manifest, icons, cached offline startup under subpath, V1 excluded')
})().catch(e=>{console.error(e);process.exitCode=1})
