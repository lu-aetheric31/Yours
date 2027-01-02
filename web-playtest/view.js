const C={night:"#101936",deep:"#182851",blue:"#305083",snow:"#fffbe9",cyan:"#96eeff",
  gold:"#ffca58",sun:"#fff1ab",fade:"#9dbcdc",foam:"#7fffd2",violet:"#d6abff",
  page:"#fff3cd",petrol:"#11616e",red:"#c94759"};
function two(n) { return String(n).padStart(2,"0") }
function star(x,y,r,col) { rect(x-r,y,2*r+1,1,col); rect(x,y-r,1,2*r+1,col) }
function stripes(x,y,n,step) {
  for (let i=0;i<n;i++) rect(x+i*step,y,step-4,3,i%2?C.red:C.petrol);
}
function rect(x,y,w,h,c){ctx.fillStyle=c;ctx.fillRect(Math.round(x),Math.round(y),Math.round(w),Math.round(h))}
function slab(x,y,w,h,c,r=3){rect(x+r,y,w-2*r,h,c);rect(x,y+r,w,h-2*r,c);rect(x+1,y+1,w-2,h-2,c)}
function pic(name,x,y,s=1,flip=false){let im=assets[name];if(!im||!im.complete||!im.naturalWidth)return;ctx.save();ctx.translate(Math.round(x),Math.round(y));if(flip)ctx.scale(-1,1);ctx.drawImage(im,0,0,Math.round(im.width*s),Math.round(im.height*s));ctx.restore()}
function tw(str,s=1){return (String(str).length*6-1)*s}
function label(str,x,y,col=C.snow,s=1,align=0){str=String(str).toUpperCase();if(align)x-=tw(str,s)*(align===1 ? .5 : 1);for(let ch of str){let g=glyph[ch];if(g)for(let row=0;row<7;row++){let bits=parseInt(g.slice(row*2,row*2+2),16);for(let k=0;k<5;k++)if(bits&(16>>k))rect(x+k*s,y+row*s,s,s,col)}x+=6*s}}
function button(id,text,x,y,w,h=25){let on=cursor===id && page!=="play";hits.push({id,x,y,w,h});slab(x,y+2,w,h,C.night);slab(x,y,w,h,on?C.gold:C.blue);label(text,x+w/2,y+(h-7)/2,on?C.night:C.snow,1,1)}
function panel(x=110,y=36,w=420,h=288){rect(0,0,W,H,"#10193688");slab(x-3,y-3,w+6,h+8,C.night,6);slab(x,y,w,h,C.deep,5);rect(x+5,y,w-10,1,C.cyan)}
function size() { return ice.pocket?37:Math.min(42,Math.floor(240/ice.h)) }
function center(i) {
  const s=size();
  if (ice.pocket) return [267+(i%ice.w-(ice.w-1)/2)*s,65+Math.floor(i/ice.w)*s+(i>=ice.bag*ice.w?23:0)];
  return [(ice.wings?267:320)+(i%ice.w-(ice.w-1)/2)*s,172+(Math.floor(i/ice.w)-(ice.h-1)/2)*s];
}
function drawBoard(){
 if (!daily) {
   const i=regionId(),stage=islandRecord(i).stage;
   paintIsland(i,stage,34,235,.84);
   if(stage===3) star(43,212+2*Math.sin(t*2),2,C.gold);
 }
 let s=size();
 const order=ice.pocket?layout(state[2]):null;
 if (ice.pocket) pocketBase();
 const ready=state[1]===ice.all && (!ice.drift || (state[2]&ice.pins)===ice.pins);
 let tiles=Array.from({length:ice.cells.length},(_,i)=>i);
 if (anim?.swap) tiles=tiles.filter(i=>!movingStrip(i)).concat(tiles.filter(movingStrip));
 for(const i of tiles){let source=order?order[i]:i,c=ice.cells[source];if(ice.sea[source]||(c==="X"&&(state[2]&ice.cracks[i])))continue;
 let [cx,cy]=movingStrip(i)?pocketCenter(i):center(i),x=cx-s/2,y=cy-s/2;
 slab(x-1,y+4,s+2,s+6,C.night);slab(x,y+3,s,s+4,"#2174a0");rect(x+4,y+s,5,5,"#41bbd8")
 let col=({X:"#66cada",O:"#cebcff",B:"#ffd997",M:ready?"#aaf4c6":"#ddf6ef"})[c]||["#a2e8f6","#afeaf8","#abecfa"][(i*7+Math.floor(i/ice.w))%3];
 if (ice.pocket && !"BM".includes(c)) {
   const r=Math.floor(i/ice.w);
   if (r===ice.bag) col="#91f0dd";
   else if (ice.seams&(1<<r)) col=r===Math.floor(state[0]/ice.w)?"#ffdf93":"#d3c6fa";
 }
 slab(x,y,s,s,"#5ebdd7",2);slab(x+1,y,s-2,s-2,col,2);rect(x+3,y,s-6,2,"#e2feff");
 for(let k=0;k<3;k++)rect(x+4+(i*31+k*11)%(s-13),y+5+(i*17+k*23)%(s-10),2+k*2,1,"#d4f6fc");
 if(c==="#")pic("rock",cx-15,cy-11,1.25);
 if(c==="L"&&!(state[1]&ice.letters[source]))pic("mail",cx-13,cy-10+Math.round(Math.sin(t*3+i)*1.6),1.5);
 if(c==="M"){
   if (ice.pocket && state[0]===i && !anim) pic("box",cx+6,cy-16,.85);
   else pic("box",cx-12,cy-22,1.25);
   if (ice.pocket && ready) star(cx-13,cy-14,4,C.gold);
 }
 if(c==="B"){for(let j=0;j<5;j++){rect(x+3,y+4+j*(s-8)/5,s-6,5,"#c3753c");rect(x+4,y+4+j*(s-8)/5,s-8,2,"#f7b85d")}}
 if(c==="X"){ctx.strokeStyle=C.blue;ctx.lineWidth=2;ctx.beginPath();ctx.moveTo(x,y+6);ctx.lineTo(x+9,y+15);ctx.lineTo(x+14,y+12);ctx.lineTo(x+21,y+20);ctx.lineTo(x+s-1,y+s-4);ctx.stroke()}
 if(c==="O"){for(let k=0;k<4;k++){let r=14-k*3;slab(cx-r,cy-r,r*2,r*2,["#8659dd","#f4caff","#6947b7","#47338e"][k])}label("*",cx,cy-4,C.snow,1,1)}
 if (movingStrip(i)) ctx.restore();
 }
 if (ice.pocket) pocketLayer();
 else if (ice.drift) stampLayer();
 else if (ice.wings && !ice.swing) airLayer();
 let [x,y]=ice.swing?swingLayer():center(state[0]);
 if (anim?.swap) y-=21*Math.sin(Math.PI*(reduced?1:Math.min(1,anim.elapsed/anim.duration)));
 else if (anim && !anim.trip && !anim.swing) {
   const next=anim.trace[anim.at], [a,b]=center(next[0]);
   let f=reduced?1:Math.min(1,anim.elapsed/anim.duration);
   if (ice.cells[state[0]]==="O" && ice.cells[next[0]]==="O") f=f<.5?0:1;
   x+=(a-x)*f; y+=(b-y)*f;
 } else if (!reduced && !anim?.swing) y+=Math.round(Math.sin(t*3)*.75);
 slab(x-12,y+9,24,5,"#539fc5");
 skate(x,y);
 if (!anim && !aiming && hint>=0 && hint<4) arrow(x+dirs[hint]*24,y+dys[hint]*24,hint);
 else if (!anim && ice.wings && localLevel()===0 && !replay && (moves===""||moves==="04"))
   arrow(x+20+Math.sin(t*5)*2,y,0);
 if (page==="play" || page==="replay") drawHUD();
}

function drawHUD() {
  slab(10,8,302,30,"#101936eb");
  label(episode>=0?"The Last Winter Post":daily?day:(ice.wings?DATA.regions:coasts)[chapter],22,12,C.cyan);
  label((daily?"":two(localLevel()+1)+" ")+ice.name,22,21,C.snow,2);
  slab(323,8,256,30,"#101936eb");
  pic("mail",334,17);
  const letters=Object.values(ice.letters);
  label(letters.filter(bit=>state[1]&bit).length+"/"+letters.length,357,16,C.gold,2);
  rect(400,14,1,18,C.blue);
  label(ice.wings?"Moves":"Slides",409,20,C.snow);
  label(moves.length,453,16,C.snow,moves.length<1000?2:1);
  pic("stamp",502,17); label("Par",520,20,C.sun); label(ice.par,555,16,C.gold,2,1);
  if (ice.pocket) pocketCard();
  else if (ice.swing) swingCard();
  else if (ice.drift) rollCard();
  else if (ice.wings) ticket();
  if (replay) {
    slab(116,314,408,34,C.night,4);
    if (ice.pocket) satchel(138,331,.59);
    else if (ice.swing) spool(138,331,state[3]<0,.65);
    else if (carbon()) inkPad(138,331,chapter===9,1,.55);
    else if (ice.drift) postage(138,331,.63); else glider(138,333);
    label("Your delivery   /   Replay",161,328); button(0,"End replay",386,320,129);
    return;
  }
  button(3,"II",585,8,44,30);
  const notice=message && performance.now()<until;
  const help=notice?message:ice.pocket?pocketTip():ice.swing?swingTip():ice.drift?rollTip():ice.wings?wingTip():state[1]===ice.all?
    "All letters aboard! Reach the mailbox.":"Collect every letter. Reach the red mailbox.";
  slab(320-tw(help)/2-9,302,tw(help)+18,17,C.night);
  label(help,320,307,notice||state[1]===ice.all?C.sun:C.snow,1,1);
  slab(93,323,454,30,"#101936ea");
  const keys=pad?["X","Back","Y","Start"]:["Z","R","H","Esc"];
  [aiming?"Cancel":"Undo","Restart","Hint",aiming?"Cancel":"Pause"].forEach((v,i)=>button(i+4,keys[i]+"  "+v,101+i*111,326,105,22));
}

const menuNames=["Paper wings","Coast route","Coast book","Daily post","Settings","Field guide","Night shift","Stamp drift","Carbon copy","Spool swing","Pocket coast"];
const menuOrder=[0,6,7,8,9,10,1,3,2,4,5];
function menu() {
  harbor();
  sprite(102,62,204,124,160,86);
  star(54,49,4,C.snow); star(260,131,4,C.sun); star(271,117,2,C.snow);
  pic("box",499,178,4);
  titleCourier();
  for (let i=0;i<16;i++) {
    const u=i/16;
    rect(263+109*u,122-31*u+12*Math.sin(5*u+t*.7),3,2,C.sun);
  }
  glider(386,88+Math.sin(t*2)*5,0,3);
  star(421,56+Math.cos(t*2)*3,3,C.sun);
  const records={0:profile.wingBest,1:profile.best,6:profile.nightBest,7:profile.driftBest,8:profile.copyBest,9:profile.swingBest,10:profile.pocketBest};
  menuOrder.slice(0,-3).forEach((i,row)=>{
    const active=i===cursor, x=55+(active?4:0), y=146+row*19;
    hits.push({id:i,x:51,y:y-1,w:227,h:19});
    slab(x,y,218,18,active?C.gold:"#101936da");
    if (active) rect(x+3,y,212,2,C.sun);
    if (!i) glider(x+17,y+11,0,.85);
    else if (i===10) satchel(x+17,y+9,.44);
    else if (i===9) spool(x+17,y+9,false,.5);
    else if (i===8) inkPad(x+17,y+10,false,1,.46,.08);
    else if (i===7) postage(x+17,y+10,.47,-.1);
    else if (i===6) lantern(x+17,y+11,true,.7);
    else if (i===1) pic("mail",x+9,y+6);
    else star(x+17,y+10,5,active?C.night:C.gold);
    label(menuNames[i],x+33,y+3,active?C.night:C.snow,2);
    if (records[i]) {
      const done=records[i].filter(Boolean).length, count=records[i].length;
      label(two(done)+"/"+two(count),x+210,y+6,active?C.petrol:done===count?C.gold:C.cyan,1,2);
    }
  });
  button(2,menuNames[2],55,301,106,21);
  button(4,menuNames[4],167,301,106,21);
  button(5,menuNames[5],55,326,218,21);
  const desc=["Fold your slides into a bird","40 classic deliveries","Replay a coast route",
    "One puzzle a day","Sound, motion and colors","Learn the ice","Carry sparks across the sea",
    "Peel up your own path","One stamp makes two prints","Swing on a moving spool","Pack a row of the coast"];
  slab(290,324,325,24,"#101936ee");
  mapButton(15,pad?"X   Story campaign":"T   Story campaign",290,294,170,23,cursor===15?C.gold:C.petrol);
  mapButton(14,pad?"Y   World map":"M   World map",468,294,147,23,cursor===14?C.gold:C.blue);
  label(cursor===15?"The Last Winter Post   /   "+two(winterPage())+" of 12":cursor===14?"Visit the islands":desc[cursor],302,333,C.snow);
  if (cursor===10) satchel(347,234+Math.sin(t*2)*2,2.18,-.1);
  if (cursor===9) {
    for (let i=0;i<12;i++) {
      const a=i*Math.PI/23,x=347-49*Math.sin(a),y=235-49*Math.cos(a);
      rect(x-2,y-2,5,5,C.night); rect(x-1,y-1,3,3,C.gold);
    }
    arrow(298,235,1); spool(347,235,false,2.12,.16*Math.sin(t*2));
  }
  if (cursor===8) {
    inkPad(336,218+Math.sin(t*2)*4,false,1,1.38,-.2);
    inkPad(361,246+Math.cos(t*2)*4,true,1,1.3,.18);
  }
  if (cursor===7) postage(346,224+Math.sin(t*2)*4,1.82,-.17);
  if (cursor===6) lantern(354,248,true,2.2);
  if (records[cursor]) {
    const campaign=cursor===1?routes:charts.slice(({0:0,6:NIGHT_START,7:DRIFT_START,8:COPY_START,9:SWING_START,10:POCKET_START})[cursor]);
    pic("stamp",557,330); label(two(stamps(records[cursor],campaign)),583,333,C.gold);
  }
}

function bookView() {
  const flying=page==="flights", per=flying?8:10, cols=per/2;
  const records=flying?chartProfile(chapter*8).scores:profile.best;
  const book=flying?charts.slice(offset(chapter*8)):routes;
  const local=chapter-offset(chapter*8)/8, pages=records.length/per;
  panel(80,34,480,292);
  label(flying?chartBook()+"   /   "+flightTitle():"Route book   /   Coast route",320,52,C.cyan,1,1);
  label((flying?DATA.regions:coasts)[chapter],320,73,C.snow,2,1);
  button(11,"<",108,67,33); button(12,">",499,67,33);
  for (let i=0;i<pages;i++) rect(323-pages*7+i*14,99,9,3,i===local?C.gold:C.blue);
  for (let j=0;j<per;j++) {
    const n=local*per+j, x=107+j%cols*436/cols, y=114+Math.floor(j/cols)*56;
    const w=436/cols-10, cx=x+w/2, locked=n>unlocked(records);
    hits.push({id:j,x,y,w,h:45});
    slab(x-2,y-2,w+4,50,cursor===j?C.gold:C.night,4);
    slab(x,y,w,45,locked?C.deep:C.blue);
    label(two(n+1),cx,y+8,locked?C.fade:C.snow,2,1);
    if (locked || !records[n]) label(locked?"Sealed":"Next",cx,y+29,locked?C.fade:C.foam,1,1);
    else if (records[n]<=book[n][2]) pic("stamp",cx-6,y+26);
    else pic("mail",cx-8,y+27);
  }
  if (cursor<per) {
    const n=local*per+cursor;
    let line=book[n][0]+"  /  Par "+book[n][2]+(records[n]?"  /  Best "+records[n]:"");
    if (n>unlocked(records)) line="Complete "+(flying && !isDrift() && !swingMode() && !pocketMode()?"flight ":"route ")+two(n)+" to open this letter.";
    label(line,320,231,C.sun,1,1);
  }
  button(10,"Main menu",108,259,124);
  if (hasReply(flying)) button(13,"Read reply",242,259,124);
  pic("stamp",393,265); label(two(stamps(records,book))+" / "+records.length,420,268,C.gold);
  label((pad?"LB / RB":"Q / E")+"  Change region",320,300,C.fade,1,1);
}

function receipt() {
  const best=episode>=0?profile.winterBest[episode]:daily?profile.daily[day]:(ice.wings?chartProfile(level).scores:profile.best)[localLevel()];
  const last=!daily && (level+1)%(ice.wings?8:10)===0;
  panel(155,54,330,ice.wings?265:237);
  if (ice.pocket) satchel(320,98,1.7,-.12);
  else if (ice.swing) spool(320,98,state[3]<0,1.7,-.14);
  else if (carbon()) {
    inkPad(301,99,chapter===9,1,1.15,-.14);
    inkPad(339,99,chapter===9,1,1.15,.14);
  } else if (ice.drift) postage(320,100,1.36,-.14);
  else if (ice.wings) glider(320,103,0,2.4);
  else pic("stamp",300,78,3);
  label(moves.length<=ice.par?"Gold stamp!":"Delivered!",320,137,C.gold,2,1);
  label((ice.wings?"Moves ":"Slides ")+moves.length+"   /   Par "+ice.par+"   /   Best "+best,320,166,C.snow,1,1);
  const n=moves.replace(/[0-3]/g,"").length;
  if (newOutfit) label("New color in Settings!",320,184,C.sun,1,1);
  else if (ice.wings) label((moves.length-n)+" slides   /   "+n+(ice.pocket?" swap":ice.swing?" swing":ice.drift?" strip":" flight")+(n===1?"":"s"),320,184,C.sun,1,1);
  button(0,episode>=0?(episode===11?"Open last letter":"Next chapter"):last?"Read reply":daily?"Main menu":ice.wings && !ice.pocket && !ice.swing && !ice.drift?"Next flight":"Next route",189,207,262,27);
  button(1,"Retry",189,246,daily?262:123);
  if (!daily) button(2,ice.wings?chartBook():"Route book",324,246,127);
  if (ice.wings) button(3,"Watch replay",189,280,262,24);
}

function guide() {
  const flying=page==="how";
  panel(83,22,474,313);
  label(flying && (pocketMode() || swingMode() || isDrift())?flightTitle():flying?"Flight school":"Field guide",320,45,C.snow,2,1);
  const tips=flying && pocketMode()?[
    ["Bag","The bottom strip is in your mailbag."],
    ["Zips","Stand on a row marked with a zip tab."],
    ["Swap","Space, A or tap Swap to trade strips."],
    ["Stay","You keep the same spot when you swap."],
    ["Water","Keep a solid tile under your skates."],
    ["Mail","Pick up letters on ice or swap one in."],
    ["Box","Pack the mailbox and put it on a zip row."],
    ["Flip","In Purl Inlet, packed rows turn around."],
    ["Gold","Each slide and swap counts as one move."]]:flying && swingMode()?[
    ["Line up","Share a row or column with the spool."],
    ["Gaps","Twine reaches across water and rocks."],
    ["Dots","Mint marks show possible launch tiles."],
    ["Swing","Space, A or tap Swing to turn 90 degrees."],
    ["Land","Stop on the ring. No pickups in midair."],
    ["Spool","It moves to your launch tile and blocks it."],
    ["Turns","Gold turns clockwise. Blue turns back."],
    ["Wax","Swing FROM each red seal to press it."],
    ["Gold","Each slide and each swing counts once."]]:flying && isDrift()?[
    ["Peel","Skate off a whale stamp to add it to your roll."],
    ["Unroll",pad?"A, then choose a direction.":"Space, then choose a direction."],
    ["Ticket","Tap a lit arrow to lay a strip in one step."],
    ["Length","The roll fills as many empty spaces as it can."],
    ["Turns","Unroll from a stamp to turn over open water."],
    ["Posts","Cover every brass post. It keeps its stamp."],
    ["Brakes","A covered post stops your slide."],
    ["Mail","Collect every letter and reach the red mailbox."],
    ["Gold","Each slide or strip counts as one move."]]:flying?[
    ["Record","The plan keeps your most recent slides."],
    ["Send",pad?"A or tap Send. Start from solid ice.":"Space or tap Send. Start from solid ice."],
    ["Perches","Birds start here. Perches stop your slide."],
    ["Dots","Flight preview. Birds stop at the chart edge."],
    ["Paper","Each bridge replaces the last. Look for X."],
    ["Bells","Fly over each bell. It stays rung."],
    ["Wind","Pinwheels turn the remaining path clockwise."],
    ["Twins","Purple swaps east and west. Both fly at once."],
    ["Gold","Each slide and each send counts as one move."]]:[
    ["Skate","Arrows, WASD, a controller or tap to move."],
    ["Letters","Collect them all. Reach the red mailbox."],
    ["Wings","Slides give your bird flight instructions."],
    ["Send","Space or tap Send. Pause for flight rules."],
    ["Docks","Wooden planks stop you mid-slide."],
    ["Cracks","Cracked ice breaks when you leave it."],
    ["Stars","Enter one to land on its twin."],
    ["Stamps","Match par to earn a gold stamp."],
    ["Tools","Z undo   H hint   R restart   Esc pause"]];
  if (flying && carbon()) tips.splice(3,5,
    ["Print","One stamp covers both matching pads."],
    ["Pairs","Flowers and diamonds use separate stamps."],
    ["Cross","A white stamp border means you can skate."],
    ["Slash","This pad waits for its twin to peel."],
    ["Refund","Leave both prints to get the stamp back."]);
  if (flying && isNight()) {
    tips[5]=["Lamps","Fly from a lit lamp to a dark one."];
    tips[8]=["Sparks","New lamps supply sparks on later flights."];
  }
  tips.forEach(([key,line],i)=>{
    const y=78+i*23;
    if (!(i%2)) slab(100,y-6,440,19,C.night);
    label(key,111,y,C.foam); label(line,188,y);
  });
  button(0,"Back",235,295,170);
}
function draw() {
  ctx.imageSmoothingEnabled=false; rect(0,0,W,H,C.night);
  const title=page==="menu" || page==="guide" || (page==="settings" && from==="menu");
  pic(!title && pocketMode()?"pocket"+(chapter-13):!title && swingMode()?"swing"+(chapter-10):!title && carbon()?"copy"+(chapter-8):!title && isDrift()?"drift"+(chapter-6):!title && isNight()?"night"+(chapter-4):"coast"+(title?4:chapter),0,0);
  for (let i=0;i<65;i++) {
    const x=(i*269+t*(8+i%8))%640, y=(i*61+t*(9+i%5*2))%360;
    rect(x,y,1+(i%7===0?1:0),1,"#ffffff88");
  }
  hits=[];
  if (page==="winter") { storyPage(); return }
  if (page==="world") { worldMap(); return }
  if (["play","replay","pause","complete","how"].includes(page) || (page==="settings" && !title)) drawBoard();
  switch (page) {
    case "menu": menu(); break;
    case "brief": briefing(); break;
    case "flights": case "map": bookView(); break;
    case "reread": case "letter": case "airletter": case "postcard": reply(); break;
    case "complete": receipt(); celebrate(); if (episode>=0) storyPostmark(); else if (!daily) worldBadge(); break;
    case "guide": case "how": guide(); break;
    case "pause": {
      panel(191,48,258,264);
      if (episode<0) mapButton(40,pad?"Y  World map":"M  World map",16,164,130,25);
      label(ice.wings?flightTitle():"Paused",320,73,C.snow,2,1);
      const rows=["Resume","Restart","Settings",ice.wings?chartBook():"Route book","Main menu"];
      if (ice.wings) rows.push(ice.pocket?"Pocket guide":ice.swing?"Swing guide":ice.drift?"Stamp guide":"How to fly");
      rows.forEach((v,i)=>button(i,v,219,106+i*32,202));
      break;
    }
    case "settings": {
      panel(133,30,374,300);
      label("Settings",320,51,C.snow,2,1);
      const rows=["Music "+(musicOn?"On":"Off"),"Effects "+(soundOn?"On":"Off"),
        "Motion "+(reduced?"Reduced":"Normal"),"Hat "+(profile.coat+1)+" / "+outfits(),"Back"];
      rows.forEach((v,i)=>button(i,v,200,91+i*38,240));
      label(outfits()<5?"New color at "+[3,10,20,40][outfits()-1]+" gold stamps":"All colors unlocked",320,289,C.fade,1,1);
      break;
    }
  }
  if (!persistent && page==="menu") {
    slab(271,300,359,18,C.night);
    label("Browser saving unavailable. Progress lasts this session.",450,305,C.gold,1,1);
  }
}
