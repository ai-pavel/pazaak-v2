// Each deployment has its own cache, including sites hosted under a subpath.
const scope = self.registration.scope;
const prefix = 'pazaak-v2:' + scope + ':';
const cacheName = prefix + 'dac91add264b0f18d01f';
const files = ['index.html','manifest.webmanifest','icon-180.png','icon-192.png','icon-512.png'];
const urls = files.map(path => new URL(path,scope).href);

// Wait for open games to close before activating a newer build.
self.addEventListener('install',event=>{
  event.waitUntil(caches.open(cacheName).then(cache=>
    cache.addAll(urls.map(url=>new Request(url,{cache:'reload'})))
  ));
});
self.addEventListener('activate',event=>{
  event.waitUntil((async()=>{
    const names=await caches.keys();
    await Promise.all(names.filter(name=>name.startsWith(prefix)&&name!==cacheName)
      .map(name=>caches.delete(name)));
    await self.clients.claim();
  })());
});
self.addEventListener('fetch',event=>{
  if(event.request.method!=='GET')return;
  const url=new URL(event.request.url);
  url.search='';
  const key=url.href===scope?urls[0]:url.href;
  if(!urls.includes(key))return;
  event.respondWith((async()=>{
    const cache=await caches.open(cacheName);
    const cached=await cache.match(key);
    return cached || fetch(event.request);
  })());
});
