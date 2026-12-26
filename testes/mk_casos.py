# Monta os ZIPs de teste que usam os arquivos de verdade (7515) e os casos de estrutura de ZIP.
import zipfile,glob,os,io,re
x=open('dados/JohnDeere7515.xml',encoding='utf-8-sig').read()
def rodas(z):
    for f in sorted(glob.glob('dados/wheelsa/*')):
        if not f.endswith('.shapes'): z.write(f,'wheelsa/'+os.path.basename(f))
with zipfile.ZipFile('t/jd7515.zip','w',zipfile.ZIP_DEFLATED) as z:      # rodas do 7515 (node vazio)
    z.writestr('modDesc.xml','<modDesc descVersion="72"><storeItems><storeItem xmlFilename="JohnDeere7515.xml"/></storeItems></modDesc>')
    z.writestr('JohnDeere7515.xml',x);rodas(z)
# 7515 com um .i3d de teste que tem todas as peças que o XML cita (opções do FS22 e engates)
fn=re.search(r'<base>[\s\S]*?<filename>\s*([^<]+?)\s*</filename>',x).group(1)
tree={}
for r in set(re.findall(r'[nN]ode="(\d+>[\d|]*)"',x)):
    c,rest=r.split('>');node=tree.setdefault(int(c),{})
    for i in ([int(v) for v in rest.split('|')] if rest else []): node=node.setdefault(i,{})
def emit(node,path):
    out=[]
    for i in range((max(node)+1) if node else 0):
        p=path+(str(i) if path.endswith('>') else '|'+str(i));ch=node.get(i,{})
        out+= [f'<TransformGroup name="{p}" translation="1 2 3">']+emit(ch,p)+['</TransformGroup>'] if ch else [f'<TransformGroup name="{p}" translation="1 2 3"/>']
    return out
L=['<?xml version="1.0" encoding="iso-8859-1"?>','<i3D name="7515" version="1.6">','<Files/><Materials/><Scene>']
for c in range(max(tree)+1): L+=[f'<TransformGroup name="{c}>" translation="0 0 0">']+emit(tree.get(c,{}),f'{c}>')+['</TransformGroup>']
L.append('</Scene>\n</i3D>')
with zipfile.ZipFile('t/jd7515b.zip','w',zipfile.ZIP_DEFLATED) as z:
    z.writestr('modDesc.xml','<modDesc descVersion="72"><storeItems><storeItem xmlFilename="JohnDeere7515.xml"/></storeItems></modDesc>')
    z.writestr('JohnDeere7515.xml',x);z.writestr(fn,'\n'.join(L));rodas(z)
# estruturas de ZIP: mod em pasta (com ZIP dentro), 2 mods em pastas, ZIP do Windows, pacote de ZIPs, peças de versões misturadas
src=zipfile.ZipFile('t/mod.zip');s10=open('t/s10.bin','rb').read()
def build(path,prefixes,extra=None,sep='/'):
    with zipfile.ZipFile(path,'w') as z:
        for pre in prefixes:
            for i in src.infolist(): z.writestr((pre+i.filename).replace('/',sep),src.read(i))
            for k,v in (extra or {}).items(): z.writestr((pre+k).replace('/',sep),v)
build('t/pasta.zip',['FS22_Trator/'],{'pecas/fs25.i3d.shapes':s10,'pecas/estragado.i3d.shapes':os.urandom(64)})
build('t/dois.zip',['FS22_TratorA/','mods/FS22_TratorB/'])
build('t/windows.zip',[''],None,'\\')
inner=io.BytesIO()
with zipfile.ZipFile(inner,'w') as iz: iz.writestr('Partes/peca1.i3d','<i3D/>');iz.writestr('Partes/peca2.dds','DDS')
build('t/jd_pasta.zip',['FS22_John_Deere_6J_7515/'],{'Partes/pecas_extra.zip':inner.getvalue(),'Adesivos/a.dds':'x','sounds/x.ogg':'x'})
def modbytes():
    b=io.BytesIO()
    with zipfile.ZipFile(b,'w') as z:
        for i in src.infolist(): z.writestr(i.filename,src.read(i))
    return b.getvalue()
lixo=io.BytesIO()
with zipfile.ZipFile(lixo,'w') as z: z.writestr('leia.txt','x')
with zipfile.ZipFile('t/pacote.zip','w') as z: z.writestr('FS22_A.zip',modbytes());z.writestr('FS22_B.zip',modbytes());z.writestr('extras.zip',lixo.getvalue())
xm=src.read('trator.xml').decode().replace('linkNode="wheelLeftFront"','linkNode="0>0|1|0"').replace('linkNode="wheelRightFront"','linkNode="0>0|1|1"')
with zipfile.ZipFile('t/modidx.zip','w') as o:
    for i in src.infolist(): o.writestr(i.filename, xm if i.filename=='trator.xml' else src.read(i))
