// Testes com malhas reais: o aro do 7515 (Rodas.i3d.shapes) e o rim001 do FS22 (malha de 1254 vértices, a mesma do 6135J).
// Os arquivos em dados/bh_aros estão em v5 (como saíram do BH); aqui voltam para v7 (formato do FS22) para entrar no conversor.
const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const b=await chromium.launch(),p=await b.newPage();
await p.goto('file://'+require('path').resolve(__dirname,'..','Conversor_FS25_FS22_e_FS19.html'));
for(const [de,para] of [['dados/bh_aros/Rodas_v5.i3d.shapes','t/Rodas_v7.i3d.shapes'],['dados/bh_aros/rim001_v5.i3d.shapes','t/rim001_v7.i3d.shapes']]){
 const r=await p.evaluate(async b64=>{KEY=new Uint32Array(Uint8Array.from(atob(KB64),c=>c.charCodeAt(0)).buffer);
  const {ver,seed,ents}=readShapes(Uint8Array.from(atob(b64),c=>c.charCodeAt(0)).buffer);if(ver!==5)throw Error('esperava v5');
  const E=ents.map(([t,d])=>{if(t!==1)return [t,d];const dv=new DataView(d.buffer,d.byteOffset,d.byteLength),nl=dv.getInt32(0,true);let off=((4+nl+3)&~3)+4+16;
   const ne=dv.getUint32(off+4,true),opt=dv.getUint32(off+12,true);off+=16;let nuv=0;for(const f of[2,4,8,16])if(opt&f)nuv++;
   const parts=[d.subarray(0,off)];for(let i=0;i<ne;i++){parts.push(d.subarray(off+16*i,off+16*i+16));const u=new Uint8Array(4*nuv),uv=new DataView(u.buffer);for(let k=0;k<nuv;k++)uv.setFloat32(4*k,1,true);parts.push(u)}
   parts.push(d.subarray(off+16*ne));return [t,cat(parts)]});
  const u=new Uint8Array(await writeShapes(7,seed,E).arrayBuffer());let s='';for(let i=0;i<u.length;i+=8192)s+=String.fromCharCode(...u.subarray(i,i+8192));return btoa(s)},fs.readFileSync(de).toString('base64'));
 fs.writeFileSync(para,Buffer.from(r,'base64'))}
await b.close()})();
