const canvas=document.querySelector("canvas"), ctx=canvas.getContext("2d");
const W=640, H=360, assets={}, glyph=DATA.glyphs;
for (const [name,url] of Object.entries(DATA.images)) {
  const image=new Image();
  image.src=url;
  assets[name]=image;
}
const music=new Audio(DATA.music);
music.loop=true;
music.volume=.35;
let audio, soundOn=true, musicOn=true;
function beep(hz=600,len=.08) {
  if (!soundOn) return;
  try {
    audio??=new AudioContext();
    if (audio.state==="suspended") audio.resume();
    const o=audio.createOscillator(), g=audio.createGain();
    o.frequency.value=hz;
    g.gain.setValueAtTime(.045,audio.currentTime);
    g.gain.exponentialRampToValueAtTime(.001,audio.currentTime+len);
    o.connect(g); g.connect(audio.destination);
    o.start(); o.stop(audio.currentTime+len);
  } catch {}
}
function unlockAudio() { if (musicOn && music.paused) music.play().catch(()=>{}) }

// Keep the original storage key. Each campaign remembers its route, moves
// and records. Outfits are shared across campaigns.
const profileKey="floe-post-web";
let persistent=true;
function loadProfile() {
  const data={winterBest:DATA.winter.map(()=>0),winterPaths:DATA.winter.map(()=>""),
    replies:[-1,-1,-1],best:Array(40).fill(0),coat:0,route:0,moves:"",daily:{},
    wingBest:Array(32).fill(0),wingRoute:0,wingMoves:"",
    nightBest:Array(16).fill(0),nightRoute:0,nightMoves:"",
    driftBest:Array(16).fill(0),driftRoute:0,driftMoves:"",
    copyBest:Array(16).fill(0),copyRoute:0,copyMoves:"",
    swingBest:Array(24).fill(0),swingRoute:0,swingMoves:"",
    pocketBest:Array(24).fill(0),pocketRoute:0,pocketMoves:""};
  try {
    const saved=JSON.parse(localStorage.getItem(profileKey));
    if (saved && typeof saved==="object") {
      for (const [scores,route,path] of [["best","route","moves"],["wingBest","wingRoute","wingMoves"],["nightBest","nightRoute","nightMoves"],["driftBest","driftRoute","driftMoves"],["copyBest","copyRoute","copyMoves"],["swingBest","swingRoute","swingMoves"],["pocketBest","pocketRoute","pocketMoves"]]) {
        const old=saved[scores];
        if (!Array.isArray(old) || old.length!==data[scores].length) continue;
        data[scores]=old.map(x=>Number.isSafeInteger(x)&&x>0?x:0);
        const max=unlocked(data[scores]);
        data[route]=Number.isInteger(saved[route]) ? Math.max(0,Math.min(saved[route],max)) : 0;
        if (typeof saved[path]==="string") data[path]=saved[path].slice(0,4096);
      }
      data.winterBest=data.winterBest.map((_,i)=>{
        const n=saved.winterBest?.[i];
        return Number.isSafeInteger(n) && n>0?Math.min(n,99999):0;
      });
      data.winterPaths=data.winterPaths.map((_,i)=>typeof saved.winterPaths?.[i]==="string"?saved.winterPaths[i].slice(0,4096):"");
      data.replies=data.replies.map((_,i)=>[0,1].includes(saved.replies?.[i])?saved.replies[i]:-1);
      if (saved.daily && typeof saved.daily==="object") data.daily=saved.daily;
      data.coat=Math.min(4,Math.max(0,saved.coat|0));
    }
  } catch { persistent=false }
  return data;
}
const profile=loadProfile();
function save() {
  try { localStorage.setItem(profileKey,JSON.stringify(profile)); persistent=true }
  catch { persistent=false }
}
function unlocked(scores) {
  const next=scores.indexOf(0);
  return next===-1 ? scores.length-1 : next;
}
function stamps(scores,book) { return scores.filter((n,i)=>n && n<=book[i][2]).length }
function gold() { return stamps(profile.best,routes)+stamps(profile.wingBest,charts)+stamps(profile.nightBest,charts.slice(NIGHT_START))+stamps(profile.driftBest,charts.slice(DRIFT_START))+stamps(profile.copyBest,charts.slice(COPY_START))+stamps(profile.swingBest,charts.slice(SWING_START))+stamps(profile.pocketBest,charts.slice(POCKET_START)) }
function outfits() { return 1+[3,10,20,40].filter(n=>gold()>=n).length }

const AIM_ROLL=8;
let aiming=false;
let episode=-1, page="menu", cursor=0, hits=[], chapter=0, level=0, day="", daily=false;
let state, past=[], moves="", pending=-1, anim=null, replay=null, hint=-1;
let message="", until=0, t=0, reduced=false, pad=false, from="menu", newOutfit=false;
function go(screen,selection=0) {
  if (screen==="menu") episode=-1;
  aiming=false; page=screen; pageTime=0; cursor=selection; hits=[]; pending=-1;
  canvas.style.cursor="default";
}
function note(text) { message=text; until=performance.now()+4500 }
function pocketMode() { return chapter>=13 }
function swingMode() { return chapter>=10 && chapter<13 }
function carbon() { return chapter===8 || chapter===9 }
function chartBook() { return episode>=0?"Story book":pocketMode()?"Pocket book":swingMode()?"Swing book":isDrift()?"Stamp book":"Flight book" }
function isDrift() { return chapter>=6 && chapter<10 }
function isNight() { return chapter===4 || chapter===5 }
function offset(idx) { return idx>=POCKET_START?POCKET_START:idx>=SWING_START?SWING_START:idx>=COPY_START?COPY_START:idx>=DRIFT_START?DRIFT_START:idx>=NIGHT_START?NIGHT_START:0 }
function localLevel() { return episode>=0?episode:level-offset(chapter*8) }
function flightTitle() { return pocketMode()?"Pocket coast":swingMode()?"Spool swing":carbon()?"Carbon copy":isDrift()?"Stamp drift":isNight()?"Night shift":"Paper wings" }
function chartProfile(idx) {
  const prefix=idx>=POCKET_START?"pocket":idx>=SWING_START?"swing":idx>=COPY_START?"copy":idx>=DRIFT_START?"drift":idx>=NIGHT_START?"night":"wing";
  return {scores:profile[prefix+"Best"],path:profile[prefix+"Moves"],route:profile[prefix+"Route"]};
}
function openWings(idx,resume=false) {
  const log=chartProfile(idx), n=idx-offset(idx);
  if (idx%8===0 && !log.scores[n] && !(resume && n===log.route && log.path)) {
    level=idx; chapter=idx/8; daily=false;
    go("brief");
  } else start(idx,resume,true);
}
function start(idx,resume=false,wings=false,story=-1) {
  episode=story;
  daily=idx===-1;
  let mirror=0;
  if (daily) {
    const now=new Date();
    day=[now.getFullYear(),two(now.getMonth()+1),two(now.getDate())].join("-");
    const serial=Math.floor(Date.parse(day+"T00:00:00Z")/86400000);
    idx=40+((serial*17%60)+60)%60;
    mirror=Math.floor(serial/60)%4;
    chapter=((serial%4)+4)%4;
  } else chapter=Math.floor(idx/(wings?8:10));
  level=idx; ice=make(idx,mirror,wings,DATA.winter[episode]);
  resetPose(); facingLeft=false; state=initial(); past=[]; moves=""; anim=null; replay=null;
  hint=-1; message=""; newOutfit=false;
  const current=episode>=0?episode:wings?chartProfile(idx).route:profile.route;
  if (resume && !daily && current===localLevel()) {
    const saved=episode>=0?profile.winterPaths[episode]:wings?chartProfile(idx).path:profile.moves;
    for (const ch of saved) {
      if (!(ice.drift?"01234567":wings?"01234":"0123").includes(ch)) break;
      const next=slide(state,+ch);
      if (next===state || won(next)) break;
      past.push(state); state=next; moves+=ch;
    }
  }
  remember(); go("play");
}
function restart() { start(daily?-1:level,false,ice.wings,episode) }
function remember() {
  if (daily || replay) return;
  if (episode>=0) profile.winterPaths[episode]=moves;
  else if (ice.pocket) { profile.pocketRoute=localLevel(); profile.pocketMoves=moves }
  else if (ice.swing) { profile.swingRoute=localLevel(); profile.swingMoves=moves }
  else if (carbon()) { profile.copyRoute=localLevel(); profile.copyMoves=moves }
  else if (ice.drift) { profile.driftRoute=localLevel(); profile.driftMoves=moves }
  else if (isNight()) { profile.nightRoute=localLevel(); profile.nightMoves=moves }
  else if (ice.wings) { profile.wingRoute=level; profile.wingMoves=moves }
  else { profile.route=level; profile.moves=moves }
  save();
}
function canPrint() { return state[3]>0 && [0,1,2,3].some(d=>reach(state,d).length>0) }
function toggleRoll() {
  if (anim) { pending=pending===AIM_ROLL?-1:AIM_ROLL; return }
  if (!aiming && !canPrint()) {
    note(state[3]?"Move next to open water to unroll.":"Skate off a stamp to collect it.");
    beep(130); return;
  }
  aiming=!aiming; message=""; beep();
}
function sendOrAim() { if (ice.drift) toggleRoll(); else if (ice.wings) push(SEND) }
function push(d) {
  if (anim) { pending=d; return }
  const trace=[], next=slide(state,d,trace);
  if (next===state) {
    if (ice.drift && d>=4) note("Choose a highlighted direction or cancel.");
    else if (d===SEND && ice.wings) note(ice.pocket?pocketReason(state):ice.swing?swingReason(state):reason(state));
    beep(130); return;
  }
  if (d===0 || d===2) facingLeft=d===2;
  if (!replay) past.push(state);
  aiming=false; moves+=d; hint=-1; message=""; remember();
  const swing=ice.swing && d===SEND;
  const swap=ice.pocket && d===SEND;
  const trip=!ice.drift && !swing && !swap && d===SEND ? flight(state[3],state[1]) : null;
  anim={trace,trip,swap,swing,printing:ice.drift && d>=4,d,at:0,elapsed:0,duration:swap?540:swing?480+85*radius(state):trip?180+115*trip.length:d>=4?140:82};
  beep(swap?490:swing?260:trip ? 740 : 300+d*45, swing ? .23 : trip ? .18 : .12);
}
function finish() {
  previousStage=daily || episode>=0?-1:islandRecord(regionId()).stage;
  const n=moves.length, before=outfits();
  if (episode>=0) {
    profile.winterBest[episode]=Math.min(profile.winterBest[episode]||Infinity,n);
    profile.winterPaths[episode]="";
  } else if (daily) profile.daily[day]=Math.min(profile.daily[day]||Infinity,n);
  else {
    const scores=ice.wings?chartProfile(level).scores:profile.best;
    scores[localLevel()]=Math.min(scores[localLevel()]||Infinity,n);
    const next=scores.includes(0)?unlocked(scores):Math.min(scores.length-1,localLevel()+1);
    if (ice.pocket) { profile.pocketRoute=next; profile.pocketMoves="" }
    else if (ice.swing) { profile.swingRoute=next; profile.swingMoves="" }
    else if (carbon()) { profile.copyRoute=next; profile.copyMoves="" }
    else if (ice.drift) { profile.driftRoute=next; profile.driftMoves="" }
    else if (isNight()) { profile.nightRoute=next; profile.nightMoves="" }
    else if (ice.wings) { profile.wingRoute=next; profile.wingMoves="" }
    else { profile.route=next; profile.moves="" }
  }
  newOutfit=outfits()>before;
  save(); go("complete"); beep(1040,.3);
}
function arrive() {
  const before=state;
  state=anim.trace[anim.at++];
  if (!reduced && before[1]!==state[1]) {
    for (const bit of Object.values(ice.letters)) if ((state[1]&bit) && !(before[1]&bit)) {
      const [x,y]=center(state[0]); pickups.push({x,y,age:0});
    }
  }
  if (anim.at===anim.trace.length) brakeTime=.14;
  if (ice.drift && state[2]!==before[2]) {
    const change=state[2]^before[2];
    if (anim.printing && (change&(change-1n))) beep(860,.17);
    beep(anim.printing?630:before[3]===state[3]?290:480,.09);
  }
  if (anim.swap) beep(660,.12);
  if (anim.swing) beep((ice.seals[before[0]] & ~before[1])?810:390,.17);
  if (state[1]!==before[1]) beep(anim.trip ? 890 : 1110, anim.trip ? .48 : .16);
  if (anim.at<anim.trace.length) return;
  anim=null;
  if (replay) {
    replay.wait=won(state)?1000:+replay.moves[moves.length]>=4?880:380;
    if (won(state)) beep(1040,.3);
    return;
  }
  if (won(state)) { finish(); return }
  if (solve(state)===null) note("No path left. Undo a move or restart.");
  else if (atPost(state)) note(ice.swing && Object.keys(ice.seals).length?"Launch from every wax seal and pick up the mail.":ice.drift&&ice.pins?"Cover every brass post and collect the mail.":isNight() && Object.keys(ice.bells).length?"Light the lamps, ring the bell and collect the mail.":isNight()?"Light every lantern and collect the mail.":Object.keys(ice.bells).length?
    "Ring all the bells and collect every letter.":"Collect every letter before delivering.");
  if (pending>=0) { const d=pending; pending=-1; if (d===AIM_ROLL) toggleRoll(); else push(d) }
}
function undo() {
  if (aiming) { toggleRoll(); return }
  if (!past.length) { beep(130); return }
  resetPose(); state=past.pop(); moves=moves.slice(0,-1); anim=null; pending=-1;
  hint=-1; message=""; remember(); beep(440);
}
function suggest() {
  if (anim) return;
  const path=solve(state);
  if (path) {
    hint=+path[0];
    let tip=["Slide right","Slide down","Slide left","Slide up","Send the bird"][hint];
    if (ice.pocket && hint===4) tip="Swap your row with the bag";
    else if (ice.swing && hint===4) tip="Swing around the spool";
    else if (ice.drift) {
      if (hint>=4) tip=(aiming?"Unroll ":pad?"A then ":"Space then ")+["right","down","left","up"][hint-4];
      else aiming=false;
    }
    note(tip+". "+path.length+(path.length===1?" move left.":" moves left."));
  } else note("No path left. Undo a move or restart.");
  beep();
}
function watch() {
  replay={moves,state,wait:550};
  resetPose(); facingLeft=false; state=initial(); moves=""; message=""; hint=-1;
  go("replay");
}
function endReplay() {
  moves=replay.moves; state=replay.state; replay=null; anim=null;
  go("complete");
}
function advance(ms) {
  pageTime+=ms*.001;
  greeting=Math.max(0,greeting-ms*.001);
  if (page==="play" || page==="replay") {
    brakeTime=Math.max(0,brakeTime-ms*.001);
    idleTime=anim?0:idleTime+ms*.001;
    if (pickups.length) pickups=pickups.filter(p=>(p.age+=ms*.001)<.42);
  }
  if (page!=="play" && page!=="replay") return;
  if (anim) {
    anim.elapsed+=ms;
    while (anim && anim.elapsed>=(reduced?22:anim.duration)) {
      anim.elapsed-=reduced?22:anim.duration;
      arrive();
    }
  } else if (replay) {
    replay.wait-=ms;
    if (replay.wait<=0) {
      if (moves.length===replay.moves.length) endReplay();
      else push(+replay.moves[moves.length]);
    }
  }
}
