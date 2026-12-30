"use strict";
const canvas=document.querySelector("canvas"), ctx=canvas.getContext("2d");
const W=640,H=360, assets={}, glyph=DATA.glyphs, routes=DATA.routes;
const C={night:"#101936",deep:"#182851",blue:"#305083",snow:"#fffbe9",cyan:"#96eeff",gold:"#ffca58",sun:"#fff1ab",fade:"#9dbcdc"};
for(const [name,url] of Object.entries(DATA.images)){let im=new Image();im.src=url;assets[name]=im}
const music=new Audio(DATA.music); music.loop=true; music.volume=.35;
let audio, soundOn=true, musicOn=true;
function beep(hz=600,len=.08){if(!soundOn)return;try{audio??=new AudioContext();if(audio.state==="suspended")audio.resume();let o=audio.createOscillator(),g=audio.createGain();o.frequency.value=hz;g.gain.setValueAtTime(.045,audio.currentTime);g.gain.exponentialRampToValueAtTime(.001,audio.currentTime+len);o.connect(g);g.connect(audio.destination);o.start();o.stop(audio.currentTime+len)}catch{}}
function unlockAudio(){if(musicOn)music.play().catch(()=>{})}
let profile={best:Array(40).fill(0),coat:0,route:0,moves:"",daily:{}};
try{let p=JSON.parse(localStorage.getItem("floe-post-web"));if(p&&Array.isArray(p.best)&&p.best.length===40)profile={...profile,...p}}catch{}
function save(){try{localStorage.setItem("floe-post-web",JSON.stringify(profile))}catch{}}
const dirs=[1,0,-1,0], dys=[0,1,0,-1], coasts=["Driftwood Bay","Ember Inlet","Glass Strait","Starfall Sound"];
let page="menu", level=0, chapter=0, daily=false, ice, state, past=[], moves="", hint=-1, message="", until=0, anim=null, cursor=0, selected=0, hits=[], t=0, reduced=false, day="", last=0, pending=-1, from="menu";
function make(idx,mirror=0){
 let [name,rows,par]=routes[idx];rows=rows.slice();if(mirror&1)rows.reverse();if(mirror&2)rows=rows.map(r=>[...r].reverse().join(""));
 let cells=rows.join(""), letters={}, cracks={}, tunnels=[],start,post;
 [...cells].forEach((c,i)=>{if(c==="S")start=i;if(c==="M")post=i;if(c==="L")letters[i]=1<<Object.keys(letters).length;if(c==="X")cracks[i]=1<<Object.keys(cracks).length;if(c==="O")tunnels.push(i)});
 return {name,par,w:rows[0].length,h:rows.length,cells,letters,cracks,tunnels,start,post,all:(1<<Object.keys(letters).length)-1}
}
function slide(s,d,trace){let [p,m,b]=s, origin=p, q;
 while(true){let x=p%ice.w+dirs[d],y=Math.floor(p/ice.w)+dys[d];if(x<0||x>=ice.w||y<0||y>=ice.h)break;
 q=x+y*ice.w;let c=ice.cells[q];if(c==="#"||c==="~"||(c==="X"&&(b&ice.cracks[q])))break;
 b|=ice.cracks[p]||0;p=q;m|=ice.letters[p]||0;if(trace)trace.push([p,m,b]);
 if(c==="B"||c==="M")break;if(c==="O"){p=ice.tunnels[0]===p?ice.tunnels[1]:ice.tunnels[0];if(trace)trace.push([p,m,b]);break}
 }return p===origin?s:[p,m,b]
}
function won(s){return s[0]===ice.post&&s[1]===ice.all}
function solve(s){let queue=[[s,""]],seen=new Set([s.join(",")]);for(let i=0;i<queue.length;i++){let [p,path]=queue[i];if(won(p))return path;for(let d=0;d<4;d++){let n=slide(p,d),k=n.join(",");if(!seen.has(k)){seen.add(k);queue.push([n,path+d])}}}return null}
function unlocked(){let n=profile.best.findIndex(x=>!x);return n<0?39:n}
function gold(){return profile.best.filter((v,i)=>v&&v<=routes[i][2]).length}
function start(idx,resume=false){
 daily=idx===-1;let mirror=0;
 if(daily){let now=new Date();day=[now.getFullYear(),String(now.getMonth()+1).padStart(2,"0"),String(now.getDate()).padStart(2,"0")].join("-");
 let serial=Math.floor(Date.parse(day+"T00:00:00Z")/86400000);idx=40+((serial*17%60)+60)%60;mirror=Math.floor(serial/60)%4;chapter=((serial%4)+4)%4}
 else chapter=Math.floor(idx/10);
 level=idx;ice=make(idx,mirror);state=[ice.start,0,0];past=[];moves="";anim=null;pending=-1;hint=-1;message="";
 if(resume&&!daily&&profile.route===idx){for(let ch of profile.moves||""){if(!/[0-3]/.test(ch))break;let n=slide(state,+ch);if(n===state||won(n))break;past.push(state);state=n;moves+=ch}}
 remember();page="play";cursor=0;
}
function remember(){if(!daily){profile.route=level;profile.moves=moves;save()}}
function note(s){message=s;until=performance.now()+4500}
function push(d){if(anim){pending=d;return}let trace=[],next=slide(state,d,trace);if(next===state){beep(130);return}
 past.push(state);moves+=d;hint=-1;message="";remember();anim={trace,at:0,elapsed:0};beep(300+d*45,.12)
}
function arrive(){if(!anim)return;state=anim.trace[anim.at++];if(anim.at>=anim.trace.length){anim=null;
 if(won(state)){let n=moves.length;if(daily)profile.daily[day]=Math.min(profile.daily[day]||Infinity,n);
 else{profile.best[level]=Math.min(profile.best[level]||Infinity,n);profile.route=unlocked();profile.moves=""}
 save();page="complete";cursor=0;pending=-1;beep(1040,.3);return}
 if(solve(state)===null)note("No path left. Undo or restart.");
 if(pending>=0){let d=pending;pending=-1;push(d)}
 }}
function undo(){if(!past.length)return;state=past.pop();moves=moves.slice(0,-1);anim=null;pending=-1;hint=-1;message="";remember();beep(440)}
function suggest(){if(anim)return;let path=solve(state);if(path){hint=+path[0];note("Try "+["right","down","left","up"][hint]+". "+path.length+" slides left.")}else note("No path left. Undo or restart.");beep()}
function go(p){page=p;cursor=0;hits=[];beep()}
function rect(x,y,w,h,c){ctx.fillStyle=c;ctx.fillRect(Math.round(x),Math.round(y),Math.round(w),Math.round(h))}
function slab(x,y,w,h,c,r=3){rect(x+r,y,w-2*r,h,c);rect(x,y+r,w,h-2*r,c);rect(x+1,y+1,w-2,h-2,c)}
function pic(name,x,y,s=1,flip=false){let im=assets[name];if(!im||!im.complete||!im.naturalWidth)return;ctx.save();ctx.translate(Math.round(x),Math.round(y));if(flip)ctx.scale(-1,1);ctx.drawImage(im,0,0,Math.round(im.width*s),Math.round(im.height*s));ctx.restore()}
function tw(str,s=1){return (String(str).length*6-1)*s}
function label(str,x,y,col=C.snow,s=1,align=0){str=String(str).toUpperCase();if(align)x-=tw(str,s)*(align===1?.5:1);for(let ch of str){let g=glyph[ch];if(g)for(let row=0;row<7;row++){let bits=parseInt(g.slice(row*2,row*2+2),16);for(let k=0;k<5;k++)if(bits&(16>>k))rect(x+k*s,y+row*s,s,s,col)}x+=6*s}}
function button(id,text,x,y,w,h=25){let on=cursor===id;hits.push({id,x,y,w,h});slab(x,y+2,w,h,C.night);slab(x,y,w,h,on?C.gold:C.blue);label(text,x+w/2,y+(h-7)/2,on?C.night:C.snow,1,1)}
function panel(x=110,y=36,w=420,h=288){rect(0,0,W,H,"#10193688");slab(x-3,y-3,w+6,h+8,C.night,6);slab(x,y,w,h,C.deep,5);rect(x+5,y,w-10,1,C.cyan)}
function title(){label("FLOE",66,32,C.night,6);label("FLOE",64,29,C.snow,6);label("POST",66,91,C.night,6);label("POST",64,88,C.gold,6)}
function center(i){let s=size();return [320+(i%ice.w-(ice.w-1)/2)*s,172+(Math.floor(i/ice.w)-(ice.h-1)/2)*s]}
function size(){return Math.min(42,Math.floor(240/ice.h))}
function drawBoard(){
 let s=size();
 for(let i=0;i<ice.cells.length;i++){let c=ice.cells[i];if(c==="~"||(c==="X"&&(state[2]&ice.cracks[i])))continue;
 let [cx,cy]=center(i),x=cx-s/2,y=cy-s/2;
 slab(x-1,y+4,s+2,s+6,C.night);slab(x,y+3,s,s+4,"#2174a0");rect(x+4,y+s,5,5,"#41bbd8")
 let col=({X:"#66cada",O:"#cebcff",B:"#ffd997",M:state[1]===ice.all?"#aaf4c6":"#ddf6ef"})[c]||["#a2e8f6","#afeaf8","#abecfa"][(i*7+Math.floor(i/ice.w))%3];
 slab(x,y,s,s,"#5ebdd7",2);slab(x+1,y,s-2,s-2,col,2);rect(x+3,y,s-6,2,"#e2feff");
 for(let k=0;k<3;k++)rect(x+4+(i*31+k*11)%(s-13),y+5+(i*17+k*23)%(s-10),2+k*2,1,"#d4f6fc");
 if(c==="#")pic("rock",cx-15,cy-11,1.25);
 if(c==="L"&&!(state[1]&ice.letters[i]))pic("mail",cx-13,cy-10+Math.round(Math.sin(t*3+i)*1.6),1.5);
 if(c==="M")pic("box",cx-12,cy-22,1.25);
 if(c==="B"){for(let j=0;j<5;j++){rect(x+3,y+4+j*(s-8)/5,s-6,5,"#c3753c");rect(x+4,y+4+j*(s-8)/5,s-8,2,"#f7b85d")}}
 if(c==="X"){ctx.strokeStyle=C.blue;ctx.lineWidth=2;ctx.beginPath();ctx.moveTo(x,y+6);ctx.lineTo(x+9,y+15);ctx.lineTo(x+14,y+12);ctx.lineTo(x+21,y+20);ctx.lineTo(x+s-1,y+s-4);ctx.stroke()}
 if(c==="O"){for(let k=0;k<4;k++){let r=14-k*3;slab(cx-r,cy-r,r*2,r*2,["#8659dd","#f4caff","#6947b7","#47338e"][k])}label("*",cx,cy-4,C.snow,1,1)}
 }
 let [x,y]=center(state[0]);if(anim){let n=anim.trace[anim.at];if(n){let [a,b]=center(n[0]),f=reduced?1:Math.min(1,anim.elapsed/82);if(ice.cells[state[0]]==="O"&&ice.cells[n[0]]==="O")f=f<.5?0:1;x+=(a-x)*f;y+=(b-y)*f}}
 slab(x-12,y+9,24,5,"#539fc5");pic("bird"+Math.min(4,Math.max(0,profile.coat|0)),x-11,y-22,1);
 if(hint>=0){let dx=dirs[hint],dy=dys[hint];label(">",x+dx*29,y+dy*29-4,C.gold,2,1)}
 slab(10,8,302,30,C.night);label(daily?day:coasts[chapter],22,12,C.cyan);label((daily?"":String(level+1).padStart(2,"0")+" ")+ice.name,22,21,C.snow,2);
 slab(323,8,256,30,C.night);pic("mail",334,17);let count=Object.values(ice.letters).filter(v=>state[1]&v).length;
 label(count+"/"+Object.keys(ice.letters).length,357,16,C.gold,2);label("Slides "+moves.length,409,20,C.snow);label("Par "+ice.par,515,20,C.gold);
 button(3,"II",585,8,44,30);
 let help=performance.now()<until?message:state[1]===ice.all?"All letters aboard! Reach the mailbox.":"Collect every letter. Reach the red mailbox.";
 slab(320-tw(help)/2-9,302,tw(help)+18,17,C.night);label(help,320,307,C.snow,1,1);
 slab(57,324,526,26,C.night);
 ["Undo","Restart","Hint","Pause"].forEach((v,i)=>button(i+4,v,125+i*109,328,101,18))
}
function draw(){
 ctx.imageSmoothingEnabled=false;rect(0,0,W,H,C.night);
 pic("coast"+(page==="menu"?4:chapter),0,0);
 if(!reduced)for(let i=0;i<65;i++){let x=(i*269+t*(.008+i%8*.001))%640,y=(i*61+t*(.009+i%5*.002))%360;rect(x,y,1+(i%7===0?1:0),1,"#ffffff88")}
 hits=[];
 if(page==="menu"){
 title();pic("box",499,178,4);pic("bird"+Math.min(4,Math.max(0,profile.coat|0)),385,153,4);
 ["Continue","Route book","Daily post","Settings","Field guide"].forEach((v,i)=>{if(i===0&&!profile.moves&&!profile.best[0])v="Start route";button(i,v,62,164+i*29,189,23)});
 }else if(page==="play")drawBoard();
 else if(page==="map"){panel();label(coasts[chapter],320,62,C.snow,2,1);button(11,"<",125,60,32);button(12,">",483,60,32);
 for(let j=0;j<10;j++){let n=chapter*10+j;button(20+j,n<=unlocked()?String(n+1).padStart(2,"0"):"Locked",130+j%5*78,106+Math.floor(j/5)*52,69,39)}
 label(routes[chapter*10+selected][0],320,224,C.sun,1,1);button(10,"Back",245,269,150)}
 else if(page==="complete"){panel(155,62,330,236);pic("stamp",300,80,3);label(moves.length<=ice.par?"Gold stamp!":"Delivered!",320,133,C.gold,2,1);label("Slides "+moves.length+" / Par "+ice.par,320,164,C.snow,1,1);button(0,"Next",190,207,260,27);button(1,"Retry",190,246,123);button(2,"Route book",324,246,127)}
 else if(page==="pause"){panel(191,64,258,232);label("Paused",320,89,C.snow,2,1);["Resume","Restart","Settings","Route book","Main menu"].forEach((v,i)=>button(i,v,219,124+i*30,202))}
 else if(page==="settings"){panel(133,30,374,300);label("Settings",320,51,C.snow,2,1);["Music "+(musicOn?"On":"Off"),"Effects "+(soundOn?"On":"Off"),"Motion "+(reduced?"Reduced":"Normal"),"Hat "+(profile.coat+1),"Back"].forEach((v,i)=>button(i,v,200,91+i*38,240))}
 else if(page==="postcard"){panel(105,50,430,257);label(coasts[chapter],320,75,C.cyan,1,1);label(["A lamp in the fog","An extra bowl","Soundings","For the courier"][chapter],320,105,C.snow,2,1);
 let lines=["A tiny red hat came skimming out of the mist.","There is a fish waiting on the step.","The recipe arrived just as the pot boiled.","There is a bowl by the stove for you.","Your bundle of drawings made it to the ship!","The children pinned them above my bunk.","Look across the bay at all those lights.","Every one is a home you reached."];
 label(lines[chapter*2],320,150,C.snow,1,1);label(lines[chapter*2+1],320,171,C.snow,1,1);button(0,"Continue",230,244,180)}
 else if(page==="guide"){panel();label("Field guide",320,54,C.snow,2,1);["Slide until an edge or rock stops you.","Collect every letter and reach the mailbox.","Docks stop you. Cracked ice sinks on exit.","Purple stars send you to their twin.","Match par to earn a gold stamp.","Z undo / H hint / R restart / Esc pause"].forEach((v,i)=>label(v,320,95+i*23,C.snow,1,1));button(0,"Back",245,269,150)}
}
function choose(id){beep();if(page==="menu"){if(id===0)start(profile.route,true);if(id===1){chapter=Math.floor(unlocked()/10);selected=0;go("map")}if(id===2)start(-1);if(id===3){from="menu";go("settings")}if(id===4)go("guide")}
 else if(page==="play"){if(id===3)go("pause");if(id===4)undo();if(id===5)start(daily?-1:level);if(id===6)suggest();if(id===7)go("pause")}
 else if(page==="pause"){if(id===0)go("play");if(id===1)start(daily?-1:level);if(id===2){from="pause";go("settings")}if(id===3){chapter=Math.floor(profile.route/10);go("map")}if(id===4)go("menu")}
 else if(page==="map"){if(id===10)go("menu");else if(id===11||id===12){chapter=(chapter+(id===11?3:1))%4;selected=0}else if(id>=20&&id<30){selected=id-20;let n=chapter*10+selected;if(n<=unlocked())start(n,n===profile.route)}}
 else if(page==="complete"){if(id===1)start(daily?-1:level);else if(id===2){chapter=Math.floor(profile.route/10);go("map")}else if(daily)go("menu");else if(level%10===9)go("postcard");else start(level+1)}
 else if(page==="postcard"){if(level===39)go("menu");else start(level+1)}
 else if(page==="settings"){if(id===0){musicOn=!musicOn;if(musicOn)unlockAudio();else music.pause()}if(id===1)soundOn=!soundOn;if(id===2)reduced=!reduced;if(id===3){let max=1+(gold()>=3)+(gold()>=10)+(gold()>=20)+(gold()>=40);profile.coat=(profile.coat+1)%max;save()}if(id===4)go(from)}
 else if(page==="guide")go("menu")
}
function escape(){if(page==="play")go("pause");else if(page==="pause")go("play");else if(page==="settings")go(from);else go("menu")}
function key(k){unlockAudio();let d=({ArrowRight:0,d:0,ArrowDown:1,s:1,ArrowLeft:2,a:2,ArrowUp:3,w:3})[k];
 if(d!==undefined){if(page==="play")push(d);else if(page==="map"&&d%2===0)choose(d===0?12:11);else{let ids=hits.filter(h=>page==="map"?h.id>=20&&h.id<30:h.id<10).map(h=>h.id);let ix=ids.indexOf(cursor);if(ids.length)cursor=ids[(ix+(d===1||d===0?1:ids.length-1)+ids.length)%ids.length];if(page==="map")selected=cursor-20}return}
 if(k==="Escape"||k==="p"){escape();return}if(page==="play"){if(k==="z"||k==="Backspace")undo();if(k==="h")suggest();if(k==="r")start(daily?-1:level)}
 else if(k==="Enter"||k===" ")choose(page==="map"?20+selected:cursor)
 else if(page==="map"&&(k==="q"||k==="e"))choose(k==="q"?11:12)
}
document.addEventListener("keydown",e=>{if(["ArrowUp","ArrowDown","ArrowLeft","ArrowRight"," ","Backspace"].includes(e.key))e.preventDefault();if(!e.repeat)key(e.key.length===1?e.key.toLowerCase():e.key)});
canvas.addEventListener("pointerdown",e=>{unlockAudio();let r=canvas.getBoundingClientRect(),x=(e.clientX-r.left)*640/r.width,y=(e.clientY-r.top)*360/r.height;
 if(e.button===2){if(page==="play")undo();else escape();return}
 let h=hits.find(h=>x>=h.x&&x<h.x+h.w&&y>=h.y&&y<h.y+h.h);if(h){cursor=h.id;choose(h.id)}else if(page==="play"&&y>40&&y<302){let [cx,cy]=center(state[0]),dx=x-cx,dy=y-cy;if(Math.hypot(dx,dy)>9)push(Math.abs(dx)>Math.abs(dy)?dx>0?0:2:dy>0?1:3)}
});
canvas.addEventListener("contextmenu",e=>e.preventDefault());
let padPrev=[],padAxis=-1;
function gamepad(){let p=navigator.getGamepads?.()[0];if(!p){padPrev=[];padAxis=-1;return}
 let map={0:"Enter",1:"Escape",2:"z",3:"h",4:"q",5:"e",8:"r",9:"Escape",12:"ArrowUp",13:"ArrowDown",14:"ArrowLeft",15:"ArrowRight"};
 p.buttons.forEach((b,i)=>{if(b.pressed&&!padPrev[i]&&map[i])key(map[i])});padPrev=p.buttons.map(b=>b.pressed);
 let x=p.axes[0]||0,y=p.axes[1]||0;if(Math.max(Math.abs(x),Math.abs(y))<.4)padAxis=-1;else if(padAxis<0&&Math.max(Math.abs(x),Math.abs(y))>.7){padAxis=Math.abs(x)>Math.abs(y)?x>0?0:2:y>0?1:3;key(["ArrowRight","ArrowDown","ArrowLeft","ArrowUp"][padAxis])}}
function frame(now){let dt=Math.min(80,now-(last||now));last=now;t=now;if(anim&&page==="play"){anim.elapsed+=dt;while(anim&&anim.elapsed>=(reduced?1:82)){anim.elapsed-=reduced?1:82;arrive()}}gamepad();draw();requestAnimationFrame(frame)}
requestAnimationFrame(frame);
