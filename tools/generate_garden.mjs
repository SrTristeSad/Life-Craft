// Original static garden models. No third-party assets or dependencies.
import {readFileSync,writeFileSync} from "node:fs";
function gardenModel(id){
 const lines=["# Life Craft original garden mesh: "+id],v=[]; let n=0;
 const fix=x=>Number(x.toFixed(6)).toString();
 function tri(a,b,c,color,center){
    let u=b.map((x,i)=>x-a[i]),w=c.map((x,i)=>x-a[i]);
    let norm=[u[1]*w[2]-u[2]*w[1],u[2]*w[0]-u[0]*w[2],u[0]*w[1]-u[1]*w[0]],len=Math.hypot(...norm);
    if(len<1e-9)return;
    if(center&&norm.reduce((s,x,i)=>s+x*(a[i]-center[i]),0)<0){[b,c]=[c,b];norm=norm.map(x=>-x);}
    norm=norm.map(x=>x/len);
    for(const p of [a,b,c]){
       lines.push("v "+p.map(fix).join(" "),"vt "+fix((color+.5)/10)+" 0.5","vn "+norm.map(fix).join(" "));
    }
    lines.push("f "+[n+1,n+2,n+3].map(i=>i+"/"+i+"/"+i).join(" "));n+=3;
 }
 function quad(a,b,c,d,color,center){tri(a,b,c,color,center);tri(a,c,d,color,center);}
 function box(x1,y1,z1,x2,y2,z2,color){
    const p=[[x1,y1,z1],[x2,y1,z1],[x2,y2,z1],[x1,y2,z1],[x1,y1,z2],[x2,y1,z2],[x2,y2,z2],[x1,y2,z2]],center=[(x1+x2)/2,(y1+y2)/2,(z1+z2)/2];
    for(const q of [[0,1,2,3],[4,5,6,7],[0,4,7,3],[1,5,6,2],[0,1,5,4],[3,2,6,7]])quad(...q.map(i=>p[i]),color,center);
 }
 function ring(x,y,z,r,sides){return Array.from({length:sides},(_,i)=>[x+r*Math.cos(i*2*Math.PI/sides),y,z+r*Math.sin(i*2*Math.PI/sides)])}
 function frustum(x,z,y1,y2,r1,r2,color,sides=8,topColor=color){
    let a=ring(x,y1,z,r1,sides),b=ring(x,y2,z,r2,sides),center=[x,(y1+y2)/2,z];
    for(let i=0;i<sides;i++){
      let j=(i+1)%sides;quad(a[i],a[j],b[j],b[i],color,center);
      tri([x,y1,z],a[j],a[i],color,center);
      tri([x,y2,z],b[i],b[j],topColor,center);
    }
 }
 function leaf(x,y,z,rx,ry,rz,color){
    const p=[[x+rx,y,z],[x,y,z+rz],[x-rx,y,z],[x,y,z-rz],[x,y+ry,z],[x,y-ry,z]],center=[x,y,z];
    for(let i=0;i<4;i++){let j=(i+1)%4;tri(p[i],p[j],p[4],color,center);tri(p[j],p[i],p[5],color,center)}
 }
 function flower(x,z,base,top,color){
    frustum(x,z,base,top,.014,.012,4,5);
    leaf(x-.037,base+(top-base)*.45,z,.062,.027,.035,4);
    leaf(x+.039,base+(top-base)*.65,z+.02,.06,.023,.034,4);
    for(let k=0;k<5;k++){
      let a=k*2*Math.PI/5;
      leaf(x+.045*Math.cos(a),top,z+.045*Math.sin(a),.047,.028,.047,color);
    }
    leaf(x,top+.013,z,.035,.025,.035,6);
 }
 if(id==="garden_flowerpot"){
    frustum(0,0,-.5,-.18,.15,.215,0,10,3);
    frustum(0,0,-.21,-.15,.225,.225,0,10,3);
    flower(-.085,-.025,-.15,.17,5);flower(.075,.043,-.15,.24,5);flower(.015,-.078,-.15,.1,6);
 }else if(id==="garden_planter"){
    box(-.45,-.5,-.24,.45,-.14,.24,1);
    box(-.46,-.2,-.26,.46,-.12,.26,2);
    box(-.40,-.125,-.20,.40,-.11,.20,3);
    for(const x of [-.33,-.11,.11,.33]){box(x-.025,-.5,-.265,x+.025,-.13,-.241,2);flower(x,0,-.11,.18+(x<0?.05:0),5);flower(x+.032,.11,-.11,.10,6);}
 }else if(id==="garden_hedge"){
    box(-.48,-.5,-.21,.48,-.35,.21,2);
    for(let i=0;i<5;i++){
      const x=-.4+i*.2;leaf(x,-.1,0,.1,.36,.29,4);
      leaf(x,-.23,.15,.10,.23,.15,4);leaf(x,-.22,-.15,.10,.23,.15,4);
      leaf(x,.16,0,.10,.12,.16,4);
      if(i%2===0)leaf(x,.11,-.18,.043,.041,.043,5);
    }
 }else if(id==="garden_bench"){
    for(const x of [-.35,.35]){
      box(x-.055,-.5,-.19,x+.055,-.13,.19,2);
      box(x-.055,-.13,.15,x+.055,.38,.22,2);
    }
    for(const z of [-.15,0,.15])box(-.46,-.16,z-.062,.46,-.085,z+.062,1);
    for(const y of [.08,.24])box(-.46,y,.145,.46,y+.1,.21,1);
 }else if(id==="garden_fence"){
    box(-.5,-.26,-.045,.5,-.18,.045,9);box(-.5,.12,-.045,.5,.20,.045,9);
    for(const x of [-.46,-.23,0,.23,.46]){
      box(x-.024,-.5,-.035,x+.024,.32,.035,9);
      frustum(x,0,.30,.43,.039,0,9,4);
    }
 }else if(id==="garden_birdbath"){
    frustum(0,0,-.5,-.4,.24,.21,7,12);
    frustum(0,0,-.4,.11,.09,.12,7,12);
    frustum(0,0,.09,.23,.15,.33,7,12,8);
    let outer=ring(0,.27,0,.33,12),inner=ring(0,.23,0,.28,12);
    for(let i=0;i<12;i++){let j=(i+1)%12;quad(outer[i],outer[j],inner[j],inner[i],7);}
 }else throw Error(id);
 return lines.join("\n")+"\n";
}
for(const id of ["garden_flowerpot","garden_planter","garden_hedge","garden_bench","garden_fence","garden_birdbath"]){
 const path="mods/lifecraft_life/models/lc_"+id+".obj";
 const data=gardenModel(id);
 if(process.argv.includes("--check")){
   if(readFileSync(path,"utf8")!==data) throw Error("Asset differs: "+id);
 }else writeFileSync(path,data);
 console.log(id+": "+data.split("\n").filter(x=>x.startsWith("f ")).length+" triangles");
}
