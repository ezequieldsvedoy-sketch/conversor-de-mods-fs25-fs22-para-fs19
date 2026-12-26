const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const [file,route]=[process.argv[2],process.argv[3]||'22to19'];
 const b=await chromium.launch(),p=await b.newPage();p.on('pageerror',e=>console.log('PAGEERROR',e.message));
 await p.goto('file://'+require('path').resolve(__dirname,'..','Conversor_FS25_FS22_e_FS19.html'));
 await p.evaluate(()=>document.querySelectorAll('.aba').forEach(a=>a.hidden=false));await p.selectOption('#alvo',route);await p.dispatchEvent('#alvo','change');if(process.env.AROS)await p.selectOption('#o-aros',process.env.AROS);   // AROS=nao: correção dos aros desligada
 await p.setInputFiles('#mod',process.env.NOME?{name:process.env.NOME,mimeType:'application/zip',buffer:fs.readFileSync(file)}:file);await p.setInputFiles('#orig','t/orig.zip');   // NOME: testa um nome de arquivo com acento
 await p.click('#go');await p.waitForSelector('#result:not([hidden])',{timeout:60000});

 const saves=await p.$$eval('#saves button, #save:not([hidden])',bs=>bs.map(b=>b.id||b.textContent));
 const outs=[];for(const s of saves){const sel=s==='save'?'#save':`#saves button:text("${s}")`;const [dl]=await Promise.all([p.waitForEvent('download'),p.click(sel)]);const fn='t/o_'+dl.suggestedFilename();await dl.saveAs(fn);outs.push(fn)}
 console.log(await p.textContent('#log'));console.log('SAIDAS:',outs.join(' '));await b.close()})();
