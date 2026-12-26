// Monta t/aros_rodas.shapes (v7, como o FS22): malhas de aro genéricas (o shader RIM estica) para testar a correção dos aros.
// Aro: barril em x=±0.519 com raio 0.532 (normais e tangentes inclinadas) + disco em x=0.05 com raio 0.25. UV e cor nos vértices.
const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const b=await chromium.launch(),p=await b.newPage();
await p.goto('file://'+require('path').resolve(__dirname,'..','Conversor_FS25_FS22_e_FS19.html'));
const r=await p.evaluate(async()=>{KEY=new Uint32Array(Uint8Array.from(atob(KB64),c=>c.charCodeAt(0)).buffer);
 function malha(rb,xb,rd){const P=[],N=[],T=[],UV=[],C=[],I=[];
  for(const x of [-xb,xb])for(let i=0;i<16;i++){const a=2*Math.PI*i/16,c=Math.cos(a),s=Math.sin(a);P.push([x,rb*c,rb*s]);N.push([Math.sign(x)*0.6,0.8*c,0.8*s]);T.push([0.6,-0.8*s,0.8*c,-1]);UV.push([i/16,x>0?1:0]);C.push([i/16,0.5,0.25,1])}
  for(let i=0;i<16;i++){const a=2*Math.PI*i/16;P.push([0.05,rd*Math.cos(a),rd*Math.sin(a)]);N.push([1,0,0]);T.push([0,1,0,1]);UV.push([0.5+0.4*Math.cos(a),0.5+0.4*Math.sin(a)]);C.push([1,1,1,1])}
  for(let i=0;i<16;i++){const j=(i+1)%16;I.push(i,j,16+i,j,16+j,16+i)}
  for(let i=1;i<15;i++)I.push(32,32+i,32+i+1);
  return {P,N,T,UV,C,I}}
 function ent(nome,id,m,subs){                  // malha no formato v7 (normais, 1 UV, tangentes, cor)
  const vc=m.P.length,cn=m.I.length,nuv=1,opt=1|2|0x20|0x80,nb=new TextEncoder().encode(nome),hl=(4+nb.length+3)&~3;
  const size=hl+4+16+16+subs.length*(16+4*nuv)+cn*2;const pad=(4-size%4)%4,tot=size+pad+vc*(12+12+16+8+16)+4;
  const o=new Uint8Array(tot),dv=new DataView(o.buffer);let q=0;
  dv.setInt32(0,nb.length,true);o.set(nb,4);q=hl;dv.setUint32(q,id,true);q+=4;
  for(const v of [0,0,0,2.5119])dv.setFloat32(q,v,true),q+=4;        // esfera grande como a do FS22 (cobre o que o shader estica)
  for(const v of [cn,subs.length,vc,opt])dv.setUint32(q,v,true),q+=4;
  for(const s of subs){for(const v of s)dv.setUint32(q,v,true),q+=4;dv.setFloat32(q,1.5,true);q+=4}
  for(const v of m.I)dv.setUint16(q,v,true),q+=2;q+=pad;
  for(const arr of [m.P,m.N,m.T,m.UV,m.C])for(const v of arr)for(const x of v)dv.setFloat32(q,x,true),q+=4;
  dv.setUint32(q,0,true);q+=4;if(q!==tot)throw Error('tamanho '+q+' '+tot);return o}
 const A=malha(0.532,0.519,0.25),PN=malha(0.8,0.3,0.4),T48=[[0,48,0,138]];
 const ents=[[1,ent('aroShape',1,A,T48)],[1,ent('aroMistoShape',2,A,[[0,32,0,96],[32,16,96,42]])],[1,ent('aroXmlShape',3,A,T48)],
   [1,ent('aroConflitoShape',4,A,T48)],[1,ent('aroEstaticoShape',5,A,T48)],[1,ent('pneuShape',6,PN,T48)]];
 const u=new Uint8Array(await writeShapes(7,9,ents).arrayBuffer());let s='';for(let i=0;i<u.length;i+=8192)s+=String.fromCharCode(...u.subarray(i,i+8192));return btoa(s)});
fs.writeFileSync('t/aros_rodas.shapes',Buffer.from(r,'base64'));await b.close()})();
