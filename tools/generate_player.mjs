// Original Life Craft model generator. Run: node tools/generate_player.mjs [--check]
import {writeFileSync,readFileSync,mkdirSync} from "node:fs";
function buildRig(){
 const bytes=(...a)=>Uint8Array.from(a),ascii=s=>Uint8Array.from([...s].map(x=>x.charCodeAt(0))),concat=(...xs)=>{const a=new Uint8Array(xs.reduce((n,x)=>n+x.length,0));let o=0;for(const x of xs){a.set(x,o);o+=x.length}return a};
 const i=(...v)=>{const a=new Uint8Array(v.length*4),d=new DataView(a.buffer);v.forEach((x,k)=>d.setInt32(k*4,x,true));return a};
 const f=(...v)=>{const a=new Uint8Array(v.length*4),d=new DataView(a.buffer);v.forEach((x,k)=>d.setFloat32(k*4,x,true));return a};
 const cstr=s=>concat(ascii(s),bytes(0)),chunk=(tag,...v)=>{const b=concat(...v);return concat(ascii(tag),i(b.length),b)};
 const bones={torso:{pivot:[0,8,0],verts:[]},head:{pivot:[0,13,0],verts:[]},arm_l:{pivot:[-2.6,12.5,0],verts:[]},arm_r:{pivot:[2.6,12.5,0],verts:[]},
 leg_l:{pivot:[-1.1,7.4,0],verts:[]},leg_r:{pivot:[1.1,7.4,0],verts:[]},shin_l:{pivot:[0,-3.2,0],parent:"leg_l",verts:[]},shin_r:{pivot:[0,-3.2,0],parent:"leg_r",verts:[]}};
 const vs=[],ts=[],faces=[[[0,3,2,1],[0,0,-1]],[[4,5,6,7],[0,0,1]],[[0,4,7,3],[-1,0,0]],[[1,2,6,5],[1,0,0]],[[0,1,5,4],[0,-1,0]],[[3,7,6,2],[0,1,0]]];
 function box(bone,x,y,z,X,Y,Z,col){
  const p=[[x,y,z],[X,y,z],[X,Y,z],[x,Y,z],[x,y,Z],[X,y,Z],[X,Y,Z],[x,Y,Z]];
  for(const [idx,normal] of faces){const start=vs.length;for(const k of idx){bones[bone].verts.push(vs.length);vs.push(f(...p[k],...normal,(col+0.5)/8,0.5));}ts.push(i(start,start+1,start+2,start,start+2,start+3));}
 }
 box("torso",-2.35,7.1,-1.45,2.35,13,1.45,1);
 box("torso",-2.45,7,-1.55,2.45,7.65,1.55,4);
 box("torso",-1.85,8,-1.56,-1.15,12.8,-1.4,4);
 box("torso",1.15,8,-1.56,1.85,12.8,-1.4,4);
 box("torso",-1.55,8,-1.65,1.55,10.8,-1.45,2);
 box("torso",-0.37,7.05,-1.7,0.37,7.6,-1.5,7);
 box("head",-1.95,13,-1.85,1.95,17.1,1.85,0);
 box("head",-2.15,16.4,-2,2.15,17.7,2,3);
 box("head",-2.05,14.8,1.45,2.05,16.6,2,3);
 box("head",-1.35,15.05,-1.91,-0.7,15.48,-1.85,5);
 box("head",0.7,15.05,-1.91,1.35,15.48,-1.85,5);
 box("head",-0.25,14.48,-2.05,0.25,14.94,-1.85,0);
 box("head",-0.45,13.95,-1.92,0.45,14.1,-1.85,3);
 for(const [side,sign] of [["l",-1],["r",1]]){
  const a=sign<0?-3.55:2.35,b=sign<0?-2.35:3.55;
  box("arm_"+side,a,10,-1.02,b,12.8,1.02,1);
  box("arm_"+side,a+0.08,6.9,-0.9,b-0.08,10.05,0.9,0);
  const x=sign<0?-2.05:0.15,X=sign<0?-0.15:2.05;
  box("leg_"+side,x,4.12,-1.1,X,7.35,1.1,2);
  box("shin_"+side,x,1.55,-1.1,X,4.27,1.1,2);
  box("shin_"+side,x-0.05,0,-1.65,X+0.05,1.7,1.18,4);
 }
 const ranges={idle:[1,20],walk:[21,40],dig:[41,60],walk_dig:[61,80],ride:[81,100],sit:[101,120],carry:[121,140],walk_carry:[141,160]};
 function angles(name,mode,t){
  const wave=Math.sin(t*2*Math.PI),walking=mode==="walk"||mode==="walk_dig"||mode==="walk_carry",dig=mode==="dig"||mode==="walk_dig";
  if(mode==="sit"){
   if(name.startsWith("leg"))return [Math.PI/2,0];
   if(name.startsWith("shin"))return [-Math.PI/2,0];
   if(name.startsWith("arm"))return [.32,0];
   if(name==="head")return [.035*wave,0];
   return [0,0];
  }
  if(mode==="ride"){
   if(name.startsWith("leg"))return [-1.05,0];
   if(name.startsWith("arm"))return [-.45,0];
   return [0,0];
  }
  if(mode==="carry"||mode==="walk_carry"){
   if(name.startsWith("arm"))return [1.08+.025*wave,name==="arm_l"?.27:-.27];
   if(name==="head")return [.035,0];
  }
  if(name==="arm_r"&&dig)return [-.85+.85*Math.cos(t*2*Math.PI),0];
  if(name==="arm_l"&&dig)return [-.2,0];
  if(walking){
   if(name==="arm_l"||name==="leg_r")return [.45*wave,0];
   if(name==="arm_r"||name==="leg_l")return [-.45*wave,0];
   if(name==="shin_l")return [-.22*Math.max(0,wave),0];
   if(name==="shin_r")return [-.22*Math.max(0,-wave),0];
  }
  if(mode==="idle"&&name==="head")return [.025*wave,0];
  return [0,0];
 }
 const transform=(name,pos)=>concat(cstr(name),f(...pos,1,1,1,1,0,0,0));
 function boneNode(name){
  const b=bones[name],keys=[];
  for(const [mode,[start,end]] of Object.entries(ranges))for(const frame of [start,start+5,start+10,start+15,end]){
   const [ax,az]=angles(name,mode,(frame-start)/(end-start)),cx=Math.cos(ax/2),sx=Math.sin(ax/2),cz=Math.cos(az/2),sz=Math.sin(az/2);
   keys.push(concat(i(frame),f(cx*cz,sx*cz,-sx*sz,cx*sz)));
  }
  return chunk("NODE",transform(name,b.pivot),chunk("BONE",...b.verts.map(v=>concat(i(v),f(1)))),chunk("KEYS",i(4),...keys),
    ...Object.keys(bones).filter(k=>bones[k].parent===name).map(boneNode));
 }
 const children=Object.keys(bones).filter(k=>!bones[k].parent).map(boneNode);
 const model=chunk("BB3D",i(1),chunk("TEXS",cstr("lc_player.png"),i(1,2),f(0,0,1,1,0)),
  chunk("BRUS",i(1),cstr("palette"),f(1,1,1,1,0),i(1,0,0)),
  chunk("NODE",transform("root",[0,0,0]),chunk("MESH",i(0),chunk("VRTS",i(1,1,2),...vs),chunk("TRIS",i(0),...ts)),chunk("ANIM",i(0,160),f(30)),...children));
 return {model,ranges,boneCount:Object.keys(bones).length,vertices:vs.length};
}
function buildAssets(){
 const bytes=(...a)=>Uint8Array.from(a), ascii=s=>Uint8Array.from([...s].map(x=>x.charCodeAt(0))), concat=(...xs)=>{const a=new Uint8Array(xs.reduce((n,x)=>n+x.length,0));let o=0;for(const x of xs){a.set(x,o);o+=x.length}return a};
 const i=(...v)=>{const a=new Uint8Array(v.length*4),d=new DataView(a.buffer);v.forEach((x,k)=>d.setInt32(k*4,x,true));return a};
 const f=(...v)=>{const a=new Uint8Array(v.length*4),d=new DataView(a.buffer);v.forEach((x,k)=>d.setFloat32(k*4,x,true));return a};
 const cstr=s=>concat(ascii(s),bytes(0)), chunk=(tag,...v)=>{const b=concat(...v);return concat(ascii(tag),i(b.length),b)};
 const {model,ranges,boneCount,vertices}=buildRig();
 // Small real RGBA PNG palette, no third-party libraries. PNG uses big-endian lengths.
 const be=x=>{const a=new Uint8Array(4);new DataView(a.buffer).setUint32(0,x,false);return a};
 function crc(a){let c=0xffffffff;for(const x of a){c^=x;for(let k=0;k<8;k++)c=(c>>>1)^((c&1)?0xedb88320:0);}return (c^0xffffffff)>>>0;}
 function pngchunk(tag,data){const t=ascii(tag);return concat(be(data.length),t,data,be(crc(concat(t,data))));}
 const colors=[[225,178,135],[79,132,92],[70,87,118],[92,63,43],[111,77,48],[38,38,34],[239,227,198],[197,141,72]];
 const pixels=[];
 for(let y=0;y<8;y++){pixels.push(0);for(let x=0;x<64;x++)pixels.push(...colors[Math.floor(x/8)],255);}
 const raw=Uint8Array.from(pixels),len=raw.length;
 let s1=1,s2=0;for(const b of raw){s1=(s1+b)%65521;s2=(s2+s1)%65521;}
 const deflate=concat(bytes(0x78,0x01,1,len&255,len>>>8,(~len)&255,((~len)>>>8)&255),raw,be((s2<<16)|s1));
 const png=concat(bytes(137,80,78,71,13,10,26,10),pngchunk("IHDR",concat(be(64),be(8),bytes(8,6,0,0,0))),pngchunk("IDAT",deflate),pngchunk("IEND",bytes()));
 return {model,png,ranges,boneCount,vertices};
}
const a=buildAssets();
const files={"mods/lifecraft_life/models/lc_player.b3d":a.model,"mods/lifecraft_life/textures/lc_player.png":a.png};
for(const [path,data] of Object.entries(files)){
 if(process.argv.includes("--check")){if(!Buffer.from(data).equals(readFileSync(path)))throw Error("Generated asset differs: "+path);}
 else{mkdirSync(path.slice(0,path.lastIndexOf("/")),{recursive:true});writeFileSync(path,data);}
}
console.log("Player assets: "+a.vertices+" vertices, "+a.boneCount+" bones, "+Object.keys(a.ranges).length+" animation ranges");
