// CC0 voxel source boxes preserve every colored source voxel. Greedy meshing
// emits only exterior surfaces, with stable palette UVs and node-scale bounds.
import {readFileSync,writeFileSync} from 'node:fs';
const data=JSON.parse(readFileSync("assets/cc0/zaddy_props.json","utf8"));
const alphabet="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_";
function mesh(name,d){
 const [X,Y,Z]=d.size, cells=new Map(),k=(x,y,z)=>x+","+y+","+z;
 if(d.boxes.length%7)throw Error(name+" incomplete box");
 for(let i=0;i<d.boxes.length;i+=7){
  const [x,y,z,u,v,w,c]=d.boxes.slice(i,i+7).split("").map(ch=>alphabet.indexOf(ch));
  if(x<0||y<0||z<0||u>X||v>Y||w>Z||u<=x||v<=y||w<=z||c<0||c>=d.colors.length)throw Error(name+" bad source box");
  for(let a=x;a<u;a++)for(let b=y;b<v;b++)for(let e=z;e<w;e++){
   const key=k(a,b,e);if(cells.has(key))throw Error(name+" overlap");cells.set(key,c);
  }
 }
 if(cells.size!==d.count)throw Error(name+" source voxel count mismatch");
 const out=["# Adapted from zaddy99999 CC0: "+name,"o "+name], verts=[],faces=[];
 for(let i=0;i<8;i++)out.push("vt "+((i+.5)/8)+" 0.5");
 const point=([x,y,z])=>{
  const [rx,rz,h]=d.bounds;
  let height=z/Z*h;
  // Retain the seat height used by the seated villager animation.
  if(name==="bench")height=z<=5?z/5*.57:.57+(z-5)/5*(h-.57);
  return [(x/X*2-1)*rx,(d.base_y??-.5)+height,(y/Y*2-1)*rz].map(a=>Number(a.toFixed(5)));
 };
 for(let axis=0;axis<3;axis++){
  const a=(axis+1)%3,b=(axis+2)%3;
  for(const dir of [-1,1])for(let layer=0;layer<d.size[axis];layer++){
   const U=d.size[a],V=d.size[b],mask=Array(U*V).fill(-1);
   for(let j=0;j<V;j++)for(let i=0;i<U;i++){
    const p=[0,0,0];p[axis]=layer;p[a]=i;p[b]=j;
    const c=cells.get(k(...p));p[axis]+=dir;
    if(c!==undefined&&!cells.has(k(...p)))mask[j*U+i]=c;
   }
   for(let j=0;j<V;j++)for(let i=0;i<U;i++){
    const c=mask[j*U+i];if(c<0)continue;
    let w=1,h=1;while(i+w<U&&mask[j*U+i+w]===c)w++;
    while(j+h<V&&Array.from({length:w},(_,t)=>mask[(j+h)*U+i+t]===c).every(Boolean))h++;
    for(let v=0;v<h;v++)for(let u=0;u<w;u++)mask[(j+v)*U+i+u]=-1;
    const corners=[[i,j],[i+w,j],[i+w,j+h],[i,j+h]].map(([u,v])=>{
     const p=[0,0,0];p[axis]=layer+(dir>0?1:0);p[a]=u;p[b]=v;return point(p);
    });
    const n=verts.length+1;verts.push(...corners);
    // Coordinate permutation flips orientation from VOX to OBJ.
    for(const f of dir<0?[[0,1,2],[0,2,3]]:[[0,2,1],[0,3,2]])faces.push(f.map(v=>(v+n)+"/"+(c+1)).join(" "));
   }
  }
 }
 if(!faces.length||faces.length>d.count*12)throw Error(name+" invalid mesh");
 for(const p of verts)out.push("v "+p.join(" "));
 for(const f of faces)out.push("f "+f);
 return out.join("\n")+"\n";
}
for(const [name,d] of Object.entries(data)){
 const path="mods/lifecraft_world/models/lc_cc0_"+name+".obj",out=mesh(name,d);
 if(process.argv.includes("--check")){
  if(readFileSync(path,"utf8")!==out)throw Error("CC0 mesh out of date: "+path);
 }else writeFileSync(path,out);
}
