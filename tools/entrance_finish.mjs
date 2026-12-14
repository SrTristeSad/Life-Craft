// Profile-preserving doorway cornices, in exported OBJ coordinates.
const targets=new Set(["town_section_024","town_section_026","town_section_097","town_section_154","town_civic_section_025","town_civic_section_108","town_civic_section_171","town_civic_section_215","town_civic_section_228"]);
export function entranceFinish(name,source){
 if(!targets.has(name)||source.includes("# Entrance cornice v1"))return source;
 const rows=source.trimEnd().split("\n");
 const nv=rows.filter(l=>l.startsWith("v ")).length,nn=rows.filter(l=>l.startsWith("vn ")).length;
 const verts=[],norms=[],faces=[];
 const fmt=n=>String(Number(n.toFixed(6)));
 function box(x1,y1,z1,x2,y2,z2,material){
  const base=verts.length;
  verts.push([x1,y1,z1],[x2,y1,z1],[x2,y2,z1],[x1,y2,z1],[x1,y1,z2],[x2,y1,z2],[x2,y2,z2],[x1,y2,z2]);
  for(const quad of [[0,3,2,1],[4,5,6,7],[0,4,7,3],[1,2,6,5],[0,1,5,4],[3,7,6,2]]){
   const [a,b,c]=quad.map(i=>verts[base+i]);
   const u=b.map((q,i)=>q-a[i]),v=c.map((q,i)=>q-a[i]);
   const n=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]],len=Math.hypot(...n);
   norms.push("vn "+n.map(q=>fmt(q/len)).join(" "));
   for(const ix of [[quad[0],quad[1],quad[2]],[quad[0],quad[2],quad[3]]])faces.push("f "+ix.map(i=>(nv+base+i+1)+"/"+material+"/"+(nn+norms.length)).join(" "));
  }
 }
 // Raised horizontal trim above the existing door opening. Above the
 // awning attachment, with no changes to collision or doorway cells.
 box(-.5,.12,-.58,.5,.24,-.41,3);
 box(-.5,.24,-.66,.5,.30,-.41,4);
 box(-.5,.30,-.60,.5,.35,-.41,3);
 rows.splice(rows.findIndex(l=>l.startsWith("vn ")),0,...verts.map(v=>"v "+v.map(fmt).join(" ")));
 rows.splice(rows.findIndex(l=>l.startsWith("f ")),0,...norms);
 return rows.concat("# Entrance cornice v1",faces).join("\n")+"\n";
}
