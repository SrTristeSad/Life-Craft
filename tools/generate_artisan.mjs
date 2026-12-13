// Original editable artisan mesh generator.
import {writeFileSync} from 'node:fs';
function model(key){
 const lines=["# Life Craft original artisan machine","o "+key,"vt 0.125 0.5","vt 0.375 0.5","vt 0.625 0.5","vt 0.875 0.5"];let n=0;
 function box(x1,y1,z1,x2,y2,z2,c){let p=[[x1,y1,z1],[x2,y1,z1],[x2,y2,z1],[x1,y2,z1],[x1,y1,z2],[x2,y1,z2],[x2,y2,z2],[x1,y2,z2]];for(let v of p)lines.push("v "+v.join(" "));for(let f of [[0,3,2],[0,2,1],[4,5,6],[4,6,7],[0,4,7],[0,7,3],[1,2,6],[1,6,5],[0,1,5],[0,5,4],[3,7,6],[3,6,2]])lines.push("f "+f.map(i=>`${n+i+1}/${c}`).join(" "));n+=8;}
 function lathe(x,z,rings,c,sides=12){let start=n;for(let [y,r] of rings)for(let i=0;i<sides;i++){let t=i*2*Math.PI/sides;lines.push("v "+[x+r*Math.cos(t),y,z+r*Math.sin(t)].map(q=>q.toFixed(4)).join(" "));n++;}for(let j=0;j<rings.length-1;j++)for(let i=0;i<sides;i++){let a=start+j*sides+i+1,b=start+j*sides+(i+1)%sides+1;for(let f of [[a,a+sides,b+sides],[a,b+sides,b]])lines.push("f "+f.map(i=>i+"/"+c).join(" "));}for(let j of [0,rings.length-1]){let k=start+j*sides+1;for(let i=1;i<sides-1;i++){let f=j===0?[k,k+i,k+i+1]:[k,k+i+1,k+i];lines.push("f "+f.map(i=>i+"/"+c).join(" "));}}}
 const base=()=>box(-4.5,-5,-4.1,4.5,-3.6,4.1,1);
 if(key==="keg"){lathe(0,0,[[-5,2.8],[-4,3.5],[-1.8,4.1],[1.8,4.1],[3.6,3.5],[4.3,2.9]],1);for(let y of [-3,2.4])lathe(0,0,[[y,3.9],[y+.65,3.9]],2);box(-.55,-1,-4.8,.55,0,-3.7,2);box(-.35,0,-4.7,.35,1,-4.2,3);lathe(0,0,[[4.3,1.1],[4.8,1.1]],3);}
 else if(key==="preserves_jar"){lathe(0,0,[[-5,2.8],[-4.5,3.5],[1.6,3.5],[2.6,2.5],[3,2.5]],4);lathe(0,0,[[3,2.7],[3.6,2.7]],2);box(-1.9,-2.5,-3.55,1.9,.6,-3.4,3);}
 else if(key==="mayonnaise_machine"){base();lathe(0,0,[[-3.6,3],[-2.8,3.6],[1.5,3.6],[2.3,3]],2);lathe(0,0,[[2.3,2.4],[3.3,2.4]],3);box(-.45,3.3,-.45,.45,4.5,.45,2);box(-2,4,-.35,2,4.5,.35,1);box(-1.8,-1,-3.7,1.8,.6,-3.5,4);}
 else if(key==="cheese_press"||key==="oil_maker"){base();for(let x of [-3.6,2.7])box(x,-3.6,-3,x+.9,4,3,1);box(-4,3.5,-3.4,4,4.4,3.4,1);lathe(0,0,[[-3.6,2.8],[-2.9,3.1],[-.5,3.1]],key==="cheese_press"?3:2);lathe(0,0,[[-.5,.5],[4.8,.5]],2);box(-2.5,4.3,-.35,2.5,4.8,.35,3);if(key==="oil_maker")box(-.6,-2,-4.7,.6,-1.3,-2.8,2);}
 else {base();for(let x of [-4,3])box(x,-3.6,-3.5,x+1,4.5,3.5,1);box(-4,3.6,-3.5,4,4.5,3.5,1);box(-3,-1.9,-3.3,3,-1.3,3.3,1);for(let z of [-2.4,2.4])box(-3,0,z,3,.7,z+.6,2);for(let x=-2.5;x<=2.5;x+=.5)box(x,-.1,-2.2,x+.12,.1,2.4,3);box(-2.8,-.35,-1.8,2.8,-.15,1.8,4);}
 return lines.join("\n")+"\n";
}
for(const key of ['mayonnaise_machine','cheese_press','preserves_jar','loom','oil_maker','keg'])writeFileSync('mods/lifecraft_life/models/lc_artisan_'+key+'.obj',model(key));
