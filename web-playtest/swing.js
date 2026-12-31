// Swing state = skater, letters and pressed seals, pivot, turn sign.
function radius([p,,anchor]) {
  const dx=p%ice.w-anchor%ice.w, dy=Math.floor(p/ice.w)-Math.floor(anchor/ice.w);
  return dx && dy?0:Math.abs(dx)+Math.abs(dy);
}
function projection(s) {
  if (!radius(s)) return -1;
  const [p,,anchor,turn]=s, x=anchor%ice.w, y=Math.floor(anchor/ice.w);
  const a=x-turn*(Math.floor(p/ice.w)-y), b=y+turn*(p%ice.w-x);
  return a<0 || a>=ice.w || b<0 || b>=ice.h?-1:b*ice.w+a;
}
function swingBlocked(i,pivot) {
  return i<0 || i===pivot || !!ice.sea[i] || ice.cells[i]==="#";
}
function landing(s) {
  const i=projection(s);
  return swingBlocked(i,s[2])?-1:i;
}
function takeoffs([,mail,anchor,turn]) {
  const out=[];
  for (let p=0;p<ice.cells.length;p++) {
    if (!swingBlocked(p,anchor) && landing([p,mail,anchor,turn])>=0) out.push(p);
  }
  return out;
}
function swingReason(s) {
  if (!radius(s)) return "Line up in the same row or column as the spool.";
  if (projection(s)<0) return "That swing leaves the map. Try a shorter line.";
  return "Aim for ice. The red X marks a blocked landing.";
}
function swingAction(s,d,trace) {
  let [p,mail,anchor,turn]=s;
  if (d===SEND) {
    const dest=landing(s);
    if (dest<0) return s;
    const after=[dest,mail|ice.seals[p]|ice.letters[dest],p,ice.slots===-2?-turn:turn];
    if (trace) trace.push(after);
    return after;
  }
  while (true) {
    const next=adjacent(p,d);
    if (swingBlocked(next,anchor)) break;
    p=next; mail|=ice.letters[p]||0;
    if (trace) trace.push([p,mail,anchor,turn]);
    if ("BM".includes(ice.cells[p])) break;
  }
  return p===s[0]?s:[p,mail,anchor,turn];
}

function spool(x,y,reverse=false,scale=1,angle=0) { sprite(reverse?538:490,174,40,42,x,y,scale,angle) }
function waxSeal(x,y,pressed=false,scale=1) { sprite(pressed?538:490,222,32,38,x,y,scale) }
function twine(x,y,a,b) {
  const n=Math.max(1,Math.ceil(Math.hypot(a-x,b-y)/2));
  for (const r of [2,1]) for (let j=0;j<n;j++) {
    rect(x+(a-x)*j/n-r,y+(b-y)*j/n-r,2*r+1,2*r+1,r===2?C.night:j%5<3?C.snow:"#ff6556");
  }
}
function arcPoint(origin,anchor,angle) {
  const [x,y]=anchor, dx=origin[0]-x, dy=origin[1]-y, c=Math.cos(angle), s=Math.sin(angle);
  return [x+dx*c-dy*s,y+dx*s+dy*c];
}
function swingLayer() {
  const [p,mail,pivot,turn]=state, origin=center(p), anchor=center(pivot);
  const reverse=turn<0, hue=reverse?C.cyan:C.gold, dest=landing(state);
  for (const [index,bit] of Object.entries(ice.seals)) {
    const i=+index, [x,y]=center(i);
    if (i!==pivot) waxSeal(x+(p===i?12:0),y+(p===i?9:0),mail&bit,p===i ? .55 : 1);
  }
  if (anim?.swing) {
    const f=reduced?1:Math.min(1,anim.elapsed/anim.duration);
    const ease=v=>v*v*(3-2*v), u=ease(Math.min(1,f/.79)), end=ease(Math.max(0,(f-.78)/.22));
    const pos=arcPoint(origin,anchor,u*turn*Math.PI/2);
    const blend=(pt,t)=>anchor.map((a,i)=>a+(pt[i]-a)*t);
    const [x,y]=blend(origin,end);
    if (end<.96) twine(...anchor,...blend(pos,1-end));
    spool(x,y-Math.sin(end*Math.PI)*8,end<.85||ice.slots!==-2?reverse:!reverse,size()/42,end*turn*2*Math.PI);
    return pos;
  }
  if (!anim && (page==="play" || page==="replay") && !won(state)) {
    for (const i of takeoffs(state)) {
      if (i===p || i===dest) continue;
      const [x,y]=center(i);
      slab(x-17,y+8,9,9,C.night,2);
      rect(x-15,y+10,5,5,C.foam); rect(x-14,y+11,2,2,C.snow);
    }
    if (dest>=0) {
      twine(...anchor,...origin);
      const n=radius(state)*7;
      for (let j=2;j<n-2;j++) {
        const [x,y]=arcPoint(origin,anchor,(j+t*2.8%1)/n*turn*Math.PI/2);
        rect(x-2,y-2,5,5,C.night); rect(x-1,y-1,3,3,j%3?hue:C.snow);
      }
      const [cx,cy]=center(dest);
      for (let j=0;j<28;j++) {
        const a=j*Math.PI/14, x=cx+17*Math.cos(a), y=cy+17*Math.sin(a);
        rect(x-2,y-2,5,5,C.night); rect(x-1,y-1,3,3,hint===4?C.foam:hue);
      }
    } else if (projection(state)>=0) {
      const [x,y]=center(projection(state));
      for (const k of [-1,1]) for (let j=-9;j<=9;j++) {
        rect(x+j-2,y+k*j-2,5,5,C.night);rect(x+j-1,y+k*j-1,3,3,"#ff6556");
      }
    }
  }
  spool(...anchor,reverse,size()/42);
  if (ice.seals[pivot]) waxSeal(anchor[0]+12,anchor[1]+10,true,.58);
  if (pivot===ice.post) pic("box",anchor[0]+5,anchor[1]-1,.72);
  return origin;
}

function swingCard() {
  const x=484,y=61,mid=x+70,rev=state[3]<0,ink=rev?"#1362a2":"#ab451e";
  const ready=landing(state)>=0 && !anim && !won(state);
  slab(x-2,y-2,144,221,C.night,4); slab(x,y,140,215,C.page);
  stripes(x+6,y+4,13,10); label("Parcel twine",mid,y+17,C.deep,1,1);
  for (let k=0;k<39;k++) {
    const a=k*Math.PI/22;
    rect(mid+28*Math.sin(a)*(rev?1:-1)-1,y+62+28*Math.cos(a),3,3,ink);
  }
  arrow(mid,y+91,rev?0:2);
  spool(mid,y+63,rev,1.09);
  label(rev?"Counterclockwise":"Clockwise",mid,y+106,ink,1,1);
  for (let j=0;j<16;j++) rect(x+7+j*8,y+120,4,1,"#b79d81");
  const seals=Object.values(ice.seals);
  if (seals.length) {
    const n=seals.filter(bit=>state[1]&bit).length;
    waxSeal(x+26,y+140,n===seals.length,.8);
    label("Seals  "+n+"/"+seals.length,x+46,y+137,C.deep);
  } else label(radius(state)?"Radius  "+radius(state):"Find a mint dot",mid,y+137,C.petrol,1,1);
  slab(x+9,y+164,122,28,C.night);
  slab(x+9,y+162,122,27,hint===4?C.gold:ready?C.foam:"#c4c6c6");
  label(anim?.swing?"Swinging...":replay?"Replay":pad?"A   Swing":"Space  Swing",mid,y+172,C.night,1,1);
  if (page==="play") hits.push({id:8,x:x+5,y:y+158,w:130,h:37});
  let foot=radius(state)?"No landing":"Line up";
  if (ready) foot=ice.slots===-2?"Reverses next":"Ready";
  label(anim?.swing?"Reeling in":won(state)?"Delivered!":foot,mid,y+199,C.petrol,1,1);
}
function swingTip() {
  if (won(state)) return "Delivered!";
  if (anim?.swing) return "The spool moves to your takeoff tile.";
  const n=localLevel();
  if (n===0) {
    if (!moves) return "Slide right to the mint dot. That puts you in range of the spool.";
    if (moves==="0") return pad?"Press A to swing along the dotted arc.":"Press Space or click Swing to land on the letter.";
    if (moves==="04") return "The spool moved to your old tile. Slide right to deliver.";
  }
  if (n===1) return "The spool blocks a slide. Stop beside it for a short swing.";
  if (n===2) return "A longer line swings you farther. Try the mint dot by the letter.";
  if (n===3 && !moves) return "Swing first. Your starting spot becomes the next pivot.";
  if (n===8 && !moves.includes("4")) return "The spool reverses after each swing. Gold goes clockwise.";
  const seal=ice.seals[state[0]];
  if (seal && !(state[1]&seal)) return "Swing from this seal to press it with the spool.";
  if (landing(state)>=0) return state[3]<0?"The blue spool swings counterclockwise. Check the landing ring.":
    "The dotted arc leads to the ring. Your takeoff tile becomes the new pivot.";
  if (Object.keys(ice.seals).length && state[1]!==ice.all) return "Start a swing on every red seal. A green check means it is pressed.";
  if (state[1]===ice.all) return "All letters aboard. Reach the red mailbox.";
  return "Stop on a mint dot to swing. The line can cross water and rocks.";
}
