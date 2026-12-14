// Original civic and residential prefab generator; preserves the 0.0.86 IDs.
// Run from repository root: node tools/generate_civic_prefabs.mjs
import {writeFileSync} from 'node:fs';
import {architectureOBJ} from './architecture_obj.mjs';
import {facadeFinish} from './facade_finish.mjs';
import {roofFinish} from './roof_finish.mjs';
import {entranceFinish} from './entrance_finish.mjs';
import {canopyFinish} from './canopy_finish.mjs';
function makeCivic(){
 const profiles=[
 {id:"clinic",w:12,d:10,wall:"plaster",roof:"roof_dark",style:"clinic",palette:[[235,237,218],[211,221,204],[59,111,112],[99,154,145],[137,151,145],[181,195,181],[75,103,119],[98,131,144],[52,77,92],[100,151,130],[242,245,223],[49,126,103]]},
 {id:"carpentry",w:13,d:11,wall:"planks",roof:"roof_dark",style:"workshop",palette:[[193,149,95],[167,121,76],[93,65,45],[132,89,52],[125,126,113],[163,160,140],[73,84,79],[96,110,101],[48,63,59],[111,139,113],[232,189,117],[208,211,199]]},
 {id:"museum",w:15,d:12,wall:"stone_brick",roof:"roof_dark",style:"museum",palette:[[205,196,172],[182,176,155],[133,124,104],[230,219,192],[133,136,133],[177,177,162],[76,98,115],[99,121,136],[53,74,90],[98,117,124],[225,200,136],[249,236,193]]},
 {id:"community_center",w:15,d:12,wall:"plaster",roof:"roof_dark",style:"hall",palette:[[232,212,174],[206,181,145],[76,104,83],[116,143,103],[128,125,107],[179,171,146],[73,94,99],[100,126,127],[47,71,77],[118,150,111],[241,197,101],[245,235,193]]},
 {id:"home_west",w:11,d:7,wall:"planks",roof:"roof_dark",style:"cottage",palette:[[150,177,140],[126,154,119],[84,101,77],[191,199,164],[113,116,105],[165,164,146],[74,90,104],[98,116,129],[51,67,80],[95,139,153],[235,214,160],[245,235,204]]},
 {id:"home_east",w:11,d:7,wall:"plaster",roof:"roof_red",style:"cottage",palette:[[239,218,172],[220,192,144],[124,83,61],[180,134,91],[140,127,110],[180,167,141],[168,79,62],[198,104,79],[121,57,47],[164,98,100],[238,188,130],[246,228,190]]},
 ];
 const models=new Map(),variants=new Map(),defs=[],cells={};
 const fmt=x=>String(Number(x.toFixed(5)));
 function mesh(){
  let lines=[],n=0;
  function solid(v,faces){
   for(const p of v)lines.push("v "+p.map(fmt).join(" "));
   for(const [indices,color] of faces){
    for(let i=1;i<indices.length-1;i++){
     let tri=[indices[0],indices[i],indices[i+1]];
     const a=v[tri[0]],b=v[tri[1]],c=v[tri[2]];
     const u=b.map((x,k)=>x-a[k]),w=c.map((x,k)=>x-a[k]);
     const cross=[u[1]*w[2]-u[2]*w[1],u[2]*w[0]-u[0]*w[2],u[0]*w[1]-u[1]*w[0]];
     if(cross.reduce((a,x)=>a+x*x,0)>1e-12)lines.push("f "+tri.map(k=>`${n+k+1}/${color}`).join(" "));
    }
   }
   n+=v.length;
  }
  function prism(x1,x2,z1,z2,b1,b2,t1,t2,c){
   if(x2<=x1||z2<=z1)return;
   const v=[[x1,b1,z1],[x2,b2,z1],[x2,t2,z1],[x1,t1,z1],[x1,b1,z2],[x2,b2,z2],[x2,t2,z2],[x1,t1,z2]];
   const faces=[[0,3,2,1],[4,5,6,7],[0,4,7,3],[1,2,6,5],[0,1,5,4],[3,7,6,2]];
   solid(v,faces.map((face,i)=>[face,Array.isArray(c)?c[i]:c]));
  }
  function box(x1,y1,z1,x2,y2,z2,c){if(y2>y1)prism(x1,x2,z1,z2,y1,y1,y2,y2,c);}
  function panel(side,a,b,c,d,depth,col){
   if(side==="front")box(a,b,-depth,c,d,-.42,col);
   if(side==="back")box(-c,b,.42,-a,d,depth,col);
   if(side==="left")box(-depth,b,-c,-.42,d,-a,col);
   if(side==="right")box(.42,b,a,depth,d,c,col);
  }
  function emblem(points,col,z=-.65){
   const k=points.length,v=points.map(([x,y])=>[x,y,z]).concat(points.map(([x,y])=>[x,y,-.60]));
   const front=Array.from({length:k},(_,i)=>i);
   const f=[[front,col],[front.map(i=>2*k-1-i),col]];
   for(let i=0;i<k;i++){const j=(i+1)%k;f.push([[i,j,j+k,i+k],col]);}
   solid(v,f);
  }
  function canopy(col){
   const v=[[-.5,-.35,-1.08],[.5,-.35,-1.08],[.5,-.25,-1.08],[-.5,-.25,-1.08],[-.5,-.05,-.42],[.5,-.05,-.42],[.5,.05,-.42],[-.5,.05,-.42]];
   solid(v,[[[0,3,2,1],col],[[4,5,6,7],col],[[0,4,7,3],3],[[1,2,6,5],3],[[0,1,5,4],3],[[3,7,6,2],col]]);
   box(-.5,-.42,-1.08,.5,-.35,-1.02,3);
  }
  function text(){
   const header=["# Original Life Craft civic and cottage prefab section"];
   for(let i=0;i<12;i++)header.push("vt "+fmt((i+.5)/12)+" 0.5");
   return [...header,...lines].join("\n")+"\n";
  }
  return {box,prism,panel,emblem,canopy,text};
 }
 function legacy(p,x,y,z,base){
  const c=Math.floor(p.w/2);
  if(base===p.roof)return base+"_"+(x<0||x>=p.w?"eave":p.w%2===1&&x===c?"ridge":x<p.w/2?"rise":"fall");
  if(base===p.wall&&z===0){
   if(y>=9&&y<=10&&x===c-1)return base+"_jamb_left";
   if(y>=9&&y<=10&&x===c+1)return base+"_jamb_right";
   if(y===11&&Math.abs(x-c)<=1)return base+"_lintel";
  }
  return base;
 }
 function add(p,x,y,z,base,m){
  const obj=m.text();
  let model=models.get(obj);
  if(!model){model="town_civic_section_"+String(models.size+1).padStart(3,"0");models.set(obj,model);}
  const old=legacy(p,x,y,z,base),key=[p.id,base,old,model].join(":");
  let name=variants.get(key);
  if(!name){name="town_civic_prefab_"+String(variants.size+1).padStart(3,"0");variants.set(key,name);defs.push({name,base,old,model,profile:p.id});}
  cells[p.id][`${x}:${y}:${z}`]=name;
 }
 function wall(p,x,y,z,base){
  const m=mesh(),W=p.w,D=p.d,c=Math.floor(W/2);
  const corner=(x===0||x===W-1)&&(z===0||z===D-1);
  const a=x===0?-.42:-.5,b=x===W-1?.42:.5,d=z===0?-.42:-.5,e=z===D-1?.42:.5;
  if(y===9){m.box(a,-.5,d,b,-.09,e,5);m.box(a,-.09,d,b,.5,e,1);}
  else m.box(a,-.5,d,b,.5,e,y>=13?2:1);
  const sides=[];
  if(z===0)sides.push(["front",x,W,[2,W-3],1]);
  if(z===D-1)sides.push(["back",x,W,[2,W-3],-1]);
  if(x===0)sides.push(["left",z,D,[Math.floor(D/2)],-1]);
  if(x===W-1)sides.push(["right",z,D,[Math.floor(D/2)],1]);
  for(const [side,i,len,windows,sign] of sides){
   const P=(a,b,c,d,depth,col)=>m.panel(side,a,b,c,d,depth,col);
   if(y===9){P(-.5,-.5,.5,-.38,.48,5);P(-.5,-.12,.5,.03,.49,6);}
   if(y===11)P(-.5,-.5,.5,-.36,.49,3);
   if(y===12)P(-.5,.27,.5,.5,.50,3);
   if(corner&&y<=12){
    const edge=(i===0?-1:1)*sign;
    if(edge<0)P(-.5,-.5,-.21,.5,.50,3);else P(.21,-.5,.5,.5,.50,3);
   }
   if(p.style==="workshop"&&y<=12){
    for(let j=0;j<4;j++)P(-.38+j*.25,y===9?-.07:-.5,-.35+j*.25,.5,.445,2);
   }
   if(p.style==="museum"&&y<=12){
    for(let j=0;j<2;j++){
     const yy=j*.5-.5;
     P(-.5,yy,.5,yy+.025,.435,2);
     const off=(j+y)%2===0?-.22:.22;
     P(off,yy,off+.025,yy+.5,.435,2);
    }
    // Stone pilasters under the cornice on both sides of the front hall.
    if(side==="front"&&(i===1||i===len-2||i===Math.floor(len/2)-2||i===Math.floor(len/2)+2)){
     P(-.21,-.5,.21,.5,.48,4);
     P(-.16,-.5,-.105,.5,.50,3);P(.105,-.5,.16,.5,.50,3);
     if(y===9||y===12)P(-.29,y===9?-.48:.32,.29,y===9?-.20:.5,.50,4);
    }
   }
   if(p.style==="cottage"&&y>=10&&y<=12){
    // Continuous siding bands give each house a horizontal scale.
    for(let j=0;j<4;j++)P(-.5,-.5+j*.25,.5,-.48+j*.25,.45,2);
   }
   if((p.style==="hall"||p.style==="clinic")&&y<=12&&!corner&&(i===3||i===len-4)){
    P(-.12,-.5,.12,.5,.47,4);
   }
   if(y===10){
    for(const wi of windows){
     const delta=(wi-i)*sign;
     if(Math.abs(delta)===1){
      const l=delta>0?.04:-.49,r=delta>0?.49:-.04;
      P(l,-.43,r,.43,.48,3);P(l+.05,-.37,r-.05,.37,.495,10);
      for(let j=0;j<4;j++)P(l+.06,-.30+j*.18,r-.06,-.27+j*.18,.50,4);
     }
    }
   }
   if(y===9&&windows.includes(i))P(-.5,.34,.5,.49,.50,4);
   if(y===11&&windows.includes(i))P(-.5,-.5,.5,-.27,.50,3);
   if(side==="front"&&y<=10&&Math.abs(i-c)===1){
    if(i<c)P(.24,-.5,.5,.5,.50,3);else P(-.5,-.5,-.24,.5,.50,3);
   }
   if(side==="front"&&y===11&&Math.abs(i-c)<=1)P(-.5,-.5,.5,-.23,.50,3);
   if(y>=13&&(side==="front"||side==="back")&&i===c)P(-.095,-.5,.095,.5,.49,3);
  }
  if(z===0&&y===11&&(p.style==="clinic"||p.style==="hall")&&Math.abs(x-c)<=2)m.canopy(p.style==="clinic"?4:10);
  // Wall-mounted sculpted emblems: no sign/label on private residences.
  if(z===0&&y===12&&p.style!=="cottage"&&Math.abs(x-c)<=1){
   m.box(-.5,-.30,-.57,.5,.23,-.42,3);
   m.box(-.5,-.245,-.60,.5,.175,-.57,10);
   if(x===c){
    if(p.style==="clinic"){
     // Green medical cross, rather than the protected red cross emblem.
     m.box(-.07,-.21,-.65,.07,.14,-.60,12);
     m.box(-.22,-.09,-.66,.22,.035,-.60,12);
    }else if(p.style==="workshop"){
     m.emblem([[-.30,.12],[.26,-.11],[.22,-.19],[-.28,.03]],12);
     for(let j=0;j<5;j++){let a=-.19+j*.08,y=.012-j*.034;m.emblem([[a,y],[a+.04,y-.07],[a+.07,y-.03]],12);}
     m.box(-.35,.035,-.67,-.23,.15,-.60,11);
    }else if(p.style==="museum"){
     // A small classical temple relief.
     m.emblem([[-.30,.06],[0,.17],[.30,.06]],12);
     m.box(-.28,.025,-.65,.28,.063,-.60,12);
     for(let j=-1;j<=1;j++)m.box(j*.18-.035,-.16,-.65,j*.18+.035,.03,-.60,12);
     m.box(-.29,-.20,-.65,.29,-.15,-.60,12);
    }else if(p.style==="hall"){
     m.box(-.018,-.19,-.66,.018,.14,-.60,12);
     for(let j=0;j<3;j++){let yy=-.13+j*.10;m.emblem([[-.02,yy],[-.21,yy+.07],[-.17,yy+.12],[-.02,yy+.045]],12);m.emblem([[.02,yy],[.02,yy+.045],[.17,yy+.12],[.21,yy+.07]],12);}
    }
   }
  }
  add(p,x,y,z,base,m);
 }
 function roof(p,x,y,z){
  const m=mesh(),W=p.w,D=p.d,c=Math.floor(W/2);
  const shape=x<0||x>=W?"eave":W%2===1&&x===c?"ridge":x<W/2?"rise":"fall";
  const h=x=>shape==="eave"?-.5:shape==="ridge"?-Math.abs(x):shape==="rise"?x:-x;
  const xx=shape==="ridge"?[-.5,0,.5]:[-.5,.5];
  for(let i=0;i<xx.length-1;i++){
   const a=xx[i],b=xx[i+1],ta=h(a),tb=h(b);
   for(let j=0;j<4;j++)m.prism(a,b,-.5+j*.25,-.25+j*.25,ta-.15,tb-.15,ta,tb,[9,9,9,9,3,j%2===0?7:8]);
   if(x>=0&&x<W&&(z===0||z===D-1))m.prism(a,b,z===0?-.42:-.5,z===0?.5:.42,-.5,-.5,Math.max(-.5,ta-.12),Math.max(-.5,tb-.12),2);
   if(z===-1||z===D)m.prism(a,b,z===-1?-.5:.39,z===-1?-.39:.5,ta-.20,tb-.20,ta-.10,tb-.10,3);
  }
  add(p,x,y,z,p.roof,m);
 }
 for(const p of profiles){
  const W=p.w,D=p.d,c=Math.floor(W/2);cells[p.id]={};
  for(let z=-1;z<=D;z++)for(let x=-1;x<=W;x++){
   const ry=13+Math.max(0,Math.min(x,W-1-x));
   for(let y=9;y<=ry;y++){
    if(y===ry){roof(p,x,y,z);continue;}
    if(x<0||x>=W||z<0||z>=D)continue;
    const edge=x===0||x===W-1||z===0||z===D-1;
    if(y<=12&&edge){
     if(z===0&&x===c&&y<=10)continue;
     if(y===10&&(((z===0||z===D-1)&&(x===2||x===W-3))||((x===0||x===W-1)&&z===Math.floor(D/2))))continue;
     wall(p,x,y,z,(x===0||x===W-1)&&(z===0||z===D-1)?"trunk":p.wall);
    }else if(y>=13&&(z===0||z===D-1))wall(p,x,y,z,p.wall);
   }
  }
 }
 const lua=["-- Generated by tools/generate_civic_prefabs.mjs","local T={names={},defs={},cells={},palettes={}}"];
 for(const p of profiles)lua.push(`T.palettes.${p.id}={${p.palette.map(c=>"{"+c.join(",")+"}").join(",")}}`);
 for(const d of defs)lua.push(`T.names[#T.names+1]="${d.name}"; T.defs.${d.name}={base="${d.base}",old="${d.old}",model="${d.model}",profile="${d.profile}"}`);
 for(const [id,rows] of Object.entries(cells)){lua.push(`T.cells.${id}={}`);for(const [key,name] of Object.entries(rows))lua.push(`T.cells.${id}["${key}"]="${name}"`);}
 lua.push("return T");
 return {models:[...models].map(([obj,name])=>({obj,name})),defs,cells,lua:lua.join("\n")+"\n"};
}
const prefab=makeCivic();
for(const m of prefab.models)writeFileSync("mods/lifecraft_world/models/lc_"+m.name+".obj",canopyFinish(m.name,entranceFinish(m.name,roofFinish(m.name,facadeFinish(m.name,architectureOBJ(m.obj))))));
writeFileSync("mods/lifecraft_world/civic_prefab_layout.lua",prefab.lua);
console.log(prefab.models.length+" reusable mesh sections; "+prefab.defs.length+" node variants");
