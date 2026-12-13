// Rebuild animated villagers from the original authored OBJ meshes.
import {readFileSync,writeFileSync} from "node:fs";
function buildVillager(id,source){
 const bytes=(...a)=>Uint8Array.from(a),ascii=s=>Uint8Array.from([...s].map(x=>x.charCodeAt(0))),concat=(...xs)=>{const a=new Uint8Array(xs.reduce((n,x)=>n+x.length,0));let o=0;for(const x of xs){a.set(x,o);o+=x.length}return a};
 const i=(...v)=>{const a=new Uint8Array(v.length*4),d=new DataView(a.buffer);v.forEach((x,k)=>d.setInt32(k*4,x,true));return a};
 const f=(...v)=>{const a=new Uint8Array(v.length*4),d=new DataView(a.buffer);v.forEach((x,k)=>d.setFloat32(k*4,x,true));return a};
 const cstr=s=>concat(ascii(s),bytes(0)),chunk=(tag,...v)=>{const b=concat(...v);return concat(ascii(tag),i(b.length),b)};
 const positions=[],uvs=[],triangles=[];
 for(const line of source.split(/\r?\n/)){
  const [tag,...v]=line.trim().split(/\s+/);
  if(tag==="v")positions.push(v.map(Number));
  if(tag==="vt")uvs.push(v.map(Number));
  if(tag==="f"){if(v.length!==3)throw Error("Expected triangle");triangles.push(v.map(s=>s.split("/").map(Number)));}
 }
 if(positions.length%8!==0||positions.length<120||uvs.length!==8)throw Error("Unexpected villager mesh");
 const width=Math.abs(positions[0][0]);
 const bones={torso:{pivot:[0,0,0],verts:[]},head:{pivot:[0,6.9,0],verts:[]},arm_l:{pivot:[-width-0.5,6.1,0],verts:[]},arm_r:{pivot:[width+0.5,6.1,0],verts:[]},leg_l:{pivot:[-1,0.2,0],verts:[]},leg_r:{pivot:[1,0.2,0],verts:[]}};
 const fixed=["torso","head","torso","arm_l","arm_r","arm_l","arm_r","leg_l","leg_r","leg_l","leg_r","head","head","head","head"];
 const vs=[],ts=[];
 for(const tri of triangles){
  const box=Math.floor((tri[0][0]-1)/8);
  if(tri.some(t=>Math.floor((t[0]-1)/8)!==box))throw Error("Face crosses box");
  const verts=tri.map(t=>positions[t[0]-1]);
  const low=Math.min(...positions.slice(box*8,box*8+8).map(v=>v[1]));
  const bone=fixed[box]??(low>=6?"head":"torso");
  const a=verts[0],b=verts[1],c=verts[2],u=b.map((v,k)=>v-a[k]),v=c.map((v,k)=>v-a[k]);
  const cross=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]];
  const len=Math.hypot(...cross);if(!len)throw Error("Degenerate triangle");
  const normal=cross.map(x=>x/len),start=vs.length;
  for(let k=0;k<3;k++){bones[bone].verts.push(vs.length);vs.push(f(...verts[k],...normal,...uvs[tri[k][1]-1]));}
  ts.push(i(start,start+1,start+2));
 }
 const ranges={idle:[1,20],walk:[21,40],work:[41,60],talk:[61,80]};
 const strengths={mira:0.85,bram:1.12,elin:0.8,rowan:0.92,ada:1.0};
 function angles(name,mode,t){
  const w=Math.sin(t*2*Math.PI),c=Math.cos(t*2*Math.PI),strength=strengths[id];
  let x=0,y=0,z=0;
  if(mode==="idle"){if(name==="head")y=0.035*w;if(name==="arm_l"||name==="arm_r")x=0.025*w;}
  if(mode==="walk"){
   if(name==="arm_l"||name==="leg_r")x=w*0.42*strength;
   if(name==="arm_r"||name==="leg_l")x=-w*0.42*strength;
   if(name==="head")y=0.035*w;
  }
  if(mode==="work"){
   if(name==="arm_r"){
    if(id==="bram")x=-0.85+0.85*c;
    else if(id==="ada"){x=-0.5+0.35*c;y=0.23*w;}
    else if(id==="rowan"){x=-0.6+0.23*c;z=0.24*w;}
    else if(id==="mira"){x=-0.38+0.24*c;z=-0.12;}
    else{x=-0.28+0.12*c;y=0.12*w;}
   }
   if(name==="arm_l")x=id==="bram"?-0.18:-0.27+0.1*w;
   if(name==="head")x=0.08+0.04*w;
  }
  if(mode==="talk"){
   if(name==="arm_r"){x=-0.25-0.25*(1+c)/2;z=-0.16*w;}
   if(name==="head"){x=0.08*w;y=0.04*c;}
  }
  return [x,y,z];
 }
 function quaternion([x,y,z]){
  const cx=Math.cos(x/2),sx=Math.sin(x/2),cy=Math.cos(y/2),sy=Math.sin(y/2),cz=Math.cos(z/2),sz=Math.sin(z/2);
  return [cx*cy*cz+sx*sy*sz,sx*cy*cz-cx*sy*sz,cx*sy*cz+sx*cy*sz,cx*cy*sz-sx*sy*cz];
 }
 const transform=(name,pos)=>concat(cstr(name),f(...pos,1,1,1,1,0,0,0));
 const children=Object.entries(bones).map(([name,b])=>{
  const keys=[];
  for(const [mode,[start,end]] of Object.entries(ranges)){
   for(const frame of [start,start+5,start+10,start+15,end]){
    keys.push(concat(i(frame),f(...quaternion(angles(name,mode,(frame-start)/(end-start))))));
   }
  }
  return chunk("NODE",transform(name,b.pivot),chunk("BONE",...b.verts.map(v=>concat(i(v),f(1)))),chunk("KEYS",i(4),...keys));
 });
 if(Object.values(bones).some(b=>!b.verts.length))throw Error("Unweighted bone");
 const model=chunk("BB3D",i(1),chunk("TEXS",cstr("blank.png"),i(1,2),f(0,0,1,1,0)),chunk("BRUS",i(1),cstr("palette"),f(1,1,1,1,0),i(1,0,0)),chunk("NODE",transform("root",[0,0,0]),chunk("MESH",i(0),chunk("VRTS",i(1,1,2),...vs),chunk("TRIS",i(0),...ts)),chunk("ANIM",i(0,80),f(30)),...children));
 return {model,vertices:vs.length,bones:Object.keys(bones).length};
}
for(const id of ["mira","bram","elin","rowan","ada"]){
 const base="mods/lifecraft_npcs/models/lc_"+id;
 const a=buildVillager(id,readFileSync(base+".obj","utf8"));
 if(process.argv.includes("--check")){if(!Buffer.from(a.model).equals(readFileSync(base+".b3d")))throw Error("Asset differs: "+id);}
 else writeFileSync(base+".b3d",a.model);
 console.log(id+": "+a.vertices+" vertices, "+a.bones+" bones, 80 frames");
}
