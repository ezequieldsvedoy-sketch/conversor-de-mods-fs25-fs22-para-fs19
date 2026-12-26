# Monta t/pastas_mod.json: as pastas data simuladas (t/pastas.json) + a pasta do mod já extraída
# (o conteúdo de FS22_John_Deere_6J_7515/ de t/jd_pasta.zip), como o celular entrega pela ponte do Android.
import zipfile,json,base64
P=json.load(open('t/pastas.json'));z=zipfile.ZipFile('t/jd_pasta.zip');pre='FS22_John_Deere_6J_7515/'
P['MODDIR']={'nome':'/storage/emulated/0/Download/FS22 John Deere 6J 7515','f':{n[len(pre):]:base64.b64encode(z.read(n)).decode() for n in z.namelist() if n.startswith(pre) and not n.endswith('/')}}
json.dump(P,open('t/pastas_mod.json','w'))
print(len(P['MODDIR']['f']),'arquivos na pasta do mod:',sorted(P['MODDIR']['f']))
