// Original organic nature geometry. Run from repository root.
import {writeFileSync,readFileSync} from 'node:fs';
function organic(key){
 const out=["# Life Craft original continuous nature mesh","o "+key];for(let i=0;i<8;i++)out.push("vt "+((i+.5)/8)+" 0.5");
 let count=0;
 function poly(v,faces){for(const p of v)out.push("v "+p.map(x=>Number(x.toFixed(5))).join(" "));for(const [q,c] of faces)out.push("f "+q.map(i=>(count+i+1)+"/"+c).join(" "));count+=v.length;}
 function rings(levels,colors,n=12,phase=.15){
  const v=[],f=[];
  for(let j=0;j<levels.length;j++){const [y,rx,rz,x=0,z=0,rough=0]=levels[j];for(let k=0;k<n;k++){const a=phase+k*2*Math.PI/n,r=1+rough*Math.sin(k*2.4+j*.9);v.push([x+rx*r*Math.cos(a),y,z+rz*r*Math.sin(a)]);}}
  for(let j=0;j<levels.length-1;j++)for(let k=0;k<n;k++){const a=j*n+k,b=j*n+(k+1)%n,c=b+n,d=a+n,col=typeof colors==="function"?colors(j,k):colors;f.push([[a,d,c],col],[[a,c,b],col]);}
  for(const j of [0,levels.length-1])for(let k=1;k<n-1;k++){const a=j*n;f.push([j===0?[a,a+k,a+k+1]:[a,a+k+1,a+k],typeof colors==="function"?colors(Math.max(0,j-1),k):colors]);}
  poly(v,f);
 }
 // Shared end rings ensure all combinations of stacked trunk sections
 // meet exactly. Longitudinal flutes are geometry, not a pixel texture.
 function trunk(levels){
  const n=16,phase=.15,v=[],f=[];
  for(const [y,r,lean=0] of levels)for(let k=0;k<n;k++){
   const a=phase+k*2*Math.PI/n;
   const ridge=1+.075*Math.cos(k*Math.PI/2)+.032*Math.sin(k*2.1);
   v.push([lean+r*ridge*Math.cos(a),y,r*ridge*Math.sin(a)]);
  }
  for(let j=0;j<levels.length-1;j++)for(let k=0;k<n;k++){
   const a=j*n+k,b=j*n+(k+1)%n,d=a+n,c=b+n;
   const col=k%4===2?6:k%4===0?5:4;
   f.push([[a,d,c],col],[[a,c,b],col]);
  }
  for(const j of [0,levels.length-1])for(let k=1;k<n-1;k++){
   const a=j*n;f.push([j===0?[a,a+k,a+k+1]:[a,a+k+1,a+k],4]);
  }
  poly(v,f);
 }
 function blob(x,y,z,rx,ry,rz,phase){rings([[-.95,.18],[-.64,.75],[-.1,1],[.48,.86],[.88,.42],[1,.08]].map(([h,r],j)=>[y+h*ry,rx*r,rz*r,x+Math.sin(j*1.8+phase)*rx*.06,z+Math.cos(j*1.7+phase)*rz*.05,.065]),(j,k)=>j>=3?3:j===0||k%5===0?1:2,12,phase);}
 function branch(a,b,ra,rb){
  const d=b.map((x,k)=>x-a[k]),l=Math.hypot(...d),axis=d.map(x=>x/l),h=Math.abs(axis[1])>.9?[1,0,0]:[0,1,0];
  const cross=(p,q)=>[p[1]*q[2]-p[2]*q[1],p[2]*q[0]-p[0]*q[2],p[0]*q[1]-p[1]*q[0]];
  const u=cross(axis,h),len=Math.hypot(...u);for(let k=0;k<3;k++)u[k]/=len;const w=cross(axis,u),v=[],f=[],s=8;
  for(const [p,r] of [[a,ra],[b,rb]])for(let k=0;k<s;k++){const t=k*2*Math.PI/s;v.push(p.map((x,i)=>x+r*(u[i]*Math.cos(t)+w[i]*Math.sin(t))));}
  for(let k=0;k<s;k++){const q=(k+1)%s,col=k%4===0?5:k%4===2?6:4;f.push([[k,q,q+s],col],[[k,q+s,k+s],col]);}
  for(let k=1;k<s-1;k++)f.push([[0,k+1,k],4],[[s,s+k,s+k+1],5]);
  poly(v,f);
 }
 if(key==="trunk_base"){
  trunk([[-.5,.35],[-.37,.34],[-.18,.29],[.14,.255,.008],[.5,.25]]);
  for(let k=0;k<6;k++){const a=k*2*Math.PI/6+.3,dx=Math.cos(a),dz=Math.sin(a);
   branch([.14*dx,-.13,.14*dz],[.29*dx,-.35,.29*dz],.10,.075);
   branch([.29*dx,-.35,.29*dz],[.43*dx,-.44,.43*dz],.075,.028);
  }
 }else if(key==="trunk_middle")trunk([[-.5,.25],[-.27,.245,.01],[.03,.24,-.013],[.28,.247,.007],[.5,.25]]);
 else if(key==="trunk_top")trunk([[-.5,.25],[-.18,.235,.009],[.15,.195,.015],[.5,.15]]);
 else if(key==="oak"||key==="maple"){
  const scale=key==="oak"?1:.88;
  for(const [x,z] of [[-1.02,.10],[.86,.75],[.62,-1.03],[-.10,1.02]]){
   const a=[0,-1.45,0],b=[x*scale*.52,-.92,z*scale*.52],c=[x*scale,-.32,z*scale];
   branch(a,b,.16,.115);branch(b,c,.115,.06);
   branch(b,[c[0]*.78-c[2]*.27,-.12,c[2]*.78+c[0]*.27],.075,.035);
  }
  blob(0,.25,0,1.40*scale,1.12,1.32*scale,.2);
  if(key==="maple"){
   // Distinct crown shoulders and an elevated smaller central lobe.
   blob(-.48,.73,-.14,.70,.62,.67,1.8);
   blob(.66,.38,-.24,.72,.72,.64,2.1);
  }else{
   // Broad, low irregular lobes break the uniform outline of the oak.
   blob(-1.36,-.28,-.58,.70,.67,.72,2.3);
   blob(.95,-.28,-.86,.82,.74,.69,.45);
  }
  blob(-1.02*scale,-.40,.08,1.16*scale,.88,1.15*scale,.7);
  blob(.94*scale,-.30,.54*scale,1.14*scale,.92,1.12*scale,1.3);
  blob(.36*scale,-.35,-1.02*scale,1.15*scale,.95,1.12*scale,2);
  blob(-.10,-.50,1.02*scale,1.10*scale,.88,1.02*scale,2.5);
 }else if(key==="pine"){
  branch([0,-1.48,0],[0,1.35,0],.17,.05);
  for(let k=0;k<5;k++){
   const a=k*2*Math.PI/5+.4,dx=Math.cos(a),dz=Math.sin(a);
   branch([0,-1.28,0],[.78*dx,-.96,.78*dz],.10,.055);
   branch([.78*dx,-.96,.78*dz],[1.24*dx,-.91,1.24*dz],.055,.025);
  }
  for(const [y,r,h] of [[-1.44,1.48,1.12],[-.78,1.22,1.05],[-.12,.87,.98],[.47,.54,.96]])rings([[y,.36*r,.36*r],[y+.12,r,r,0,0,.08],[y+.43,r*.81,r*.81,0,0,.08],[y+h*.69,r*.42,r*.42],[y+h,.075,.075]],(j,k)=>j===0?1:j===3?3:k%4===0?1:2,12,.23+y*.17);
 }else if(key==="loose_rock"){
  rings([[-.5,.20,.22],[-.41,.37,.31,0,.015,.12],[-.23,.34,.29,.035,0,.12],[-.075,.16,.18,.05,-.05,.1]],(j,k)=>j===0?1:k%3===0?2:3,9,.42);
  rings([[-.5,.11,.10,-.28,.23],[-.42,.17,.15,-.28,.23,.10],[-.28,.09,.08,-.30,.21]],(j,k)=>j===0?1:2,7,.3);
 }else throw Error(key);
 const vertices=out.filter(x=>x.startsWith("v ")).map(x=>x.slice(2).split(" ").map(Number));
 const crown=["oak","maple","pine"].includes(key),bounds=[0,1,2].map(k=>[Math.min(...vertices.map(v=>v[k])),Math.max(...vertices.map(v=>v[k]))]);
 if(vertices.some(p=>p.some(x=>!Number.isFinite(x)))||bounds[0][0]<(crown?-2.5:-.501)||bounds[0][1]>(crown?2.5:.501)||bounds[2][0]<(crown?-2.5:-.501)||bounds[2][1]>(crown?2.5:.501)||bounds[1][0]<(crown?-1.65:-.501)||bounds[1][1]>(crown?1.51:.501))throw Error(key+" "+JSON.stringify(bounds));
 return out.join("\n")+"\n";
}
for(const key of ["trunk_base","trunk_middle","trunk_top","oak","maple","pine","loose_rock"]){
 const path='mods/lifecraft_world/models/lc_nature_'+key+'.obj',data=organic(key);
 if(process.argv.includes("--check")){
  if(readFileSync(path,"utf8")!==data)throw Error("Generated nature mesh differs: "+path);
 }else writeFileSync(path,data);
}
