// simula o APK: objeto Android com as pastas data (FS22 e FS19) e o "salvar como"
const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const P=JSON.parse(fs.readFileSync('t/pastas.json','utf8'));
 const b=await chromium.launch(),p=await b.newPage({viewport:{width:390,height:844}});p.on('pageerror',e=>console.log('PAGEERROR',e.message));
 await p.addInitScript(P=>{const sel={FS22:1,FS19:1};const find=(k,path)=>{const f=P[k]&&sel[k]?P[k].f:null;if(!f)return null;const lp=path.toLowerCase();for(const n in f)if(n.toLowerCase()===lp)return f[n];return null};
  window.__out=[];window.Android={pickData:k=>{sel[k]=1;setTimeout(()=>androidDataPicked(k))},clearData:k=>{delete sel[k]},dataName:k=>sel[k]&&P[k]?P[k].nome:'',
   dataSize:(k,path)=>{const v=find(k,path);if(v!==null)return atob(v).length;const lp=path.toLowerCase().replace(/\/$/,'')+'/';return P[k]&&sel[k]&&Object.keys(P[k].f).some(n=>n.toLowerCase().startsWith(lp))?-2:-1},
   dataRead:(k,path,o,n)=>{const v=find(k,path);return v===null?'':btoa(atob(v).slice(o,o+n))},
   dataList:(k,dir)=>{const pre=dir.toLowerCase().replace(/\/$/,'')+'/';return Object.keys(P[k].f).filter(n=>n.toLowerCase().startsWith(pre)).map(n=>n.slice(pre.length)).join('\n')},
   begin:n=>{window.__name=n;window.__out=[]},chunk:s=>window.__out.push(s),finish:()=>{window.__done=1;setTimeout(()=>androidSaved(true,window.__name))}}},P);
 await p.goto('file://'+require('path').resolve(__dirname,'..','Conversor_FS25_FS22_e_FS19.html'));
 await p.screenshot({path:'app.png',fullPage:true});
 await p.setInputFiles('#mod','t/mod.zip');if(process.env.TEX){await p.evaluate(()=>document.querySelectorAll('.aba').forEach(a=>a.hidden=false));await p.selectOption('#o-tex',process.env.TEX);}if(process.argv[2]){await p.evaluate(()=>document.querySelectorAll('.aba').forEach(a=>a.hidden=false));await p.selectOption('#o-copy',process.argv[2]);}
 await p.click('#go');await p.waitForFunction(()=>window.__done,null,{timeout:60000});
 console.log(await p.textContent('#log'));
 const b64=await p.evaluate(()=>window.__out.map(s=>atob(s)).join(''));fs.writeFileSync('t/out_app.zip',Buffer.from(b64,'latin1'));await b.close()})();
