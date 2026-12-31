// Keep original tile indices in the bag. A packed row uses three bits for
// its source and one for orientation, matching the Godot replay state.
function layout(z) {
  if (!ice.layouts.has(z)) {
    const map=[];
    for (let r=0;r<ice.h;r++) {
      const strip=z>>(r*4)&15;
      for (let x=0;x<ice.w;x++) map.push((strip&7)*ice.w+(strip&8?ice.w-1-x:x));
    }
    ice.layouts.set(z,map);
  }
  return ice.layouts.get(z);
}
function pocketReason(s) {
  if (!(ice.seams & (1<<Math.floor(s[0]/ice.w)))) return "Find a row marked with a zip.";
  const i=layout(s[2])[ice.bag*ice.w+s[0]%ice.w];
  return "~#".includes(ice.cells[i])?"Water under your skates. Try another column.":"";
}
function pocketAction(s,d,trace) {
  let [p,m,z]=s;
  if (d===SEND) {
    if (pocketReason(s)) return s;
    const a=4*Math.floor(p/ice.w), b=4*ice.bag;
    const packed=((z>>a)&15) ^ (ice.slots===-4?8:0);
    z=(z&~((15<<a)|(15<<b)))|((z>>b&15)<<a)|(packed<<b);
    const next=[p,m|(ice.letters[layout(z)[p]]||0),z,0];
    if (trace) trace.push(next);
    return next;
  }
  const order=layout(z);
  while (true) {
    const q=adjacent(p,d);
    if (q<0 || q>=ice.bag*ice.w || "~#".includes(ice.cells[order[q]])) break;
    p=q; m|=ice.letters[order[p]]||0;
    if (trace) trace.push([p,m,z,0]);
    if ("BM".includes(ice.cells[order[p]])) break;
  }
  return s[0]===p?s:[p,m,z,0];
}
function satchel(x,y,size=1,angle=0) { sprite(394,244,46,42,x,y,size,angle) }
function movingStrip(i) {
  const r=Math.floor(i/ice.w);
  return anim?.swap && (r===ice.bag || r===Math.floor(state[0]/ice.w));
}
function pocketCenter(i) {
  const [x,y]=center(i);
  const incoming=Math.floor(i/ice.w)===ice.bag;
  const end=incoming?Math.floor(state[0]/ice.w):ice.bag;
  const v=reduced?1:Math.min(1,anim.elapsed/anim.duration);
  const u=v*v*(3-2*v), arc=Math.sin(u*Math.PI), scale=1-.48*arc;
  const face=ice.slots===-4 && !incoming?Math.cos(u*Math.PI):1;
  const px=267+(x-267)*scale*face+arc*(incoming?-101:101);
  const py=y+(center(end*ice.w)[1]-y)*u;
  ctx.save();
  ctx.translate(px,py);
  ctx.scale(scale*Math.max(.035,Math.abs(face)),scale);
  ctx.translate(-px,-py);
  return [px,py];
}
function pocketBase() {
  const left=center(0)[0]-18, span=ice.w*37, by=center(ice.bag*ice.w)[1];
  slab(left-41,by-25,span+49,51,C.night,5);
  slab(left-39,by-23,span+45,47,C.petrol,4);
  slab(left-3,by-21,span+6,43,C.deep);
  for (let j=1;j<span;j+=9) {
    rect(left+j,by-24,5,2,C.sun);
    rect(left+j,by+22,5,2,C.sun);
  }
  satchel(left-21,by,.76,-.12);
  if (page==="play") hits.push({id:8,x:left-41,y:by-25,w:span+49,h:51});
  for (let r=0;r<ice.bag;r++) {
    if (!(ice.seams&(1<<r))) continue;
    const y=center(r*ice.w)[1], active=r===Math.floor(state[0]/ice.w), ink=active?C.gold:C.violet;
    slab(left-32,y-13,31,26,C.night,4); slab(left-30,y-11,30,22,ink);
    slab(left-27,y-5,14,10,C.night,2); rect(left-24,y-2,6,4,ink);
    for (let j=0;j<3;j++) rect(left-14+j*4,y-3+j%2*3,4,4,C.night);
    if (active) slab(left-3,y-19,span+6,38,"#ffca5847");
    for (let j=0;j<span;j+=8) rect(left+j,y+15,4,2,ink);
  }
}
function pocketLayer() {
  if (anim?.swap) return;
  const i=ice.bag*ice.w+state[0]%ice.w, [x,y]=center(i);
  const wet=ice.cells[layout(state[2])[i]]==="~", hue=wet?"#ff6556":C.foam;
  for (let dx of [-1,1]) for (let dy of [-1,1]) {
    const px=x+dx*16, py=y+dy*16;
    rect(px-(dx===1?8:1),py-2,10,5,C.night); rect(px-2,py-(dy===1?8:1),5,10,C.night);
    rect(px-(dx===1?7:1),py-1,9,3,hue); rect(px-1,py-(dy===1?7:1),3,9,hue);
  }
  if (wet) for (let j=-6;j<=6;j++) {
    rect(x+j-1,y+j-1,3,3,hue); rect(x+j-1,y-j-1,3,3,hue);
  }
  arrow(x,y-26,1);
}
function pocketPreview(order,row,y,flip) {
  for (let j=0;j<ice.w;j++) {
    const x=554+(j-(ice.w-1)*.5)*13;
    const source=order[row*ice.w+(flip?ice.w-1-j:j)], c=ice.cells[source];
    slab(x-6,y-6,13,14,C.night,2);
    if (c==="~") { rect(x-3,y,7,1,C.blue); continue }
    slab(x-5,y-5,11,11,c==="B"?C.gold:C.cyan,1);
    if (c==="M") pic("box",x-5,y-9,.53);
    if (c==="L" && !(state[1]&ice.letters[source])) pic("mail",x-6,y-4,.72);
  }
}
function pocketCard() {
  const x=484,y=61,row=Math.floor(state[0]/ice.w), order=layout(state[2]);
  const active=ice.seams&(1<<row), ready=!pocketReason(state) && !anim && !won(state);
  slab(x-2,y-2,144,221,C.night,4); slab(x,y,140,215,C.page);
  stripes(x+6,y+4,13,10); label("Mailbag",554,y+16,C.deep,1,1);
  satchel(554,y+50,1.06,.08);
  label("Onto ice",554,y+80,C.petrol,1,1);
  pocketPreview(order,ice.bag,y+98,false);
  label(ice.slots===-4?"Into bag - flip":"Into bag",554,y+117,C.petrol,1,1);
  if (active) pocketPreview(order,row,y+136,ice.slots===-4);
  else label("Find a zip",554,y+133,C.blue,1,1);
  slab(x+9,y+162,122,29,C.night);
  slab(x+9,y+160,122,28,hint===4?C.gold:ready?C.foam:"#c4c6c6");
  label(anim?.swap?"Packing...":replay?"Replay":pad?"A   Swap":"Space  Swap",554,y+171,C.night,1,1);
  if (page==="play") hits.push({id:8,x:x+5,y:y+155,w:130,h:39});
  label(won(state)?"Delivered!":anim?.swap?"Swapping":anim?"Skating":!active?"Find a zip":ready?"Ready":"Over water",554,y+198,C.petrol,1,1);
}
function pocketTip() {
  if (won(state)) return "Delivered!";
  if (anim?.swap) return ice.slots===-4?"The row you pack flips left to right.":"The gold strip goes into the bag.";
  if (level===POCKET_START) {
    if (moves==="") return "Slide right to line up with ice in your bag.";
    if (moves==="0") return pad?"Press A to swap the gold row with your bag.":"Press Space or click Swap to trade the gold row with your bag.";
    if (moves==="04") return "You packed the gap! Skate right across the new ice.";
    if (moves==="040") return "Slide up through the letter to the mailbox.";
  }
  if (pocketReason(state)) return pocketReason(state);
  if (ice.slots===-4) return "The row you pack flips left to right. Check the lower preview.";
  if (layout(state[2]).indexOf(ice.post)>=ice.bag*ice.w) return "Your mailbox is in the bag. Swap it onto the ice.";
  if (state[1]===ice.all) return "All letters aboard! Bring the mailbox to you or skate to it.";
  return "Swap this row with the strip in your bag. You stay put.";
}
