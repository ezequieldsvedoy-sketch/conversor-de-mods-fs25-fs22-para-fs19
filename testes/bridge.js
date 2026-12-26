const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch(),p=await b.newPage();
p.on('pageerror',e=>console.log('PAGEERROR',e.message));
await p.addInitScript(()=>{window.__parts=[];window.Android={begin:n=>{window.__name=n;window.__parts=[]},chunk:s=>window.__parts.push(s),finish:()=>{window.__done=true;setTimeout(()=>androidSaved(true,window.__name),0)}}});
await p.goto('file://'+require('path').resolve(__dirname,'..','Conversor_FS25_FS22_e_FS19.html'));
const r=await p.evaluate(async()=>{
  const u=new Uint8Array(3*1024*1024+12345);for(let i=0;i<u.length;i++)u[i]=(i*31+7)&255;
  await saveBlob(new Blob([u]),'teste_FS19.zip');
  const bin=window.__parts.map(s=>atob(s)).join('');let ok=bin.length===u.length;
  for(let i=0;ok&&i<u.length;i++)if(bin.charCodeAt(i)!==u[i])ok=false;
  await new Promise(r=>setTimeout(r,50));
  return {pedacos:window.__parts.length,ok,nome:window.__name,log:document.getElementById('log').textContent};});
console.log(JSON.stringify(r));await b.close()})();
