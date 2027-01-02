// Run on the exact single-file game, including the embedded Godot charts and art.
const fs=require("node:fs"), vm=require("node:vm"), assert=require("node:assert/strict");
const {execFileSync}=require("node:child_process");
if (!process.argv[2]) execFileSync("python3",["tools/build_web.py"],{stdio:"inherit"});
const html=fs.readFileSync(process.argv[2]||"build/Floe Post.html","utf8");
assert(Buffer.byteLength(html)<20_000_000);
assert(!/<(?:script|link|img|audio)[^>]+(?:src|href)=/i.test(html),"External resource");
const scripts=Array.from(html.matchAll(/<script>([\s\S]*?)<\/script>/g),m=>m[1]).join("\n");
const noop=()=>{};
const gfx=new Proxy({},{get:()=>noop});
const handlers={};
const on=(name,cb)=>{ handlers[name]=cb };
const canvasMock={getContext:()=>gfx,addEventListener:on,style:{},
  getBoundingClientRect:()=>({width:1280,height:720,left:12,top:8})};
const old={best:[3,...Array(39).fill(0)],route:1,moves:"",daily:{"2020-01-03":9},coat:0};
let stored=JSON.stringify(old);
function boot(blocked=false) {
  const ctx=vm.createContext({console,assert,handlers,
    document:{querySelector:()=>canvasMock,addEventListener:on,getElementById:()=>({})},
    Audio:class{play(){return Promise.resolve()} pause(){}},Image:class{complete=true;naturalWidth=16},
    localStorage:{
      getItem:()=>{if(blocked)throw Error("Private browser");return stored},
      setItem:(k,v)=>{if(blocked)throw Error("Private browser");assert.equal(k,"floe-post-web");stored=v}
    },
    navigator:{},requestAnimationFrame:noop,performance:{now:()=>10}});
  vm.runInContext(scripts,ctx);
  return code=>vm.runInContext(code,ctx);
}
const helpers=`
soundOn=false;
function settle() {
  for (let i=0;i<80 && anim;i++) advance(50);
  assert(!anim,"Unsettled animation");
}
function hit(x,y,button=0) {
  draw();
  handlers.pointerdown({clientX:12+2*x,clientY:8+2*y,button});
}
function press(k) { handlers.keydown({key:k,preventDefault(){}}) }
function playRoute() {
  const path=solve(state);
  assert.equal(path.length,ice.par,ice.name);
  for (const d of path) {
    if (ice.drift && +d>=4) {
      press(" "); draw(); assert(aiming); press(arrows[+d-4]);
    } else press(d==="4"?" ":arrows[+d]);
    settle();
  }
  draw();
  assert.equal(page,"complete",ice.name);
  assert.equal(moves,path);
  return path;
}
`;
const first=boot();
first(helpers+`
assert.equal(profile.best[0],3);
assert.equal(profile.route,1);
assert.equal(profile.wingRoute,0);
assert.equal(profile.daily["2020-01-03"],9);
assert.equal(charts.length,128);
assert.equal(routes.length,100);
assert(assets.wings && DATA.music.startsWith("data:audio/ogg"));
assert.equal(islandRecord(16).stage,1);
hit(532,302); assert.equal(page,"world"); draw();
press("ArrowRight"); press("Enter"); assert.equal(page,"world"); assert.equal(island,1);
press("ArrowLeft"); press("Enter"); assert.equal(page,"brief");
press("Enter"); press("ArrowRight"); settle();
press("Escape"); press("m"); assert.equal(page,"world"); press("Escape"); assert.equal(page,"pause");
press("Escape"); assert.equal(moves,"0"); press("r"); press("Escape"); choose(4);
hit(431,230);
assert(greeting>0); assert.equal(page,"menu");
assert(assets.courier); draw();
reduced=true; draw(); reduced=false;
hit(135,160);
assert.equal(page,"brief");
hit(217,277);
assert.equal(page,"play");
press(" "); assert.equal(moves,""); assert(message);
hit(240,172);
settle(); press("h");
assert.equal(hint,SEND);
hit(545,236);
advance(70); draw();
assert(anim.trip);
hit(500,172,2);
assert.equal(moves,"0"); assert(!anim);
navigator.getGamepads=()=>[{buttons:[{pressed:true}],axes:[]}];
gamepad(); settle();
assert.equal(moves,"04");
assert(state[2]!==0n);
assert.equal(profile.wingMoves,"04");
`);
const run=boot();
run(helpers+`
press("Enter");
assert.equal(page,"play"); assert.equal(moves,"04");
assert(state[2]!==0n,"Resume a bridge");
press("z"); press("z"); assert.deepEqual(state,initial());
press("Escape"); choose(5); draw(); assert.equal(page,"how");
press("Escape"); choose(3); draw(); assert.equal(page,"flights");
press("e"); press("Enter"); assert.equal(page,"flights","Locked chapter opened");
press("q"); press("Enter"); assert.equal(page,"brief");

let sends=0, replaced=0;
for (let n=0;n<charts.length;n++) {
  if (n===32) {
    assert.equal(sends,49); assert.equal(replaced,17); assert.equal(gold(),33);
    press("ArrowDown"); press("Enter");
    assert.equal(page,"brief"); assert.equal(chapter,4);
    press("Enter"); press("ArrowRight"); settle(); suggest();
    assert.equal(hint,SEND);
    press(" "); settle(); draw();
    assert(state[1]&ice.goals);
    assert.equal(profile.nightMoves,"04");
    press("Escape"); choose(4); press("Enter");
    assert.equal(moves,"04"); assert(state[1]&ice.goals);
    press("z"); assert.equal(state[1]&ice.goals,0);
    press("z"); press("Escape"); choose(3);
    press("q"); draw(); press("Enter");
    assert.equal(chapter,5); assert.equal(page,"flights");
    press("e"); press("Enter");
  }
  if (n===48) {
    assert.equal(gold(),49);
    press("ArrowDown"); press("Enter");
    assert.equal(page,"brief"); assert.equal(chapter,6);
    press("Enter"); press("ArrowRight"); press(" "); press("ArrowRight"); settle();
    assert.equal(moves,"04","Early unroll");
    press("r"); press("ArrowRight"); settle(); press("h"); draw();
    assert.equal(hint,4); assert.equal(state[3],1);
    press(" "); assert(aiming); press("Escape"); assert(!aiming);
    press(" "); press("ArrowRight"); advance(50); draw();
    assert(anim.printing); press("z"); assert.equal(moves,"0"); assert.equal(state[3],1);
    hit(600,198); settle(); assert.equal(profile.driftMoves,"04");
    press("Escape"); choose(4); press("Enter");
    assert.equal(moves,"04"); assert.equal(state[3],0);
    press("z"); press("z"); assert.deepEqual(state,initial());
    press("Escape"); choose(5); draw(); press("Escape"); choose(3);
    press("q"); draw(); press("Enter");
    assert.equal(chapter,7); assert.equal(page,"flights");
    press("e"); press("Enter");
  }
  if (n===64) {
    assert.equal(gold(),65);
    press("ArrowDown"); press("Enter"); assert.equal(page,"brief"); assert.equal(chapter,8);
    press("Enter"); press("ArrowRight"); settle(); press("h"); draw();
    assert.equal(hint,4); hit(601,198); advance(72); draw(); settle();
    assert.equal(inkCount(ice.pairs.C),2); assert.equal(state[3],0);
    press("Escape"); choose(4); press("Enter");
    assert.equal(moves,"04"); assert.equal(inkCount(ice.pairs.C),2);
    press("z"); assert.equal(state[3],1); assert.equal(inkCount(ice.pairs.C),0);
    press("z"); press("Escape"); choose(5); draw(); press("Escape"); choose(3);
    press("q"); draw(); press("Enter");
    assert.equal(chapter,9); assert.equal(page,"flights"); assert(!hasReply(true));
    press("e"); press("Enter");
  }
  if (n===67) {
    press("ArrowRight"); press(" "); press("ArrowRight"); settle();
    press("ArrowRight"); settle(); draw();
    assert.equal(inkCount(ice.pairs.C),1); assert.equal(state[3],0);
    press("Escape"); choose(4); press("Enter");
    assert.equal(moves,"040"); assert.equal(inkCount(ice.pairs.C),1);
    press("r");
  }
  if (n===80) {
    assert.equal(gold(),81);
    press("ArrowDown"); press("Enter"); assert.equal(page,"brief"); assert.equal(chapter,10);
    press("Enter"); press(" "); assert.equal(moves,""); assert(message);
    press("ArrowRight"); settle(); press("h"); draw(); assert.equal(hint,4);
    assert.equal(landing(state),11);
    const start=state;
    hit(545,236); advance(140); draw(); assert(anim.swing); press("z");
    assert.deepEqual(state,start);
    press(" "); settle(); assert.equal(state[2],start[0]);
    press("Escape"); choose(4); press("Enter");
    assert.equal(moves,"04"); assert.equal(state[2],start[0]);
    press("r"); press("Escape"); choose(5); draw(); press("Escape"); choose(3);
    press("q"); draw(); press("Enter"); assert.equal(chapter,12); assert.equal(page,"flights");
    press("e"); press("Enter");
  }
  if (n===104) {
    assert.equal(gold(),105);
    press("ArrowDown"); press("Enter"); assert.equal(page,"brief"); assert.equal(chapter,13);
    press("Enter"); press(" "); assert.equal(moves,""); assert(message);
    press("ArrowRight"); settle(); press("h"); draw(); assert.equal(hint,4);
    const origin=state;
    hit(545,236); advance(140); draw(); assert(anim.swap); press("z");
    assert.deepEqual(state,origin);
    hit(267,274); settle(); assert.notEqual(state[2],origin[2]);
    const packed=state;
    press("Escape"); choose(4); press("Enter");
    assert.equal(moves,"04"); assert.deepEqual(state,packed);
    press("r"); press("Escape"); choose(5); draw(); press("Escape"); choose(3);
    press("q"); draw(); press("Enter"); assert.equal(chapter,15); assert.equal(page,"flights");
    press("e"); press("Enter");
  }
  if (n%8===0) {
    assert.equal(page,"brief"); draw(); press("Enter");
  }
  assert.equal(level,n); assert.equal(page,"play");
  assert(ice.wings);
  draw();
  const path=playRoute();
  let s=initial();
  assert(ice.drift?/[4-7]/.test(path):path.includes("4"));
  for (const d of path) {
    const trace=[], after=slide(s,+d,trace);
    assert.deepEqual(trace.at(-1),after);
    if (ice.pocket && d==="4") {
      assert.equal(after[0],s[0]); assert.notEqual(after[2],s[2]);
      const row=Math.floor(s[0]/ice.w), map=layout(s[2]), next=layout(after[2]);
      for (let k=0;k<ice.w;k++) {
        assert.equal(next[row*ice.w+k],map[ice.bag*ice.w+k]);
        assert.equal(next[ice.bag*ice.w+k],map[row*ice.w+(ice.slots===-4?ice.w-1-k:k)]);
      }
    } else if (ice.swing && d==="4") {
      assert.equal(after[0],landing(s)); assert.equal(after[2],s[0]);
      assert.equal(after[3],ice.slots===-2?-s[3]:s[3]);
    } else if (!ice.drift && d==="4") {
      const trip=flight(s[3],s[1]);
      sends++;
      if (s[2]&~trip.mask) replaced++;
      assert.equal(after[0],s[0]);
      assert.equal(after[2],trip.mask);
      assert.equal(after[1],s[1]|trip.bells|trip.lights);
      assert.equal(after[3],0);
    }
    if (!ice.drift && !ice.pocket && ice.sea[after[0]]) assert.equal(slide(after,SEND),after);
    s=after;
  }
  const saved=JSON.stringify(profile);
  hit(80,230); assert.equal(page,"world"); draw();
  assert.equal(island,Math.floor(n/8)); assert.equal(islandRecord(island).count,n%8+1);
  press("z"); draw(); assert.equal(historyStep,1);
  press("Escape"); assert.equal(page,"complete"); assert.equal(JSON.stringify(profile),saved);
  press("ArrowUp"); press("Enter");
  assert.equal(page,"replay");
  let delivered=false;
  for (let i=0;i<800 && replay;i++) {
    advance(50);
    if (i%23===0) draw();
    if (replay && won(state)) delivered=true;
  }
  assert(delivered && page==="complete","Incomplete replay "+n);
  assert.equal(JSON.stringify(profile),saved);
  if (!n) { choose(3); advance(600); press("Escape"); assert(won(state) && !anim && !replay) }
  press("Enter");
  if (n%8===7) { assert.equal(page,"airletter"); draw(); press("Enter") }
}
assert.equal(page,"menu");
assert.equal(sends,77); assert.equal(replaced,26);
assert.equal(profile.route,1); assert.equal(profile.best[0],3);
assert.equal(profile.daily["2020-01-03"],9);
assert.equal(gold(),129);
console.log("48 flights, 32 stamp routes, 24 swing routes, 24 pocket routes and 128 replays, 77 launches, 26 bridge replacements, separate saves passed");

choose(2); draw(); assert.equal(page,"map");
press("ArrowLeft"); press("Enter");
assert.equal(level,0);
press("ArrowRight"); press("ArrowUp"); settle();
assert.equal(moves,"03"); press("r");
for (let n=0;n<40;n++) {
  assert.equal(level,n); draw(); playRoute(); press("Enter");
  if (n%10===9) { assert.equal(page,"postcard"); draw(); press("Enter") }
}
assert.equal(page,"menu"); assert.equal(gold(),168); assert.equal(outfits(),5);
choose(3); assert(daily); draw(); playRoute(); assert(profile.daily[day]); press("Enter");
assert.equal(page,"menu");
for (let n=40;n<100;n++) for (let m=0;m<4;m++) {
  ice=make(n,m);
  let s=initial(), path=solve(s);
  assert.equal(path.length,ice.par);
  for (const d of path) s=slide(s,+d);
  assert(won(s));
}
const beforeLetters=JSON.stringify(profile);
press("m"); draw(); assert.equal(page,"world");
for (let i=0;i<20;i++) {
  assert.equal(islandRecord(i).stage,3);
  if (island!==i) hit(...DATA.points[i]);
  assert.equal(island,i); draw();
  for (let k=1;k<=4;k++) { press("z"); draw(); assert.equal(historyStep,k%4) }
}
press("Enter"); assert.equal(page,"map"); assert.equal(chapter,3); press("Escape");
console.log("All 20 restored islands and their histories passed");
for (let region=0;region<20;region++) {
  const wings=region<16, i=wings?region:region-16;
  openBook(wings,i*(wings?8:10)); draw();
  press("ArrowUp"); press("ArrowRight"); press("Enter"); draw();
  assert.equal(page,wings?"reread":"letter");
  press("Escape"); assert.equal(chapter,i); assert.equal(cursor,13);
}
assert.equal(JSON.stringify(profile),beforeLetters);
console.log("40 coast deliveries, 240 daily layouts and 20 archived letters passed");
`);
const winter=boot();
winter(helpers+`
assert.equal(winterPage(),0);
const scores=JSON.stringify([profile.wingBest,profile.nightBest,profile.wingRoute,profile.nightRoute]);
hit(381,304); draw(); assert.equal(page,"winter");
press("e"); assert.equal(episode,0);
hit(365,323); press("ArrowRight"); settle();
press("Escape"); choose(3); press("Escape"); key("z",true); key("Enter",true);
assert.equal(moves,"0"); press("r");
for (let i=0;i<12;i++) {
  if (i) {
    assert.equal(page,"winter"); assert.equal(episode,i); draw();
    if (DATA.scenes[i][4]>=0) hit(510,323); else press("Enter");
  }
  assert.equal(ice.name,DATA.winter[i][0]); draw(); playRoute();
  assert.equal(profile.winterBest[i],ice.par);
  assert.equal(profile.winterPaths[i],"");
  choose(3); draw(); press("Escape"); choose(0);
}
draw();
assert.equal(episode,12);
assert.equal(JSON.stringify(profile.replies),"[1,1,1]");
for (let i=0;i<6;i++) assert.equal(storyLine("@"+i),DATA.answers[i][1]);
assert.equal(JSON.stringify([profile.wingBest,profile.nightBest,profile.wingRoute,profile.nightRoute]),scores);
`);
boot()(helpers+`
press("t"); assert.equal(episode,12);
press("q"); assert.equal(episode,11);
hit(330,33); assert.equal(episode,1); assert.equal(cursor,1);
hit(298,325); assert.equal(profile.replies[0],0);
press("Escape"); choose(4); press("t"); draw(); assert.equal(episode,12);
assert.equal(storyLine("@3"),DATA.answers[3][0]);
console.log("Twelve Winter Post deliveries, reply changes, ending and reload passed");
`);
const privateWindow=boot(true);
privateWindow(helpers+`
assert(!persistent);
press("Enter"); press("Enter");
reduced=true;
playRoute();
assert.equal(profile.wingBest[0],3);
assert(!persistent);
console.log("Offline session with storage blocked passed");
`);

// Optional cross-check against the current Godot implementation. Compare both
// the optimal route and every alternative action from each of its positions.
if (process.env.GODOT) {
  const log=execFileSync(process.env.GODOT,["--headless","--script","tests/web_reference.gd"],{encoding:"utf8"});
  const line=log.split("\n").find(s=>s.startsWith("FLIGHT_REFERENCE "));
  assert(line,"Missing Godot comparison data");
  const reference=line.slice("FLIGHT_REFERENCE ".length);
  run(`
    let comparisons=0;
    const unpack=s=>[s[0],s[1],String(s[2]),s[3]];
    const reference=${reference};
    assert.equal(reference.length,charts.length+DATA.winter.length);
    reference.forEach(([path,steps],n)=>{
      const ep=n-charts.length;
      ice=ep<0?make(n,0,true):make(DATA.scenes[ep][0]*8,0,true,DATA.winter[ep]);
      let s=initial();
      assert.equal(path,solve(s));
      for (let j=0;j<steps.length;j++) {
        const choices=(ice.drift?[0,1,2,3,4,5,6,7]:[0,1,2,3,4]).map(d=>unpack(slide(s,d)));
        const trip=ice.pocket||ice.drift||ice.swing?null:flight(s[3],s[1]);
        const step=ice.pocket?[unpack(s),layout(s[2]),pocketReason(s),layout(slide(s,4)[2]),choices]:ice.swing?[unpack(s),takeoffs(s),projection(s),landing(s),choices]:ice.drift?[unpack(s),[0,1,2,3].map(d=>reach(s,d)),choices]:
          [unpack(s),trip.paths,trip.clipped,trip.bells,trip.lights,trip.flames,String(trip.mask),choices];
        assert.deepEqual(step,steps[j],ice.name+" move "+j);
        s=slide(s,+path[j]);
        comparisons+=choices.length;
      }
      assert(won(s));
    });
    console.log("Godot matched all flight, stamp, swing and pocket previews and "+comparisons+" possible next actions");
  `);
}
