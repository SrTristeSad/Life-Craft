// Original node-scale outdoor models. Run from repository root.
import {writeFileSync,readFileSync} from 'node:fs';
function organicCover(key){
 const out=["# Original Life Craft sculpted vegetation; node units","o "+key];
 for(let i=0;i<8;i++)out.push("vt "+((i+.5)/8)+" 0.5");
 const v=[],f=[];
 const add=p=>{v.push(p.map((x,i)=>Number((i===1?Math.max(-.5,x):x).toFixed(5))));return v.length-1;};
 const sub=(a,b)=>a.map((x,i)=>x-b[i]),cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
 const unit=p=>{const n=Math.hypot(...p)||1;return p.map(x=>x/n);};
 function tri(a,b,c,col){if(Math.hypot(...cross(sub(v[b],v[a]),sub(v[c],v[a])))>1e-9)f.push([a,b,c,col]);}
 function quad(a,b,c,d,col){tri(a,b,c,col);tri(a,c,d,col);}
 function stem(points,r1,r2,col,sides=6){
  const rows=[];
  for(let j=0;j<points.length;j++){
   const a=points[j],dir=unit(sub(points[Math.min(j+1,points.length-1)],points[Math.max(0,j-1)]));
   const u=unit(cross(dir,Math.abs(dir[1])>.92?[1,0,0]:[0,1,0])),w=cross(dir,u),r=r1+(r2-r1)*j/(points.length-1),row=[];
   for(let k=0;k<sides;k++){const t=k*2*Math.PI/sides;row.push(add(a.map((x,i)=>x+r*(u[i]*Math.cos(t)+w[i]*Math.sin(t)))));}
   rows.push(row);
  }
  for(let j=0;j<rows.length-1;j++)for(let k=0;k<sides;k++){const q=(k+1)%sides;quad(rows[j][k],rows[j][q],rows[j+1][q],rows[j+1][k],col);}
  for(const j of [0,rows.length-1])for(let k=1;k<sides-1;k++)tri(rows[j][0],rows[j][k],rows[j][k+1],col);
 }
 // Raised central rib with a curved, tapered, narrow leaf outline.
 function leaf(a,b,width,lift,col,side=col){
  const d=sub(b,a),len=Math.hypot(d[0],d[2]),ux=len>1e-6?-d[2]/len:1,uz=len>1e-6?d[0]/len:0,rows=[];
  // One raised rib for small leaflets; a second section only for broad leaves.
  // Shared pointed end vertices replace repeated nearly-degenerate tip rings.
  const root=add(a),tip=add(b);
  const profile=width<.028||key==="fern"?[[.46,1]]:[[.32,.85],[.69,.82]];
  for(const [t,w] of profile){
   const c=a.map((x,i)=>x+d[i]*t);c[1]+=lift*Math.sin(Math.PI*t);
   const h=.009*Math.sin(Math.PI*t);
   rows.push([add([c[0]-ux*width*w,c[1],c[2]-uz*width*w]),add([c[0],c[1]+h,c[2]]),add([c[0]+ux*width*w,c[1],c[2]+uz*width*w]),add([c[0],c[1]-h,c[2]])]);
  }
  for(let k=0;k<4;k++){
   const q=(k+1)%4,c=k===1?side:col;
   tri(root,rows[0][q],rows[0][k],c);
   for(let j=0;j<rows.length-1;j++)quad(rows[j][k],rows[j][q],rows[j+1][q],rows[j+1][k],c);
   tri(rows[rows.length-1][k],rows[rows.length-1][q],tip,c);
  }
 }
 function oval(center,radii,col,angle=0,sides=8,bands=4,shade=col){
  const [rx,ry,rz]=radii,c=Math.cos(angle),s=Math.sin(angle),rows=[];
  const bottom=add([center[0],center[1]-ry,center[2]]),top=add([center[0],center[1]+ry,center[2]]);
  for(let j=1;j<bands;j++){
   const t=-Math.PI/2+j*Math.PI/bands,q=Math.cos(t),y=center[1]+ry*Math.sin(t),row=[];
   for(let k=0;k<sides;k++){const a=k*2*Math.PI/sides,x=rx*q*Math.cos(a),z=rz*q*Math.sin(a);row.push(add([center[0]+x*c-z*s,y,center[2]+x*s+z*c]));}
   rows.push(row);
  }
  for(let k=0;k<sides;k++){
   const q=(k+1)%sides;tri(bottom,rows[0][k],rows[0][q],col);
   for(let j=0;j<rows.length-1;j++)quad(rows[j][k],rows[j+1][k],rows[j+1][q],rows[j][q],j===rows.length-2?shade:col);
   tri(top,rows[rows.length-1][q],rows[rows.length-1][k],shade);
  }
 }
 const angle=i=>i*2.399963;
 function grass(cx,cz,h,r,num,dry=false){
  for(let i=0;i<num;i++){
   const a=angle(i),d=.022+(i%3)*.013,reach=r*(.68+(i%4)*.10);
   leaf([cx+Math.cos(a)*d,-.499,cz+Math.sin(a)*d],[cx+Math.cos(a)*reach,-.5+h*(.69+(i%5)*.075),cz+Math.sin(a)*reach],.022+(i%3)*.009,h*.22,dry?2:1+i%2,3);
  }
 }
 function bloom(x,z,h,dx,dz,petals,col){
  const head=[x+dx,-.5+h,z+dz];
  stem([[x,-.499,z],[x+dx*.15,-.5+h*.35,z+dz*.14],[x+dx*.55,-.5+h*.75,z+dz*.58],head],.012,.008,4);
  for(const [t,s] of [[.27,-1],[.52,1],[.68,-1]]){const p=[x+dx*t,-.5+h*t,z+dz*t];leaf(p,[p[0]+s*.115,p[1]+.075,p[2]+s*.05],.036,.022,2,3);}
  oval([head[0],head[1]-.016,head[2]],[.04,.022,.04],2,0,8,4,3);
  for(let k=0;k<petals;k++){const a=k*2*Math.PI/petals+.3;oval([head[0]+.05*Math.cos(a),head[1]+.007+(k%2)*.006,head[2]+.05*Math.sin(a)],[.052,.023,.032],col,a,8,4,6);}
  oval([head[0],head[1]+.019,head[2]],[.035,.029,.035],7,0,8,4,8);
 }
 if(key==="grass_tuft"){
  grass(-.15,.08,.27,.20,8);grass(.17,-.13,.24,.18,7);grass(.06,.20,.16,.14,5);
 }else if(key==="dune_grass"){
  grass(-.13,.03,.34,.22,8,true);grass(.16,-.11,.29,.20,7,true);grass(.05,.19,.21,.15,5,true);
 }else if(key==="meadow_flower"){
  grass(-.09,.02,.13,.15,6);bloom(-.18,.07,.37,-.035,.025,5,5);bloom(.12,-.15,.46,.065,.015,6,6);bloom(.14,.16,.29,-.025,.025,5,5);
 }else if(key==="fern"){
  for(let i=0;i<7;i++){
   const a=i*2*Math.PI/7+.23,dx=Math.cos(a),dz=Math.sin(a),h=.26+(i%3)*.035,len=.34+(i%2)*.035;
   const curve=t=>[dx*len*t,-.495+h*Math.sin(t*Math.PI*.65),dz*len*t];
   stem(Array.from({length:6},(_,k)=>curve(k/5)),.012,.0035,4,5);
   for(let k=1;k<=6;k++){
    const t=.1+k*.125,p=curve(t),w=.117*Math.sin(Math.PI*t)*(.95-.30*t);
    for(const s of [-1,1])leaf(p,[p[0]+dx*.04-dz*s*w,p[1]-.017+t*.015,p[2]+dz*.04+dx*s*w],.028*(1-.48*t),.018,1+k%2,3);
   }
   leaf(curve(.86),curve(1),.020,.008,3,2);
  }
 }else if(key==="shrub"){
  for(let i=0;i<9;i++){
   const a=angle(i),r=.17+(i%3)*.035,x=Math.cos(a)*r,z=Math.sin(a)*r,y=-.5+.26+(i%4)*.041;
   stem([[0,-.499,0],[x*.38,y-.085,z*.38],[x,y,z]],.022,.008,4);
   for(let k=0;k<4;k++){const t=a+k*Math.PI*.5,p=[x*.77,y-.06+(k%2)*.053,z*.77];leaf(p,[p[0]+Math.cos(t)*.13,p[1]+.10,p[2]+Math.sin(t)*.13],.056,.035,1+(i+k)%3,3);}
   oval([x,y+.025,z],[.104,.061,.088],i%2===0?2:1,a,8,4,3);
   if(i%2===0)oval([x+Math.cos(a)*.061,y+.064,z+Math.sin(a)*.061],[.03,.033,.03],8,0,7);
  }
  for(let i=0;i<3;i++){const a=angle(i),p=[Math.cos(a)*.075,-.22,Math.sin(a)*.075],q=[Math.cos(a)*.14,-.025,Math.sin(a)*.14];stem([[0,-.499,0],p,q],.016,.006,4,5);leaf(p,q,.056,.032,2,3);}
 }else if(key==="reed"){
  for(let i=0;i<6;i++){
   const a=angle(i),x=Math.cos(a)*.13,z=Math.sin(a)*.13,h=.60+(i%3)*.095,tip=[x+.075*Math.cos(a),-.5+h,z+.075*Math.sin(a)];
   stem([[x,-.499,z],[x,-.5+h*.43,z],[x+.025*Math.cos(a),-.5+h*.75,z+.025*Math.sin(a)],tip],.013,.008,4);
   oval([tip[0],tip[1]-.045,tip[2]],[.027,.069,.027],8,0,8,5,7);
   leaf([x,-.44,z],[x+.20*Math.cos(a+.7),-.10,z+.20*Math.sin(a+.7)],.025,.08,2,3);
   leaf([x,-.31,z],[x+.16*Math.cos(a-.8),-.01,z+.16*Math.sin(a-.8)],.019,.035,1,3);
  }
  grass(.04,.03,.22,.18,5);
 }else throw Error(key);
 const tops={grass_tuft:-.15,dune_grass:-.08,meadow_flower:.025,fern:-.06,shrub:.065,reed:.34};
 if(v.some(p=>p.some(x=>!Number.isFinite(x))||Math.abs(p[0])>.49||Math.abs(p[2])>.49||p[1]<-.5||p[1]>tops[key]+.00001))throw Error(key+" bounds "+JSON.stringify([0,1,2].map(k=>[Math.min(...v.map(p=>p[k])),Math.max(...v.map(p=>p[k]))])));
 if(f.length<100)throw Error("Incomplete mesh "+key);
 for(const p of v)out.push("v "+p.join(" "));
 for(const [a,b,c,col] of f)out.push(`f ${a+1}/${col} ${b+1}/${col} ${c+1}/${col}`);
 return out.join("\n")+"\n";
}

function mesh(key){
 if(["grass_tuft","dune_grass","meadow_flower","fern","shrub","reed"].includes(key))return organicCover(key);
 const lines=["# Life Craft original outdoor model; node units","o "+key];for(let i=0;i<8;i++)lines.push(`vt ${(i+.5)/8} 0.5`);let n=0;
 function poly(vertices,faces,c){for(const v of vertices)lines.push("v "+v.map(x=>Number(x.toFixed(5))).join(" "));for(const f of faces)lines.push("f "+f.map(i=>`${i+n+1}/${c}`).join(" "));n+=vertices.length;}
 function box(x1,y1,z1,x2,y2,z2,c){poly([[x1,y1,z1],[x2,y1,z1],[x2,y2,z1],[x1,y2,z1],[x1,y1,z2],[x2,y1,z2],[x2,y2,z2],[x1,y2,z2]],[[0,3,2],[0,2,1],[4,5,6],[4,6,7],[0,4,7],[0,7,3],[1,2,6],[1,6,5],[0,1,5],[0,5,4],[3,7,6],[3,6,2]],c);}
 function rings(x,z,levels,c,sides=8,angle=Math.PI/8){
  let v=[],f=[];for(const [y,rx,rz] of levels)for(let i=0;i<sides;i++){const t=angle+2*Math.PI*i/sides;v.push([x+rx*Math.cos(t),y,z+rz*Math.sin(t)]);}
  for(let j=0;j<levels.length-1;j++)for(let i=0;i<sides;i++){let a=j*sides+i,b=j*sides+(i+1)%sides;f.push([a,a+sides,b+sides],[a,b+sides,b]);}
  for(let j of [0,levels.length-1])for(let i=1;i<sides-1;i++){let k=j*sides;f.push(j===0?[k,k+i,k+i+1]:[k,k+i+1,k+i]);}poly(v,f,c);
 }
 function blade(x,z,dx,dz,h,w,c,y=-.5){
  const l=Math.hypot(dx,dz)||1,px=-dz/l*w,pz=dx/l*w;
  const v=[[x-px*.35,y,z-pz*.35],[x+px*.35,y,z+pz*.35],[x+dx*.43+px,y+h*.55,z+dz*.43+pz],[x+dx,y+h,z+dz],[x+dx*.43-px,y+h*.55,z+dz*.43-pz],[x+dx*.44,y+h*.59,z+dz*.44]];
  const fs=[[0,1,5],[1,2,5],[2,3,5],[3,4,5],[4,0,5]];poly(v,fs.concat(fs.map(f=>[...f].reverse())),c);
 }
 if(["oak","maple","pine"].includes(key)){
  const corners=[[-.5,-.36],[-.36,-.5],[.36,-.5],[.5,-.36],[.5,.36],[.36,.5],[-.36,.5],[-.5,.36]], v=[];
  const levels=key==="pine"?[[-.5,.87],[-.26,1],[.22,.96],[.5,.76]]:key==="maple"?[[-.5,.82],[-.25,1],[.27,1],[.5,.81]]:[[-.5,.87],[-.29,1],[.3,1],[.5,.87]];
  for(const [y,r] of levels)for(const [x,z] of corners)v.push([x*r,y,z*r]);
  for(let j=0;j<3;j++)for(let i=0;i<8;i++){let a=j*8+i,b=j*8+(i+1)%8;poly([v[a],v[a+8],v[b+8],v[b]],[[0,1,2],[0,2,3]],j===0?1:j===2?3:i%3===0?2:1);}
  for(const j of [0,3]){let vv=v.slice(j*8,j*8+8);poly(vv,Array.from({length:6},(_,i)=>j===0?[0,i+1,i+2]:[0,i+2,i+1]),j===0?1:3);}
 }
 else if(key==="lantern"){rings(0,0,[[-.5,.18,.18],[-.36,.20,.20]],2);rings(0,0,[[-.36,.06,.06],[.75,.06,.06]],1);box(-.23,.75,-.23,.23,.85,.23,2);box(-.17,.85,-.17,.17,1.15,.17,3);for(const x of [-.18,.14])for(const z of [-.18,.14])box(x,.85,z,x+.04,1.15,z+.04,1);rings(0,0,[[1.15,.25,.25],[1.25,.14,.14]],2);}
 else if(key==="bench"){for(const x of [-.43,.32]){box(x,-.5,-.26,x+.11,-.06,.26,2);box(x,.07,.19,x+.11,.48,.28,2);}for(let i=0;i<4;i++)box(-.49,-.06,-.28+i*.14,.49,.07,-.16+i*.14,1);for(const y of [.26,.36])box(-.49,y,.19,.49,y+.08,.30,1);}
 else if(key==="planter"){box(-.42,-.5,-.42,.42,-.12,.42,1);for(const x of [-.42,.35])box(x,-.42,-.43,x+.07,-.15,.43,2);box(-.37,-.12,-.37,.37,-.065,.37,4);for(const [x,z,h] of [[-.19,.16,.16],[.18,-.17,.22],[.03,.03,.30]]){rings(x,z,[[-.065,.016,.016],[h,.016,.016]],5,6,0);for(let j=0;j<5;j++){let t=j*Math.PI*2/5;rings(x+.048*Math.cos(t),z+.048*Math.sin(t),[[h-.025,.035,.035],[h+.012,.03,.03]],6+(j%2),6,0);}rings(x,z,[[h-.01,.025,.025],[h+.025,.025,.025]],8,6,0);blade(x,z,.08,-.06,.14,.04,5,-.055);}}
 else throw Error(key);
 return lines.join("\n")+"\n";
}
for(const key of ["grass_tuft","meadow_flower","fern","shrub","reed","dune_grass","oak","maple","pine","lantern","bench","planter"]){
 const path='mods/lifecraft_world/models/lc_outdoor_'+key+'.obj',data=mesh(key);
 if(process.argv.includes("--check")){
  if(readFileSync(path,"utf8")!==data)throw Error("Generated outdoor mesh differs: "+path);
 }else writeFileSync(path,data);
}
