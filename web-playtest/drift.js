// The ticket, directional preview and solver all use the same placement rule.
function postage(x,y,scale=1,angle=0) { sprite(345,201,42,44,x,y,scale,angle) }
function tack(x,y,filled,scale=1) { sprite(filled?435:393,201,28,30,x,y,scale) }
function stampLayer() {
  const s=size();
  ice.sea.forEach((bit,i)=>{
    if (!bit) return;
    const [x,y]=center(i), solid=!!(bit&state[2]);
    if (solid) postage(x,y,s/42);
    else {
      for (const a of [-1,1]) for (const b of [-1,1]) {
        const xx=x+a*(s/2-5), yy=y+b*(s/2-5);
        rect(xx,yy,3,2,"#96eeff80");
        rect(xx+(a===1?2:0),yy-b*2,1,3,"#96eeff80");
      }
      rect(x-4,y,8,1,"#96eeff80");
    }
    if (bit&ice.pins) tack(x,y-(solid?3:0),solid,solid ? .85 : 1);
  });
  if (page==="play" && !anim && (aiming || hint>=4)) {
    for (let d=0;d<4;d++) {
      if (!aiming && d!==hint-4) continue;
      const strip=reach(state,d), color=hint===d+4?C.gold:C.foam;
      for (const i of strip) {
        const [x,y]=center(i);
        slab(x-18,y-18,36,36,color+"47");
        for (let j=0;j<5;j++) for (const k of [-1,1]) {
          rect(x-15+j*7,y+16*k,4,2,color);
          rect(x+16*k,y-15+j*7,2,4,color);
        }
        if (!(ice.sea[i]&ice.pins)) arrow(x,y,d);
      }
      const [x,y]=center(state[0]), r=21+Math.sin(t*4)*2;
      if (strip.length) arrow(x+dirs[d]*r,y+dys[d]*r,d);
    }
  }
  if (anim?.printing) {
    const i=ice.sea.indexOf(state[2]^anim.trace[anim.at][2]), [x,y]=center(i);
    const u=reduced?1:Math.min(1,anim.elapsed/anim.duration), d=anim.d-4, dist=s*(1-u)*.65;
    postage(x-dirs[d]*dist,y-dys[d]*dist-Math.sin(u*Math.PI)*7,(.54+.46*u)*s/42,(u-1)*.38);
  }
}

function rollCard() {
  const x=484, y=61, n=state[3], ready=!anim && page==="play" && canPrint();
  slab(x-2,y-2,144,221,C.night,4);
  slab(x,y,140,215,C.page);
  stripes(x+6,y+4,13,10);
  label("Stamp roll",x+70,y+17,C.deep,1,1);
  for (let i=0;i<ice.stock;i++) {
    const xx=x+70+(i-(ice.stock-1)*.5)*36;
    if (i<n) postage(xx,y+51,.78);
    else {
      slab(xx-15,y+36,30,30,"#d8cbaa");
      slab(xx-13,y+38,26,26,"#eee1c5");
      label("-",xx,y+47,"#ad9575",1,1);
    }
  }
  label(n+" / "+ice.stock+" ready",x+70,y+76,C.petrol,1,1);
  for (let j=0;j<16;j++) rect(x+7+j*8,y+91,4,1,"#b79d81");
  if (ice.pins) {
    const posts=ice.sea.filter(bit=>bit&ice.pins), full=posts.filter(bit=>bit&state[2]).length;
    tack(x+26,y+107,full===posts.length,.72);
    label("Posts  "+full+"/"+posts.length,x+46,y+104,C.deep);
  } else label("Unroll toward",x+70,y+104,C.deep,1,1);
  for (const [j,d] of [2,3,1,0].entries()) {
    const ok=ready && reach(state,d).length, xx=x+9+j*31;
    slab(xx,y+122,28,28,ok?(hint===4+d?C.blue:C.petrol):"#d8cbaa",2);
    if (ok) {
      arrow(xx+13,y+136,d);
      hits.push({id:20+d,x:xx-1,y:y+120,w:30,h:32});
    } else label("-",xx+14,y+132,"#9c8466",1,1);
  }
  slab(x+9,y+164,122,28,C.night);
  slab(x+9,y+162,122,27,aiming||hint>=4?C.gold:ready?C.foam:"#c4c6c6");
  const action=anim?.printing?"Unrolling...":replay?"Replay":aiming?"Cancel":pad?"A   Unroll":"Space  Unroll";
  label(action,x+70,y+172,C.night,1,1);
  if (page==="play") hits.push({id:8,x:x+5,y:y+158,w:130,h:37});
  label(replay?"Stamp drift":aiming?"Choose direction":ready?"Ready":n?"Find water":"Peel a stamp",x+70,y+199,C.petrol,1,1);
}

function rollTip() {
  if (won(state)) return "Delivered!";
  if (aiming) return "Choose a direction to unroll. Press "+(pad?"A":"Space")+" again to cancel.";
  const n=localLevel();
  if (n===0) {
    if (!moves) return "Slide right. The whale stamp peels off as you leave it.";
    if (moves==="0") return pad?"Press A then right to lay your stamp.":"Press Space then right, or tap the right arrow on the ticket.";
    if (moves==="04") return "Skate right across your stamp and deliver the letter.";
  }
  if (n===1) return "One strip uses as many stamps as will fit in the gap.";
  if (n===2) return "Cross the first gap, then use the same stamp again.";
  if (n===3) return "At the end of the strip, unroll again while standing on a stamp.";
  if (n===8) return "Cover the brass post with a stamp. It stays there and stops your slide.";
  if ((state[2]&ice.pins)!==ice.pins) return "Cover every post. Each keeps a stamp for the rest of this delivery.";
  if (ice.sea[state[0]]) return "You can unroll from a stamp, even around a corner.";
  if (state[1]===ice.all) return "All letters aboard. Reach the red mailbox.";
  return "Skate off a whale stamp to collect it. Unroll it across water.";
}
