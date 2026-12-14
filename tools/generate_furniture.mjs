// Original editable furniture generator. Run from repository root.
import {writeFileSync} from 'node:fs';
function chestGeometry(key,box){
 const reinforced=key==="storage_chest_large";
 const w=reinforced?4.6:4.2,d=reinforced?4.1:3.1,top=reinforced?2.5:.65;
 box(-w,-5,-d,w,top-.65,d,1);
 box(-w-.16,top-.65,-d-.2,w+.16,top+.45,d+.2,2);
 box(-w+.18,top+.45,-d+.03,w-.18,top+.65,d-.03,1);
 for(let y of [-4.2,top-1.2])box(-w-.06,y,-d-.08,w+.06,y+.35,d+.08,2);
 for(let x of [-w+.5,w-.9])box(x,-4.75,-d-.14,x+.4,top+.5,d+.14,reinforced?7:2);
 for(let x of [-w+.2,w-.8])for(let z of [-d+.15,d-.75])box(x,-5,z,x+.6,-4.65,z+.6,2);
 box(-.65,top-1.25,-d-.24,.65,top-.25,-d-.04,reinforced?6:5);
 box(-.24,top-1.02,-d-.3,.24,top-.47,-d-.24,5);
 if(reinforced){for(let x of [-w+.75,w-1.25])for(let y of [-3.2,1.2])box(x,y,-d-.21,x+.3,y+.3,-d-.14,5);}
}
function benchGeometry(box){
 // Original timber bench with trestles, lower shelf, vise and hand tools.
 for(const x of [-4.5,3.25])for(const z of [-3.5,2.25])box(x,-5,z,x+1.25,1,z+1.25,2);
 box(-4.8,1,-3.9,4.8,2.4,3.9,1);
 box(-4.3,-2.8,-3.4,4.3,-1.6,3.4,2);
 box(-4.6,-.1,2.7,4.6,1,3.6,2);
 for(const x of [-3.6,-1.8,0,1.8,3.6])box(x,2.4,-3.7,x+.045,2.43,3.7,2);
 // Metal vise on the front right; wooden block and small hammer.
 box(2.9,2.4,-4.4,4.8,3.4,-1.3,7);
 box(3.1,3.4,-4.4,4.6,3.9,-3.7,6);
 box(3.1,3.4,-2.0,4.6,3.9,-1.3,6);
 box(3.7,2.75,-4.85,4,3.05,-4.35,5);
 box(-3.7,2.4,-2.3,-1.2,3.15,.3,1);
 box(-.7,2.4,1.2,1.7,2.75,1.6,2);
 box(1.25,2.4,.65,2.05,3.1,2.15,6);
}
function model(key){
 const lines=["# Original Life Craft furniture","o "+key]; for(let i=0;i<8;i++)lines.push("vt "+((i+.5)/8)+" 0.5");let n=0;
 function box(x1,y1,z1,x2,y2,z2,c){let p=[[x1,y1,z1],[x2,y1,z1],[x2,y2,z1],[x1,y2,z1],[x1,y1,z2],[x2,y1,z2],[x2,y2,z2],[x1,y2,z2]];for(let v of p)lines.push("v "+v.join(" "));for(let face of [[0,3,2],[0,2,1],[4,5,6],[4,6,7],[0,4,7],[0,7,3],[1,2,6],[1,6,5],[0,1,5],[0,5,4],[3,7,6],[3,6,2]])lines.push("f "+face.map(i=>`${n+i+1}/${c}`).join(" "));n+=8;}
 function lathe(x,z,rings,c,sides=12){let start=n;for(let [y,r] of rings)for(let i=0;i<sides;i++){let t=i*2*Math.PI/sides;lines.push("v "+[x+r*Math.cos(t),y,z+r*Math.sin(t)].map(q=>q.toFixed(4)).join(" "));n++;}for(let j=0;j<rings.length-1;j++)for(let i=0;i<sides;i++){let a=start+j*sides+i+1,b=start+j*sides+(i+1)%sides+1;for(let f of [[a,a+sides,b+sides],[a,b+sides,b]])lines.push("f "+f.map(i=>i+"/"+c).join(" "));}for(let j of [0,rings.length-1]){let k=start+j*sides+1;for(let i=1;i<sides-1;i++){let f=j===0?[k,k+i,k+i+1]:[k,k+i+1,k+i];lines.push("f "+f.map(i=>i+"/"+c).join(" "));}}}
 const legs=(r,h)=>{for(let x of [-r,r-1])for(let z of [-r,r-1])box(x,-5,z,x+1,h,z+1,2)};
 if(key==="wooden_chair"){legs(3.6,-1);box(-3.8,-1,-3.8,3.8,0,3.8,1);box(-3.1,0,-3.1,3.1,.35,2.9,3);for(let x of [-3.6,2.6])box(x,-1,2.3,x+1,4.8,3.6,2);box(-3.6,3.7,2.4,3.6,4.8,3.6,1);box(-3.3,4.35,2.25,3.3,4.65,2.4,2);for(let x of [-2,-.4,1.2])box(x,.2,2.6,x+.65,3.7,3.3,1);}
 else if(key==="wooden_table"){legs(4,1.5);box(-4.6,1.5,-4.6,4.6,2.7,4.6,1);for(let x of [-3.7,-1.8,0,1.8,3.7])box(x,2.7,-4.3,x+.05,2.73,4.3,2);for(let z of [-3.8,3.2])box(-3.8,.4,z,3.8,1.5,z+.6,2);for(let x of [-3.8,3.2])box(x,.4,-3.2,x+.6,1.5,3.2,2);}
 else if(key==="bed"){for(let x of [-4.4,3.4])for(let z of [-4.7,3.7])box(x,-5,z,x+1,-1.6,z+1,2);box(-4.4,-3.8,-4.8,4.4,-1.6,4.8,1);box(-4.2,-1.6,-4.5,4.2,.1,4.5,4);box(-4.25,.1,-4.5,4.25,.55,.5,3);for(let x of [-3.5,0,3.5])box(x,.55,-4.4,x+.06,.58,.4,4);box(-2.8,.1,1,2.8,1.2,3.5,4);box(-4.4,-1.6,3.6,4.4,4.6,4.8,2);box(-4.1,3.5,3.5,4.1,4.2,3.6,1);box(-4.2,4.2,3.6,4.2,4.6,4.8,1);box(-4.25,.1,-4.45,4.25,.55,-4.12,2);}
 else if(key==="rug"){box(-4.8,-5,-4.8,4.8,-4.7,4.8,3);box(-4.4,-4.7,-4.4,4.4,-4.67,4.4,4);box(-3.8,-4.67,-3.8,3.8,-4.64,3.8,3);for(let i=-3;i<=3;i++){box(i-.3,-4.64,-.7,i+.3,-4.61,.7,5);for(let z of [-3.65,3.35])box(i-.17,-4.64,z,i+.17,-4.61,z+.3,4);}}
 else if(key==="floor_lamp"){lathe(0,0,[[-5,2.6],[-4.7,3],[-4,2.3]],5);lathe(0,0,[[-4,.45],[-3.8,.58],[-3.5,.58],[-3.3,.45],[1.3,.45],[1.45,.58],[1.6,.58],[2,.45]],2);lathe(0,0,[[1.6,2.5],[1.72,2.5],[1.82,2.43]],5);lathe(0,0,[[1.82,2.43],[4.66,1.5]],4);lathe(0,0,[[4.66,1.5],[4.8,1.45]],5);lathe(0,0,[[4.8,.4],[4.95,.4]],5);}
 else if(key==="cabinet"){box(-4.3,-5,-3.5,4.3,4.2,3.5,2);box(-4.5,4.2,-3.7,4.5,4.8,3.7,1);for(let x of [-4,.15]){box(x,-3.8,-3.6,x+3.85,3.8,-3.4,1);box(x+.35,-3.3,-3.65,x+3.5,3.3,-3.6,2);}for(let x of [-.65,.65])lathe(x,-3.8,[[-.25,.22],[.3,.22]],5,8);box(-4.3,-5,-3.65,4.3,-4.35,3.65,1);for(let x of [-4,.15]){box(x+.35,-.12,-3.76,x+3.5,.12,-3.65,1);box(x+.35,-3.3,-3.75,x+.55,3.3,-3.65,1);box(x+3.3,-3.3,-3.75,x+3.5,3.3,-3.65,1);}}
 else if(key==="storage_chest"||key==="storage_chest_large")chestGeometry(key,box);
 else if(key==="workbench")benchGeometry(box);
 else if(key==="stove"){box(-4.8,-5,-4.5,4.8,3.5,4.5,6);box(-4.8,3.5,-4.5,4.8,3.9,4.5,7);box(-4.6,3.9,3.2,4.6,4.8,4.5,6);box(-3.9,-3.7,-4.55,3.9,1.1,-4.5,8);box(-3.2,-2.8,-4.6,3.2,.3,-4.55,7);box(-2.7,.6,-4.75,2.7,.9,-4.5,5);for(let x of [-2.4,2.4])for(let z of [-2,1.2]){lathe(x,z,[[3.9,1.45],[4.08,1.45]],8);lathe(x,z,[[4.08,1.05],[4.16,1.05]],6);lathe(x,z,[[4.16,.72],[4.22,.72]],8);}for(let x of [-2.7,0,2.7])box(x-.35,2,-4.8,x+.35,2.8,-4.5,5);}
 else throw Error(key);
 return lines.join("\n")+"\n";
}
for(const key of ["wooden_chair","wooden_table","bed","rug","floor_lamp","cabinet","stove","storage_chest","storage_chest_large","workbench"])writeFileSync('mods/lifecraft_life/models/lc_furniture_'+key+'.obj',model(key));
