// Original node-scale outdoor models. Run from repository root.
import {writeFileSync} from 'node:fs';
function mesh(key){
 const lines=["# Life Craft original outdoor model; node units","o "+key];for(let i=0;i<8;i++)lines.push(`vt ${(i+.5)/8} 0.5`);let n=0;
 function poly(vertices,faces,c){for(const v of vertices)lines.push("v "+v.map(x=>Number(x.toFixed(5))).join(" "));for(const f of faces)lines.push("f "+f.map(i=>`${i+n+1}/${c}`).join(" "));n+=vertices.length;}
 function box(x1,y1,z1,x2,y2,z2,c){poly([[x1,y1,z1],[x2,y1,z1],[x2,y2,z1],[x1,y2,z1],[x1,y1,z2],[x2,y1,z2],[x2,y2,z2],[x1,y2,z2]],[[0,3,2],[0,2,1],[4,5,6],[4,6,7],[0,4,7],[0,7,3],[1,2,6],[1,6,5],[0,1,5],[0,5,4],[3,7,6],[3,6,2]],c);}
 function rings(x,z,levels,c,sides=8,angle=Math.PI/8){
  let v=[],f=[];for(const [y,rx,rz] of levels)for(let i=0;i<sides;i++){const t=angle+2*Math.PI*i/sides;v.push([x+rx*Math.cos(t),y,z+rz*Math.sin(t)]);}
  for(let j=0;j<levels.length-1;j++)for(let i=0;i<sides;i++){let a=j*sides+i,b=j*sides+(i+1)%sides;f.push([a,a+sides,b+sides],[a,b+sides,b]);}
  for(let j of [0,levels.length-1])for(let i=1;i<sides-1;i++){let k=j*sides;f.push(j===0?[k,k+i,k+i+1]:[k,k+i+1,k+i]);}poly(v,f,c);
 }
 function blade(x,z,dx,dz,h,w,c,y=-.5){
  const l=Math.hypot(dx,dz)||1,px=-dz/l*w,pz=dx/l*w;
  const v=[[x-px*.35,y,z-pz*.35],[x+px*.35,y,z+pz*.35],[x+dx*.43+px,y+h*.55,z+dz*.43+pz],[x+dx,y+h,z+dz],[x+dx*.43-px,y+h*.55,z+dz*.43-pz],[x+dx*.44,y+h*.59,z+dz*.44]];
  const fs=[[0,1,5],[1,2,5],[2,3,5],[3,4,5],[4,0,5]];poly(v,fs.concat(fs.map(f=>[...f].reverse())),c);
 }
 function tuft(h,c){for(let i=0;i<9;i++){const t=i*2.399963;const r=.07+(i%3)*.027;blade(Math.cos(t)*r,Math.sin(t)*r,Math.cos(t)*(.18+(i%3)*.04),Math.sin(t)*(.18+(i%3)*.04),h*(.65+(i%4)*.1),.045,c+(i%2));}}
 function flower(x,z,h,c){rings(x,z,[[-.5,.014,.014],[h,.014,.014]],2,6,0);blade(x,z,.10,.06,.16,.04,3,-.22);for(let i=0;i<5;i++){const t=i*2*Math.PI/5;const xx=x+.059*Math.cos(t),zz=z+.059*Math.sin(t);rings(xx,zz,[[h-.015,.042,.042],[h+.023,.035,.035]],c,6,0);}rings(x,z,[[h,.035,.035],[h+.036,.03,.03]],5,8,0);}
 if(key==="grass_tuft")tuft(.53,1);
 else if(key==="dune_grass")tuft(.48,2);
 else if(key==="reed"){for(let i=0;i<6;i++){const t=i*2.399963,x=.17*Math.cos(t),z=.17*Math.sin(t),h=.40+(i%3)*.08;rings(x,z,[[-.5,.012,.012],[h,.012,.012]],2,6,0);rings(x,z,[[h-.11,.028,.028],[h,.031,.031]],4,7,0);blade(x,z,.13*Math.cos(t),.13*Math.sin(t),.32,.028,3,-.35);}}
 else if(key==="fern"){for(let i=0;i<7;i++){let t=i*2*Math.PI/7,dx=Math.cos(t),dz=Math.sin(t);blade(0,0,dx*.37,dz*.37,.48,.028,1);for(let j=1;j<=4;j++){let v=j/5,x=dx*.29*v,z=dz*.29*v,y=-.5+.4*v;for(const s of [-1,1])blade(x,z,dx*.04-dz*s*.115*(1-v*.6),dz*.04+dx*s*.115*(1-v*.6),.055,.024,2+(j%2),y);}}}
 else if(key==="shrub"){rings(0,0,[[-.5,.045,.045],[-.1,.035,.035]],1,6);for(const [x,z,y,r,c] of [[-.15,0,-.32,.22,1],[.14,.09,-.29,.22,2],[0,-.13,-.29,.23,2],[0,0,-.13,.23,3]])rings(x,z,[[y-.15,r*.65,r*.65],[y,r,r],[y+.17,r*.55,r*.55]],c);for(const [x,z] of [[-.12,.13],[.16,-.06],[.01,.02]])rings(x,z,[[-.08,.028,.028],[-.025,.023,.023]],4,6);}
 else if(key==="meadow_flower"){flower(-.18,.02,.17,4);flower(.14,.11,.28,4);flower(.02,-.18,.08,5);}
 else if(["oak","maple","pine"].includes(key)){
  const corners=[[-.5,-.36],[-.36,-.5],[.36,-.5],[.5,-.36],[.5,.36],[.36,.5],[-.36,.5],[-.5,.36]], v=[];
  const levels=key==="pine"?[[-.5,.87],[-.26,1],[.22,.96],[.5,.76]]:key==="maple"?[[-.5,.82],[-.25,1],[.27,1],[.5,.81]]:[[-.5,.87],[-.29,1],[.3,1],[.5,.87]];
  for(const [y,r] of levels)for(const [x,z] of corners)v.push([x*r,y,z*r]);
  for(let j=0;j<3;j++)for(let i=0;i<8;i++){let a=j*8+i,b=j*8+(i+1)%8;poly([v[a],v[a+8],v[b+8],v[b]],[[0,1,2],[0,2,3]],j===0?1:j===2?3:i%3===0?2:1);}
  for(const j of [0,3]){let vv=v.slice(j*8,j*8+8);poly(vv,Array.from({length:6},(_,i)=>j===0?[0,i+1,i+2]:[0,i+2,i+1]),j===0?1:3);}
 }
 else if(key==="lantern"){rings(0,0,[[-.5,.18,.18],[-.36,.20,.20]],2);rings(0,0,[[-.36,.06,.06],[.75,.06,.06]],1);box(-.23,.75,-.23,.23,.85,.23,2);box(-.17,.85,-.17,.17,1.15,.17,3);for(const x of [-.18,.14])for(const z of [-.18,.14])box(x,.85,z,x+.04,1.15,z+.04,1);rings(0,0,[[1.15,.25,.25],[1.25,.14,.14]],2);}
 else if(key==="bench"){for(const x of [-.43,.32]){box(x,-.5,-.26,x+.11,-.06,.26,2);box(x,.07,.19,x+.11,.48,.28,2);}for(let i=0;i<4;i++)box(-.49,-.06,-.28+i*.14,.49,.07,-.16+i*.14,1);for(const y of [.26,.36])box(-.49,y,.19,.49,y+.08,.30,1);}
 else if(key==="planter"){box(-.42,-.5,-.42,.42,-.12,.42,1);for(const x of [-.42,.35])box(x,-.42,-.43,x+.07,-.15,.43,2);box(-.37,-.12,-.37,.37,-.065,.37,4);for(const [x,z,h] of [[-.19,.16,.16],[.18,-.17,.22],[.03,.03,.30]]){rings(x,z,[[-.065,.016,.016],[h,.016,.016]],5,6,0);for(let j=0;j<5;j++){let t=j*Math.PI*2/5;rings(x+.048*Math.cos(t),z+.048*Math.sin(t),[[h-.025,.035,.035],[h+.012,.03,.03]],6+(j%2),6,0);}rings(x,z,[[h-.01,.025,.025],[h+.025,.025,.025]],8,6,0);blade(x,z,.08,-.06,.14,.04,5,-.055);}}
 else throw Error(key);
 return lines.join("\n")+"\n";
}
for(const key of ["grass_tuft","meadow_flower","fern","shrub","reed","dune_grass","oak","maple","pine","lantern","bench","planter"])writeFileSync('mods/lifecraft_world/models/lc_outdoor_'+key+'.obj',mesh(key));
