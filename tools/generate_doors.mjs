// Original editable fixed door mesh generator, node units.
import {writeFileSync} from 'node:fs';
function doorMesh(pose,half){
 const lines=["# Original Life Craft wooden door; node units","o door_"+pose+"_"+half];for(let i=0;i<4;i++)lines.push(`vt ${(i+.5)/4} 0.5`);let n=0;
 const theta=pose==="closed"?0:pose==="open"?Math.PI/2:Math.PI/4;
 function box(x1,y1,z1,x2,y2,z2,c){
  const vv=[[x1,y1,z1],[x2,y1,z1],[x2,y2,z1],[x1,y2,z1],[x1,y1,z2],[x2,y1,z2],[x2,y2,z2],[x1,y2,z2]];
  for(let [x,y,z] of vv){const xx=-.44+x*Math.cos(theta)-z*Math.sin(theta),zz=-.43+x*Math.sin(theta)+z*Math.cos(theta);lines.push("v "+[xx,y,zz].map(a=>Number(a.toFixed(5))).join(" "));}
  for(let f of [[0,3,2],[0,2,1],[4,5,6],[4,6,7],[0,4,7],[0,7,3],[1,2,6],[1,6,5],[0,1,5],[0,5,4],[3,7,6],[3,6,2]])lines.push("f "+f.map(i=>`${n+i+1}/${c}`).join(" "));n+=8;
 }
 for(let i=0;i<5;i++)box(i*.18,-.5,-.025,i*.18+.177,.5,.025,i%2?3:1);
 box(0,-.5,-.032,.90,-.42,.032,2);box(0,.42,-.032,.90,.5,.032,2);
 box(0,-.42,-.032,.07,.42,.032,2);box(.83,-.42,-.032,.90,.42,.032,2);
 if(half==="lower")box(.72,.23,-.048,.81,.31,.048,4);
 return lines.join("\n")+"\n";
}
for(const pose of ['closed','swing','open'])for(const half of ['lower','upper'])writeFileSync('mods/lifecraft_world/models/lc_door_'+pose+'_'+half+'.obj',doorMesh(pose,half));
