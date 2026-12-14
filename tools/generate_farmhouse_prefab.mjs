// Original Life Craft farmhouse prefab, generated from the existing plan.
// Run from repository root: node tools/generate_farmhouse_prefab.mjs
import {writeFileSync} from 'node:fs';
import {architectureOBJ} from './architecture_obj.mjs';
function makeFarmhouse(){
 // Author the whole architectural shell in the existing house's coordinate
 // system. Bake bounded, reusable sections for Luanti's node-mesh renderer.
 const W=13,D=11,center=6,entries=new Map(),models=new Map(),bases={};
 const palette=[[237,218,179],[218,199,163],[119,81,51],[154,109,68],[110,114,105],[145,146,130],[177,81,54],[198,101,67],[145,59,45],[86,117,87],[114,144,102],[92,62,44]];
 const round=n=>String(Number(n.toFixed(5)));
 function mesh(){
  let lines=[],n=0;
  function prism(x1,x2,z1,z2,b1,b2,t1,t2,colors){
   const v=[[x1,b1,z1],[x2,b2,z1],[x2,t2,z1],[x1,t1,z1],[x1,b1,z2],[x2,b2,z2],[x2,t2,z2],[x1,t1,z2]];
   for(const p of v)lines.push("v "+p.map(round).join(" "));
   const faces=[[0,3,2,1],[4,5,6,7],[0,4,7,3],[1,2,6,5],[0,1,5,4],[3,7,6,2]];
   for(let k=0;k<faces.length;k++){
    const face=faces[k],color=Array.isArray(colors)?colors[k]:colors;
    for(const ix of [[face[0],face[1],face[2]],[face[0],face[2],face[3]]]){
     let a=v[ix[0]],b=v[ix[1]],c=v[ix[2]],u=b.map((x,i)=>x-a[i]),w=c.map((x,i)=>x-a[i]);
     const cross=[u[1]*w[2]-u[2]*w[1],u[2]*w[0]-u[0]*w[2],u[0]*w[1]-u[1]*w[0]];
     if(cross.reduce((x,y)=>x+y*y,0)>1e-12)lines.push("f "+ix.map(i=>`${n+i+1}/${color}`).join(" "));
    }
   }
   n+=8;
  }
  function box(x1,y1,z1,x2,y2,z2,c){if(x2>x1&&y2>y1&&z2>z1)prism(x1,x2,z1,z2,y1,y1,y2,y2,c);}
  function panel(side,u1,y1,u2,y2,depth,col){
   // outward depth: .43.. .5, local u along the wall.
   if(side==="front")box(u1,y1,-depth,u2,y2,-.43,col);
   if(side==="back")box(-u2,y1,.43,-u1,y2,depth,col);
   if(side==="left")box(-depth,y1,-u2,-.43,y2,-u1,col);
   if(side==="right")box(.43,y1,u1,depth,y2,u2,col);
  }
  function text(){
   const header=["# Original Life Craft farmhouse prefab section"];
   for(let i=0;i<palette.length;i++)header.push("vt "+round((i+.5)/palette.length)+" 0.5");
   return [...header,...lines].join("\n")+"\n";
  }
  return {box,prism,panel,text};
 }
 function add(dx,y,dz,base,m){
  const obj=m.text(),key=base+"\n"+obj;
  let name=models.get(key);
  if(!name){name="farmhouse_prefab_"+String(models.size+1).padStart(2,"0");models.set(key,name);bases[name]=base;}
  entries.set(`${dx}:${y}:${dz}`,name);
 }
 function roofY(dx){return 13+Math.max(0,Math.min(dx,W-1-dx));}
 function wall(dx,y,dz,base){
  const m=mesh(),corner=(dx===0||dx===W-1)&&(dz===0||dz===D-1);
  const minx=dx===0?-.43:-.5,maxx=dx===W-1?.43:.5,minz=dz===0?-.43:-.5,maxz=dz===D-1?.43:.5;
  // Continuous plaster planes and a low stone foundation.
  if(y===9){m.box(minx,-.5,minz,maxx,-.04,maxz,[5,5,5,5,5,6]);m.box(minx,-.04,minz,maxx,.5,maxz,1);}
  else m.box(minx,-.5,minz,maxx,.5,maxz,y>=13?2:1);
  const sides=[];
  if(dz===0)sides.push(["front",dx,W,[2,W-3],1]);
  if(dz===D-1)sides.push(["back",dx,W,[2,W-3],-1]);
  if(dx===0)sides.push(["left",dz,D,[Math.floor(D/2)],-1]);
  if(dx===W-1)sides.push(["right",dz,D,[Math.floor(D/2)],1]);
  for(const [side,index,length,windows,sign] of sides){
   const P=(a,b,c,d,depth,color)=>m.panel(side,a,b,c,d,depth,color);
   // Wrap continuous sill, waist and cornice around all elevations.
   if(y===9){P(-.5,-.5,.5,-.40,.50,5);P(-.5,-.08,.5,.04,.50,6);}
   if(y===11)P(-.5,-.5,.5,-.30,.5,3);
   if(y===12)P(-.5,.30,.5,.5,.5,3);
   if(y<=12&&corner){
    const edge=(index===0?-1:1)*sign;
    if(edge<0)P(-.5,-.5,-.20,.5,.5,3);else P(.20,-.5,.5,.5,.5,3);
   } else if(y<=12&&(index===4||index===length-5)&&!windows.includes(index)){
    P(-.13,-.5,.13,.5,.5,4);
   }
   // Recessed sage-green shutter leaves beside original transparent windows.
   if(y===10){
    for(const wi of windows){
     const du=(wi-index)*sign;
     if(Math.abs(du)===1){
      const a=du>0?.03:-.48,b=du>0?.48:-.03;
      P(a,-.44,b,.44,.48,3);
      P(a+.055,-.38,b-.055,.38,.495,10);
      for(let j=0;j<5;j++){const yy=-.31+j*.145;P(a+.065,yy,b-.065,yy+.035,.5,11);}
     }
    }
   }
   if(y===9&&windows.includes(index))P(-.46,.36,.46,.49,.62,4);
   if(y===11&&windows.includes(index))P(-.5,-.5,.5,-.28,.5,3);
   // Entry architrave without altering the two-cell door opening.
   if(side==="front"&&y<=10&&Math.abs(index-center)===1){
    const d=center-index;
    if(d>0)P(.25,-.5,.5,.5,.5,3);else P(-.5,-.5,-.25,.5,.5,3);
   }
   if(side==="front"&&y===11&&Math.abs(index-center)<=1)P(-.5,-.5,.5,-.22,.5,3);
   // Timber gable, continuous central king post.
   if(y>=13&&(side==="front"||side==="back")&&index===center)P(-.15,-.5,.15,.5,.5,3);
  }
  add(dx,y,dz,base,m);
 }
 function roof(dx,y,dz){
  const m=mesh();
  const shape=dx<0||dx>=W?"eave":dx===center?"ridge":dx<center?"rise":"fall";
  const h=x=>shape==="eave"?-.5:shape==="ridge"?-Math.abs(x):shape==="rise"?x:-x;
  const xs=shape==="ridge"?[-.5,0,.5]:[-.5,.5];
  for(let i=0;i<xs.length-1;i++){
   const a=xs[i],b=xs[i+1],ta=h(a),tb=h(b);
   // One continuous thin roof surface, with small courses along its length.
   for(let j=0;j<4;j++){
    const z1=-.5+j*.25,z2=z1+.25;
    m.prism(a,b,z1,z2,ta-.16,tb-.16,ta,tb,[9,9,9,9,12,j%2===0?7:8]);
    // Raised tile lip below the original roof plane, continuous at slope seams.
    m.prism(a,b,z1,z1+.045,ta-.19,tb-.19,ta-.04,tb-.04,9);
   }
   // Fill the triangular gable under the slope at the actual wall plane.
   if(dx>=0&&dx<W&&(dz===0||dz===D-1)){
    const z1=dz===0?-.43:-.5,z2=dz===0?.5:.43;
    m.prism(a,b,z1,z2,-.5,-.5,Math.max(-.5,ta-.13),Math.max(-.5,tb-.13),2);
   }
   // Fascia on the outer roof edge, keeping both eaves at the same pitch.
   if(dz===-1||dz===D){
    const z1=dz===-1?-.5:.40,z2=dz===-1?-.40:.5;
    m.prism(a,b,z1,z2,ta-.20,tb-.20,ta-.065,tb-.065,3);
   }
  }
  add(dx,y,dz,"roof_red",m);
 }
 for(let z=-1;z<=D;z++)for(let x=-1;x<=W;x++)for(let y=9;y<=19;y++){
  if(y===roofY(x)){roof(x,y,z);continue;}
  if(x<0||x>=W||z<0||z>=D)continue;
  const edge=x===0||x===W-1||z===0||z===D-1;
  if(y<=12&&edge){
   if(z===0&&x===center&&y<=10)continue;
   if(y===10&&(((z===0||z===D-1)&&(x===2||x===W-3))||((x===0||x===W-1)&&z===Math.floor(D/2))))continue;
   const corner=(x===0||x===W-1)&&(z===0||z===D-1);
   wall(x,y,z,corner?"trunk":"planks");
  }else if(y>=13&&y<roofY(x)&&(z===0||z===D-1))wall(x,y,z,"planks");
 }
 const out=[];
 for(const [key,name] of models){const obj=key.slice(key.indexOf("\n")+1);out.push({name,base:bases[name],obj});}
 let lua=["-- Generated by tools/generate_farmhouse_prefab.mjs; do not edit manually.","local F={names={},bases={},cells={}}","F.palette={"+palette.map(c=>"{"+c.join(",")+"}").join(",")+"}"];
 for(const m of out)lua.push(`F.names[#F.names+1]="${m.name}"; F.bases["${m.name}"]="${m.base}"`);
 for(const [key,name] of entries)lua.push(`F.cells["${key}"]="${name}"`);
 lua.push('function F.variant(dx,y,dz,base)','    local name=F.cells[dx..":"..y..":"..dz]','    return name and F.bases[name]==base and name or base','end','return F');
 return {models:out,lua:lua.join("\n")+"\n",count:entries.size};
}
const prefab=makeFarmhouse();
for(const m of prefab.models)writeFileSync("mods/lifecraft_world/models/lc_"+m.name+".obj",architectureOBJ(m.obj));
writeFileSync("mods/lifecraft_world/farmhouse_prefab_layout.lua",prefab.lua);
console.log(prefab.count+" cells; "+prefab.models.length+" reusable mesh sections");
