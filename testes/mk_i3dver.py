# Monta t/i3dver.zip: o trator de t/pilares.zip com o cabeçalho do .i3d em version="1.7" (precisa rodar mk_pilares.py antes).
import zipfile
src=zipfile.ZipFile('t/pilares.zip');z=zipfile.ZipFile('t/i3dver.zip','w')
for n in src.namelist():
    d=src.read(n)
    if n=='trator.i3d':d=d.replace(b'<i3D name="t" version="1.6">',b'<i3D name="t" version="1.7" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://i3d.giants.ch/schema/i3d-1.7.xsd">')
    z.writestr(n,d)
z.close()
