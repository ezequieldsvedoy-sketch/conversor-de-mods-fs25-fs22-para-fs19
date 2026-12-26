const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch(),p=await b.newPage();p.on('pageerror',e=>console.log('PAGEERROR',e.message));
 await p.goto('file://'+require('path').resolve(__dirname,'..','Conversor_FS25_FS22_e_FS19.html'));
 await p.setInputFiles('#mod','t/jd7515c.zip');await p.click('#go');await p.waitForSelector('#result:not([hidden])',{timeout:60000});
 const [dl]=await Promise.all([p.waitForEvent('download',{timeout:30000}),(async()=>{await p.click('#save')})()]);
 console.log(await p.textContent('#log'));await dl.saveAs('t/jd7515c_out.zip');await b.close()})();
