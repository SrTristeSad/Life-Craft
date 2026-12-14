// Original Life Craft model generator. Run: node tools/generate_player.mjs [--check]
import {writeFileSync,readFileSync,mkdirSync} from "node:fs";
// The player camera looks along positive Z. Bake the 180 degree facing
// correction into the geometry, joint pivots and animation rotations.
const faceForward=([x,y,z])=>[-x,y,-z];
function sculptPlayer(style,outfit){
 if(!Number.isInteger(style)||style<1||style>4||!Number.isInteger(outfit)||outfit<1||outfit>2)throw Error("Invalid appearance");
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

 // Coordinates match the original player's feet, hip, shoulders and camera.
 rings("torso",[[7.05,1.68,1.19],[7.55,1.92,1.37],[9.3,1.85,1.34],[11.3,2.18,1.42],[12.4,2.22,1.20],[13,.83,.74]],1,12);
 rings("torso",[[7.13,1.92,1.38],[7.48,2.0,1.42],[7.72,1.95,1.39]],4,12);
 rings("torso",[[12.9,.72,.66],[13.18,.70,.66],[13.55,.64,.60]],0);
 if(outfit===1){
  patch("torso",[[-1.32,7.65],[-1.30,10.2],[-.91,11.2],[.91,11.2],[1.30,10.2],[1.32,7.65]],-1.48,.33,2);
  for(const sign of [-1,1]){
   const x=sign*1.04;
   rect("torso",x-.19,10.8,x+.19,12.52,-1.48,.60,4);
   ell("torso",x,10.86,-1.60,.16,.16,.08,7,8,4);
  }
  rect("torso",-.77,9.0,.77,9.94,-1.57,.13,12);
  ell("torso",0,7.39,-1.47,.27,.23,.11,7,8,4);
 }else{
  patch("torso",[[-1.65,7.62],[-1.98,11.17],[-.70,12.60],[-.16,11.18],[-.16,7.62]],-1.49,.40,11);
  patch("torso",[[.16,7.62],[.16,11.18],[.70,12.60],[1.98,11.17],[1.65,7.62]],-1.49,.40,11);
  for(let k=0;k<3;k++)ell("torso",0,10.6-k*.83,-1.48,.13,.13,.07,7,8,4);
  rect("torso",.82,9.04,1.49,9.75,-1.58,.14,12);
  patch("torso",[[-.55,12.08],[0,11.85],[.55,12.08],[.48,12.51],[0,12.38],[-.48,12.51]],-1.43,.35,12);
 }
 for(const [side,sign] of [["l",-1],["r",1]]){
  const x=sign*1.1,a=sign*2.6;
  rings("leg_"+side,[[4.02,.76,.88,x,0],[4.55,.85,.98,x,0],[6.65,1.0,1.10,x,0],[7.46,.91,1.0,x,0]],2);
  rings("shin_"+side,[[1.50,.76,.78,x,0],[2.05,.80,.86,x,0],[3.94,.86,.91,x,0],[4.35,.77,.80,x,0]],2);
  rings("shin_"+side,[[0,.86,1.28,x,-.20],[.16,.98,1.38,x,-.25],[.40,.98,1.33,x,-.25]],13);
  rings("shin_"+side,[[.35,.97,1.34,x,-.24],[.86,.93,1.22,x,-.20],[1.45,.84,.88,x,0],[1.72,.85,.90,x,0]],4);
  rings("arm_"+side,[[9.83,.62,.70,a,0],[10.40,.68,.77,a,0],[11.88,.73,.85,a,0],[12.57,.59,.72,a,0],[12.83,.23,.30,a,0]],1);
  rings("forearm_"+side,[[7.86,.50,.48,a,0],[8.65,.60,.62,a,0],[9.95,.64,.69,a,0],[10.25,.60,.65,a,0]],outfit===2?11:0);
  rings("forearm_"+side,[[7.79,.57,.52,a,0],[8.16,.61,.57,a,0]],outfit===2?12:9);
  ell("forearm_"+side,a,7.50,-.03,.55,.60,.54,0,10,5);
  ell("forearm_"+side,a-sign*.32,7.71,-.39,.23,.33,.27,0,8,4);
 }
 const cy=15.18,hx=2.04,hy=2.27,hz=1.73;
 ell("head",0,cy,0,hx,hy,hz,0,14,8);
 for(const sign of [-1,1]){
  const x=sign*.78;
  ell("head",sign*1.9,15.05,.03,.38,.49,.38,0,9,5);
  ell("head",sign*2.0,15.05,-.26,.15,.25,.10,8,8,4);
  ell("head",x,15.48,-1.54,.36,.41,.20,6,10,6);
  ell("head",x+.015,15.48,-1.73,.19,.275,.10,14,10,5);
  ell("head",x+.015,15.47,-1.80,.115,.185,.075,5,9,5);
  ell("head",x-.045,15.59,-1.86,.055,.072,.044,15,8,4);
  ell("head",x,16.01,-1.49,.30,.084,.12,3,10,4);
  ell("head",sign*1.19,14.90,-1.38,.27,.15,.063,8,10,4);
 }
 ell("head",0,15.01,-1.67,.23,.32,.30,0,10,6);
 ell("head",0,14.30,-1.57,.35,.072,.095,5,12,4);
 for(const sign of [-1,1])ell("head",sign*.31,14.35,-1.53,.075,.075,.081,5,8,4);
 // Curved scalp with a distinct silhouette for each of four hairstyles.
 const grid=[];
 for(let j=0;j<=5;j++){
  const row=[];
  for(let k=0;k<16;k++){
   const a=k*2*Math.PI/16,front=Math.max(0,-Math.cos(a)),back=Math.max(0,Math.cos(a));
   const lower=style===3?1.77+.55*back-.70*front:style===1?1.48+.30*back-.50*front:1.58+.43*back-.60*front;
   const t=.02+(lower-.02)*j/5,x=(hx+.15)*Math.sin(t)*Math.sin(a),y=cy+(hy+.22)*Math.cos(t),z=(hz+.18)*Math.sin(t)*Math.cos(a);
   row.push(vertex("head",[x,y,z],[x/(hx*hx),(y-cy)/(hy*hy),z/(hz*hz)],3));
  }
  grid.push(row);
 }
 for(let j=0;j<5;j++)for(let k=0;k<16;k++){const q=(k+1)%16;tri(grid[j][k],grid[j+1][k],grid[j+1][q]);tri(grid[j][k],grid[j+1][q],grid[j][q]);}
 if(style===1){
  for(let k=0;k<5;k++)ell("head",-1.32+k*.66,17.02-(k%2)*.08,-.92,.48,.52,.73,3,9,5);
  for(const sign of [-1,1])ell("head",sign*1.89,15.53,.20,.31,.61,.54,3,9,5);
 }else if(style===2){
  for(const [x,y,z,rx] of [[-1.22,16.96,-.67,.62],[-.51,17.21,-.83,.79],[.33,17.02,-1.12,.79],[1.12,16.78,-.85,.59]])ell("head",x,y,z,rx,.48,.69,3,10,5);
  ell("head",-.51,17.36,-1.14,.41,.12,.12,10,10,4);
 }else if(style===3){
  for(const sign of [-1,1])ell("head",sign*1.68,14.62,.73,.57,1.38,.88,3,10,6);
  for(const [x,y,z,rx,ry] of [[-.92,16.82,-1.17,.81,.61],[-.15,16.69,-1.55,.65,.51],[.51,16.98,-1.16,.61,.52]])ell("head",x,y,z,rx,ry,.46,3,10,5);
  ell("head",-1.00,17.13,-1.3,.48,.12,.12,10,10,4);
  ell("head",1.65,15.94,-1.01,.25,.16,.10,7,8,4);
 }else{
  ell("head",0,15.08,1.70,.88,1.52,.79,3,11,7);
  ell("head",0,13.90,1.94,.62,1.16,.61,3,10,6);
  rings("head",[[16.04,.67,.61,0,1.72],[16.21,.71,.64,0,1.72]],12);
  for(let k=0;k<4;k++)ell("head",-1.14+k*.71,16.85+(k%2)*.15,-1.33,.55,.50,.46,3,10,5);
  ell("head",-1.06,17.04,-1.44,.40,.12,.12,10,10,4);
 }
 for(let k=0;k<verts.length;k++){
  verts[k]=faceForward(verts[k]);normals[k]=faceForward(normals[k]);
 }
 const bounds=[0,1,2].map(k=>[Math.min(...verts.map(v=>v[k])),Math.max(...verts.map(v=>v[k]))]);
 if(bounds[0][0]<-3.65||bounds[0][1]>3.65||bounds[1][0]!==0||bounds[1][1]>17.8||bounds[2][0]<-3||bounds[2][1]>3)throw Error("Player bounds "+JSON.stringify(bounds));
 const obj=["# Original Life Craft player: hair "+style+", outfit "+outfit,"o player"];
 for(let k=0;k<16;k++)obj.push("vt "+((k+.5)/16)+" 0.5");
 for(const v of verts)obj.push("v "+v.join(" "));
 for(const n of normals)obj.push("vn "+n.join(" "));
 for(const q of faces)obj.push("f "+q.map(k=>(k+1)+"/"+(colors[k]+1)+"/"+(k+1)).join(" "));
 return {verts,normals,faces,groups,colors,bounds,obj:obj.join("\n")+"\n"};
}

function buildRig(style=1,outfit=1){
 const bytes=(...a)=>Uint8Array.from(a),ascii=s=>Uint8Array.from([...s].map(x=>x.charCodeAt(0))),concat=(...xs)=>{const a=new Uint8Array(xs.reduce((n,x)=>n+x.length,0));let o=0;for(const x of xs){a.set(x,o);o+=x.length}return a};
 const i=(...v)=>{const a=new Uint8Array(v.length*4),d=new DataView(a.buffer);v.forEach((x,k)=>d.setInt32(k*4,x,true));return a};
 const f=(...v)=>{const a=new Uint8Array(v.length*4),d=new DataView(a.buffer);v.forEach((x,k)=>d.setFloat32(k*4,x,true));return a};
 const cstr=s=>concat(ascii(s),bytes(0)),chunk=(tag,...v)=>{const b=concat(...v);return concat(ascii(tag),i(b.length),b)};
 const bones={torso:{pivot:[0,8,0],verts:[]},head:{pivot:[0,13,0],verts:[]},arm_l:{pivot:[-2.6,12.5,0],verts:[]},arm_r:{pivot:[2.6,12.5,0],verts:[]},
 forearm_l:{pivot:[0,-2.5,0],parent:"arm_l",verts:[]},forearm_r:{pivot:[0,-2.5,0],parent:"arm_r",verts:[]},
 leg_l:{pivot:[-1.1,7.4,0],verts:[]},leg_r:{pivot:[1.1,7.4,0],verts:[]},shin_l:{pivot:[0,-3.2,0],parent:"leg_l",verts:[]},shin_r:{pivot:[0,-3.2,0],parent:"leg_r",verts:[]}};
 const geometry=sculptPlayer(style,outfit),vs=[],ts=[];
 for(let k=0;k<geometry.verts.length;k++){
  const bone=bones[geometry.groups[k]];
  if(!bone)throw Error("Unknown bone "+geometry.groups[k]);
  bone.verts.push(k);
  vs.push(f(...geometry.verts[k],...geometry.normals[k],(geometry.colors[k]+.5)/16,.5));
 }
 for(const q of geometry.faces){
  if(q.some(k=>k<0||k>=vs.length))throw Error("Invalid vertex index");
  ts.push(i(...q));
 }
 const weights=Object.values(bones).flatMap(b=>b.verts);
 if(weights.length!==vs.length||new Set(weights).size!==vs.length||Object.values(bones).some(b=>!b.verts.length))throw Error("Invalid rig weights");
 const ranges={idle:[1,20],walk:[21,40],dig:[41,60],walk_dig:[61,80],ride:[81,100],sit:[101,120],carry:[121,140],walk_carry:[141,160]};
 function angles(name,mode,t){
  const wave=Math.sin(t*2*Math.PI),walking=mode==="walk"||mode==="walk_dig"||mode==="walk_carry",dig=mode==="dig"||mode==="walk_dig";
  if(mode==="sit"){
   if(name.startsWith("leg"))return [Math.PI/2,0];
   if(name.startsWith("shin"))return [-Math.PI/2,0];
   if(name.startsWith("arm"))return [.32,0];
   if(name.startsWith("forearm"))return [.36,0];
   if(name==="head")return [.035*wave,0];
   return [0,0];
  }
  if(mode==="ride"){
   if(name.startsWith("leg"))return [-1.05,0];
   if(name.startsWith("arm"))return [-.45,0];
   if(name.startsWith("forearm"))return [.28,0];
   return [0,0];
  }
  if(mode==="carry"||mode==="walk_carry"){
   if(name.startsWith("arm"))return [1.08+.025*wave,name==="arm_l"?.27:-.27];
   if(name.startsWith("forearm"))return [.30,0];
   if(name==="head")return [.035,0];
  }
  if(name==="arm_r"&&dig)return [-.85+.85*Math.cos(t*2*Math.PI),0];
  if(name==="arm_l"&&dig)return [-.2,0];
  if(name==="forearm_r"&&dig)return [.18+.22*(1+Math.cos(t*2*Math.PI))/2,0];
  if(walking){
   if(name==="arm_l"||name==="leg_r")return [.45*wave,0];
   if(name==="arm_r"||name==="leg_l")return [-.45*wave,0];
   if(name==="shin_l")return [-.42*Math.max(0,wave),0];
   if(name==="shin_r")return [-.42*Math.max(0,-wave),0];
   if(name.startsWith("forearm"))return [.06+.1*Math.max(0,name==="forearm_l"?wave:-wave),0];
  }
  if(mode==="idle"&&name==="head")return [.025*wave,0];
  return [0,0];
 }
 const transform=(name,pos)=>concat(cstr(name),f(...pos,1,1,1,1,0,0,0));
 function boneNode(name){
  const b=bones[name],keys=[];
  for(const [mode,[start,end]] of Object.entries(ranges))for(const frame of [start,start+5,start+10,start+15,end]){
   const [ax,az]=angles(name,mode,(frame-start)/(end-start)),cx=Math.cos(ax/2),sx=Math.sin(ax/2),cz=Math.cos(az/2),sz=Math.sin(az/2);
   keys.push(concat(i(frame),f(cx*cz,-sx*cz,-sx*sz,-cx*sz)));
  }
  return chunk("NODE",transform(name,faceForward(b.pivot)),chunk("BONE",...b.verts.map(v=>concat(i(v),f(1)))),chunk("KEYS",i(4),...keys),
    ...Object.keys(bones).filter(k=>bones[k].parent===name).map(boneNode));
 }
 const children=Object.keys(bones).filter(k=>!bones[k].parent).map(boneNode);
 const model=chunk("BB3D",i(1),chunk("TEXS",cstr("lc_player.png"),i(1,2),f(0,0,1,1,0)),
  chunk("BRUS",i(1),cstr("palette"),f(1,1,1,1,0),i(1,0,0)),
  chunk("NODE",transform("root",[0,0,0]),chunk("MESH",i(0),chunk("VRTS",i(1,1,2),...vs),chunk("TRIS",i(0),...ts)),chunk("ANIM",i(0,160),f(30)),...children));
 return {model,obj:geometry.obj,bounds:geometry.bounds,ranges,boneCount:Object.keys(bones).length,vertices:vs.length,faces:ts.length};
}
function buildAssets(style=1,outfit=1){
 const bytes=(...a)=>Uint8Array.from(a), ascii=s=>Uint8Array.from([...s].map(x=>x.charCodeAt(0))), concat=(...xs)=>{const a=new Uint8Array(xs.reduce((n,x)=>n+x.length,0));let o=0;for(const x of xs){a.set(x,o);o+=x.length}return a};
 const i=(...v)=>{const a=new Uint8Array(v.length*4),d=new DataView(a.buffer);v.forEach((x,k)=>d.setInt32(k*4,x,true));return a};
 const f=(...v)=>{const a=new Uint8Array(v.length*4),d=new DataView(a.buffer);v.forEach((x,k)=>d.setFloat32(k*4,x,true));return a};
 const cstr=s=>concat(ascii(s),bytes(0)), chunk=(tag,...v)=>{const b=concat(...v);return concat(ascii(tag),i(b.length),b)};
 const rig=buildRig(style,outfit);
 // Small real RGBA PNG palette, no third-party libraries. PNG uses big-endian lengths.
 const be=x=>{const a=new Uint8Array(4);new DataView(a.buffer).setUint32(0,x,false);return a};
 function crc(a){let c=0xffffffff;for(const x of a){c^=x;for(let k=0;k<8;k++)c=(c>>>1)^((c&1)?0xedb88320:0);}return (c^0xffffffff)>>>0;}
 function pngchunk(tag,data){const t=ascii(tag);return concat(be(data.length),t,data,be(crc(concat(t,data))));}
 const skin=[225,178,135],shirt=[79,132,92],pants=[70,87,118],hair=[92,63,43];
 const mix=(a,b,t)=>a.map((v,k)=>Math.floor(v*(1-t)+b[k]*t+.5));
 const colors=[skin,shirt,pants,hair,[111,77,48],[38,38,34],[239,227,198],[197,141,72],
  mix(skin,[206,112,107],.23),mix(shirt,[60,48,42],.25),mix(hair,[224,183,132],.23),
  mix(shirt,[60,48,42],.32),mix(pants,[229,213,174],.28),[55,48,42],[104,120,87],[255,251,238]];
 const pixels=[];
 for(let y=0;y<8;y++){pixels.push(0);for(let x=0;x<128;x++)pixels.push(...colors[Math.floor(x/8)],255);}
 const raw=Uint8Array.from(pixels),len=raw.length;
 let s1=1,s2=0;for(const b of raw){s1=(s1+b)%65521;s2=(s2+s1)%65521;}
 const deflate=concat(bytes(0x78,0x01,1,len&255,len>>>8,(~len)&255,((~len)>>>8)&255),raw,be((s2<<16)|s1));
 const png=concat(bytes(137,80,78,71,13,10,26,10),pngchunk("IHDR",concat(be(128),be(8),bytes(8,6,0,0,0))),pngchunk("IDAT",deflate),pngchunk("IEND",bytes()));
 return {...rig,png};
}
for(let style=1;style<=4;style++)for(let outfit=1;outfit<=2;outfit++){
 const a=buildAssets(style,outfit);
 const name=style===1&&outfit===1?"lc_player":"lc_player_h"+style+"_o"+outfit;
 const files={["mods/lifecraft_life/models/"+name+".b3d"]:a.model};
 if(style===1&&outfit===1){
  files["mods/lifecraft_life/models/lc_player.obj"]=a.obj;
  files["mods/lifecraft_life/textures/lc_player.png"]=a.png;
 }
 for(const [path,data] of Object.entries(files)){
  if(process.argv.includes("--check")){if(!Buffer.from(data).equals(readFileSync(path)))throw Error("Generated asset differs: "+path);}
  else{mkdirSync(path.slice(0,path.lastIndexOf("/")),{recursive:true});writeFileSync(path,data);}
 }
 console.log(name+": "+a.vertices+" vertices, "+a.faces+" triangles, "+a.boneCount+" bones, "+Object.keys(a.ranges).length+" animation ranges");
}
