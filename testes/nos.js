// Confere o resolverNo direto na página: nome do i3dMapping -> índice, com id/node em qualquer ordem e quebrado em várias linhas.
const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch(),p=await b.newPage();p.on('pageerror',e=>console.log('PAGEERROR',e.message));
 await p.goto('file://'+require('path').resolve(__dirname,'..','Conversor_FS25_FS22_e_FS19.html'));
 console.log(await p.evaluate(()=>{const x=`<i3dMappings>
    <i3dMapping id="axisFrontLeft"
                node="0>0|2|0"/>
    <i3dMapping node="0>0|2|0|0" id="driveFrontLeft"/>
    <i3dMapping id="hubFrontLeft" node=" 0>0|2|0|1 "/>
</i3dMappings>`;const m=mapaI3d(x);
  return ['axisFrontLeft','driveFrontLeft','hubFrontLeft',' hubFrontLeft ','0>0|5','semMapa'].map(r=>'['+r+'] -> '+resolverNo(m,r)).join('\n')}));
 await b.close()})();
