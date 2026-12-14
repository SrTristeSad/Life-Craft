// Reinforced commercial canopies, preserving original node and mesh IDs.
const targets=new Set(["town_section_019","town_section_021","town_section_024","town_section_026","town_civic_section_022","town_civic_section_025","town_civic_section_033","town_civic_section_214","town_civic_section_215"]);
export function canopyFinish(name,source){
 if(!targets.has(name)||source.includes("# Canopy support v1"))return source;
 const rows=source.trimEnd().split("\n"),nv=rows.filter(l=>l.startsWith("v ")).length,nn=rows.filter(l=>l.startsWith("vn ")).length;
 const verts=[],norms=[],faces=[],fmt=n=>String(Number(n.toFixed(6)));
 const civic=name.startsWith("town_civic");
 const top=civic?-.35:-.37;
 function beam(x1,x2,z1,z2,y1,y2,h,mat){
  const base=verts.length;
  verts.push([x1,y1-h,z1],[x2,y1-h,z1],[x2,y1,z1],[x1,y1,z1],[x1,y2-h,z2],[x2,y2-h,z2],[x2,y2,z2],[x1,y2,z2]);
  for(const q of [[0,3,2,1],[4,5,6,7],[0,4,7,3],[1,2,6,5],[0,1,5,4],[3,7,6,2]]){
   const [a,b,c]=q.map(i=>verts[base+i]),u=b.map((n,i)=>n-a[i]),v=c.map((n,i)=>n-a[i]);
   const n=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]],len=Math.hypot(...n);
   norms.push("vn "+n.map(n=>fmt(n/len)).join(" "));
   for(const f of [[q[0],q[1],q[2]],[q[0],q[2],q[3]]])faces.push("f "+f.map(i=>(nv+base+i+1)+"/"+mat+"/"+(nn+norms.length)).join(" "));
  }
 }
 // Two sloped ribs beneath the canvas and a continuous front rail.
 beam(-.34,-.28,-1.05,-.42,top,-.055,.055,3);
 beam(.28,.34,-1.05,-.42,top,-.055,.055,3);
 beam(-.5,.5,-1.075,-1.015,top+.015,top+.015,.055,4);
 rows.splice(rows.findIndex(l=>l.startsWith("vn ")),0,...verts.map(v=>"v "+v.map(fmt).join(" ")));
 rows.splice(rows.findIndex(l=>l.startsWith("f ")),0,...norms);
 const marker=rows.findIndex(l=>l==="# Entrance cornice v1");
 rows.splice(marker<0?rows.length:marker,0,"# Canopy support v1",...faces,"# End canopy support");
 return rows.join("\n")+"\n";
}
