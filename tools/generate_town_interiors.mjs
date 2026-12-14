// Original editable town interior mesh generator. Run from repository root.
import {writeFileSync} from 'node:fs';
function model(key){
 const lines=["# Original Life Craft town interior","o "+key];for(let i=0;i<12;i++)lines.push("vt "+((i+.5)/12)+" 0.5");let n=0;
 function box(x1,y1,z1,x2,y2,z2,c){const verts=[[x1,y1,z1],[x2,y1,z1],[x2,y2,z1],[x1,y2,z1],[x1,y1,z2],[x2,y1,z2],[x2,y2,z2],[x1,y2,z2]];for(const v of verts)lines.push("v "+v.join(" "));for(const f of [[0,3,2],[0,2,1],[4,5,6],[4,6,7],[0,4,7],[0,7,3],[1,2,6],[1,6,5],[0,1,5],[0,5,4],[3,7,6],[3,6,2]])lines.push("f "+f.map(i=>`${n+i+1}/${c}`).join(" "));n+=8;}
 function lathe(x,z,rings,c,sides=10){let start=n;for(const [y,r] of rings)for(let i=0;i<sides;i++){let t=i*2*Math.PI/sides;lines.push("v "+[x+r*Math.cos(t),y,z+r*Math.sin(t)].map(q=>q.toFixed(4)).join(" "));n++;}for(let j=0;j<rings.length-1;j++)for(let i=0;i<sides;i++){let a=start+j*sides+i+1,b=start+j*sides+(i+1)%sides+1;for(const f of [[a,a+sides,b+sides],[a,b+sides,b]])lines.push("f "+f.map(i=>i+"/"+c).join(" "));}for(const j of [0,rings.length-1]){let k=start+j*sides+1;for(let i=1;i<sides-1;i++){let f=j===0?[k,k+i,k+i+1]:[k,k+i+1,k+i];lines.push("f "+f.map(i=>i+"/"+c).join(" "));}}}
 function table(top){const underside=top-1.4;box(-4.5,underside,-4.2,4.5,top,4.2,1);for(const x of [-4,2.6])for(const z of [-3.6,2.2])box(x,-5,z,x+1.4,underside,z+1.4,2);}
 function shelving(frame=1){for(const x of [-4.6,3.7])box(x,-5,-3.4,x+.9,8.8,3.4,frame);for(const y of [-4.5,.3,5.4,8.2])box(-4.6,y,-3.4,4.6,y+1.1,3.4,frame);box(-3.7,-3.4,2.8,3.7,8.2,3.4,2);}
 function jar(x,y,z,c){lathe(x,z,[[y,.8],[y+.3,1],[y+1.7,1],[y+2,.65]],c);lathe(x,z,[[y+2,.7],[y+2.3,.7]],5);}
 function bed(c,foot=false){
  // Two separate node-sized sections: contiguous frame, mattress and blanket.
  const z1=foot?-4.6:-5,z2=foot?5:3.6;
  for(const x of [-4.3,3.3]){const z=foot?-4.5:3.5;box(x,-5,z,x+1,-3,z+1,2);}
  box(-4.3,-3.8,z1,4.3,-3,foot?5:4.6,1);
  box(-4.2,-3,z1,4.2,-.8,z2,4);
  box(-4.2,-.8,z1,4.2,-.3,foot?5:.9,c);
  if(!foot){box(-3.1,-.8,1.3,3.1,.4,3.5,4);box(-4.3,-3,3.6,4.3,4.2,4.6,2);box(-3.9,3.2,3.5,3.9,3.6,3.6,1);}
  else box(-4.3,-3,-4.6,4.3,.1,-4.1,2);
 }
 if(["shop_shelf","pantry_shelf","residence_bookcase"].includes(key)){shelving();for(const y of [-3.4,1.4,6.5]){if(key==="residence_bookcase"){for(let i=0;i<5;i++){let x=-3.2+i*1.3;box(x,y,-2.4,x+1.05,Math.min(y+2.5,8.15),1.6,[3,6,7,10,11][i]);box(x+.15,y+.3,-2.45,x+.9,y+.5,-2.4,4);}}else if(y<6){jar(-2,y,0,key==="pantry_shelf"?10:7);jar(1.3,y,.3, key==="pantry_shelf"?3:4);if(key==="pantry_shelf"){box(-.65,y,-2.8,.35,y+.85,-1.4,1);box(-.55,y+.85,-2.7,.25,y+1.65,-1.5,10);}if(key==="shop_shelf"){box(-.65,y,-2.8,.35,y+1.55,-1.4,10);box(-.65,y+1.55,-2.8,.35,y+1.75,-1.4,4);box(-.45,y+.45,-2.85,.15,y+1.05,-2.8,4);}}else{box(-2.8,y,-2.1,2.8,8.1,2.1,key==="pantry_shelf"?10:7);}}}
 else if(key==="medicine_cabinet"){box(-4.6,-5,-3.2,4.6,.6,3.2,4);for(const x of [-4.6,3.4])box(x,.6,-3.2,x+1.2,8.6,3.2,7);for(const y of [3.9,8.2])box(-4.6,y,-3.2,4.6,y+.9,3.2,4);for(const y of [.6,4.8]){jar(-2,y,0,6);jar(1.1,y,.5,8);}box(-.3,-2,-3.3,.3,-1.3,-3.2,5);for(const y of [.6,4.8]){box(-.55,y,-2.7,.55,y+1.3,-1.2,4);box(-.45,y+.5,-2.75,.45,y+.8,-2.7,6);}}
 else if(key==="supply_crate"||key==="residence_trunk"){let trunk=key==="residence_trunk";box(-4.3,-5,-3.6,4.3,trunk?-.8:1.7,3.6,1);for(const x of [-3.2,2.3])box(x,-5,-3.9,x+.9,trunk?1.1:2.1,3.9,2);box(-4.5,trunk?-.8:1.7,-3.8,4.5,trunk?1:2.5,3.8,2);if(trunk)box(-1,-1.4,-4.2,1,.2,-3.8,5);else for(const y of [-4.3,.2])box(-4.7,y,-3.9,4.7,y+.7,3.9,2);}
 else if(key==="smith_anvil"){box(-3.4,-5,-3,3.4,-3.7,3,8);box(-1.9,-3.7,-1.8,1.9,.1,1.8,8);box(-4.2,.1,-2.3,3.1,2.1,2.3,9);box(3.1,.5,-1.3,4.7,1.8,1.3,9);box(-3,2.1,-2,2.3,2.9,2,6);box(-3.15,2.65,-2.15,2.45,2.9,-2,9);box(-3.15,2.65,2,2.45,2.9,2.15,9);box(-2.35,-3.7,-2.1,2.35,-3.2,2.1,9);}
 else if(key==="smith_forge"){box(-4.8,-5,-4.8,4.8,-.5,4.8,3);for(const x of [-4.8,3])box(x,-.5,-4.8,x+1.8,2.8,4.8,3);box(-3,-.5,2.8,3,3.8,4.8,3);box(-2.4,-.5,-2.8,2.4,.3,2.2,10);for(const x of [-1.7,0,1.7])lathe(x,0,[[.3,.65],[1,.5],[1.8,.12]],11);box(-2,3.8,1.5,2,9,4.6,8);box(-2.15,8.4,1.35,2.15,9,4.75,9);for(const y of [-4,-2.8,-1.6])box(-4.6,y,-4.85,4.6,y+.12,-4.8,8);}
 else if(key==="smith_rack"||key==="carpenter_rack"){for(const x of [-4.4,3.2])box(x,-5,1.6,x+1.1,7.8,3.5,2);box(-4.4,5.7,1.3,4.4,7.3,3.7,1);for(const x of [-2.5,1.5]){box(x,-2,-.4,x+.7,5.9,1.4,1);box(x-1,4.9,-1.6,x+1.6,6.3,1.5,9);if(key==="smith_rack"){box(x-.15,-2.3,-.55,x+.85,-1.65,1.5,8);box(x-1,5.9,-1.75,x+1.6,6.3,-1.6,6);}}}
 else if(key==="clinic_cot"){for(const x of [-3.9,2.6])for(const z of [-4.1,2.8])box(x,-5,z,x+1.3,-1.5,z+1.3,8);box(-4.3,-1.5,-4.7,4.3,.2,4.7,7);box(-4.1,.2,-4.5,4.1,1.5,4.5,4);box(-3,1.5,1.7,3,2.4,4.2,4);for(const x of [-3.9,2.6])box(x,-3.8,-3.4,x+1.3,-3.25,3.4,8);box(-4.1,.2,-4.5,4.1,.45,-4.25,6);}
 else if(key==="clinic_desk"||key==="dining_table"||key==="carpenter_bench"){
  const top=key==="dining_table"?3.2:4.5;
  table(top);
  // Rounded-looking layered apron edges beneath the tabletop.
  box(-4.2,top-2.0,-4.05,4.2,top-1.4,-3.55,2);
  box(-4.2,top-2.0,3.55,4.2,top-1.4,4.05,2);
  if(key==="clinic_desk"){box(-2.5,top,-1.9,1.6,top+.5,1.5,4);lathe(2.8,1.7,[[top,.6],[top+2,.6]],6);box(-2.2,top+.5,-1.6,1.3,top+.57,1.2,4);for(let z=-1.3;z<1;z+=.45)box(-1.9,top+.57,z,.9,top+.6,z+.045,8);}
  if(key==="carpenter_bench"){box(-4.3,-1.9,-3,4.3,-.8,3,2);box(-3.5,top,-2,2.4,top+1,1.2,1);box(2.8,top,-3.6,4.8,top+1.8,.2,9);box(3,top+1.8,-3.6,4.6,top+2.2,-2.9,8);box(3,top+1.8,-.5,4.6,top+2.2,.2,8);box(-3.5,top+1,1.5,1.5,top+1.3,1.9,2);box(-3.5,top+1.3,1.1,-2.5,top+2,2.3,9);}
 }
 else if(key==="dining_chair"){
  for(const x of [-3.1,2])for(const z of [-3.1,2])box(x,-5,z,x+1.1,z>0?6.1:-1.3,z+1.1,2);
  box(-3.5,-1.3,-3.5,3.5,.1,3.5,1);
  box(-3.2,4.6,2,3.2,6.3,3.2,1);
  for(const x of [-1.8,0,1.8])box(x-.3,.1,2.4,x+.3,4.6,3,2);
 }
 else if(key==="inn_hearth"){box(-4.6,-5,-4.3,4.6,1.2,4.3,8);box(-4.8,1.2,-4.6,4.8,2.3,4.6,9);lathe(-1.6,-1,[[2.3,1.4],[3.3,1.4]],8);lathe(2.2,-.3,[[2.3,1.2],[4.3,1.2]],9);box(-3.2,-3,-4.8,3.2,-.4,-4.3,3);box(2,2.3,2.3,4,8.6,4.3,8);lathe(2.2,-.3,[[4.3,1.25],[4.55,.95]],8);lathe(2.2,-.3,[[4.55,.3],[4.8,.3]],5);box(-3.1,-2.9,-4.85,3.1,-2.65,-4.8,9);for(let x=-2.5;x<=2.5;x+=1)box(x,-2.65,-4.85,x+.2,-.55,-4.8,9);}
 else if(key==="lumber_stack"){for(let j=0;j<4;j++){let y=-5+j*1.35;for(let i=0;i<3;i++){let z=-3.8+i*2.5;box(-4.7+(j%2)*.4,y,z,4.7-(j%2)*.4,y+1.1,z+2.2,j%2?2:1);}}}
 else if(key==="interior_lamp"||key==="residence_lamp"||key==="residence_lamp_off"){let tall=key==="interior_lamp";let top=tall?9.1:6.6;lathe(0,0,[[-5,2.2],[-3.7,2.2]],5);lathe(0,0,[[-3.7,.55],[top-4,.55]],8);lathe(0,0,[[top-4,2.1],[top-3,2.1]],5);lathe(0,0,[[top-3,1.6],[top-1.1,1.6]],key.endsWith("_off")?8:12);lathe(0,0,[[top-1.1,2.2],[top,.8]],5);}
 else if(key.startsWith("residence_bed_"))bed(key.includes("green")?7:6,key.endsWith("_foot"));
 else if(key==="residence_wardrobe"){box(-4.3,-5,-3.5,4.3,8.7,3.5,2);box(-4.7,8.7,-3.9,4.7,9.8,3.9,1);for(const x of [-3.9,.2]){box(x,-3.7,-3.9,x+3.7,7.7,-3.5,1);box(x+.3,-3.3,-3.95,x+3.4,7.3,-3.9,2);}for(const x of [-1.3,.6])box(x,.8,-4.3,x+.7,2.2,-3.9,5);}
 else throw Error(key);
 return lines.join("\n")+"\n";
}
for(const key of ["shop_shelf","pantry_shelf","medicine_cabinet","supply_crate","smith_anvil","smith_forge","smith_rack","clinic_cot","clinic_desk","dining_table","dining_chair","inn_hearth","carpenter_bench","carpenter_rack","lumber_stack","interior_lamp","residence_bed_green","residence_bed_blue","residence_bed_green_foot","residence_bed_blue_foot","residence_wardrobe","residence_bookcase","residence_trunk","residence_lamp","residence_lamp_off"])writeFileSync('mods/lifecraft_world/models/lc_interior_'+key+'.obj',model(key));
