// Original Life Craft stylized villagers; no external assets.
import {readFileSync,writeFileSync} from 'node:fs';
function sculpt(id,work=false){
 const profiles={mira:[1.84,1.56,2.05,1.76,2.02,.59,.72],bram:[2.24,1.85,2.16,1.83,2.46,.76,.84],elin:[1.68,1.46,2.02,1.74,1.87,.55,.67],rowan:[2.12,1.81,2.12,1.83,2.32,.68,.79],ada:[1.95,1.62,2.07,1.78,2.15,.64,.74]};
 const [body,hip,hx,hz,shoulder,arm,leg]=profiles[id];
 const verts=[],normals=[],faces=[],groups=[],colors=[];
 const round=x=>Number(x.toFixed(5));
 function vertex(bone,pos,normal,col){
  const len=Math.hypot(...normal)||1;
  verts.push(pos.map(round));normals.push(normal.map(x=>round(x/len)));groups.push(bone);colors.push(col);
  return verts.length-1;
 }
 function tri(a,b,c){
  const v=verts[a],u=verts[b].map((x,k)=>x-v[k]),w=verts[c].map((x,k)=>x-v[k]);
  if(Math.hypot(u[1]*w[2]-u[2]*w[1],u[2]*w[0]-u[0]*w[2],u[0]*w[1]-u[1]*w[0])>1e-7)faces.push([a,b,c]);
 }
 function rings(bone,rs,col,n=10,normal=null){
  const grid=[];
  for(let j=0;j<rs.length;j++){
   const [y,rx,rz,x=0,z=0]=rs[j],row=[];
   const pre=rs[Math.max(0,j-1)],next=rs[Math.min(rs.length-1,j+1)],dy=next[0]-pre[0]||1;
   for(let k=0;k<n;k++){
    const a=k*2*Math.PI/n,s=Math.sin(a),c=Math.cos(a),pos=[x+rx*s,y,z+rz*c];
    const slope=((next[1]-pre[1])*s*s+(next[2]-pre[2])*c*c)/dy;
    row.push(vertex(bone,pos,normal?normal(pos):[s,-slope,c],col));
   }
   grid.push(row);
  }
  for(let j=0;j<grid.length-1;j++)for(let k=0;k<n;k++){
   const q=(k+1)%n,a=grid[j][k],b=grid[j][q],c=grid[j+1][q],d=grid[j+1][k];
   tri(a,b,c);tri(a,c,d);
  }
  for(const [j,sign] of [[0,-1],[rs.length-1,1]]){
   const r=rs[j],a=vertex(bone,[r[3]||0,r[0],r[4]||0],[0,sign,0],col);
   for(let k=0;k<n;k++){const b=grid[j][k],c=grid[j][(k+1)%n];if(sign>0)tri(a,b,c);else tri(a,c,b);}
  }
 }
 function ell(bone,x,y,z,rx,ry,rz,col,n=10,steps=5){
  const rs=[];
  for(let k=0;k<=steps;k++){const t=-Math.PI/2+Math.PI*k/steps,q=Math.max(.02,Math.cos(t));rs.push([y+ry*Math.sin(t),rx*q,rz*q,x,z]);}
  rings(bone,rs,col,n,p=>[(p[0]-x)/(rx*rx),(p[1]-y)/(ry*ry),(p[2]-z)/(rz*rz)]);
 }
 function patch(bone,points,z,depth,col){
  const a=points.map(p=>vertex(bone,[p[0],p[1],z],[0,0,-1],col));
  for(let k=1;k<a.length-1;k++)tri(a[0],a[k],a[k+1]);
  for(let k=0;k<points.length;k++){
   const p=points[k],q=points[(k+1)%points.length],n=[p[1]-q[1],q[0]-p[0],0];
   const v=[vertex(bone,[p[0],p[1],z],n,col),vertex(bone,[q[0],q[1],z],n,col),vertex(bone,[q[0],q[1],z+depth],n,col),vertex(bone,[p[0],p[1],z+depth],n,col)];
   tri(v[0],v[3],v[2]);tri(v[0],v[2],v[1]);
  }
 }
 function rect(bone,x1,y1,x2,y2,z,d,col){
  const r=Math.min(.14,(x2-x1)*.17,(y2-y1)*.17);
  patch(bone,[[x1+r,y1],[x1,y1+r],[x1,y2-r],[x1+r,y2],[x2-r,y2],[x2,y2-r],[x2,y1+r],[x2-r,y1]],z,d,col);
 }
 // Tailored clothes: 0 skin, 1 shirt, 2 trousers, 3 hair, 4 leather,
 // 5 dark, 6 ivory, 7 brass, 8 blush, 9 shade, 10 highlight,
 // 11 apron/vest, 12 accent, 13 sole, 14 iris, 15 glint.
 const hem=hip+(id==="mira"?.23:id==="elin"?.12:0);
 rings("torso",[[.04,hem*.94,1.13],[.35,hem,1.28],[1.8,hip,1.25],[3.6,body*.94,1.37],[5.08,body,1.31],[5.85,body*.93,1.13],[6.4,.82,.76]],1,12);
 rings("torso",[[.18,hip*.98,1.29],[.48,hip,1.32],[.67,hip*.99,1.30]],id==="elin"?12:4,12);
 rings("torso",[[6.34,.68,.65],[6.75,.71,.66],[7.08,.65,.61]],0);
 if(id==="mira"||id==="bram"){
  const w=id==="bram"?1.57:1.28;
  patch("torso",[[-w,.55],[-w*.86,3.35],[-w*.65,4.84],[w*.65,4.84],[w*.86,3.35],[w,.55]],-1.43,.38,11);
  for(const sign of [-1,1]){const a=sign*w*.60;rect("torso",a-.13,4.62,a+.13,5.90,-1.44,.52,id==="bram"?4:11);ell("torso",a,4.63,-1.53,.14,.14,.08,7,8,4);}
  if(id==="mira"){rect("torso",-.8,1.4,-.08,2.12,-1.50,.12,12);rect("torso",.08,1.4,.8,2.12,-1.50,.12,12);}
  else rect("torso",-.86,1.32,.86,2.14,-1.52,.13,4);
 }else if(id==="elin"){
  patch("torso",[[-1.36,.48],[-1.25,4.75],[-.52,5.92],[0,5.25],[.52,5.92],[1.25,4.75],[1.36,.48]],-1.43,.36,11);
  patch("torso",[[-.57,5.9],[-.43,6.07],[.08,5.29],[-.08,5.13]],-1.49,.3,12);
  patch("torso",[[-.08,5.29],[.43,6.07],[.57,5.9],[.08,5.13]],-1.49,.3,12);
  rect("torso",.66,2.95,1.16,3.5,-1.50,.12,12);rect("torso",.77,3.04,1.04,3.4,-1.55,.08,6);
  for(let k=0;k<3;k++)ell("torso",0,4.66-k*.67,-1.5,.105,.105,.06,7,8,4);
 }else if(id==="ada"){
  rect("torso",-.98,2.2,.98,4.78,-1.44,.33,11);
  for(const sign of [-1,1]){const a=sign*.78;rect("torso",a-.16,4.6,a+.16,6.0,-1.45,.53,11);ell("torso",a,4.48,-1.52,.15,.15,.08,7,8,4);}
  rect("torso",-.68,2.48,.68,3.36,-1.52,.13,12);rect("torso",1.03,.54,1.65,1.62,-1.25,.23,4);rect("torso",1.27,1.30,1.49,2.15,-1.42,.15,7);
 }else{
  patch("torso",[[-1.43,.55],[-1.52,4.68],[-.65,5.95],[-.19,4.83],[-.19,.55]],-1.43,.35,11);
  patch("torso",[[.19,.55],[.19,4.83],[.65,5.95],[1.52,4.68],[1.43,.55]],-1.43,.35,11);
  for(let k=0;k<3;k++)ell("torso",0,4.1-k*.74,-1.44,.125,.125,.07,7,8,4);
  patch("torso",[[-.57,5.20],[-.49,5.67],[0,5.51],[.49,5.67],[.57,5.20],[0,5.04]],-1.39,.23,12);
  rect("torso",.67,2.72,1.27,3.35,-1.50,.12,12);
 }
 for(const [side,sign] of [["l",-1],["r",1]]){
  const lx=sign*hip*.53,ax=sign*shoulder;
  rings("leg_"+side,[[-2.30,leg*.80,.80,lx,0],[-1.75,leg*.90,.89,lx,0],[-.24,leg,1.05,lx,0],[.65,leg*.91,.94,lx,0]],2);
  rings("shin_"+side,[[-3.99,leg*.64,.72,lx,0],[-3.46,leg*.76,.82,lx,0],[-2.07,leg*.83,.81,lx,0],[-1.93,leg*.75,.72,lx,0]],2);
  rings("shin_"+side,[[-5,leg*.86,1.03,lx,-.32],[-4.85,leg*.95,1.13,lx,-.30],[-4.59,leg*.94,1.11,lx,-.29]],13);
  rings("shin_"+side,[[-4.62,leg*.95,1.12,lx,-.30],[-4.25,leg*.92,1.09,lx,-.26],[-3.72,leg*.78,.78,lx,0],[-3.54,leg*.81,.79,lx,0]],4);
  rings("arm_"+side,[[3.36,arm*.79,.72,ax,0],[4.05,arm*.91,.84,ax,0],[5.36,arm,.86,ax,0],[5.99,arm*.78,.77,ax,0],[6.20,.22,.32,ax,0]],1);
  const long=id==="elin"||id==="rowan";
  rings("forearm_"+side,[[1.40,arm*.62,.52,ax,0],[2.05,arm*.73,.66,ax,0],[3.48,arm*.83,.76,ax,0],[3.74,arm*.75,.70,ax,0]],long?1:0);
  rings("forearm_"+side,[[1.38,arm*.69,.57,ax,0],[1.67,arm*.76,.63,ax,0]],long?12:9);
  ell("forearm_"+side,ax,1.07,-.02,arm*.73,.59,.56,0,9,5);ell("forearm_"+side,ax-sign*arm*.41,1.30,-.40,arm*.30,.31,.24,0,8,4);
  if(id==="bram")rings("forearm_"+side,[[1.45,arm*.77,.63,ax,0],[2,arm*.85,.70,ax,0]],4);
 }
 const cy=9.23,hy=2.51;
 ell("head",0,cy,0,hx,hy,hz,0,14,8);
 for(const sign of [-1,1]){
  ell("head",sign*hx*.93,9.05,.04,.40,.55,.40,0,9,5);ell("head",sign*(hx*.93+.12),9.04,-.29,.16,.30,.11,8,8,4);
  const ex=sign*.79,eye=sign<0?"eye_l":"eye_r";
  ell(eye,ex,9.62,-hz*.89,.39,.43,.19,6,10,6);
  ell(eye,ex+.025,9.63,-hz*.953-.035,.205,.288,.105,14,10,5);
  ell(eye,ex+.025,9.62,-hz*.953-.105,.123,.20,.074,5,9,5);
  ell(eye,ex-.04,9.74,-hz*.953-.172,.059,.078,.045,15,8,4);
  const brow={mira:[.30,.075],bram:[.35,.12],elin:[.27,.065],rowan:[.33,.095],ada:[.31,.09]}[id];
  ell("head",ex,10.18,-hz*.865,brow[0],brow[1],.12,3,10,4);
  ell("head",sign*1.20,8.96,-hz*.805,.285,.165,.065,8,10,4);
 }
 ell("head",0,9.12,-hz*.984,.23,.35,.33,0,10,6);
 const smile=id==="bram"?.27:.38;
 ell("mouth",0,8.30,-hz*.936,smile,.073,.105,5,12,4);
 for(const sign of [-1,1])ell("head",sign*smile*.88,8.35,-hz*.91,.085,.082,.09,5,8,4);
 if(id==="bram"||id==="rowan"){
  const b=id==="bram"?1:.75;
  ell("head",0,7.55,-hz*.72,1.32*b,.63*b,.56,3,12,6);
  for(const sign of [-1,1]){ell("head",sign*1.13,8.07,-hz*.73,.38*b,.58*b,.39,3,10,5);ell("head",sign*.32,8.55,-hz*.94,.36,.14,.16,3,10,4);}
 }
 const cap=[];
 for(let j=0;j<=5;j++){
  const row=[];
  for(let k=0;k<16;k++){
   const a=k*2*Math.PI/16,front=Math.max(0,-Math.cos(a)),back=Math.max(0,Math.cos(a));
   const lower=id==="mira"?1.72+.59*back-.68*front:id==="bram"?1.51+.29*back-.52*front:1.58+.43*back-.62*front;
   const t=.02+(lower-.02)*j/5,x=(hx+.15)*Math.sin(t)*Math.sin(a),y=cy+(hy+.22)*Math.cos(t),z=(hz+.18)*Math.sin(t)*Math.cos(a);
   row.push(vertex("head",[x,y,z],[x/(hx*hx),(y-cy)/(hy*hy),z/(hz*hz)],3));
  }
  cap.push(row);
 }
 for(let j=0;j<5;j++)for(let k=0;k<16;k++){const q=(k+1)%16;tri(cap[j][k],cap[j+1][k],cap[j+1][q]);tri(cap[j][k],cap[j+1][q],cap[j][q]);}
 if(id==="mira"){
  for(const sign of [-1,1])ell("head",sign*1.67,8.66,.78,.57,1.32,.91,3,10,6);
  for(const [x,y,z,rx,ry] of [[-.93,11.15,-1.18,.83,.63],[-.14,11.01,-1.58,.66,.53],[.52,11.32,-1.16,.62,.53]])ell("head",x,y,z,rx,ry,.46,3,10,5);
  ell("head",-1.02,11.5,-1.32,.5,.13,.12,10,10,4);ell("head",1.66,10.25,-1.02,.27,.17,.11,7,8,4);
 }else if(id==="bram"){
  for(let k=0;k<5;k++)ell("head",-1.36+k*.68,11.53-(k%2)*.08,-.90,.48,.54,.76,3,9,5);
  for(const sign of [-1,1])ell("head",sign*1.91,9.55,.27,.32,.64,.55,3,9,5);
 }else if(id==="elin"){
  ell("head",0,11.5,1.62,.95,.92,.91,3,12,6);
  rings("head",[[11.15,.76,.58,0,1.51],[11.31,.86,.64,0,1.51],[11.45,.86,.64,0,1.51]],12,12);
  for(const sign of [-1,1])ell("head",sign*.9,11.30,-1.2,.82,.51,.54,3,10,5);
  ell("head",-.91,11.67,-1.14,.45,.11,.12,10,10,4);
 }else if(id==="rowan"){
  for(const [x,y,z,rx] of [[-1.28,11.48,-.65,.64],[-.53,11.83,-.83,.82],[.34,11.57,-1.13,.80],[1.17,11.28,-.85,.61]])ell("head",x,y,z,rx,.58,.71,3,10,5);
  ell("head",-.52,11.98,-1.18,.43,.14,.12,10,10,4);
 }else{
  ell("head",0,9.20,1.72,.91,1.65,.81,3,11,7);ell("head",0,8.03,1.97,.63,1.20,.62,3,10,6);
  rings("head",[[10.12,.68,.62,0,1.75],[10.29,.72,.65,0,1.75]],12,10);
  for(let k=0;k<4;k++)ell("head",-1.15+k*.72,11.22+(k%2)*.17,-1.35,.56,.52,.47,3,10,5);
  ell("head",-1.08,11.40,-1.48,.41,.12,.12,10,10,4);
 }
 // Raised occupational accessories, attached to the original torso/head bones.
 // Preserve the silhouette limits, palette slots and animation frame ranges.
 if(id==="mira"){
  // Two apron pocket seams and rounded buttons.
  for(const sign of [-1,1]){
   rect("torso",sign*.44-.28,1.99,sign*.44+.28,2.07,-1.65,.18,4);
   ell("torso",sign*.44,1.78,-1.64,.075,.075,.055,7,8,4);
  }
 }else if(id==="bram"){
  // Reinforced apron rivets.
  for(const sign of [-1,1])for(const y of [1.45,2.02,3.1])
   ell("torso",sign*.70,y,-1.61,.10,.10,.07,7,8,4);
 }else if(id==="elin"){
  // Raised medical badge cross, on the existing coat pocket.
  rect("torso",.855,3.08,.955,3.36,-1.66,.14,12);
  rect("torso",.77,3.17,1.04,3.27,-1.67,.15,12);
 }else if(id==="rowan"){
  // Vest pocket edging and a small brass clasp.
  rect("torso",.68,3.25,1.27,3.36,-1.65,.17,4);
  ell("torso",.97,3.06,-1.66,.10,.10,.065,7,8,4);
 }else{
  // Carpenter's overall stitching and tool-loop rivets.
  rect("torso",-.68,3.25,.68,3.36,-1.68,.16,9);
  for(const sign of [-1,1])ell("torso",sign*.56,2.64,-1.66,.105,.105,.065,7,8,4);
 }
 // Work-only accessories share the right forearm's vertex weights.
 if(work){
  const bone="forearm_r",x=shoulder;
  function solidBox(x1,y1,z1,x2,y2,z2,col){
   const p=[[x1,y1,z1],[x2,y1,z1],[x2,y2,z1],[x1,y2,z1],[x1,y1,z2],[x2,y1,z2],[x2,y2,z2],[x1,y2,z2]];
   for(const [q,n] of [[[0,3,2,1],[0,0,-1]],[[4,5,6,7],[0,0,1]],[[0,4,7,3],[-1,0,0]],[[1,2,6,5],[1,0,0]],[[0,1,5,4],[0,-1,0]],[[3,7,6,2],[0,1,0]]]){
    const v=q.map(i=>vertex(bone,p[i],n,col));
    tri(v[0],v[1],v[2]);tri(v[0],v[2],v[3]);
   }
  }
  if(work==="meal"){
   // Small rounded bread roll held in the right hand.
   ell(bone,x,1.07,-.66,.31,.28,.42,4,12,6);
   ell(bone,x,1.27,-.66,.24,.13,.31,7,10,4);
  }else if(id==="bram"){
   // Grip crosses the hand; steel head is perpendicular to the shaft.
   solidBox(x-.13,.94,-2.2,x+.13,1.22,.16,4);
   solidBox(x-.64,.72,-2.52,x+.64,1.43,-1.92,7);
   solidBox(x-.70,.65,-2.58,x-.47,1.50,-1.86,5);
   solidBox(x+.47,.65,-2.58,x+.70,1.50,-1.86,5);
  }else if(id==="ada"){
   // Wooden handle and broad steel hand-saw blade.
   solidBox(x-.17,.83,-.75,x+.17,1.37,.12,4);
   solidBox(x-.075,.76,-2.95,x+.075,1.42,-.66,7);
   for(let k=0;k<9;k++){
    const z=-.88-k*.225;
    const p=[[x-.08,.76,z],[x-.08,.57,z-.09],[x-.08,.76,z-.18],[x+.08,.76,z],[x+.08,.57,z-.09],[x+.08,.76,z-.18]];
    for(const [q,n] of [[[0,1,2],[-1,0,0]],[[3,5,4],[1,0,0]],[[0,3,4,1],[0,-1,1]],[[1,4,5,2],[0,-1,-1]]]){
     const v=q.map(i=>vertex(bone,p[i],n,5));
     tri(v[0],v[1],v[2]);if(v.length===4)tri(v[0],v[2],v[3]);
    }
   }
  }else if(id==="mira"){
   // Small stock ledger: leather covers, pages and a binding.
   solidBox(x-.53,.83,-1.18,x+.53,1.02,-.08,4);
   solidBox(x-.47,1.02,-1.12,x+.47,1.22,-.13,6);
   solidBox(x-.53,1.22,-1.18,x+.53,1.29,-.08,12);
   solidBox(x-.55,.83,-1.18,x-.44,1.29,-.08,4);
   solidBox(x-.28,1.29,-.86,x+.28,1.32,-.48,7);
  }else if(id==="elin"){
   // Opaque medicine vial with a rounded body, neck and cork.
   rings(bone,[[.61,.19,.19,x,-.69],[.72,.29,.29,x,-.69],[1.21,.29,.29,x,-.69],[1.37,.14,.14,x,-.69],[1.51,.14,.14,x,-.69]],12,12);
   rings(bone,[[.92,.297,.297,x,-.69],[1.13,.297,.297,x,-.69]],6,12);
   rings(bone,[[1.49,.15,.15,x,-.69],[1.65,.15,.15,x,-.69]],4,10);
  }else if(id==="rowan"){
   // Folded cleaning cloth extending below the right hand.
   solidBox(x-.40,.69,-.81,x+.40,1.16,.02,6);
   solidBox(x-.43,.39,-.85,x+.43,.72,-.39,6);
   solidBox(x-.44,.40,-.86,x+.44,.48,-.38,12);
   solidBox(x-.42,.65,-.88,x+.42,.72,-.81,12);
  }else throw Error("Unknown work accessory: "+id);
 }
 const out=["# Original Life Craft rounded villager "+id,"o "+id];
 for(let k=0;k<16;k++)out.push("vt "+((k+.5)/16)+" 0.5");
 let last;
 for(let k=0;k<verts.length;k++){if(last!==groups[k]){out.push("g "+groups[k]);last=groups[k];}out.push("v "+verts[k].join(" "));}
 for(const n of normals)out.push("vn "+n.join(" "));
 for(const face of faces)out.push("f "+face.map(k=>(k+1)+"/"+(colors[k]+1)+"/"+(k+1)).join(" "));
 const bounds=[0,1,2].map(k=>[Math.min(...verts.map(v=>v[k])),Math.max(...verts.map(v=>v[k]))]);
 if(bounds[0][0]<-4.1||bounds[0][1]>4.1||bounds[1][0]<-5.001||bounds[1][1]>12.7||bounds[2][0]<-3.5||bounds[2][1]>3.5)throw Error(id+" bounds "+JSON.stringify(bounds));
 return {obj:out.join("\n")+"\n",bounds,verts:verts.length,faces:faces.length,shoulder,hip,hz};
}
function buildVillager(id,source){
 const bytes=(...a)=>Uint8Array.from(a),ascii=s=>Uint8Array.from([...s].map(x=>x.charCodeAt(0))),concat=(...xs)=>{const a=new Uint8Array(xs.reduce((n,x)=>n+x.length,0));let o=0;for(const x of xs){a.set(x,o);o+=x.length}return a};
 const i=(...v)=>{const a=new Uint8Array(v.length*4),d=new DataView(a.buffer);v.forEach((x,k)=>d.setInt32(k*4,x,true));return a};
 const f=(...v)=>{const a=new Uint8Array(v.length*4),d=new DataView(a.buffer);v.forEach((x,k)=>d.setFloat32(k*4,x,true));return a};
 const cstr=s=>concat(ascii(s),bytes(0)),chunk=(tag,...v)=>{const b=concat(...v);return concat(ascii(tag),i(b.length),b)};
 const positions=[],uvs=[],normals=[],owners=[],triangles=[],assigned=[];
 let group="torso";
 for(const line of source.split(/\r?\n/)){
  const [tag,...v]=line.trim().split(/\s+/);
  if(tag==="g")group=v[0];
  if(tag==="v"){positions.push(v.map(Number));owners.push(group);}
  if(tag==="vt")uvs.push(v.map(Number));
  if(tag==="vn")normals.push(v.map(Number));
  if(tag==="f")triangles.push(v.map(s=>s.split("/").map(Number)));
 }
 if(positions.length!==normals.length||uvs.length!==16)throw Error("Unexpected mesh");
 const p=sculpt(id);
 const bones={torso:{pivot:[0,.35,0],verts:[]},head:{pivot:[0,6.8,0],verts:[]}};
 for(const [side,sign] of [["l",-1],["r",1]]){
  bones["arm_"+side]={pivot:[sign*p.shoulder,5.95,0],verts:[]};
  bones["forearm_"+side]={pivot:[0,-2.4,0],parent:"arm_"+side,verts:[]};
  bones["leg_"+side]={pivot:[sign*p.hip*.53,.55,0],verts:[]};
  bones["shin_"+side]={pivot:[0,-2.65,0],parent:"leg_"+side,verts:[]};
 }
 // Face pivots are relative to the existing head joint (y=6.8).
 bones.eye_l={pivot:[-.79,9.62-6.8,-p.hz*.93],parent:"head",verts:[]};
 bones.eye_r={pivot:[.79,9.62-6.8,-p.hz*.93],parent:"head",verts:[]};
 bones.mouth={pivot:[0,8.30-6.8,-p.hz*.936],parent:"head",verts:[]};
 const vs=[],ts=[];
 for(const tri of triangles){
  if(tri.length!==3)throw Error("Invalid triangle");
  for(const [v,u,n] of tri){
   if(!positions[v-1]||!uvs[u-1]||n!==v)throw Error("Invalid index");
   if(assigned[v-1]!==undefined&&assigned[v-1]!==u)throw Error("Palette conflict");
   assigned[v-1]=u;
  }
  ts.push(i(...tri.map(t=>t[0]-1)));
 }
 for(let k=0;k<positions.length;k++){
  const bone=bones[owners[k]],uv=uvs[(assigned[k]||1)-1];
  if(!bone)throw Error("Invalid bone");
  bone.verts.push(k);
  vs.push(f(...positions[k],...normals[k],...uv));
 }
 const ranges={idle:[1,20],walk:[21,40],work:[41,60],talk:[61,80],sit:[81,100],sleep:[101,120],eat:[121,140]};
 const strengths={mira:0.85,bram:1.12,elin:0.8,rowan:0.92,ada:1.0};
 function angles(name,mode,t){
  const w=Math.sin(t*2*Math.PI),c=Math.cos(t*2*Math.PI),strength=strengths[id];
  let x=0,y=0,z=0;
  if(mode==="idle"){
   // Gentle breathing and individual resting posture, without foot motion.
   const breath=(1-c)/2;
   const pose={mira:[.08,.05,.045],bram:[.035,.09,.025],elin:[.06,.035,.035],rowan:[.09,.07,.055],ada:[.055,.06,.04]}[id];
   const side=name.endsWith("_r")?1:-1;
   if(name==="torso"){x=.012*breath;z=pose[2]*.30*w;}
   if(name==="head"){x=.014*breath;y=pose[2]*w;z=-pose[2]*.24*w;}
   if(name.startsWith("arm_")){x=pose[0]+.025*breath;z=side*pose[1];}
   if(name.startsWith("forearm_"))x=.07+.035*breath;
  }
  if(mode==="walk"){
   // Opposite arm/leg phases; bend the knee during forward swing,
   // not at the stationary extreme of the stride.
   const side=name.endsWith("_r")?1:-1;
   const swing=side*w;
   const lift=Math.max(0,side*c);
   const armSwing=-swing;
   if(name.startsWith("leg_"))x=.46*strength*swing;
   if(name.startsWith("shin_"))x=-.60*lift*lift;
   if(name.startsWith("arm_")){x=.32*strength*armSwing;z=side*(.035+.015*c*c);}
   if(name.startsWith("forearm_"))x=.13+.18*Math.max(0,armSwing);
   if(name==="head"){y=.025*w;x=.025*(1-Math.cos(4*Math.PI*t));z=.018*w;}
   if(name==="torso"){y=.035*w;z=-.025*w;}
  }
  if(mode==="work"){
   // Individual task loops: joint rotations only, no root motion.
   const pulse=(1-c)/2,second=Math.sin(4*Math.PI*t);
   const strike=pulse*pulse;
   if(id==="bram"){
    // Lift, hammer and return. Left hand steadies the work.
    if(name==="arm_r"){x=1.52-1.28*strike;z=-.10;}
    if(name==="forearm_r")x=.38+.52*(1-strike);
    if(name==="arm_l"){x=.42;z=.12;}
    if(name==="forearm_l")x=.62;
    if(name==="head")x=.12+.12*strike;
    if(name==="torso"){x=.05*strike;y=.055*w;}
   }else if(id==="ada"){
    // Repeated sawing movement, with the other arm bracing.
    if(name==="arm_r"){x=.64+.30*w;y=.13;z=-.12;}
    if(name==="forearm_r")x=.65-.30*w;
    if(name==="arm_l"){x=.48;z=.13;}
    if(name==="forearm_l")x=.68+.06*c;
    if(name==="head"){x=.17;y=.035*w;}
    if(name==="torso"){x=.055+.025*c;y=.04*w;}
   }else if(id==="rowan"){
    // Wipe the counter with a broad lateral sweep.
    if(name==="arm_r"){x=.62+.09*c;y=.30*w;z=-.19+.13*w;}
    if(name==="forearm_r")x=.48+.14*c;
    if(name==="arm_l"){x=.24;z=.08;}
    if(name==="forearm_l")x=.35;
    if(name==="head"){x=.10;y=.11*w;}
    if(name==="torso")y=.045*w;
   }else if(id==="mira"){
    // Sort and inspect stock with alternating reaching hands.
    if(name==="arm_r"){x=.37+.28*pulse;z=-.13;}
    if(name==="arm_l"){x=.37+.28*(1-pulse);z=.13;}
    if(name==="forearm_r")x=.40+.35*(1-pulse);
    if(name==="forearm_l")x=.40+.35*pulse;
    if(name==="head"){x=.12+.06*second;y=.08*w;}
   }else{
    // Deliberate mixing/inspection gesture at the clinic workstation.
    if(name==="arm_r"){x=.44+.10*c;y=.12*w;z=-.10;}
    if(name==="forearm_r")x=.73+.13*w;
    if(name==="arm_l"){x=.45;z=.10;}
    if(name==="forearm_l")x=.60;
    if(name==="head"){x=.17+.04*c;y=.04*w;}
   }
  }
  if(mode==="talk"){
   // Smooth raised-hand gestures with a return to the resting pose.
   const gesture=(1-c)/2, nod=(1-Math.cos(4*Math.PI*t))/2;
   const style={
    mira:{right:.42,left:.18,spread:.17,nod:.085,turn:.065},
    bram:{right:.29,left:.035,spread:.10,nod:.12,turn:.025},
    elin:{right:.22,left:.16,spread:.075,nod:.075,turn:.035},
    rowan:{right:.50,left:.32,spread:.23,nod:.065,turn:.085},
    ada:{right:.36,left:.09,spread:.13,nod:.095,turn:.05}
   }[id];
   const alternate=(1-Math.cos(2*Math.PI*t+Math.PI))/2;
   if(name==="arm_r"){x=.10+style.right*gesture;z=-.045-style.spread*gesture;y=.09*w;}
   if(name==="arm_l"){x=.08+style.left*alternate;z=.045+style.spread*.55*alternate;}
   if(name==="forearm_r")x=.18+.55*gesture;
   if(name==="forearm_l")x=.12+.36*style.left*alternate;
   if(name==="head"){x=style.nod*nod;y=style.turn*w;z=.025*w;}
   if(name==="torso"){x=.018*gesture;y=.035*w;}
  }
  if(mode==="sit"){
   // Thighs forward, shins vertical and hands relaxed near the lap.
   if(name.startsWith("leg_"))x=Math.PI/2;
   if(name.startsWith("shin_"))x=-Math.PI/2;
   if(name.startsWith("arm_")){x=.30+.02*w;z=name.endsWith("_r")?-.08:.08;}
   if(name.startsWith("forearm_"))x=.45;
   if(name==="head"){y=.035*w;x=.02*(1-c);}
  }
  if(mode==="sleep"){
   // Reclined body is rotated as a whole by the entity. Keep limbs
   // comfortably bent to reduce the length of the sleeping silhouette.
   if(name.startsWith("leg_"))x=1.12;
   if(name.startsWith("shin_"))x=-1.9;
   if(name.startsWith("arm_")){x=.17+.018*w;z=name.endsWith("_r")?-.08:.08;}
   if(name.startsWith("forearm_"))x=.45;
   if(name==="head")x=.012*w;
  }
  if(mode==="eat"){
   const bite=Math.pow((1-c)/2,1.4);
   if(name.startsWith("leg_"))x=Math.PI/2;
   if(name.startsWith("shin_"))x=-Math.PI/2;
   if(name==="arm_r"){x=.36+.78*bite;z=-.12-.34*bite;}
   if(name==="forearm_r")x=.45+.85*bite;
   if(name==="arm_l"){x=.24;z=.08;}
   if(name==="forearm_l")x=.50;
   if(name==="head"){x=.07+.12*bite;y=.035*w;}
  }
  return [x,y,z];
 }
 function quaternion([x,y,z]){
  const cx=Math.cos(x/2),sx=Math.sin(x/2),cy=Math.cos(y/2),sy=Math.sin(y/2),cz=Math.cos(z/2),sz=Math.sin(z/2);
  return [cx*cy*cz+sx*sy*sz,sx*cy*cz-cx*sy*sz,cx*sy*cz+sx*cy*sz,cx*cy*sz-sx*sy*cz];
 }
 // Positive scales avoid singular transforms. A blink compresses the
 // entire eye, including pupil and highlight, rather than leaving them open.
 function faceScale(name,mode,t){
  if(name==="eye_l"||name==="eye_r"){
   const peak={mira:.63,bram:.78,elin:.53,rowan:.69,ada:.58}[id];
   const blink=mode==="idle"?Math.max(0,1-Math.abs(t-peak)/.105):0;
   return [1,mode==="sleep"?.09:1-.91*blink,1];
  }
  if(name==="mouth"){
   const amplitude={mira:2.4,bram:1.7,elin:1.8,rowan:2.8,ada:2.1}[id];
   const open=mode==="talk"?Math.pow(Math.sin(2*Math.PI*t),2):mode==="eat"?.40*Math.pow(Math.sin(Math.PI*t),4):0;
   return [1-.08*open,1+amplitude*open,1];
  }
  return null;
 }
 const transform=(name,pos)=>concat(cstr(name),f(...pos,1,1,1,1,0,0,0));
 function boneNode(name){
  const b=bones[name],keys=[];
  for(const [mode,[start,end]] of Object.entries(ranges)){
   // Sample every authored frame for all four actions.
   const frames=Array.from({length:end-start+1},(_,i)=>start+i);
   for(const frame of frames){
    const t=(frame-start)/(end-start),scale=faceScale(name,mode,t);
    const q=scale||quaternion(angles(name,mode,t));
    if(q.some(v=>!Number.isFinite(v))|| (scale&&scale.some(v=>v<=0)))throw Error("Invalid facial key");
    keys.push(concat(i(frame),f(...q)));
   }
  }
  return chunk("NODE",transform(name,b.pivot),chunk("BONE",...b.verts.map(v=>concat(i(v),f(1)))),chunk("KEYS",i(faceScale(name,"idle",0)?2:4),...keys),...Object.keys(bones).filter(k=>bones[k].parent===name).map(boneNode));
 }
 // Validate loop closure and finite unit quaternions before exporting.
 for(const mode of Object.keys(ranges))for(const name of Object.keys(bones)){
  const start=quaternion(angles(name,mode,0)),end=quaternion(angles(name,mode,1));
  if(start.some((v,i)=>Math.abs(v-end[i])>1e-8))throw Error("Non-looping "+mode+": "+name);
  for(let k=0;k<20;k++){
   const q=quaternion(angles(name,mode,k/19));
   if(q.some(v=>!Number.isFinite(v))||Math.abs(Math.hypot(...q)-1)>1e-8)throw Error("Invalid "+mode+" pose");
  }
 }
 // Face loops must return to the neutral scale on both boundary frames.
 for(const name of ["eye_l","eye_r","mouth"])for(const mode of Object.keys(ranges)){
  if([0,1].some(t=>faceScale(name,mode,t).some((v,i)=>Math.abs(v-(mode==="sleep"&&name!=="mouth"&&i===1?.09:1))>1e-8)))throw Error("Facial loop boundary");
 }
 const children=Object.keys(bones).filter(k=>!bones[k].parent).map(boneNode);
 if(Object.values(bones).some(b=>!b.verts.length))throw Error("Unweighted bone");
 const model=chunk("BB3D",i(1),chunk("TEXS",cstr("blank.png"),i(1,2),f(0,0,1,1,0)),chunk("BRUS",i(1),cstr("palette"),f(1,1,1,1,0),i(1,0,0)),chunk("NODE",transform("root",[0,0,0]),chunk("MESH",i(0),chunk("VRTS",i(1,1,2),...vs),chunk("TRIS",i(0),...ts)),chunk("ANIM",i(0,140),f(30)),...children));
 return {model,vertices:vs.length,bones:Object.keys(bones).length};
}

for(const id of ["mira","bram","elin","rowan","ada"]){
 const s=sculpt(id),a=buildVillager(id,s.obj),base="mods/lifecraft_npcs/models/lc_"+id;
 const assets=[[base+".obj",s.obj],[base+".b3d",a.model]];
 {
  const work=sculpt(id,true),animated=buildVillager(id,work.obj);
  if(animated.bones!==a.bones||animated.vertices<=a.vertices)throw Error("Invalid work accessory");
  assets.push([base+"_work.b3d",animated.model]);
  console.log(id+": work mesh "+animated.vertices+" vertices");
 }
 if(["mira","bram","rowan"].includes(id)){
  const meal=sculpt(id,"meal"),animated=buildVillager(id,meal.obj);
  if(animated.bones!==a.bones||animated.vertices<=a.vertices)throw Error("Invalid meal mesh");
  assets.push([base+"_meal.b3d",animated.model]);
 }
 for(const [path,data] of assets){
  if(process.argv.includes("--check")){if(!Buffer.from(data).equals(readFileSync(path)))throw Error("Asset differs: "+path);}
  else writeFileSync(path,data);
 }
 console.log(id+": "+a.vertices+" vertices, "+a.bones+" bones, 140 frames");
}
