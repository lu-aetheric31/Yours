// The chapter book shares its routes, letters, responses and stamp art with Godot.
function winterPage() {
  const first=profile.winterBest.indexOf(0);
  return first<0?DATA.winter.length:first;
}
function openStory(which) {
  episode=Math.max(0,Math.min(which,winterPage()));
  const scene=DATA.scenes[episode];
  chapter=scene[0];
  go("winter",profile.replies[scene[4]]===1?1:0);
}
function chooseStory(id) {
  if (id===2) go("menu",15);
  else if (id===3) openStory(episode-1);
  else if (id===4) openStory(episode+1);
  else if (id>=50) openStory(id-50);
  else if (episode===DATA.winter.length) go("menu",15);
  else {
    const reply=DATA.scenes[episode][4];
    if (reply>=0) profile.replies[reply]=id;
    start(chapter*8,true,true,episode);
  }
}
function storyLine(line) {
  if (!line.startsWith("@")) return line;
  const i=Number(line.slice(1));
  return DATA.answers[i][Math.max(0,profile.replies[i%3])];
}
function portraitStamp(person,x,y,scale) {
  const side=64*scale, blink=!reduced && (t+person*.83)%4.6>4.42;
  slab(x-7,y-7,side+14,side+14,C.snow,2);
  for (let j=0;j<side;j+=10) for (let edge of [-7,side+4]) {
    rect(x+j,y+edge,4,3,C.deep);
    rect(x+edge,y+j,3,4,C.deep);
  }
  const im=assets.cast;
  if (im.complete && im.naturalWidth) ctx.drawImage(im,person*64,blink?64:0,64,64,x,y,side,side);
}
function storyPostmark() {
  const who=DATA.scenes[episode][1];
  slab(16,92,128,166,C.deep,4);
  portraitStamp(who,48,111,1);
  label(DATA.cast[who][0],80,196,C.sun,1,1);
  DATA.dispatches[episode].forEach((line,j)=>label(line,80,217+j*14,C.snow,1,1));
}
function storyPage() {
  const [,who,lines,,reply]=DATA.scenes[episode], last=episode===DATA.winter.length, unlocked=winterPage();
  slab(16,13,608,42,C.night,5);
  label("The Last Winter Post",31,27,C.sun,2);
  for (let n=0;n<DATA.scenes.length;n++) {
    const x=298+n*24, active=n===episode;
    if (n<=unlocked) hits.push({id:50+n,x,y:21,w:23,h:27});
    slab(x,21,21,25,active?C.gold:n<unlocked?C.petrol:n===unlocked?C.blue:C.deep,2);
    if (n<=unlocked) label(n<12?two(n+1):"*",x+11,30,active?C.night:C.snow,1,1);
    else rect(x+9,32,4,3,C.blue);
  }
  slab(16,67,608,230,C.night,6);
  slab(16,64,608,230,C.deep,6);
  portraitStamp(who,36,82,3);
  slab(40,238,184,32,C.night,3);
  label(DATA.cast[who][0],132,243,C.sun,2,1);
  label(DATA.cast[who][1],132,260,C.cyan,1,1);
  slab(249,71,368,216,C.page,4);
  for (let j=0;j<35;j++) rect(258+j*10,75,7,3,j%2?C.red:C.blue);
  label(last?"Final letter":"Chapter "+two(episode+1)+"   /   "+DATA.regions[chapter],267,90,C.petrol);
  if (!last && profile.winterBest[episode]) label("Best "+profile.winterBest[episode],598,90,C.red,1,2);
  label(last?"For the courier":DATA.winter[episode][0],267,108,C.deep,2);
  lines.forEach((line,j)=>{
    const y=139+j*18;
    rect(267,y+10,330,1,"#ecdcb1");
    label(storyLine(line),267,y,last && j===6?C.red:C.night);
  });
  if (!last) {
    const status=profile.winterPaths[episode]?"Resume delivery":profile.winterBest[episode]?"Replay delivery":"Start delivery";
    if (reply>=0) {
      label("Your reply   /   "+status,267,262,C.petrol);
      DATA.choices[reply].forEach((text,j)=>button(j,text,249+j*188,307,180,32));
    } else button(0,status,249,307,368,32);
    label("Par "+DATA.winter[episode][2],598,262,"#927551",1,2);
  } else {
    label("12 of 12 delivered",267,267,C.petrol);
    button(0,"Close letter",249,307,368,32);
  }
  mapButton(2,"Menu",16,307,72,32);
  if (episode>0) mapButton(3,pad?"LB  <":"Q  <",96,307,65,32);
  if (episode<unlocked) mapButton(4,pad?">  RB":">  E",169,307,65,32);
}
function searchStamp(x,y) {
  const mark=profile.replies[1];
  if (episode<4 || mark<0) return;
  DATA.marks[mark].forEach((row,j)=>{
    for (let k=0;k<row.length;k++) if (row[k]!==" ") rect(x+k-5,y+j-4,1,1,row[k]==="."?C.night:mark?"#dd8225":C.red);
  });
}
