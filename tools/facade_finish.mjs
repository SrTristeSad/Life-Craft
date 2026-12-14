// Stable-ID window ledges. Applied after handedness correction.
const targets=new Set(["town_section_016","town_section_090","town_civic_section_015","town_civic_section_102","town_civic_section_161"]);
export function facadeFinish(name,source){
 if(!targets.has(name)||source.includes("# Facade ledge v1"))return source;
 const rows=source.trimEnd().split("\n");
 const vertices=rows.filter(l=>l.startsWith("v "));
 const faces=rows.filter(l=>l.startsWith("f ")).slice(-12);
 const count=vertices.length;
 const old=vertices.slice(-8).map(l=>l.slice(2).split(/\s+/).map(Number));
 // Last solid is the original front-facing window sill. Retain its
 // face orientation and normal indices, extend it out from the wall.
 const lo=old.reduce((a,v)=>a.map((x,i)=>Math.min(x,v[i])),[Infinity,Infinity,Infinity]);
 const hi=old.reduce((a,v)=>a.map((x,i)=>Math.max(x,v[i])),[-Infinity,-Infinity,-Infinity]);
 if(lo[2]>=-.49||hi[2]>-.41||lo[1]<.3)throw Error("Unexpected sill "+name);
 const added=[],newFaces=[];
 for(const [xmin,xmax,ymin,ymax,zmin,zmax,material] of [[-.48,.48,.34,.43,-.68,-.49,3],[-.49,.49,.43,.49,-.73,-.49,4]]){
  const offset=count+added.length;
  for(const v of old)added.push("v "+v.map((q,i)=>q===lo[i]?[xmin,ymin,zmin][i]:[xmax,ymax,zmax][i]).join(" "));
  for(const face of faces)newFaces.push("f "+face.slice(2).split(" ").map(q=>{const [v,uv,n]=q.split("/");return (Number(v)-count+8+offset)+"/"+material+"/"+n;}).join(" "));
 }
 const at=rows.findIndex(l=>l.startsWith("vn "));
 rows.splice(at,0,...added);
 return rows.concat("# Facade ledge v1",newFaces).join("\n")+"\n";
}
