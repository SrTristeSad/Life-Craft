// Original triangular terrain mesh generator. Run from repository root.
import {writeFileSync,readFileSync} from 'node:fs';
function geometry(mask){
 const height=[0,1,2,3].map(i=>(mask>>i)&1?-.5:.5);
 const corners=[[-.5,height[0],-.5],[.5,height[1],-.5],[.5,height[2],.5],[-.5,height[3],.5]],center=[0,height.reduce((a,b)=>a+b,0)/4,0];
 const out=["# Life Craft continuous terrain fan; node units","o slope_"+mask];let n=0;
 function face(v,uv,indices){
  for(const p of v)out.push("v "+p.join(" "));
  for(const p of uv)out.push("vt "+p.join(" "));
  for(const f of indices)out.push("f "+f.map(k=>`${n+k+1}/${n+k+1}`).join(" "));
  n+=v.length;
 }
 const top=corners.concat([center]);
 face(top,top.map(([x,y,z])=>[.008+(x+.5)*.484,.008+(z+.5)*.984]),[[4,1,0],[4,2,1],[4,3,2],[4,0,3]]);
 // Separate side UVs sample the soil/stone half of the atlas.
 for(let k=0;k<4;k++){
  const a=corners[k],b=corners[(k+1)%4],v=[a,b,[b[0],-.5,b[2]],[a[0],-.5,a[2]]];
  const f=[];if(b[1]>-.5)f.push([0,1,2]);if(a[1]>-.5)f.push([0,2,3]);
  if(f.length)face(v,[[.508,.008+(a[1]+.5)*.984],[.992,.008+(b[1]+.5)*.984],[.992,.008],[.508,.008]],f);
 }
 face(corners.map(([x,y,z])=>[x,-.5,z]),[[.508,.008],[.992,.008],[.992,.992],[.508,.992]],[[0,1,2],[0,2,3]]);
 return out.join("\n")+"\n";
}
for(let mask=1;mask<=14;mask++){
 const file="mods/lifecraft_world/models/lc_terrain_slope_"+mask+".obj",data=geometry(mask);
 if(process.argv.includes("--check")){
  if(readFileSync(file,"utf8")!==data)throw Error("Generated terrain differs: "+file);
 }else writeFileSync(file,data);
}
