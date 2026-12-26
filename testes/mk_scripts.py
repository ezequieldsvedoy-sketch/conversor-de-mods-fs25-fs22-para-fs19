# Monta t/scripts.zip: o trator de t/pilares.zip + uma pasta Scripts/ com .lua do autor (precisa rodar mk_pilares.py antes).
import zipfile
src=zipfile.ZipFile('t/pilares.zip');z=zipfile.ZipFile('t/scripts.zip','w')
for n in src.namelist():
    d=src.read(n)
    if n=='modDesc.xml':d=d.decode().replace('<storeItems>','<extraSourceFiles>\n        <sourceFile filename="Scripts/meuScript.lua"/>\n<sourceFile filename="scripts/sub/outro.lua"/></extraSourceFiles>\n    <storeItems>').encode()
    z.writestr(n,d)
z.writestr('Scripts/meuScript.lua','-- script do autor do mod\nMeuScript = {}\nfunction MeuScript:loadMap(name)\n    print("ola ç")\nend\naddModEventListener(MeuScript)\n'.encode('utf-8'))
z.writestr('scripts/sub/outro.lua',b'local x = 1\r\nreturn x\r\n')
z.close()
