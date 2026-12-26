// Confere a correção dos aros no ZIP convertido, nó por nó, contra o original:
// medida final, normais (inversa transposta), tangentes, UV/cores/índices iguais, esfera, material sem RIM e nós iguais.
// Uso: node aros_check.js original.zip convertido.zip caminho/do.i3d
const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const [A,B,I]=process.argv.slice(2);const b=await chromium.launch(),p=await b.newPage();p.on('pageerror',e=>console.log('PAGEERROR',e.message));
await p.goto('file://'+require('path').resolve(__dirname,'..','Conversor_FS25_FS22_e_FS19.html'));
console.log(await p.evaluate(async({a,b,i3})=>{KEY=new Uint32Array(Uint8Array.from(atob(KB64),c=>c.charCodeAt(0)).buffer);
 const za=await JSZip.loadAsync(Uint8Array.from(atob(a),c=>c.charCodeAt(0))),zb=await JSZip.loadAsync(Uint8Array.from(atob(b),c=>c.charCodeAt(0)));
 const ta=await za.file(i3).async('binarystring'),tb=await zb.file(i3).async('binarystring'),es=ta.match(/externalShapesFile="([^"]+)"/)[1],sp=npath(dirOf(i3),es);
 const Sa=readShapes(await za.file(sp).async('arraybuffer')),Sb=readShapes(await zb.file(sp).async('arraybuffer'));
 const ma=new Map(Sa.ents.filter(e=>e[0]===1).map(e=>[idMalha(e[1]),e[1]])),mb=new Map(Sb.ents.filter(e=>e[0]===1).map(e=>[idMalha(e[1]),e[1]]));
 const Ma=matsAro(ta),Mb=matsAro(tb),ia=i3dIndex(ta),ib=i3dIndex(tb),out=['shapes: v'+Sa.ver+' -> v'+Sb.ver+' | malhas '+ma.size+' -> '+mb.size];
 const f=(L,o)=>L.dv.getFloat32(o,true);
 for(const [path,e] of ia){const eb=ib.get(path);
  const tr=['translation','rotation','scale','name'].map(k=>getA(e.tag,k)).join('|'),trb=eb?['translation','rotation','scale','name'].map(k=>getA(eb.tag,k)).join('|'):'SUMIU';
  if(tr!==trb){out.push('NÓ MUDOU '+path+': '+tr+' -> '+trb);continue}
  if(!/^<Shape\b/.test(e.tag))continue;
  const nome=getA(e.tag,'name'),sa=+getA(e.tag,'shapeId'),sb=+getA(eb.tag,'shapeId'),mida=getA(e.tag,'materialIds'),midb=getA(eb.tag,'materialIds');
  const da=ma.get(sa),db=mb.get(sb);if(!da||!db){out.push(nome+': malha '+sa+' -> '+sb+(da?'':' (não está no original)')+(db?'':' FALTA NO CONVERTIDO'));continue}
  const La=malhaLayout(da,Sa.ver),Lb=malhaLayout(db,Sb.ver);
  const mats=midb.split(/[\s,]+/).map(id=>{const m=Mb.get(id);return id+':'+(m?(m.v||'(sem variação)')+(m.wd?' wd='+m.wd.join('x'):''):'?')}).join(' + ');
  // por parte: escala aplicada (x,y) = final/original
  const partes=[];let nErr=0,tErr=0,wMud=0;
  La.subs.forEach(([fv,nv],k)=>{let hxa=0,rya=0,hxb=0,ryb=0;
    for(let v=fv;v<fv+nv;v++){const pa=La.pOff+12*v,pb=Lb.pOff+12*v;hxa=Math.max(hxa,Math.abs(f(La,pa)));rya=Math.max(rya,Math.abs(f(La,pa+4)),Math.abs(f(La,pa+8)));hxb=Math.max(hxb,Math.abs(f(Lb,pb)));ryb=Math.max(ryb,Math.abs(f(Lb,pb+4)),Math.abs(f(Lb,pb+8)))}
    const sx=hxb/hxa,sy=ryb/rya;partes.push('parte '+k+': largura '+(200*hxb).toFixed(2)+' cm, diâmetro '+(200*ryb).toFixed(2)+' cm (escala '+sx.toFixed(4)+' '+sy.toFixed(4)+')');
    for(let v=fv;v<fv+nv;v++){if(La.nOff<0||La.tOff<0)break;
      const n=[0,1,2].map(q=>f(La,La.nOff+12*v+4*q)),e2=[n[0]/sx,n[1]/sy,n[2]/sy],m=Math.hypot(...e2),nb=[0,1,2].map(q=>f(Lb,Lb.nOff+12*v+4*q));
      nErr=Math.max(nErr,...nb.map((x,q)=>Math.abs(x-e2[q]/m)));
      const t=[0,1,2].map(q=>f(La,La.tOff+16*v+4*q)),t2=[t[0]*sx,t[1]*sy,t[2]*sy],mt=Math.hypot(...t2),tb=[0,1,2].map(q=>f(Lb,Lb.tOff+16*v+4*q));
      tErr=Math.max(tErr,...tb.map((x,q)=>Math.abs(x-t2[q]/mt)));if(f(La,La.tOff+16*v+12)!==f(Lb,Lb.tOff+16*v+12))wMud++}});
  const igual=(x,y,a0,a1,b0)=>{for(let q=0;q<a1-a0;q++)if(x[a0+q]!==y[b0+q])return false;return true};
  const resto=igual(da,db,La.iOff,La.iOff+La.iLen,Lb.iOff)&&igual(da,db,La.rOff,La.fim,Lb.rOff)&&La.vc===Lb.vc&&La.fim-La.rOff===Lb.fim-Lb.rOff;
  const c=[0,1,2,3].map(q=>f(Lb,Lb.bOff+4*q));let fora=0;if(sa!==sb||!igual(da,db,La.pOff,La.pOff+La.vc*12,Lb.pOff))for(let v=0;v<Lb.vc;v++){const pb=Lb.pOff+12*v;if(Math.hypot(f(Lb,pb)-c[0],f(Lb,pb+4)-c[1],f(Lb,pb+8)-c[2])>c[3]*(1+1e-6))fora++}
  out.push(nome+': shapeId '+sa+(sb!==sa?' -> '+sb:'')+' | materiais '+mida+' -> '+mats+' | '+partes.join(' ; ')+' | normais (erro máx) '+nErr.toExponential(1)+' | tangentes '+tEr(tErr)+' lado mudou '+wMud+' | UV/cores/triângulos iguais: '+(resto?'sim':'NÃO')+' | esfera '+c[3].toFixed(4)+' cobre todos: '+(fora?'NÃO ('+fora+')':'sim'));
 }
 function tEr(x){return x.toExponential(1)}
 const filhos=[...ib.keys()].filter(k=>!ia.has(k));if(filhos.length)out.push('NÓS NOVOS: '+filhos.join(' '));
 return out.join('\n')},{a:fs.readFileSync(A).toString('base64'),b:fs.readFileSync(B).toString('base64'),i3:I}));
await b.close()})();
