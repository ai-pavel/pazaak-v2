// Minimal WASI environment. The module uses memory only, no host filesystem.
async function engine(bytes) {
  const mod = await WebAssembly.compile(bytes);
  let wasm;
  const mem = () => new DataView(wasm.memory.buffer);
  const array = (p,n) => new Uint8Array(wasm.memory.buffer,p,n);
  const encoder = new TextEncoder(), decoder = new TextDecoder();
  function sizes(a,b) {mem().setUint32(a,0,true);mem().setUint32(b,0,true);return 0}
  const wasi = {
    args_sizes_get:sizes,environ_sizes_get:sizes,args_get:()=>0,environ_get:()=>0,
    clock_res_get(i,p){mem().setBigUint64(p,1000000n,true);return 0},
    clock_time_get(i,t,p){mem().setBigUint64(p,BigInt(Date.now())*1000000n,true);return 0},
    random_get(p,n){crypto.getRandomValues(array(p,n));return 0},
    proc_exit(n){throw Error('Swift: '+n)},
    fd_write(fd,p,n,w){
      let count=0;
      for(let i=0;i<n;i++,p+=8){
        const len=mem().getUint32(p+4,true);
        console.warn(decoder.decode(array(mem().getUint32(p,true),len)));
        count+=len;
      }
      mem().setUint32(w,count,true);return 0
    }
  };
  for(const {name} of WebAssembly.Module.imports(mod)) wasi[name] ??= ()=>8;
  wasm=(await WebAssembly.instantiate(mod,{wasi_snapshot_preview1:wasi})).exports;
  wasm._initialize();
  const ptr=wasm.buffer();
  return (cmd=0,mode=0,a=0,b=0)=>{
    if(typeof a==='object'){
      const data=encoder.encode(JSON.stringify(a));
      if(data.length>=65536)throw Error('Слишком большой профиль');
      array(ptr,data.length).set(data);a=data.length
    }
    const n=wasm.pazaak(cmd,mode,a,b);
    if(n<=0)throw Error('Действие недоступно');
    return JSON.parse(decoder.decode(array(ptr,n)))
  }
}
if(typeof module!=='undefined')module.exports=engine;

// Browsers may require a user gesture before allowing audible playback.
function musicController(track,enabled,volume,onError){
  const events=['pointerdown','touchend','keydown','click'];
  let waiting=false;
  function retry(event){
    if(event.target?.closest?.('[data-do="music"]'))return;
    sync()
  }
  function listen(active){
    if(waiting===active)return;
    waiting=active;
    for(const name of events){
      if(active)document.addEventListener(name,retry,true);
      else document.removeEventListener(name,retry,true)
    }
  }
  function sync(){
    track.volume=volume();
    if(!enabled()){
      listen(false);
      track.pause();
      return
    }
    if(!track.paused)return;
    listen(true);
    track.play().catch(error=>{
      if(!enabled()||error.name==='AbortError')return;
      if(error.name!=='NotAllowedError')onError()
    })
  }
  track.addEventListener('playing',()=>listen(false));
  return sync
}
