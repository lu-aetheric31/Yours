function openBook(wings,index) {
  const per=wings?8:10;
  chapter=Math.floor(index/per);
  go(wings?"flights":"map",index%per);
}
function turnPage(step) {
  const first=offset(chapter*8)/8;
  const pages=page==="flights"?chartProfile(first*8).scores.length/8:4;
  chapter=first+(chapter-first+step+pages)%pages;
}
function hasReply(wings) {
  const end=chapter*(wings?8:10)+(wings?7:9);
  return wings?chartProfile(end).scores[end-offset(end)]>0:profile.best[end]>0;
}
function selectRoute(id) {
  const wings=page==="flights", per=wings?8:10;
  if (id===10) { go("menu",pocketMode()?10:swingMode()?9:carbon()?8:isDrift()?7:isNight()?6:wings?0:2); return }
  if (id===13) {
    if (hasReply(wings)) go(wings?"reread":"letter");
    return;
  }
  if (id===11 || id===12) {
    turnPage(id===11?-1:1);
    cursor=0; return;
  }
  const n=chapter*per+id;
  const log=wings?chartProfile(n):{route:profile.route,scores:profile.best};
  const local=wings?n-offset(n):n;
  if (id>=per || local>unlocked(log.scores)) { beep(130); return }
  if (wings) openWings(n,local===log.route);
  else start(n,n===profile.route);
}
function choose(id) {
  if (page!=="play") beep();
  if (id===40 && (page==="pause" || page==="complete")) { openWorld(); return }
  switch (page) {
    case "winter": chooseStory(id); break;
    case "world": chooseIsland(id); break;
    case "menu":
      if (id===15) {openStory(winterPage()); return}
      if (id===14) {openWorld(); return}
      if (id===0) openWings(profile.wingRoute,true);
      else if (id===1) start(profile.route,true);
      else if (id===2) openBook(false,profile.route);
      else if (id===3) start(-1);
      else if (id===4) { from="menu"; go("settings") }
      else if (id===5) go("guide");
      else if (id===6) openWings(NIGHT_START+profile.nightRoute,true);
      else if (id===7) openWings(DRIFT_START+profile.driftRoute,true);
      else if (id===8) openWings(COPY_START+profile.copyRoute,true);
      else if (id===9) openWings(SWING_START+profile.swingRoute,true);
      else if (id===10) openWings(POCKET_START+profile.pocketRoute,true);
      break;
    case "brief":
      if (id===1) openBook(true,level);
      else start(level,false,true);
      break;
    case "map": case "flights": selectRoute(id); break;
    case "play":
      if (id===3) go("pause");
      else if (id===7) escape();
      else if (id===4) undo();
      else if (id===5) restart();
      else if (id===6) suggest();
      else if (id===8) sendOrAim();
      else if (ice.drift && !anim && id>=20 && id<=23) push(id-16);
      break;
    case "pause":
      if (id===0) go("play");
      else if (id===1) restart();
      else if (id===2) { from="pause"; go("settings") }
      else if (id===3 && episode>=0) openStory(episode);
      else if (id===3) openBook(ice.wings,daily?profile.route:level);
      else if (id===4) go("menu",episode>=0?15:pocketMode()?10:swingMode()?9:carbon()?8:isDrift()?7:isNight()?6:ice.wings?0:daily?3:1);
      else if (id===5) go("how");
      break;
    case "complete":
      if (id===1) restart();
      else if (episode>=0) id===3?watch():openStory(episode+(id===0?1:0));
      else if (daily) go("menu",3);
      else if (id===2) openBook(ice.wings,level);
      else if (id===3 && ice.wings) watch();
      else if (ice.wings) level%8===7?go("airletter"):openWings(level+1);
      else if (level%10===9) go("postcard");
      else start(level+1);
      break;
    case "airletter": (level===NIGHT_START-1 || level===DRIFT_START-1 || level===COPY_START-1 || level===SWING_START-1 || level===POCKET_START-1 || level===charts.length-1)?go("menu",pocketMode()?10:swingMode()?9:carbon()?8:isDrift()?7:isNight()?6:0):openWings(level+1); break;
    case "postcard": level===39?go("menu",1):start(level+1); break;
    case "replay": endReplay(); break;
    case "reread": go("flights",13); break;
    case "letter": go("map",13); break;
    case "settings":
      if (id===0) { musicOn=!musicOn; if (musicOn) unlockAudio(); else music.pause() }
      if (id===1) soundOn=!soundOn;
      if (id===2) reduced=!reduced;
      if (id===3) { profile.coat=(profile.coat+1)%outfits(); save() }
      if (id===4) go(from,from==="menu"?4:2);
      break;
    case "guide": go("menu",5); break;
    case "how": go("pause",5); break;
  }
}
function escape() {
  switch (page) {
    case "winter": choose(2); break;
    case "world": chooseIsland(23); break;
    case "play": if (aiming || pending===AIM_ROLL) toggleRoll(); else go("pause"); break;
    case "pause": go("play"); break;
    case "settings": choose(4); break;
    case "brief": case "airletter": openBook(true,level); break;
    case "complete": choose(2); break;
    case "flights": case "map": choose(10); break;
    case "menu": break;
    default: choose(0);
  }
}
function navigate(d) {
  if (page==="play") { push(aiming || pending===AIM_ROLL?4+d:d); return }
  const step=d<=1?1:-1;
  if (page==="winter") {
    if (DATA.scenes[episode][4]>=0) cursor=cursor===0?1:0;
    else openStory(episode+step);
    beep(500,.04); return;
  }
  if (page==="world") { moveIsland(d); beep(500,.04); return }
  if (page==="map" || page==="flights") {
    const cols=page==="flights"?4:5;
    if (d%2) {
      if (cursor>=10) cursor=d===1?0:cols;
      else if ((cursor<cols)===(d===1)) cursor+=step*cols;
      else cursor=10;
    } else if (cursor<10) {
      if (cursor%cols===0 && step<0) { turnPage(-1); cursor+=cols-1 }
      else if (cursor%cols===cols-1 && step>0) { turnPage(1); cursor-=cols-1 }
      else cursor+=step;
    } else if (hasReply(page==="flights")) cursor=cursor===10?13:10;
  } else {
    if (page==="menu") {
      const j=menuOrder.indexOf(cursor);
      if (cursor===15) cursor=d===0?14:step>0?2:3;
      else if (cursor===14) cursor=d===2?15:step>0?2:3;
      else if (cursor===3 && d===1) cursor=15;
      else if ((cursor===2 || cursor===4) && d===3) cursor=14;
      else if ((cursor===2 || cursor===4) && d%2===0) cursor=cursor===2?4:2;
      else if (cursor===2 || cursor===4) cursor=d===1?5:3;
      else if (cursor===5 && step<0) cursor=2;
      else cursor=menuOrder[(j+step+menuOrder.length)%menuOrder.length];
      beep(500,.04); return;
    }
    const count=page==="brief"?2:page==="settings"?5:
      page==="pause"?(ice.wings?6:5):page==="complete"?(ice.wings?4:daily?2:3):1;
    cursor=(cursor+step+count)%count;
  }
  beep(500,.04);
}
const arrows=["ArrowRight","ArrowDown","ArrowLeft","ArrowUp"];
function key(k,controller=false) {
  pad=controller;
  unlockAudio();
  if (page==="menu" && (k==="t" || (controller && k==="z"))) {choose(15); return}
  if (page==="winter" && (k==="q" || k==="e")) {choose(k==="q"?3:4); return}
  if (page==="world") {
    if (k==="m" || k==="Escape") { choose(23); return }
    if (k==="q") {choose(21); return}
    if (k==="z") {choose(22); return}
    if (k==="Enter" || k===" ") {choose(20); return}
  }
  if (k==="m" || (controller && k==="h" && page!=="play")) { openWorld(); return }
  const d=arrows.includes(k)?arrows.indexOf(k):["d","s","a","w"].indexOf(k);
  if (d>=0) { navigate(d); return }
  if (k==="Escape" || k==="p") { escape(); return }
  if (k==="Enter" || k===" ") {
    if (page!=="play") choose(cursor);
    else sendOrAim();
  } else if (page==="play") {
    if (k==="z" || k==="Backspace") undo();
    if (k==="h") suggest();
    if (k==="r") restart();
  } else if ((page==="map" || page==="flights") && (k==="q" || k==="e")) choose(k==="q"?11:12);
}
document.addEventListener("keydown",e=>{
  if (e.metaKey || e.ctrlKey || e.altKey) return;
  if (e.target===fsButton && (e.key==="Enter" || e.key===" ")) return;
  if ([...arrows," ","Backspace"].includes(e.key)) e.preventDefault();
  if (!e.repeat) key(e.key.length===1?e.key.toLowerCase():e.key);
});
document.addEventListener("visibilitychange",()=>{
  if (document.hidden) {
    if (page==="play") go("pause");
    if (page==="replay") endReplay();
    music.pause();
  }
});

function pointer(e) {
  const r=canvas.getBoundingClientRect(), scale=Math.min(r.width/W,r.height/H);
  const x=W/2+(e.clientX-r.left-r.width/2)/scale, y=H/2+(e.clientY-r.top-r.height/2)/scale;
  const hit=hits.find(h=>x>=h.x && x<h.x+h.w && y>=h.y && y<h.y+h.h);
  return {x,y,hit};
}
canvas.addEventListener("pointermove",e=>{
  if (e.pointerType==="touch") return;
  const {hit}=pointer(e);
  canvas.style.cursor=hit?"pointer":"default";
  if (hit && (page!=="winter" || hit.id<2) && page!=="play" && page!=="world" && hit.id!==40 && hit.id!==11 && hit.id!==12) cursor=hit.id;
});
canvas.addEventListener("pointerdown",e=>{
  pad=false; unlockAudio();
  if (e.button===2) { if (page==="play") undo(); else escape(); return }
  if (e.button!==0) return;
  const {x,y,hit}=pointer(e);
  if (page==="menu" && x>=380 && x<484 && y>=146 && y<294) {
    greeting=1.1; beep(920,.15); return;
  }
  if (hit) {
    if (hit.id<11 && page!=="world") cursor=hit.id;
    choose(hit.id);
  } else if (page==="play" && y>40 && y<302 && x>0 && x<(ice.wings?478:W)) {
    const [cx,cy]=center(state[0]), dx=x-cx, dy=y-cy;
    if (Math.hypot(dx,dy)>9) navigate(Math.abs(dx)>Math.abs(dy)?dx>0?0:2:dy>0?1:3);
  }
});
canvas.addEventListener("contextmenu",e=>e.preventDefault());

const fsButton=document.getElementById("fs");
fsButton.hidden=!document.fullscreenEnabled;
fsButton.onclick=async()=>{
  fsButton.blur();
  try { await canvas.requestFullscreen() }
  catch { fsButton.hidden=true }
};

let padPrev=[], padAxis=-1, last=0;
function gamepad() {
  let p;
  try { p=navigator.getGamepads?.()[0] } catch { return }
  if (!p) { padPrev=[]; padAxis=-1; return }
  const buttons={0:"Enter",1:"Escape",2:"z",3:"h",4:"q",5:"e",8:"r",9:"Escape",
    12:"ArrowUp",13:"ArrowDown",14:"ArrowLeft",15:"ArrowRight"};
  p.buttons.forEach((b,i)=>{ if (b.pressed && !padPrev[i] && buttons[i]) key(buttons[i],true) });
  padPrev=p.buttons.map(b=>b.pressed);
  const x=p.axes[0]||0, y=p.axes[1]||0, strength=Math.max(Math.abs(x),Math.abs(y));
  if (strength<.4) padAxis=-1;
  else if (padAxis<0 && strength>.7) {
    padAxis=Math.abs(x)>Math.abs(y)?x>0?0:2:y>0?1:3;
    key(arrows[padAxis],true);
  }
}
function frame(now) {
  const dt=Math.min(80,now-(last||now));
  last=now; t=reduced?1:now*.001;
  advance(dt);
  gamepad();
  draw();
  requestAnimationFrame(frame);
}
requestAnimationFrame(frame);
