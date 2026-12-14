// Original commercial prefab generator. Run from repository root.
// node tools/generate_town_prefabs.mjs
import {writeFileSync} from 'node:fs';
import {architectureOBJ} from './architecture_obj.mjs';
import {facadeFinish} from './facade_finish.mjs';
import {roofFinish} from './roof_finish.mjs';
import {entranceFinish} from './entrance_finish.mjs';
import {canopyFinish} from './canopy_finish.mjs';
function makeTown(){
 const profiles=[
  {id:"general_store",w:13,d:10,wall:"plaster",roof:"roof_red",kind:"store",palette:[[236,218,182],[218,198,159],[64,99,116],[104,143,152],[123,118,103],[165,158,137],[173,80,53],[198,101,68],[121,60,46],[66,91,97],[233,188,89],[246,238,211]]},
  {id:"blacksmith",w:12,d:10,wall:"stone_brick",roof:"roof_dark",kind:"smith",palette:[[138,143,134],[119,125,118],[69,69,66],[95,99,94],[91,96,91],[161,162,148],[70,89,102],[92,112,124],[52,66,77],[56,62,65],[217,163,79],[214,215,205]]},
  {id:"inn",w:15,d:12,wall:"planks",roof:"roof_red",kind:"inn",palette:[[197,145,89],[177,120,72],[109,75,49],[142,99,61],[116,113,97],[162,154,131],[152,72,50],[179,91,60],[106,50,39],[68,108,86],[226,176,83],[243,218,169]]},
 ];
 const meshes=new Map(),nodes=new Map(),records=[],cells={};
 const round=n=>String(Number(n.toFixed(5)));
 function mesh(){
  let lines=[],n=0;
  function poly(v,faces){
   for(const p of v)lines.push("v "+p.map(round).join(" "));
   for(const [face,c] of faces)for(let k=1;k<face.length-1;k++){
    const ix=[face[0],face[k],face[k+1]],a=v[ix[0]],b=v[ix[1]],d=v[ix[2]];
    const u=b.map((q,i)=>q-a[i]),w=d.map((q,i)=>q-a[i]),cross=[u[1]*w[2]-u[2]*w[1],u[2]*w[0]-u[0]*w[2],u[0]*w[1]-u[1]*w[0]];
    if(cross.reduce((q,x)=>q+x*x,0)>1e-12)lines.push("f "+ix.map(i=>`${n+i+1}/${c}`).join(" "));
   }
   n+=v.length;
  }
  function prism(x1,x2,z1,z2,b1,b2,t1,t2,color){
   if(x2<=x1||z2<=z1)return;
   const v=[[x1,b1,z1],[x2,b2,z1],[x2,t2,z1],[x1,t1,z1],[x1,b1,z2],[x2,b2,z2],[x2,t2,z2],[x1,t1,z2]];
   const f=[[0,3,2,1],[4,5,6,7],[0,4,7,3],[1,2,6,5],[0,1,5,4],[3,7,6,2]];
   poly(v,f.map((a,i)=>[a,Array.isArray(color)?color[i]:color]));
  }
  function box(x1,y1,z1,x2,y2,z2,c){if(y2>y1)prism(x1,x2,z1,z2,y1,y1,y2,y2,c);}
  function panel(side,u1,y1,u2,y2,depth,c){
   if(side==="front")box(u1,y1,-depth,u2,y2,-.42,c);
   if(side==="back")box(-u2,y1,.42,-u1,y2,depth,c);
   if(side==="left")box(-depth,y1,-u2,-.42,y2,-u1,c);
   if(side==="right")box(.42,y1,u1,depth,y2,u2,c);
  }
  function frontPolygon(points,z1,z2,c){
   // Ordered clockwise from the front. Extruded solid pictograms.
   let v=points.map(([x,y])=>[x,y,z1]).concat(points.map(([x,y])=>[x,y,z2]));
   const k=points.length,front=Array.from({length:k},(_,i)=>i);
   let f=[[front,c],[front.map(i=>2*k-1-i),c]];
   for(let i=0;i<k;i++){let j=(i+1)%k;f.push([[j,i,i+k,j+k],c]);}
   poly(v,f);
  }
  function awning(color){
   // Slightly sloping canvas, attached above head height, beyond the wall.
   let v=[[-.5,-.37,-1.08],[.5,-.37,-1.08],[.5,-.29,-1.08],[-.5,-.29,-1.08],[-.5,-.06,-.42],[.5,-.06,-.42],[.5,.02,-.42],[-.5,.02,-.42]];
   poly(v,[[[0,3,2,1],color],[[4,5,6,7],color],[[0,4,7,3],color],[[1,2,6,5],color],[[0,1,5,4],color],[[3,7,6,2],color]]);
   box(-.5,-.48,-1.08,.5,-.36,-1.02,color);
  }
  function text(){
   let header=["# Original Life Craft commercial prefab section"];
   for(let i=0;i<12;i++)header.push("vt "+round((i+.5)/12)+" 0.5");
   return [...header,...lines].join("\n")+"\n";
  }
  return {box,prism,panel,frontPolygon,awning,text};
 }
 function oldVariant(p,x,y,z,base){
  const c=Math.floor(p.w/2);
  if(base===p.roof){
   const shape=x<0||x>=p.w?"eave":p.w%2&&x===c?"ridge":x<p.w/2?"rise":"fall";
   return base+"_"+shape;
  }
  if(base===p.wall&&z===0){
   if(y<=10&&y>=9&&x===c-1)return base+"_jamb_left";
   if(y<=10&&y>=9&&x===c+1)return base+"_jamb_right";
   if(y===11&&Math.abs(x-c)<=1)return base+"_lintel";
  }
  return base;
 }
 function add(p,x,y,z,base,m){
  const obj=m.text();
  let model=meshes.get(obj);
  if(!model){model="town_section_"+String(meshes.size+1).padStart(3,"0");meshes.set(obj,model);}
  const old=oldVariant(p,x,y,z,base),key=[p.id,base,old,model].join(":");
  let name=nodes.get(key);
  if(!name){
   name="town_prefab_"+String(nodes.size+1).padStart(3,"0");nodes.set(key,name);
   records.push({name,base,old,model,profile:p.id});
  }
  cells[p.id][`${x}:${y}:${z}`]=name;
 }
 function wall(p,x,y,z,base){
  const m=mesh(),W=p.w,D=p.d,c=Math.floor(W/2);
  const corner=(x===0||x===W-1)&&(z===0||z===D-1);
  const a=x===0?-.42:-.5,b=x===W-1?.42:.5,d=z===0?-.42:-.5,e=z===D-1?.42:.5;
  if(y===9){
   m.box(a,-.5,d,b,-.08,e,5);m.box(a,-.08,d,b,.5,e,1);
  }else{
   m.box(a,-.5,d,b,.5,e,y>=13?2:1);
  }
  const sides=[];
  if(z===0)sides.push(["front",x,W,[2,W-3],1]);
  if(z===D-1)sides.push(["back",x,W,[2,W-3],-1]);
  if(x===0)sides.push(["left",z,D,[Math.floor(D/2)],-1]);
  if(x===W-1)sides.push(["right",z,D,[Math.floor(D/2)],1]);
  for(const [side,index,length,windows,sign] of sides){
   const P=(u1,y1,u2,y2,depth,col)=>m.panel(side,u1,y1,u2,y2,depth,col);
   if(y===9){P(-.5,-.5,.5,-.37,.48,5);P(-.5,-.11,.5,.025,.49,6);}
   if(y===11)P(-.5,-.5,.5,-.36,.49,3);
   if(y===12)P(-.5,.31,.5,.5,.50,3);
   if(y<=12&&corner){
    const edge=(index===0?-1:1)*sign;
    if(edge<0)P(-.5,-.5,-.23,.5,.50,3);else P(.23,-.5,.5,.5,.50,3);
   }
   if(p.kind==="smith"){
    // Broad masonry courses and offset joints, not cube-per-stone tiles.
    for(let j=0;j<3;j++){
     let yy=-.5+j/3;
     if(y!==9||yy>=-.08)P(-.5,yy,.5,yy+.023,.435,5);
     const u=((j+y)%2===0?-.23:.21);
     if(y!==9||yy>=-.08)P(u,yy,u+.024,Math.min(.5,yy+.333),.437,5);
    }
   }else if(p.kind==="inn"&&y>=10&&y<=12){
    // Horizontal clapboard lines, alternating warm timber on each course.
    for(let j=0;j<5;j++){
     let yy=-.5+j*.20;
     P(-.5,yy,.5,yy+.018,.455,2);
     P(-.5,yy+.018,.5,yy+.055,.45,4);
    }
   }
   if(y===10){
    for(const wi of windows){
     const du=(wi-index)*sign;
     if(Math.abs(du)===1){
      let l=du>0?.045:-.49,r=du>0?.49:-.045;
      P(l,-.43,r,.43,.48,3);
      P(l+.05,-.37,r-.05,.37,.495,10);
      for(let j=0;j<4;j++)P(l+.06,-.30+j*.18,r-.06,-.27+j*.18,.50,4);
     }
    }
   }
   if(y===9&&windows.includes(index))P(-.5,.34,.5,.49,.50,4);
   if(y===11&&windows.includes(index))P(-.5,-.5,.5,-.29,.50,3);
   if(side==="front"&&y<=10&&Math.abs(index-c)===1){
    if(index<c)P(.24,-.5,.5,.5,.50,3);else P(-.5,-.5,-.24,.5,.50,3);
   }
   if(side==="front"&&y===11&&Math.abs(index-c)<=1)P(-.5,-.5,.5,-.23,.50,3);
   if(y>=13&&(side==="front"||side==="back")&&index===c)P(-.11,-.5,.11,.5,.49,3);
  }
  if(z===0&&y===11&&p.kind==="store"&&Math.abs(x-c)<=3)m.awning(x%2===0?3:12);
  // Physical signs, no floating labels. Each shape identifies its profession.
  if(z===0&&y===12&&Math.abs(x-c)<=1){
   m.box(-.5,-.29,-.57,.5,.25,-.42,3);
   m.box(-.5,-.24,-.59,.5,.20,-.57,10);
   if(x===c){
    const P=(points,c)=>m.frontPolygon(points,-.63,-.59,c);
    if(p.kind==="store"){
     m.box(-.022,-.20,-.64,.022,.17,-.59,11);
     for(let j=0;j<3;j++){const y=-.11+j*.10;P([[-.02,y],[-.16,y+.04],[-.15,y+.11],[-.02,y+.055]],11);P([[.02,y],[.02,y+.055],[.15,y+.11],[.16,y+.04]],11);}
    }else if(p.kind==="smith"){
     P([[-.30,.12],[-.11,-.035],[.11,-.035],[.28,.10],[.28,.15],[-.30,.15]],12);
     m.box(-.075,-.16,-.64,.075,-.03,-.59,12);
     m.box(-.19,-.21,-.64,.19,-.145,-.59,12);
    }else{
     m.box(-.17,-.19,-.63,.16,.14,-.59,11);
     m.box(-.19,.10,-.64,.18,.15,-.59,12);
     m.box(.15,.02,-.63,.27,.10,-.59,11);
     m.box(.22,-.12,-.63,.27,.08,-.59,11);
     m.box(.15,-.15,-.63,.27,-.10,-.59,11);
    }
   }
  }
  add(p,x,y,z,base,m);
 }
 function roof(p,x,y,z){
  const m=mesh(),W=p.w,D=p.d,c=Math.floor(W/2);
  const shape=x<0||x>=W?"eave":W%2&&x===c?"ridge":x<W/2?"rise":"fall";
  const height=t=>shape==="eave"?-.5:shape==="ridge"?-Math.abs(t):shape==="rise"?t:-t;
  const xs=shape==="ridge"?[-.5,0,.5]:[-.5,.5];
  for(let i=0;i<xs.length-1;i++){
   const a=xs[i],b=xs[i+1],ta=height(a),tb=height(b);
   for(let j=0;j<4;j++){
    const lo=-.5+j*.25,hi=lo+.25;
    m.prism(a,b,lo,hi,ta-.15,tb-.15,ta,tb,[9,9,9,9,3,j%2===0?7:8]);
   }
   if(x>=0&&x<W&&(z===0||z===D-1)){
    m.prism(a,b,z===0?-.42:-.5,z===0?.5:.42,-.5,-.5,Math.max(-.5,ta-.12),Math.max(-.5,tb-.12),2);
   }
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
 const models=[...meshes].map(([obj,name])=>({obj,name}));
 const lua=["-- Generated by tools/generate_town_prefabs.mjs","local T={names={},defs={},cells={},palettes={}}"];
 for(const p of profiles)lua.push(`T.palettes.${p.id}={${p.palette.map(c=>"{"+c.join(",")+"}").join(",")}}`);
 for(const r of records)lua.push(`T.names[#T.names+1]="${r.name}"; T.defs.${r.name}={base="${r.base}",old="${r.old}",model="${r.model}",profile="${r.profile}"}`);
 for(const [id,rows] of Object.entries(cells)){
  lua.push(`T.cells.${id}={}`);
  for(const [key,name] of Object.entries(rows))lua.push(`T.cells.${id}["${key}"]="${name}"`);
 }
 lua.push("-- Additional civic buildings and residences retain separate generated IDs.\nlocal extension=dofile((core and core.get_modpath(\"lifecraft_world\") or \"mods/lifecraft_world\")..\"/civic_prefab_layout.lua\")\nfor _,name in ipairs(extension.names) do\n    T.names[#T.names+1]=name\n    T.defs[name]=extension.defs[name]\nend\nfor id,cells in pairs(extension.cells) do T.cells[id]=cells end\nfor id,palette in pairs(extension.palettes) do T.palettes[id]=palette end");
 lua.push('function T.variant(id,dx,y,dz,base)','    local cells=T.cells[id]','    local name=cells and cells[dx..":"..y..":"..dz]','    return name and T.defs[name].base==base and name or base','end','return T');
 return {models,records,cells,lua:lua.join("\n")+"\n"};
}
const prefab=makeTown();
for(const m of prefab.models)writeFileSync("mods/lifecraft_world/models/lc_"+m.name+".obj",canopyFinish(m.name,entranceFinish(m.name,roofFinish(m.name,facadeFinish(m.name,architectureOBJ(m.obj))))));
writeFileSync("mods/lifecraft_world/town_prefab_layout.lua",prefab.lua);
console.log(prefab.models.length+" meshes; "+prefab.records.length+" node variants");
