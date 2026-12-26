// Prova que a conferência da estrutura pega erro: simula uma conversão que perde um arquivo e altera uma textura.
const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch(),p=await b.newPage();p.on('pageerror',e=>console.log('PAGEERROR',e.message));
 await p.goto('file://'+require('path').resolve(__dirname,'..','Conversor_FS25_FS22_e_FS19.html'));
 await p.evaluate(()=>{const orig=window.convertZip;window.convertZip=async z=>{const n=await orig(z);
   const ks=Object.keys(z.files).filter(k=>!z.files[k].dir);
   const som=ks.find(k=>/\.ogg$/i.test(k)),tex=ks.find(k=>/\.(dds|png)$/i.test(k)&&!/^pecas_/.test(k));
   if(som)z.remove(som);if(tex)z.file(tex,'estragado');return n}});
 await p.setInputFiles('#mod',process.argv[2]);await p.setInputFiles('#orig','t/orig.zip');
 await p.click('#go');await p.waitForSelector('#result:not([hidden])',{timeout:60000});
 console.log((await p.textContent('#log')).split('\n').filter(l=>/Estrutura de pastas|Estado:/.test(l)).join('\n'));await b.close()})();
