const fs=require('node:fs'),assert=require('node:assert/strict'),{execFileSync}=require('node:child_process');
(async()=>{
 const engine=await require('./runtime')(fs.readFileSync(__dirname+'/game.wasm'));
 const inputs=[],expected=[];
 for(let match=0;match<75;match++){
   engine(2);
   const game=s=>s.profile.runs['Быстрая игра'].game;
   let g=game(engine(3));
   while(!g.wins.includes(3)){
     if(g.result){g=game(engine(9));continue}
     const side=g.sides[0],slot=side.hand.findIndex(Boolean);
     const command=(!side.used&&slot>=0&&Math.random()<.4)?6:(side.table.reduce((n,c)=>n+c.value,0)>=17?5:4);
     inputs.push({game:g,command,slot});
     g=game(engine(command,0,slot));expected.push(g)
   }
 }
 const actual=JSON.parse(execFileSync(process.argv[2],[],{input:JSON.stringify(inputs),maxBuffer:20000000}));
 assert.deepEqual(actual,expected);console.log('Swift/Wasm parity:',actual.length,'turns');
 for(const mode of [2,3]){
    let p=engine().profile;p.credits=5000;engine(1,0,p);engine(2,mode);
    const key=mode===2?'Чемпионат':'Кубок';
    for(let i=0;i<(mode===2?15:8);i++){
      p=engine(3,mode).profile;p.runs[key].game.wins=[3,0];p.runs[key].game.result='Победа';
      engine(1,mode,p);p=engine(9,mode).profile
    }
    assert.ok(p.runs[key].finished);assert.equal(p.credits,mode===2?11500:50000)
 }
 console.log('League and cup payouts OK')
})().catch(e=>{console.error(e);process.exitCode=1})
