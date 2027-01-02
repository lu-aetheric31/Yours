// The map has no independent save file. It reads each island's slice of the
// campaign scores so older profiles and replayed routes produce the same town.
let island=0, historyStep=0, mapReturn="menu", mapCursor=0, previousStage=-1;
function regionId() { return ice.wings?chapter:chapter+16 }
function regionName(i) { return i<16?DATA.regions[i]:coasts[i-16] }
function islandRecord(i) {
  let campaign=0;
  while (campaign+1<DATA.starts.length && DATA.starts[campaign+1]<=i) campaign++;
  const total=i<16?8:10, first=(i-DATA.starts[campaign])*total;
  const scores=i<16?chartProfile(i*8).scores:profile.best;
  const count=scores.slice(first,first+total).filter(Boolean).length;
  const stage=count===total?3:count>=total/2?2:count?1:0;
  const limit=unlocked(scores);
  let target=first;
  while (target<first+total-1 && scores[target]) target++;
  return {campaign,total,first,count,stage,locked:limit<first,target:Math.min(target,limit)};
}
function openWorld() {
  if (episode>=0) return;
  if (!["menu","pause","complete"].includes(page)) return;
  mapReturn=page; mapCursor=cursor===40?0:cursor;
  if (page!=="menu" && !daily) island=regionId();
  else if (page==="menu") {
    const c=[0,6,7,8,9,10].indexOf(cursor);
    if (c>=0) island=DATA.starts[c]+Math.floor(chartProfile(DATA.starts[c]*8).route/8);
    else if (cursor===1 || cursor===2) island=16+Math.floor(profile.route/10);
  }
  historyStep=0;
  go("world",island);
}
function moveIsland(d) {
  let row=Math.floor(island/5), col=row%2?4-island%5:island%5;
  row=(row+dys[d]+4)%4; col=(col+dirs[d]+5)%5;
  island=cursor=row*5+(row%2?4-col:col);
  historyStep=0;
}
function chooseIsland(id) {
  if (id===23) { go(mapReturn,mapCursor); return }
  if (id<20 && id!==island) { cursor=island=id; historyStep=0; return }
  const r=islandRecord(island);
  if (id===22) { historyStep=(historyStep+1)%(r.stage+1); return }
  if (r.locked && id!==21) { beep(130); return }
  const base=island<16?DATA.starts[r.campaign]*8:0;
  if (id===21 || r.stage===3) openBook(island<16,base+(r.locked || r.stage===3?r.first:r.target));
  else if (island<16) openWings(base+r.target,true);
  else start(r.target,true);
}
function paintIsland(i,stage,x,y,scale=1,locked=false) {
  if (!assets.islands?.naturalWidth) return;
  ctx.save();
  if (locked) ctx.globalAlpha=.5;
  ctx.drawImage(assets.islands,i*72,stage*60,72,60,Math.round(x-36*scale),Math.round(y-30*scale),Math.round(72*scale),Math.round(60*scale));
  ctx.restore();
}
function mapButton(id,text,x,y,w,h,ink=C.blue) {
  hits.push({id,x,y,w,h});
  slab(x,y+2,w,h,C.night); slab(x,y,w,h,ink);
  label(text,x+w/2,y+Math.floor((h-7)/2),ink===C.gold?C.night:C.snow,1,1);
}
function ocean(x,y,w,h) {
  rect(x,y,w,h,C.deep);
  for(let j=0;j<32;j++) rect(x,y+Math.floor(j*h/32),w,Math.ceil(h/32),"rgba(22,71,108,"+Math.sin(j*Math.PI/32)+")");
  for(let j=0;j<165;j++){
    const a=x+6+(j*97+Math.trunc(4*Math.sin(t*.54+j))+w-20)%(w-20);
    const b=y+4+(j*71+j*j*3)%(h-8);
    rect(a,b,3+j%9,1,"rgba(150,238,255,"+(.09+.05*Math.sin(j+t*1.7))+")");
    if (!(j%4)) rect(a-2,b+2,5,1,"#96eeff17");
  }
}
function worldMap() {
  rect(0,0,640,360,C.night); ocean(5,39,384,283);
  const records=DATA.points.map((_,i)=>islandRecord(i));
  const restored=records.filter(r=>r.stage===3).length;
  if (restored===20) for (let k=0;k<4;k++) {
    const u=(t*.63+k*.27)%1;
    for(let j=0;j<10;j++){
      const a=j*Math.PI*.2+k;
      ctx.globalAlpha=1-u;
      rect([84,226,307,159][k]+Math.cos(a)*(5+15*u),[140,221,87,283][k]+Math.sin(a)*(5+15*u)+8*u*u,2,2,[C.gold,C.foam,"#ff6556",C.snow][k]);
      ctx.globalAlpha=1;
    }
  }
  label("World map",14,13,C.snow,2); pic("mail",164,14);
  label(records.reduce((sum,r)=>sum+r.count,0)+" / 168",188,16,C.sun);
  label(restored+" / 20 restored",376,16,C.foam,1,2);
  DATA.points.forEach(([x,y],i)=>{
    const r=records[i];
    if (i && records[i-1].campaign===r.campaign) {
      const [a,b]=DATA.points[i-1];
      for (let k=3;k<10;k++) rect(a+(x-a)*k/12-1,b+(y-b)*k/12+4,3,2,r.locked?"#527499":C.gold);
    }
  });
  DATA.points.forEach(([x,y],i)=>{
    const r=records[i];
    if (i===island) {
      for (let j=0;j<48;j++) {
        const a=j*Math.PI/24;
        rect(x+35*Math.cos(a)-1,y+19*Math.sin(a)+8,3,3,C.gold);
      }
      arrow(x,y-23+2*Math.sin(4*t),1);
    }
    paintIsland(i,r.stage,x,y,1,r.locked);
    slab(x-17,y+19,34,11,C.night,2);
    if(r.locked) {
      slab(x-4,y+23,9,6,C.fade,1); rect(x-3,y+20,7,4,C.fade); rect(x-1,y+21,3,2,C.night);
    } else label(r.count+"/"+r.total,x,y+21,i===island?C.gold:r.stage===3?C.foam:C.snow,1,1);
    hits.push({id:i,x:x-33,y:y-25,w:66,h:56});
  });
  const r=records[island], stage=r.stage-historyStep;
  slab(395,8,237,342,C.page,5); stripes(402,13,17,13);
  label(DATA.campaigns[r.campaign],514,24,C.petrol,1,1);
  label(regionName(island),514,39,C.night,2,1);
  slab(405,60,217,125,C.deep); ocean(407,62,213,121);
  paintIsland(island,stage,514,119,2);
  if (stage===3) for(let j=0;j<6;j++) star(427+j*34,80+j*37%20,Math.sin(t*2+j)>.4?3:2,C.gold);
  const cap=["Before the mail","First parcel","Halfway","Restored"][stage];
  label(historyStep?"Archive   /   "+cap:cap+"   /   "+r.count+" of "+r.total,514,194,C.petrol,1,1);
  label(DATA.notes[island][stage],514,209,C.night,1,1);
  for(let k=0;k<r.total;k++) {
    const x=514+(k-(r.total-1)*.5)*18;
    slab(x-7,225,14,8,k<r.count?C.petrol:"#d8cba9",1);
    if ([0,r.total/2-1,r.total-1].includes(k)) rect(x-2,227,4,4,k<r.count?C.gold:"#927551");
  }
  const next=[1,r.total/2,r.total,r.total][r.stage];
  let text=next===1?"First delivery brings supplies":"Next change at "+next+" deliveries";
  if (r.stage===3) text="All deliveries complete";
  if (r.locked) text="Finish "+regionName(island-1)+" first";
  label(text,514,242,C.petrol,1,1);
  if (r.locked) label("Route locked",514,267,C.blue,1,1);
  else mapButton(20,(pad?"A  ":"Enter  ")+(r.stage===3?"Open book":"Sail to route "+two(r.target+1)),408,257,211,25,C.gold);
  if(r.stage<3) mapButton(21,(pad?"LB":"Q")+"  Book",408,291,101,22);
  else label("Island log",457,299,C.petrol,1,1);
  if (r.stage) mapButton(22,(pad?"X":"Z")+(historyStep<r.stage?"  Earlier":"  Today"),517,291,102,22);
  else label("No history yet",568,299,C.blue,1,1);
  mapButton(23,pad?"B  Back":"Esc  Back",408,320,211,21);
  label(restored===20?"Island festival":"Select an island",15,337,restored===20?C.sun:C.snow);
  label(pad?"D-pad to explore":"Arrows to explore",379,337,C.cyan,1,2);
}
function worldBadge() {
  const i=regionId(),r=islandRecord(i),changed=previousStage>=0 && previousStage<r.stage;
  const reveal=changed && pageTime<.8 && !reduced;
  slab(10,97,134,157,C.night,4); slab(12,99,130,153,C.deep,4);
  label(changed?"Island changed":"Island post",77,109,changed?C.gold:C.cyan,1,1);
  paintIsland(i,reveal?previousStage:r.stage,77,158,1.5);
  if(reveal) {
    const u=Math.max(0,(pageTime-.12)/.68),cut=60-2*Math.round(30*u*u*(3-2*u)),y=113+cut*1.5;
    if (cut<60 && assets.islands.naturalWidth) {
      rect(23,y,108,203-y,C.deep);
      ctx.drawImage(assets.islands,i*72,r.stage*60+cut,72,60-cut,23,y,108,203-y);
      for(let k=0;k<9;k++) star(36+k*10,y+Math.sin(t*12+k)*3,1+k%2,C.sun);
    }
  } else if(changed) for(let k=0;k<5;k++) star(34+21*k,132+Math.sin(k*6.9+t)*5,2,C.gold);
  label(regionName(i),77,203,C.snow,1,1);
  mapButton(40,pad?"Y  World map":"M  World map",18,219,118,24);
}
