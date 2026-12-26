// Simula o APK gravando sozinho em Download/Conversor de Mods (finishPasta), com 2 mods de uma vez.
// Confere que salva um de cada vez (sem misturar os pedaços) e que o aviso aparece na tela. RENOMEIA=1: o Android renomeia o 2º. FALHA=1: não grava.
const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const b=await chromium.launch(),p=await b.newPage({viewport:{width:390,height:844}});p.on('pageerror',e=>console.log('PAGEERROR',e.message));
 await p.addInitScript(ren=>{window.__log=[];let ocupado=false,nome='',n=0,cont=0;
  window.Android={pickData(){},clearData(){},dataName:()=>'',dataSize:()=>-1,dataRead:()=>'',dataList:()=>'',
   begin(x){if(ocupado)__log.push('ERRO: begin com outro arquivo ainda gravando');ocupado=true;nome=x;n=0},chunk(s){n+=atob(s).length},
   finish(){__log.push('ERRO: abriu o salvar como');ocupado=false;setTimeout(()=>androidSaved(true,nome,n,''),50)},
   finishPasta(){const x=nome,t=n;cont++;const fin=ren&&cont===2?x.replace(/\.zip$/,' (1).zip'):x;__log.push('gravou '+x+' '+t);
     setTimeout(()=>{ocupado=false;if(ren==='falha')androidSaved(false,x,0,'');else androidSaved(true,x,t,'Download/Conversor de Mods/'+fin)},300)}}},process.env.FALHA==='1'?'falha':process.env.RENOMEIA==='1');
 await p.goto('file://'+require('path').resolve(__dirname,'..','Conversor_FS25_FS22_e_FS19.html'));
 await p.setInputFiles('#mod','t/dois.zip');await p.setInputFiles('#orig','t/orig.zip');
 await p.click('#go');await p.waitForFunction(()=>document.querySelectorAll('#salvo .salvo').length>=2,null,{timeout:60000});
 console.log((await p.evaluate(()=>__log)).join('\n'));console.log('TELA: '+(await p.textContent('#salvo')));
 console.log('OPCAO: '+await p.evaluate(()=>document.getElementById('o-salvar').value));
 await p.locator('#result').screenshot({path:'t/salvo.png'});await b.close()})();
