// Original low-poly wildlife models, 7 bones and 60 animation frames.
import {readFileSync,writeFileSync} from "node:fs";
function buildWildlife(id){
 const ascii=s=>Uint8Array.from([...s].map(x=>x.charCodeAt(0))),concat=(...xs)=>{const a=new Uint8Array(xs.reduce((n,x)=>n+x.length,0));let o=0;for(const x of xs){a.set(x,o);o+=x.length}return a};
 const ints=(...v)=>{const a=new Uint8Array(v.length*4),d=new DataView(a.buffer);v.forEach((x,k)=>d.setInt32(k*4,x,true));return a};
 const floats=(...v)=>{const a=new Uint8Array(v.length*4),d=new DataView(a.buffer);v.forEach((x,k)=>d.setFloat32(k*4,x,true));return a};
 const str=s=>concat(ascii(s),Uint8Array.of(0)),chunk=(tag,...xs)=>{const b=concat(...xs);return concat(ascii(tag),ints(b.length),b)};
 const bones={body:{pivot:[0,0,0],vertices:[]},head:{pivot:[0,0,0],vertices:[]},tail:{pivot:[0,0,0],vertices:[]}};
 const verts=[],tris=[];
 const triangles=[[0,3,2],[0,2,1],[4,5,6],[4,6,7],[0,4,7],[0,7,3],[1,2,6],[1,6,5],[0,1,5],[0,5,4],[3,7,6],[3,6,2]];
 function box(bone,x1,y1,z1,x2,y2,z2,c){
  const p=[[x1,y1,z1],[x2,y1,z1],[x2,y2,z1],[x1,y2,z1],[x1,y1,z2],[x2,y1,z2],[x2,y2,z2],[x1,y2,z2]];
  for(const face of triangles){
   const [a,b,d]=face.map(i=>p[i]);const u=b.map((v,i)=>v-a[i]),v=d.map((v,i)=>v-a[i]);const normal=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]],len=Math.hypot(...normal);
   const start=verts.length;
   for(const j of face){bones[bone].vertices.push(verts.length);verts.push(floats(...p[j],...normal.map(n=>n/len),(c+.5)/6,.5));}
   tris.push(ints(start,start+1,start+2));
  }
 }
 function leg(name,x,z,w,top,hoof){
  bones[name]={pivot:[x,top,z],vertices:[]};
  box(name,x-w,-5,z-w,x+w,top,z+w,0);
  box(name,x-w*1.12,-5,z-w*1.18,x+w*1.12,-4.4,z+w*1.18,hoof);
 }
 if(id==="rabbit"){
  box("body",-1.65,-3.9,-1.5,1.65,-.7,2,0);box("body",-1.4,-3.9,-2,1.4,-1.4,-1.3,1);
  bones.head.pivot=[0,-1.5,-1.7];box("head",-1.15,-2.2,-3.05,1.15,.25,-1.3,0);box("head",-.65,-2,-3.5,.65,-1.15,-3.02,1);
  for(const s of [-1,1]){const x=s*.65;box("head",x-.35,.1,-2.45,x+.35,3.1,-1.65,0);box("head",x-.22,.55,-2.49,x+.22,2.75,-2.40,2);box("head",s*1.04-.10,-.95,-2.85,s*1.04+.10,-.55,-2.50,3);}
  box("head",-.24,-1.50,-3.58,.24,-1.18,-3.46,2);
  bones.tail.pivot=[0,-1.9,1.8];box("tail",-.85,-2.3,1.75,.85,-.8,3,1);
  for(const s of [-1,1]){leg(s<0?"front_l":"front_r",s*.87,-1.2,.33,-3.1,1);leg(s<0?"hind_l":"hind_r",s*1.05,1.1,.55,-2.5,0);}
 }else if(id==="fox"){
  box("body",-1.85,-1.9,-3.2,1.85,2,3,0);box("body",-1.25,-2.15,-3.35,1.25,-.5,-1.2,1);
  bones.head.pivot=[0,.6,-2.6];box("head",-1.6,-.4,-5,1.6,2.4,-2.7,0);box("head",-.95,-.5,-6.1,.95,.55,-4.75,1);box("head",-.42,-.1,-6.45,.42,.42,-5.98,3);
  for(const s of [-1,1]){const x=s*1.1;box("head",x-.40,2,-4.3,x+.40,3.65,-3.5,0);box("head",x-.23,2.3,-4.36,x+.23,3.4,-4.25,2);box("head",s*1.5-.11,.95,-4.7,s*1.5+.11,1.34,-4.27,3);}
  bones.tail.pivot=[0,.1,2.6];box("tail",-1.1,-.7,2.6,1.1,1.5,6.6,0);box("tail",-.86,-.3,6.4,.86,1.35,8.1,1);
  for(const s of [-1,1]){leg(s<0?"front_l":"front_r",s*1.1,-2.25,.39,-1.15,3);leg(s<0?"hind_l":"hind_r",s*1.1,2.1,.45,-1.15,3);}
 }else if(id==="deer"){
  box("body",-2.5,2.2,-4.0,2.5,7.0,4.2,0);box("body",-1.8,2,-3.8,1.8,3.4,3.7,1);box("body",-1.35,5.5,-4.5,1.35,10.7,-2.5,0);
  bones.head.pivot=[0,10,-3.6];box("head",-1.55,9.6,-5.85,1.55,12.4,-3,0);box("head",-.95,9.45,-6.85,.95,10.8,-5.7,1);box("head",-.45,10,-7.05,.45,10.55,-6.7,3);
  for(const s of [-1,1]){const x=s*1.6;box("head",x-.4,11.5,-4.5,x+.4,13.2,-3.4,0);box("head",x-.24,11.8,-4.57,x+.24,12.9,-4.43,2);box("head",s*1.48-.12,11,-5.4,s*1.48+.12,11.48,-4.9,3);}
  bones.tail.pivot=[0,5.5,4];box("tail",-.85,4.6,3.95,.85,6.2,5.4,1);
  for(const s of [-1,1]){leg(s<0?"front_l":"front_r",s*1.55,-2.75,.49,3,3);leg(s<0?"hind_l":"hind_r",s*1.55,2.8,.56,3.25,3);}
 }else throw Error("Unknown species");
 const ranges={idle:[1,20],walk:[21,40],run:[41,60]};
 const transform=(name,pos)=>concat(str(name),floats(...pos,1,1,1,1,0,0,0));
 const children=Object.entries(bones).map(([name,b])=>{
  if(!b.vertices.length)throw Error("Empty bone");
  const keys=[];
  for(const [mode,[start,end]] of Object.entries(ranges))for(const frame of [start,start+5,start+10,start+15,end]){
   const w=Math.sin(2*Math.PI*(frame-start)/(end-start));
   let x=0,y=0;
   if(name==="head")y=.055*w;
   if(name==="tail")y=(mode==="idle"?.15:.25)*w;
   if(mode!=="idle"&&/front|hind/.test(name)){
    const sign=id==="rabbit"?(name.startsWith("front")?1:-1):(["front_l","hind_r"].includes(name)?1:-1);
    x=sign*w*(mode==="walk"?.26:.55);
   }
   const cx=Math.cos(x/2),sx=Math.sin(x/2),cy=Math.cos(y/2),sy=Math.sin(y/2);
   keys.push(concat(ints(frame),floats(cx*cy,sx*cy,cx*sy,sx*sy)));
  }
  return chunk("NODE",transform(name,b.pivot),chunk("BONE",...b.vertices.map(v=>concat(ints(v),floats(1)))),chunk("KEYS",ints(4),...keys));
 });
 return chunk("BB3D",ints(1),chunk("TEXS",str("blank.png"),ints(1,2),floats(0,0,1,1,0)),chunk("BRUS",ints(1),str("palette"),floats(1,1,1,1,0),ints(1,0,0)),chunk("NODE",transform("root",[0,0,0]),chunk("MESH",ints(0),chunk("VRTS",ints(1,1,2),...verts),chunk("TRIS",ints(0),...tris)),chunk("ANIM",ints(0,60),floats(30)),...children));
}
for(const id of ["rabbit","deer","fox"]){const path="mods/lifecraft_life/models/lc_"+id+".b3d";const model=Buffer.from(buildWildlife(id));if(process.argv.includes("--check")){if(!model.equals(readFileSync(path)))throw Error("Asset differs: "+id);}else writeFileSync(path,model);console.log(id+": "+model.length+" bytes");}
