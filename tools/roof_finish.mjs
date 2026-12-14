// Continuous ridge cap added to existing stable mesh IDs.
const targets=new Set(["town_section_003","town_section_029","town_section_042","town_section_071","town_section_079","town_civic_section_093","town_civic_section_111","town_civic_section_122","town_civic_section_147","town_civic_section_152"]);
export function roofFinish(name,source){
 if(!targets.has(name)||source.includes("# Ridge cap v1"))return source;
 const rows=source.trimEnd().split("\n");
 const nv=rows.filter(l=>l.startsWith("v ")).length;
 const nn=rows.filter(l=>l.startsWith("vn ")).length;
 const verts=[],norms=[],faces=[];
 const fmt=n=>String(Number(n.toFixed(6)));
 // Symmetric cap, with matching endpoints between neighboring cells.
 const section=[[-.19,-.19],[-.19,-.12],[-.09,.045],[0,.075],[.09,.045],[.19,-.12],[.19,-.19],[0,-.02]];
 for(const z of [-.5,.5])for(const [x,y] of section)verts.push([x,y,z]);
 const tri=(a,b,c,mat)=>{
  const u=verts[b].map((v,i)=>v-verts[a][i]),v=verts[c].map((v,i)=>v-verts[a][i]);
  const n=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]];
  const len=Math.hypot(...n);if(len<1e-9)throw Error("Degenerate ridge");
  norms.push("vn "+n.map(x=>fmt(x/len)).join(" "));
  faces.push("f "+[a,b,c].map(i=>(nv+i+1)+"/"+mat+"/"+(nn+norms.length)).join(" "));
 };
 // Clockwise section viewed along +Z. No end caps: adjacent ridge
 // sections share the same boundary, avoiding doubled internal faces.
 for(let i=0;i<section.length;i++){
  const j=(i+1)%section.length;
  tri(i,j,j+8,i<6?8:9);tri(i,j+8,i+8,i<6?8:9);
 }
 const at=rows.findIndex(l=>l.startsWith("vn "));
 rows.splice(at,0,...verts.map(v=>"v "+v.map(fmt).join(" ")));
 const firstFace=rows.findIndex(l=>l.startsWith("f "));
 rows.splice(firstFace,0,...norms);
 return rows.concat("# Ridge cap v1",faces).join("\n")+"\n";
}
