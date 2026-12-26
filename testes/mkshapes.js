const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const b=await chromium.launch(),p=await b.newPage();
await p.goto('file://'+require('path').resolve(__dirname,'..','Conversor_FS25_FS22_e_FS19.html'));
const r=await p.evaluate(async()=>{KEY=new Uint32Array(Uint8Array.from(atob(KB64),c=>c.charCodeAt(0)).buffer);
 const out={};for(const v of[6,5,10]){const u=new Uint8Array(await writeShapes(v,3,[]).arrayBuffer());out[v]=btoa(String.fromCharCode(...u))}return out});
fs.writeFileSync('t/s6.bin',Buffer.from(r[6],'base64'));fs.writeFileSync('t/s5.bin',Buffer.from(r[5],'base64'));fs.writeFileSync("t/s10.bin",Buffer.from(r[10],"base64"));await b.close()})();
