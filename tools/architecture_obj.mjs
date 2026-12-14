// Luanti's OBJ reader negates X. Export the inverse reflection and
// explicit planar normals. Keep the logical cell mesh IDs unchanged.
export function architectureOBJ(source){
 const vertices=[],normals=[],faces=[],header=[],normalIds=new Map();
 const fmt=x=>String(Number(x.toFixed(6)));
 for(const line of source.split(/\r?\n/)){
  if(line.startsWith("v "))vertices.push(line.slice(2).split(/\s+/).map(Number));
  else if(line.startsWith("f ")){
   const f=line.slice(2).split(/\s+/).map(q=>q.split("/").map(Number));
   if(f.length!==3)throw Error("Expected triangle");
   const [a,b,c]=f.map(q=>vertices[q[0]-1]);
   const u=b.map((x,i)=>x-a[i]),v=c.map((x,i)=>x-a[i]);
   const n=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]];
   const len=Math.hypot(...n);
   if(len<1e-10)continue;
   const key=[-n[0]/len,n[1]/len,n[2]/len].map(fmt).join(" ");
   let id=normalIds.get(key);
   if(!id){normals.push("vn "+key);id=normals.length;normalIds.set(key,id);}
   faces.push("f "+[f[0],f[2],f[1]].map(q=>q[0]+"/"+q[1]+"/"+id).join(" "));
  }else if(line)header.push(line);
 }
 return [...header,"# Corrected engine handedness and planar normals",...vertices.map(p=>"v "+[-p[0],p[1],p[2]].map(fmt).join(" ")),...normals,...faces].join("\n")+"\n";
}
