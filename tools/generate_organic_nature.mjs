// Original organic nature geometry. Run from repository root.
import {writeFileSync} from 'node:fs';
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
 function blob(x,y,z,rx,ry,rz,phase){rings([[-.95,.18],[-.64,.75],[-.1,1],[.48,.86],[.88,.42],[1,.08]].map(([h,r],j)=>[y+h*ry,rx*r,rz*r,x+Math.sin(j*1.8+phase)*rx*.06,z+Math.cos(j*1.7+phase)*rz*.05,.065]),(j,k)=>j>=3?3:j===0||k%5===0?1:2,12,phase);}
 function branch(a,b,ra,rb){
  const d=b.map((x,k)=>x-a[k]),l=Math.hypot(...d),axis=d.map(x=>x/l),h=Math.abs(axis[1])>.9?[1,0,0]:[0,1,0];
  const cross=(p,q)=>[p[1]*q[2]-p[2]*q[1],p[2]*q[0]-p[0]*q[2],p[0]*q[1]-p[1]*q[0]];
  const u=cross(axis,h),len=Math.hypot(...u);for(let k=0;k<3;k++)u[k]/=len;const w=cross(axis,u),v=[],f=[],s=8;
  for(const [p,r] of [[a,ra],[b,rb]])for(let k=0;k<s;k++){const t=k*2*Math.PI/s;v.push(p.map((x,i)=>x+r*(u[i]*Math.cos(t)+w[i]*Math.sin(t))));}
  for(let k=0;k<s;k++){const q=(k+1)%s;f.push([[k,q,q+s],4],[[k,q+s,k+s],4]);}poly(v,f);
 }
 if(key==="trunk_base"){
  rings([[-.5,.39,.39],[-.34,.35,.35],[.15,.265,.265],[.5,.25,.25]],(j,k)=>k%5===0?5:4);
  for(let k=0;k<5;k++){const a=k*2*Math.PI/5+.3;branch([.12*Math.cos(a),-.13,.12*Math.sin(a)],[.43*Math.cos(a),-.44,.43*Math.sin(a)],.11,.035);}
 }else if(key==="trunk_middle")rings([[-.5,.25,.25],[-.05,.24,.24],[.5,.25,.25]],(j,k)=>k%5===0?5:4);
 else if(key==="trunk_top")rings([[-.5,.25,.25],[.03,.22,.22],[.5,.15,.15]],(j,k)=>k%5===0?5:4);
 else if(key==="oak"||key==="maple"){
  const scale=key==="oak"?1:.88;
  for(const [x,z] of [[-1.02,.10],[.86,.75],[.62,-1.03]])branch([0,-1.45,0],[x*scale,-.32,z*scale],.16,.075);
  blob(0,.25,0,1.40*scale,1.12,1.32*scale,.2);
  blob(-1.02*scale,-.40,.08,1.16*scale,.88,1.15*scale,.7);
  blob(.94*scale,-.30,.54*scale,1.14*scale,.92,1.12*scale,1.3);
  blob(.36*scale,-.35,-1.02*scale,1.15*scale,.95,1.12*scale,2);
  blob(-.10,-.50,1.02*scale,1.10*scale,.88,1.02*scale,2.5);
 }else if(key==="pine"){
  branch([0,-3.65,0],[0,1.35,0],.17,.05);
  for(const [y,r,h] of [[-3.4,2.02,1.8],[-2.3,1.64,1.75],[-1.12,1.22,1.65],[.03,.74,1.40]])rings([[y,.36*r,.36*r],[y+.12,r,r,0,0,.08],[y+.43,r*.81,r*.81,0,0,.08],[y+h*.69,r*.42,r*.42],[y+h,.075,.075]],(j,k)=>j===0?1:j===3?3:k%4===0?1:2,12,.23+y*.17);
 }else if(key==="loose_rock"){
  rings([[-.5,.20,.22],[-.41,.37,.31,0,.015,.12],[-.23,.34,.29,.035,0,.12],[-.075,.16,.18,.05,-.05,.1]],(j,k)=>j===0?1:k%3===0?2:3,9,.42);
  rings([[-.5,.11,.10,-.28,.23],[-.42,.17,.15,-.28,.23,.10],[-.28,.09,.08,-.30,.21]],(j,k)=>j===0?1:2,7,.3);
 }else throw Error(key);
 const vertices=out.filter(x=>x.startsWith("v ")).map(x=>x.slice(2).split(" ").map(Number));
 const crown=["oak","maple","pine"].includes(key),bounds=[0,1,2].map(k=>[Math.min(...vertices.map(v=>v[k])),Math.max(...vertices.map(v=>v[k]))]);
 if(vertices.some(p=>p.some(x=>!Number.isFinite(x)))||bounds[0][0]<(crown?-2.5:-.501)||bounds[0][1]>(crown?2.5:.501)||bounds[2][0]<(crown?-2.5:-.501)||bounds[2][1]>(crown?2.5:.501)||bounds[1][0]<(crown?-4.51:-.501)||bounds[1][1]>(crown?1.51:.501))throw Error(key+" "+JSON.stringify(bounds));
 return out.join("\n")+"\n";
}
for(const key of ["trunk_base","trunk_middle","trunk_top","oak","maple","pine","loose_rock"])writeFileSync('mods/lifecraft_world/models/lc_nature_'+key+'.obj',organic(key));
