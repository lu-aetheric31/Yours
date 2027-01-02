"use strict";
// Keep the Godot action order. State = tile, collected objectives, terrain,
// flight plan or stamp count. On stamp routes, actions 4..7 lay a strip.
const routes = DATA.routes, charts = DATA.charts, SEND = 4, NIGHT_START = 32, DRIFT_START = 48, COPY_START = 64, SWING_START = 80, POCKET_START = 104;
const dirs = [1,0,-1,0], dys = [0,1,0,-1];
const coasts = ["Driftwood Bay","Ember Inlet","Glass Strait","Starfall Sound"];
let ice;

function make(idx, mirror=0, wings=false, custom=null) {
  const [name,grid,par,slots=0] = custom || (wings ? charts : routes)[idx];
  const pocket=wings && idx>=POCKET_START;
  let rows = grid.slice();
  if (pocket) rows.push(charts[idx][5]);
  if (mirror & 1) rows.reverse();
  if (mirror & 2) rows = rows.map(r => [...r].reverse().join(""));
  const cells = rows.join(""), letters = {}, cracks = {}, tunnels = [], bells = {};
  let count = 0;
  [...cells].forEach((c,i) => {
    if (c==="L") letters[i] = 1 << count++;
    if (c==="X") cracks[i] = 1 << Object.keys(cracks).length;
    if (c==="O") tunnels.push(i);
  });
  [...cells].forEach((c,i) => { if (c==="*") bells[i] = 1 << count++ });
  const lanterns={};
  let goals=0;
  [...cells].forEach((c,i)=>{
    if (c==="F") lanterns[i]=0;
    if (c==="D") { lanterns[i]=1<<count++; goals|=lanterns[i] }
  });
  // A chart can have more than 32 cells. Use a full-width bit per water tile.
  const sea = [...cells].map((c,i) => "~*+FDTACV".includes(c) ? 1n << BigInt(i) : 0n);
  const swing=wings && idx>=SWING_START && !pocket;
  const seals={};
  if (swing) [...cells].forEach((c,i)=>{ if (c==="W") seals[i]=1<<count++ });
  const drift=wings && idx>=DRIFT_START && idx<SWING_START;
  let pins=0n, strip=0n, stock=0;
  if (drift) [...cells].forEach((c,i)=>{
    if (c==="A") pins|=sea[i];
    if (c==="T") { strip|=sea[i]; stock++ }
  });
  const pairs={}, partners={}, impressions=sea.slice();
  for (const kind of ["C","V"]) {
    const a=cells.indexOf(kind), b=cells.lastIndexOf(kind);
    if (a<0 || !drift) continue;
    pairs[kind]=sea[a]|sea[b];
    partners[a]=b; partners[b]=a;
    impressions[a]=impressions[b]=pairs[kind];
  }
  return {pocket,bag:rows.length-1,seams:pocket?charts[idx][4]:0,layouts:new Map(),swing,seals,drift,pins,strip,stock,pairs,partners,impressions,name,par,slots,wings,cells,letters,cracks,tunnels,bells,sea,lanterns,goals,
    start:cells.indexOf("S"), post:cells.indexOf("M"), w:rows[0].length, h:rows.length,
    all:(1<<count)-1, perches:["P","Q"].map(c=>cells.indexOf(c)).filter(i=>i>=0),
    tapeMask:slots>0 ? (1<<(6*slots))-1 : 0, flights:new Map(), solutions:new Map()};
}

function initial() {
  if (ice.pocket) {
    let order=0;
    for (let r=0;r<ice.h;r++) order|=r<<(r*4);
    return [ice.start,0,order,0];
  }
  if (ice.swing) return [ice.start,0,ice.cells.indexOf("R"),1];
  return [ice.start,0,ice.wings ? ice.strip : 0,0];
}
function atPost(s) { return (ice.pocket?layout(s[2])[s[0]]:s[0])===ice.post }
function won(s) { return atPost(s) && s[1]===ice.all && (!ice.drift || (s[2]&ice.pins)===ice.pins) }
function adjacent(p,d) {
  const x=p%ice.w+dirs[d], y=Math.floor(p/ice.w)+dys[d];
  return x<0 || x>=ice.w || y<0 || y>=ice.h ? -1 : x+y*ice.w;
}

// A stroke stores direction in two bits and length in four. Cache the complete
// prediction so flight paths, bridge placement, replays and hints agree.
function flight(tape,mail=0) {
  // New lights supply sparks only from the following launch onwards.
  const key=tape|((mail&ice.goals)<<18);
  if (ice.flights.has(key)) return ice.flights.get(key);
  const flames=[];
  let lights=0;
  const plan=[], paths=[], marks=[];
  for (let n=tape; n; n>>=6) plan.unshift([n&3,(n&63)>>2]);
  let mask=0n, bells=0, length=0, clipped=false;
  ice.perches.forEach((start,k) => {
    const path=[start], ends=[];
    let p=start, turn=0, carrying=false;
    const sparks=[false];
    strokes: for (const [dir,steps] of plan) {
      const base=k===0 ? dir : 2-dir;
      for (let i=0;i<steps;i++) {
        p=adjacent(p,(base+turn)&3);
        if (p<0) { clipped=true; break strokes }
        path.push(p);
        mask |= ice.sea[p];
        bells |= ice.bells[p] || 0;
        if (ice.cells[p]==="+") turn++;
        const lamp=ice.lanterns[p];
        if (lamp!==undefined) {
          if (!lamp || (mail&lamp)) carrying=true;
          else if (carrying) { lights|=lamp; carrying=false }
        }
        if (ice.goals) sparks.push(carrying);
      }
      ends.push(path.length-1);
    }
    length=Math.max(length,path.length-1);
    paths.push(path);
    flames.push(sparks);
    marks.push(ends);
  });
  const trip={plan,paths,marks,mask,bells,lights,flames,length,clipped};
  ice.flights.set(key,trip);
  return trip;
}

function reason([p,mail,bridge,tape]) {
  if (!(tape >> (6*(ice.slots-1)))) return "Fill the flight plan by sliding.";
  if (ice.sea[p]) return "Skate onto solid ice before sending.";
  const trip=flight(tape,mail);
  if (!trip.length) return "The bird faces out to sea. Try another slide.";
  if (bridge===trip.mask && (mail|trip.bells|trip.lights)===mail) return "That flight changes nothing. Try another slide.";
  return "";
}

// Stamp Drift state reuses the bridge mask. Slot 3 holds stamps in the roll.
function reach(s,d) {
  const cells=[];
  let x=s[0], occupied=s[2];
  for (let i=0;i<s[3];i++) {
    x=adjacent(x,d);
    if (x<0 || !ice.impressions[x] || (ice.impressions[x]&occupied)) break;
    occupied|=ice.impressions[x];
    cells.push(x);
  }
  return cells;
}
function stampAction(s,d,trace) {
  let [p,mail,strip,roll]=s;
  if (d>=4) {
    for (const cell of reach(s,d-4)) {
      strip|=ice.impressions[cell]; roll--;
      if (trace) trace.push([p,mail,strip,roll]);
    }
    return roll===s[3]?s:[p,mail,strip,roll];
  }
  while (true) {
    const x=adjacent(p,d);
    if (x<0 || ice.cells[x]==="#" || (ice.sea[x] && !(strip&ice.sea[x]))) break;
    if (ice.sea[p] && ice.cells[p]!=="A") {
      strip&=~ice.sea[p];
      if (!(strip&ice.impressions[p])) roll++;
    }
    p=x; mail|=ice.letters[x]||0;
    if (trace) trace.push([p,mail,strip,roll]);
    if ("BMA".includes(ice.cells[p])) break;
  }
  return p===s[0]?s:[p,mail,strip,roll];
}
function slide(s,d,trace) {
  if (ice.pocket) return pocketAction(s,d,trace);
  if (ice.swing) return swingAction(s,d,trace);
  if (ice.drift) return stampAction(s,d,trace);
  let [p,mail,b,tape=0]=s;
  if (d===SEND) {
    if (!ice.wings || reason(s)) return s;
    const trip=flight(tape,mail), result=[p,mail|trip.bells|trip.lights,trip.mask,0];
    if (trace) trace.push(result);
    return result;
  }
  let distance=0;
  while (true) {
    const q=adjacent(p,d);
    if (q<0 || ice.cells[q]==="#") break;
    const c=ice.cells[q];
    if (ice.wings) {
      if (ice.sea[q] && !(b & ice.sea[q])) break;
    } else {
      if (c==="~" || (c==="X" && (b&ice.cracks[q]))) break;
      b |= ice.cracks[p] || 0;
    }
    p=q;
    distance++;
    mail |= ice.letters[p] || 0;
    if (trace) trace.push([p,mail,b,tape]);
    if ("BMPQ".includes(c)) break;
    if (c==="O") {
      p=ice.tunnels[0]===p ? ice.tunnels[1] : ice.tunnels[0];
      if (trace) trace.push([p,mail,b,tape]);
      break;
    }
  }
  if (p===s[0]) return s;
  if (ice.wings) tape=((tape<<6)|(distance<<2)|d)&ice.tapeMask;
  const result=[p,mail,b,tape];
  if (trace) trace[trace.length-1]=result;
  return result;
}

function solve(s) {
  const key=s.join(",");
  if (ice.solutions.has(key)) return ice.solutions.get(key);
  const queue=[[s,""]], seen=new Set([key]);
  for (let i=0; i<queue.length; i++) {
    const [here,path]=queue[i];
    if (won(here)) {
      ice.solutions.set(key,path);
      return path;
    }
    for (let d=0; d<(ice.drift?8:ice.wings?5:4); d++) {
      const next=slide(here,d);
      if (next===here) continue;
      const k=next.join(",");
      if (!seen.has(k)) { seen.add(k); queue.push([next,path+d]) }
    }
  }
  ice.solutions.set(key,null);
  return null;
}
