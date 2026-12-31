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

// Reuse the original local storage key. Coast and Paper Wings each keep their
// own route, input history and records. Device settings and outfits are shared.
const profileKey="floe-post-web";
let persistent=true;
function loadProfile() {
  const data={best:Array(40).fill(0),coat:0,route:0,moves:"",daily:{},
    wingBest:Array(32).fill(0),wingRoute:0,wingMoves:"",
    nightBest:Array(16).fill(0),nightRoute:0,nightMoves:""};
  try {
    const saved=JSON.parse(localStorage.getItem(profileKey));
    if (saved && typeof saved==="object") {
      for (const [scores,route,path] of [["best","route","moves"],["wingBest","wingRoute","wingMoves"],["nightBest","nightRoute","nightMoves"]]) {
        const old=saved[scores];
        if (!Array.isArray(old) || old.length!==data[scores].length) continue;
        data[scores]=old.map(x=>Number.isSafeInteger(x)&&x>0?x:0);
        const max=unlocked(data[scores]);
        data[route]=Number.isInteger(saved[route]) ? Math.max(0,Math.min(saved[route],max)) : 0;
        if (typeof saved[path]==="string") data[path]=saved[path].slice(0,4096);
      }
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
function gold() { return stamps(profile.best,routes)+stamps(profile.wingBest,charts)+stamps(profile.nightBest,charts.slice(NIGHT_START)) }
function outfits() { return 1+[3,10,20,40].filter(n=>gold()>=n).length }

let page="menu", cursor=0, hits=[], chapter=0, level=0, day="", daily=false;
let state, past=[], moves="", pending=-1, anim=null, replay=null, hint=-1;
let message="", until=0, t=0, reduced=false, pad=false, from="menu", newOutfit=false;
function go(screen,selection=0) {
  page=screen; cursor=selection; hits=[]; pending=-1;
  canvas.style.cursor="default";
}
function note(text) { message=text; until=performance.now()+4500 }
function isNight() { return chapter>=4 }
function localLevel() { return isNight()?level-NIGHT_START:level }
function flightTitle() { return isNight()?"Night shift":"Paper wings" }
function openWings(idx,resume=false) {
  if (idx>=NIGHT_START) {
    const n=idx-NIGHT_START;
    if (n%8===0 && !profile.nightBest[n] && !(resume && n===profile.nightRoute && profile.nightMoves)) {
      level=idx; chapter=idx/8; daily=false;
      go("brief");
    } else start(idx,resume,true);
    return;
  }
  const continuing=resume && idx===profile.wingRoute && profile.wingMoves;
  if (idx%8===0 && !profile.wingBest[idx] && !continuing) {
    level=idx; chapter=idx/8; daily=false;
    go("brief");
  } else start(idx,resume,true);
}
function start(idx,resume=false,wings=false) {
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
  level=idx; ice=make(idx,mirror,wings);
  state=initial(); past=[]; moves=""; anim=null; replay=null;
  hint=-1; message=""; newOutfit=false;
  const current=isNight()?profile.nightRoute:wings?profile.wingRoute:profile.route;
  if (resume && !daily && current===localLevel()) {
    const saved=isNight()?profile.nightMoves:wings?profile.wingMoves:profile.moves;
    for (const ch of saved) {
      if (!(wings?"01234":"0123").includes(ch)) break;
      const next=slide(state,+ch);
      if (next===state || won(next)) break;
      past.push(state); state=next; moves+=ch;
    }
  }
  remember(); go("play");
}
function restart() { start(daily?-1:level,false,ice.wings) }
function remember() {
  if (daily || replay) return;
  if (isNight()) { profile.nightRoute=localLevel(); profile.nightMoves=moves }
  else if (ice.wings) { profile.wingRoute=level; profile.wingMoves=moves }
  else { profile.route=level; profile.moves=moves }
  save();
}
function push(d) {
  if (anim) { pending=d; return }
  const trace=[], next=slide(state,d,trace);
  if (next===state) {
    if (d===SEND && ice.wings) note(reason(state));
    beep(130); return;
  }
  if (!replay) past.push(state);
  moves+=d; hint=-1; message=""; remember();
  const trip=d===SEND ? flight(state[3],state[1]) : null;
  anim={trace,trip,at:0,elapsed:0,duration:trip?180+115*trip.length:82};
  beep(trip ? 740 : 300+d*45, trip ? .18 : .12);
}
function finish() {
  const n=moves.length, before=outfits();
  if (daily) profile.daily[day]=Math.min(profile.daily[day]||Infinity,n);
  else {
    const scores=isNight()?profile.nightBest:ice.wings?profile.wingBest:profile.best;
    scores[localLevel()]=Math.min(scores[localLevel()]||Infinity,n);
    const next=scores.includes(0)?unlocked(scores):Math.min(scores.length-1,localLevel()+1);
    if (isNight()) { profile.nightRoute=next; profile.nightMoves="" }
    else if (ice.wings) { profile.wingRoute=next; profile.wingMoves="" }
    else { profile.route=next; profile.moves="" }
  }
  newOutfit=outfits()>before;
  save(); go("complete"); beep(1040,.3);
}
function arrive() {
  const before=state;
  state=anim.trace[anim.at++];
  if (state[1]!==before[1]) beep(anim.trip ? 890 : 1110, anim.trip ? .48 : .16);
  if (anim.at<anim.trace.length) return;
  anim=null;
  if (replay) {
    replay.wait=won(state)?1000:replay.moves[moves.length]==="4"?880:380;
    if (won(state)) beep(1040,.3);
    return;
  }
  if (won(state)) { finish(); return }
  if (solve(state)===null) note("No path left. Undo a move or restart.");
  else if (state[0]===ice.post) note(isNight()?"Light every lantern and collect the mail.":Object.keys(ice.bells).length?
    "Ring all the bells and collect every letter.":"Collect every letter before delivering.");
  if (pending>=0) { const d=pending; pending=-1; push(d) }
}
function undo() {
  if (!past.length) { beep(130); return }
  state=past.pop(); moves=moves.slice(0,-1); anim=null; pending=-1;
  hint=-1; message=""; remember(); beep(440);
}
function suggest() {
  if (anim) return;
  const path=solve(state);
  if (path) {
    hint=+path[0];
    const tip=["Slide right","Slide down","Slide left","Slide up","Send the bird"][hint];
    note(tip+". "+path.length+(path.length===1?" move left.":" moves left."));
  } else note("No path left. Undo a move or restart.");
  beep();
}
function watch() {
  replay={moves,state,wait:550};
  state=initial(); moves=""; message=""; hint=-1;
  go("replay");
}
function endReplay() {
  moves=replay.moves; state=replay.state; replay=null; anim=null;
  go("complete");
}
function advance(ms) {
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
