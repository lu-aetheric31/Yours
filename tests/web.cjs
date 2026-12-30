const fs=require("node:fs"),vm=require("node:vm"),assert=require("node:assert/strict");
const routes=fs.readFileSync("game/routes.gd","utf8").split("\n").filter(s=>s.startsWith("\t[")).map(s=>JSON.parse(s.trim().replace(/,$/,"")));
const ctx={console,DATA:{routes,glyphs:{},images:{},music:""},document:{querySelector:()=>({getContext:()=>({}),addEventListener:()=>{}}),addEventListener:()=>{}},Audio:class{play(){return Promise.resolve()}},Image:class{},localStorage:{getItem:()=>null,setItem:()=>{}},requestAnimationFrame:()=>{},performance:{now:()=>0},navigator:{}};
vm.runInNewContext(fs.readFileSync("web-playtest/game.js","utf8")+`
let checked=0;
for(let i=0;i<100;i++)for(let m=0;m<(i<40?1:4);m++){
 ice=make(i,m);let s=[ice.start,0,0],path=solve(s);
 if(path===null||path.length!==ice.par)throw Error("Par mismatch "+i+" "+m);
 for(let d of path)s=slide(s,+d);
 if(!won(s))throw Error("Unsolved "+i);
 checked++;
}
console.log(checked+" browser layouts solved at par");
`,ctx);
