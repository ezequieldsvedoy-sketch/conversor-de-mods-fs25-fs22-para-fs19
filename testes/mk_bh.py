# 7515 do FS22 com o .i3d de verdade (o do BH tem a mesma árvore de nós) e as rodas do FS22, para comparar com a conversão do BH
import zipfile,glob,os
with zipfile.ZipFile('t/jd7515c.zip','w',zipfile.ZIP_DEFLATED) as z:
    z.writestr('modDesc.xml','<modDesc descVersion="72"><storeItems><storeItem xmlFilename="JohnDeere7515.xml"/></storeItems></modDesc>')
    z.write('dados/JohnDeere7515.xml','JohnDeere7515.xml');z.write('dados/JohnDeere7515_i3d_BH.i3d','JohnDeere7515.i3d')
    for f in sorted(glob.glob('dados/wheelsa/*')):
        if not f.endswith('.shapes'): z.write(f,'wheelsa/'+os.path.basename(f))
    for f in sorted(glob.glob('dados/sounds/*')): z.write(f,'sounds/'+os.path.basename(f))
# o mesmo, com o modDesc de verdade do 7515 (já tem <extraSourceFiles> com os scripts do mod)
md=open('dados/modDesc_7515.xml',encoding='utf-8').read()
with zipfile.ZipFile('t/jd7515d.zip','w',zipfile.ZIP_DEFLATED) as z:
    z.writestr('modDesc.xml',md)
    z.write('dados/JohnDeere7515.xml','JohnDeere7515.xml');z.write('dados/JohnDeere7515_i3d_BH.i3d','JohnDeere7515.i3d')
    for f in sorted(glob.glob('dados/wheelsa/*')):
        if not f.endswith('.shapes'): z.write(f,'wheelsa/'+os.path.basename(f))
    for f in sorted(glob.glob('dados/sounds/*')): z.write(f,'sounds/'+os.path.basename(f))
