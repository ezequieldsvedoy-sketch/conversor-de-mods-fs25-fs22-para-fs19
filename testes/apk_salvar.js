// Converte um mod como o APK faz: o ZIP final sai pela ponte do Android (em pedaços) e é remontado aqui.
// Uso: node apk_salvar.js t/mod.zip t/saida.zip
const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const [ent,sai]=[process.argv[2],process.argv[3]];
 const b=await chromium.launch(),p=await b.newPage();p.on('pageerror',e=>console.log('PAGEERROR',e.message));
 await p.addInitScript(()=>{window.__parts=[];window.Android={begin:n=>{window.__name=n;window.__parts=[]},chunk:s=>window.__parts.push(s),finish:()=>{window.__done=true;setTimeout(()=>androidSaved(true,window.__name),0)}}});
 await p.goto('file://'+require('path').resolve(__dirname,'..','Conversor_FS25_FS22_e_FS19.html'));
 await p.setInputFiles('#mod',ent);await p.setInputFiles('#orig','t/orig.zip');
 await p.click('#go');await p.waitForSelector('#result:not([hidden])',{timeout:60000});
 await p.click('#save');await p.waitForFunction(()=>window.__done===true,null,{timeout:20000});
 const r=await p.evaluate(()=>({nome:window.__name,pedacos:window.__parts.length,b64:window.__parts}));
 const buf=Buffer.concat(r.b64.map(s=>Buffer.from(s,'base64')));fs.writeFileSync(sai,buf);
 const log=await p.textContent('#log');
 console.log(log.split('\n').filter(l=>/lua|Scripts|scripts|ZIP final|Salvo|PAGEERROR/i.test(l)).join('\n'));
 console.log('PONTE ANDROID: arquivo "'+r.nome+'" em '+r.pedacos+' pedaço(s), '+buf.length+' bytes');await b.close()})();
