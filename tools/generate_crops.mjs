// Original low-poly crop assets. Palette UVs, node-local bounds.
import {readFileSync,writeFileSync} from "node:fs";
function cropMesh(id,stage){
 const vs=[],ns=[],fs=[],vm=new Map(),nm=new Map();
 const maxY=id.startsWith("apple_tree")?1.45:.5;
 const fmt=x=>Number(x.toFixed(5)).toString(), clamp=(x,a,b)=>Math.min(b,Math.max(a,x));
 const clip=p=>[clamp(p[0],-.49,.49),clamp(p[1],-.5,maxY),clamp(p[2],-.49,.49)];
 const intern=(rows,map,p)=>{const k=p.map(fmt).join(" ");if(!map.has(k)){rows.push(k);map.set(k,rows.length)}return map.get(k)};
 const add=(a,b)=>a.map((x,i)=>x+b[i]),sub=(a,b)=>a.map((x,i)=>x-b[i]),mul=(a,s)=>a.map(x=>x*s);
 const dot=(a,b)=>a.reduce((s,x,i)=>s+x*b[i],0), cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
 const unit=a=>mul(a,1/Math.hypot(...a));
 function tri(a,b,c,col,center){
  [a,b,c]=[a,b,c].map(clip);
  let n=cross(sub(b,a),sub(c,a));if(Math.hypot(...n)<1e-8)return;
  if(dot(n,sub(a,center))<0){[b,c]=[c,b];n=mul(n,-1)}
  const ni=intern(ns,nm,unit(n));
  fs.push("f "+[a,b,c].map(p=>intern(vs,vm,p)+"/"+col+"/"+ni).join(" "));
 }
 function ell(p,r,c,sides=6,round=false){
  const ring=y=>Array.from({length:sides},(_,i)=>{let a=i*2*Math.PI/sides,k=round?.84:1;return add(p,[r[0]*k*Math.cos(a),r[1]*y,r[2]*k*Math.sin(a)])});
  const a=ring(round?-.62:0),b=round?ring(.62):a;
  for(let i=0;i<sides;i++){let j=(i+1)%sides;
   tri(a[j],a[i],add(p,[0,-r[1],0]),c,p);
   tri(b[i],b[j],add(p,[0,r[1],0]),c,p);
   if(round){tri(a[i],a[j],b[j],c,p);tri(a[i],b[j],b[i],c,p)}
  }
 }
 function stem(a,b,r,col=1){
  let dir=unit(sub(b,a)),axis=unit(cross(dir,Math.abs(dir[1])>.9?[1,0,0]:[0,1,0])),side=cross(dir,axis),center=mul(add(a,b),.5);
  let ring=p=>Array.from({length:4},(_,i)=>add(p,add(mul(axis,r*Math.cos(i*Math.PI/2)),mul(side,r*Math.sin(i*Math.PI/2)))));
  let x=ring(a),y=ring(b);
  for(let i=0;i<4;i++){let j=(i+1)%4;tri(x[i],x[j],y[j],col,center);tri(x[i],y[j],y[i],col,center);tri(a,x[j],x[i],col,center);tri(b,y[i],y[j],col,center)}
 }
 function leaf(a,b,w,c=3){
  let d=sub(b,a),p=unit([-d[2],0,d[0]||.00001]),m=add(a,mul(d,.55)),l=add(m,mul(p,w)),r=sub(m,mul(p,w)),top=add(m,[0,.023,0]),bottom=add(m,[0,-.012,0]);
  for(const [u,v] of [[a,l],[l,b],[b,r],[r,a]]){tri(u,v,top,c,m);tri(v,u,bottom,c===3?2:c,m)}
 }
 function radial(a,rise,len,w,count,phase=0,c=3){
  for(let i=0;i<count;i++){let t=phase+i*2*Math.PI/count;leaf(a,add(a,[len*Math.cos(t),rise,len*Math.sin(t)]),w,i%3===0&&c===3?4:c)}
 }
 function blossom(x,y,z,r,c=8){
  for(let i=0;i<5;i++){let a=i*2*Math.PI/5;ell([x+r*.64*Math.cos(a),y,z+r*.64*Math.sin(a)],[r*.48,r*.28,r*.48],c,5)}
  ell([x,y+.02,z],[r*.33,r*.23,r*.33],9,5);
 }
 if(id==="withered"){
  for(let i=0;i<5;i++){let a=i*2*Math.PI/5,p=[.16*Math.cos(a),-.26,.16*Math.sin(a)];stem([0,-.5,0],p,.013,10);leaf(p,[.32*Math.cos(a),-.37,.32*Math.sin(a)],.075,9)}
 }else if(id==="apple_sapling"){
  stem([0,-.5,0],[0,.12,0],.035,10);radial([0,-.12,0],.15,.23,.078,5);radial([0,.08,0],.12,.14,.055,3,.6);
 }else if(id==="apple_tree"||id==="apple_tree_ripe"){
  stem([0,-.5,0],[0,.91,0],.105,10);
  for(let i=0;i<4;i++){let a=i*Math.PI/2+.35;stem([0,.16,0],[.24*Math.cos(a),.69,.24*Math.sin(a)],.06,10)}
  for(const [x,y,z,rx,ry,rz,c] of [[0,.78,0,.38,.37,.38,3],[-.23,.64,.04,.21,.29,.28,2],[.23,.72,-.06,.21,.32,.26,4],[.05,.69,.22,.24,.28,.21,3],[-.02,.74,-.22,.27,.27,.21,3],[0,1.09,0,.27,.30,.27,4]])ell([x,y,z],[rx,ry,rz],c,6,true);
  if(id==="apple_tree_ripe")for(let i=0;i<6;i++){let a=i*2*Math.PI/6+.3,p=[.32*Math.cos(a),.51+(i%2)*.18,.32*Math.sin(a)];ell(p,[.075,.083,.075],5,6,true);stem(add(p,[0,.065,0]),add(p,[0,.13,0]),.009,10);}
 }else{
  const k=[.28,.52,.78,1][stage-1],y=-.5;
  if(stage===1){
   stem([0,y,0],[0,y+.12,0],.014);radial([0,y+.03,0],.12,.13,.041,id==="potato"?3:2,id==="cranberry"?1:0);
  }else if(id==="turnip"){
   let r=stage===4?.205:stage===3?.12:.06;
   ell([0,y+r*.74,0],[r,r*.74,r],stage===4?5:7,8,true);
   radial([0,y+r*1.32,0],.30*k,.28*k,.105*k,5,.4);
   radial([0,y+r*1.35,0],.37*k,.12*k,.075*k,3,1.2);
   if(stage===4)for(let i=0;i<5;i++){let a=i*2*Math.PI/5+.4;stem([0,y+r*1.32,0],[.17*Math.cos(a),y+r*1.32+.18,.17*Math.sin(a)],.009,1);}
  }else if(id==="potato"){
   for(let i=0;i<3;i++){let a=i*2*Math.PI/3,p=[.095*k*Math.cos(a),y+.42*k,.095*k*Math.sin(a)];stem([0,y,0],p,.018);radial(p,.06*k,.20*k,.073*k,4,a)}
   if(stage>=3)for(let i=0;i<3;i++){let a=i*2*Math.PI/3;blossom(.14*Math.cos(a),y+.44*k,.14*Math.sin(a),.055)}
   if(stage===4)for(let i=0;i<3;i++){let a=i*2*Math.PI/3+.7;ell([.14*Math.cos(a),y+.095,.14*Math.sin(a)],[.09,.095,.083],5,6,true)}
  }else if(id==="tomato"){
   stem([0,y,0],[0,y+.77*k,0],.022);
   for(let j=0;j<3;j++)radial([0,y+(.19+j*.19)*k,0],.10*k,.25*k,.07*k,3,j*2.4);
   if(stage>=3)for(let i=0;i<(stage===4?5:2);i++){let a=i*2.4,p=[.18*Math.cos(a),y+(.28+(i%2)*.22)*k,.18*Math.sin(a)];stem([0,p[1]+.08,0],p,.009);ell(p,[.102,.091,.102],stage===4?5:7,7,true);radial(add(p,[0,.075,0]),.025,.085,.018,4)}
  }else if(id==="pumpkin"){
   radial([0,y+.035,0],.15*k,.34*k,.115*k,5,.5);stem([0,y,0],[.12,y+.12*k,.11],.02);
   if(stage===4){stem([.12,y+.12,.11],[.30,y+.045,.22],.012);leaf([.30,y+.045,.22],[.43,y+.15,.29],.065,4);}
   if(stage>=3){let r=stage===4?.285:.115;ell([.03,y+r*.76,0],[r,r*.76,r],stage===4?5:7,10,true);
    for(let i=0;i<8;i++){let a=i*Math.PI/4;ell([.03+.68*r*Math.cos(a),y+r*.76,.68*r*Math.sin(a)],[r*.40,r*.73,r*.40],stage===4?6:7,5)}
    stem([.03,y+1.43*r,0],[.06,y+1.70*r,0],.035,10);
   }
  }else if(id==="tulip"){
   let top=y+.67*k;stem([0,y,0],[0,top,0],.018);
   leaf([0,y+.09,0],[-.23*k,y+.46*k,.07],.085*k);leaf([0,y+.14,0],[.18*k,y+.53*k,-.08],.075*k);
   if(stage>=3){let r=stage===4?.13:.065,h=stage===4?.13:.075;for(let i=0;i<6;i++){let a=i*Math.PI/3;ell([r*.58*Math.cos(a),top+h*.42,r*.58*Math.sin(a)],[r*.62,h,r*.62],stage===4?5:7,6)}}
  }else if(id==="sunflower"){
   let top=y+.76*k;stem([0,y,0],[0,top,0],.025);
   for(let j=0;j<3;j++)radial([0,y+(.15+j*.16)*k,0],.12*k,.22*k,.085*k,2,j*1.6);
   if(stage>=3){let r=stage===4?.18:.07;
    ell([0,top,-.045],[r*.55,r*.55,.064],stage===4?9:7,8);
    if(stage===4)for(let i=0;i<10;i++){let a=i*2*Math.PI/10;ell([r*.83*Math.cos(a),top+r*.83*Math.sin(a),-.035],[r*.41,r*.41,.035],5,5)}
   }
  }else if(id==="blueberry"||id==="cranberry"){
   let tall=id==="blueberry",h=(tall?.56:.25)*k,r=(tall?.23:.31)*k;
   for(let i=0;i<5;i++){let a=i*2*Math.PI/5,p=[r*.62*Math.cos(a),y+h*(.8+(i%2)*.2),r*.62*Math.sin(a)];stem([0,y,0],p,.013);radial(p,.08*k,r*.65,.068*k,3,a)}
   if(stage>=3)for(let i=0;i<(stage===4?8:4);i++){let a=i*2.4,rr=r*.78,p=[rr*Math.cos(a),y+h*.72+(i%2)*.07,rr*Math.sin(a)];ell(p,[.056,.052,.056],stage===4?5:7,6);if(stage===4)ell(add(p,[0,.042,0]),[.022,.014,.022],6,5)}
  }else throw Error(id);
 }
 return "# Life Craft original crop mesh: "+id+" "+stage+"\n"+vs.map(s=>"v "+s).join("\n")+"\n"+Array.from({length:10},(_,i)=>"vt "+fmt((i+.5)/10)+" 0.5").join("\n")+"\n"+ns.map(s=>"vn "+s).join("\n")+"\n"+fs.join("\n")+"\n";
}
const entries=[["turnip",1],["turnip",2],["turnip",3],["turnip",4],["potato",1],["potato",2],["potato",3],["potato",4],["tomato",1],["tomato",2],["tomato",3],["tomato",4],["pumpkin",1],["pumpkin",2],["pumpkin",3],["pumpkin",4],["tulip",1],["tulip",2],["tulip",3],["tulip",4],["sunflower",1],["sunflower",2],["sunflower",3],["sunflower",4],["blueberry",1],["blueberry",2],["blueberry",3],["blueberry",4],["cranberry",1],["cranberry",2],["cranberry",3],["cranberry",4],["withered",0],["apple_sapling",0],["apple_tree",0],["apple_tree_ripe",0]];
for(const [id,stage] of entries){
 const path="mods/lifecraft_life/models/lc_crop_"+id+(stage?"_"+stage:"")+".obj";
 const data=cropMesh(id,stage);
 if(process.argv.includes("--check")){
  if(readFileSync(path,"utf8")!==data)throw Error("Asset differs: "+path);
 }else writeFileSync(path,data);
}
console.log(entries.length+" crop and fruit-tree meshes checked/generated.");
