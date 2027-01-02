// Columns match game/courier.gd. All five outfit rows share a foot anchor.
const poses=["rest","blink","read","wave","high","glide","kick","brake","cheer","reach"];
let greeting=0, idleTime=0, brakeTime=0, facingLeft=false, pageTime=0, pickups=[];
function resetPose() { idleTime=brakeTime=0; pickups=[] }
function courier(x,y,s,pose,flip=false,lean=0) {
  if (pose==="rest" && t%4.4>4.23) pose="blink";
  const atlas=assets.courier;
  if (!atlas?.naturalWidth) return;
  ctx.save();
  ctx.translate(Math.round(x),Math.round(y));
  ctx.rotate(lean);
  ctx.scale(flip?-s:s,s);
  const scarf=["#f34544","#08baab","#a475f1","#ffab24","#ff66a4"][profile.coat];
  for (let i=13;i>=0;i--) {
    const h=-15+Math.round(Math.sin(t*5+i*.46)*1.2+i*(lean ? .08 : .22));
    rect(-7-i,h-1,2,5,C.night);
    rect(-7-i,h,2,3,i===10||i===12?C.sun:scarf);
  }
  ctx.drawImage(atlas,poses.indexOf(pose)*40,38*profile.coat,40,38,-20,-36,40,38);
  if (s>=2) {
    rect(-13,-11,8,8,C.night); rect(-12,-10,6,2,C.snow);
    rect(-13,-9,8,5,"#8d3c2d"); rect(-13,-9,8,2,"#d97936"); rect(-10,-8,2,2,C.gold);
  }
  ctx.restore();
}
function titleCourier() {
  let pose="rest";
  if (!reduced) {
    if (greeting>0 || t%11<1.6) pose=Math.floor(t*6)%2?"high":"wave";
    else if (t%11>6 && t%11<8.8) pose="read";
  }
  if (greeting>0) {
    const lift=reduced?0:Math.round((1.1-greeting)*21);
    [4,6,5,3,1].forEach((w,j)=>rect(464-w,141+j*2-lift,2*w,2,"#ff6556"));
    rect(463,141-lift,2,2,C.night);
  }
  courier(431,285+Math.round(Math.sin(t*2.65)*1.35),4,pose);
}
function skate(x,y) {
  let pose="rest", lean=0;
  if (!reduced) {
    if (!anim && won(state)) pose="cheer";
    else if (anim && anim.d>=4) pose="reach";
    else if (anim) {
      pose=Math.floor(t*9)%2?"kick":"glide";
      lean=[.16,0,-.16,0][anim.d];
      for(let i=0;i<3;i++) rect(x-dirs[anim.d]*(12+i*4),y+8-dys[anim.d]*(12+i*4)+Math.sin(t*25+i)*3,4,2,C.snow);
    } else if (brakeTime>0) pose="brake";
    else if (idleTime%8>5.8) pose="read";
  }
  courier(x,y+11,1,pose,facingLeft,lean);
  if (!reduced) for (const p of pickups) {
    const u=p.age/.42, a=p.x+(342-p.x)*u*u, b=p.y+(22-p.y)*u*u-31*Math.sin(Math.PI*u);
    pic("mail",a-8,b-5); star(a-10,b+6,2,C.gold);
  }
}
function celebrate() {
  if (reduced) return;
  courier(199,120-9*Math.sin(Math.PI*Math.min(1,pageTime/.48)),1.5,pageTime<.9?"cheer":"wave");
  for (let k=0;k<8;k++) {
    const a=k*Math.PI/4+pageTime*.5;
    star(320+Math.cos(a)*54,98+Math.sin(a)*28,k%2?2:3,C.gold);
  }
}
function harbor() {
  const sweep=Math.cos(t*.76);
  for (let j=0;j<86;j++) {
    const h=Math.round(2+j*.19);
    rect(334+Math.round(sweep*j*3),147-j*.18-h,3,h*2,"rgba(255,241,171,"+(.13*Math.abs(sweep))+")");
  }
  for (let j=0;j<16;j++) {
    const w=3+(13*j)%18;
    rect(334-w/2+Math.cos(t*2+j)*6,216+j*3,w,1,"rgba(255,241,171,"+(.6-.03*j)+")");
  }
  const x=305+Math.round(10*Math.sin(t*.36)),y=235+Math.round(1.4*Math.cos(t*2));
  for (let k=0;k<5;k++) rect(x-14+k,y+k,29-2*k,1,C.night);
  rect(x-13,y,27,1,"#ff6556"); rect(x-1,y-18,2,18,C.night);
  for (let k=0;k<12;k++) {
    rect(x+1,y-17+k,k+1,1,k<8?C.page:C.gold);
    rect(x-2-k*.75,y-14+k,1+Math.floor(k*.75),1,"#51c8c9");
  }
  for(let k=0;k<4;k++) rect(x-8+Math.sin(t*2+k)*4,y+6+k*3,15-k*3,1,"rgba(150,238,255,"+(.62-k*.12)+")");
}
