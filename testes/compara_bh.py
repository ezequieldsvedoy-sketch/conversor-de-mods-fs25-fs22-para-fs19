# Compara as rodas que o app gera com as do BH (que funcionam no FS19/FS20)
import zipfile,re,glob,os,sys
import xml.etree.ElementTree as ET
def parse(t): return ET.fromstring(re.sub(r'<\?xml[^>]*\?>','',t))
z=zipfile.ZipFile(sys.argv[1]);dif=0;n=0
for f in sorted(glob.glob('dados/bh_wheelsa/*.xml')):
    nome='wheelsa/'+os.path.basename(f);n+=1
    a=parse(z.read(nome).decode('utf-8-sig'));b=parse(open(f,encoding='utf-8-sig').read())
    def partes(r,onde):
        e=r.find(onde);return {} if e is None else {c.tag:{k:v for k,v in c.attrib.items() if k in('node','nodeLeft','nodeRight','filename','widthAndDiam')} for c in e}
    def cfg(r):
        c=r.find('configurations/configuration');return {} if c is None else {x.tag:x.attrib.get('node') for x in c}
    pa,pb=partes(a,'default'),partes(b,'default')
    for d in (pa,pb):
        for t in d.values():
            if 'filename' in t: t['filename']=os.path.basename(t['filename'])
    if pa!=pb or cfg(a)!=cfg(b):
        dif+=1;print('DIFERENTE',nome,'\n   app:',pa,cfg(a),'\n   BH :',pb,cfg(b))
print(f'{n-dif} de {n} arquivos de roda iguais aos do BH')
x=z.read('JohnDeere7515.xml').decode('utf-8-sig');B=open('dados/JohnDeere7515_BH_FS19.xml',encoding='utf-8-sig').read()
def lados(t):
    r=parse(t);o=[]
    for w in r.iter('wheel'):
        if w.get('filename'): o.append((w.get('isLeft'),w.get('configId') is not None,tuple((a.get('isLeft'),a.get('offset')) for a in w.findall('additionalWheel'))))
    return o
la,lb=lados(x),lados(B)
print('rodas do trator (lado, tem configId, duplagem isLeft/offset) iguais ao BH:',la==lb,len(la),len(lb))
if la!=lb:
    for i,(p,q) in enumerate(zip(la,lb)):
        if p!=q: print('  roda',i,'app',p,'BH',q);break
