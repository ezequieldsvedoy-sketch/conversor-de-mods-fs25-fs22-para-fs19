#!/bin/bash
# Acompanha, passo a passo, se a pasta de scripts e os .lua do mod chegam intactos no ZIP final (caminho do APK).
# Uso: bash testes/acompanhar_scripts.sh [MOD.zip]     (sem MOD usa o mod de teste t/scripts.zip)
cd "$(dirname "$0")"; mkdir -p t
MOD=${1:-t/scripts.zip}; [ -z "$1" ] && { node mkshapes.js >/dev/null && python3 -I mk2.py && python3 -I mk_pilares.py && python3 -I mk_scripts.py || exit 1; }
SAI=t/acompanhar_FS19.zip; rm -f "$SAI"
lista(){ python3 -I - "$1" <<'EOF'
import zipfile,hashlib,sys
z=zipfile.ZipFile(sys.argv[1])
for n in sorted(z.namelist()):
    if n.lower().endswith('.lua'):d=z.read(n);print('   %-34s %6d bytes  sha256 %s'%(n,len(d),hashlib.sha256(d).hexdigest()[:16]))
EOF
}
echo "PASSO 1 - mod de entrada: $MOD"; lista "$MOD"
echo; echo "PASSO 2 - convertendo como o APK (FS22 -> FS19, ZIP salvo pela ponte do Android)"
node apk_salvar.js "$MOD" "$SAI" | sed 's/^/   /'
[ -f "$SAI" ] || { echo "FALHOU: o ZIP final não foi gerado"; exit 1; }
echo; echo "PASSO 3 - ZIP final: $SAI"; lista "$SAI"
echo; echo "PASSO 4 - comparando"
python3 -I - "$MOD" "$SAI" <<'EOF'
import zipfile,re,sys
a=zipfile.ZipFile(sys.argv[1]);b=zipfile.ZipFile(sys.argv[2]);bn=set(b.namelist());F=0
for n in sorted(x for x in a.namelist() if x.lower().endswith('.lua')):
    if n not in bn:print('   FALHOU  %s sumiu do ZIP final'%n);F+=1
    elif a.read(n)!=b.read(n):print('   FALHOU  %s foi modificado'%n);F+=1
    else:print('   ok      %s: mesma pasta, igual byte a byte'%n)
pa={n.split('/')[0]+'/' for n in a.namelist() if '/' in n and n.lower().endswith('.lua')}
for d in sorted(pa):print('   ok      pasta %s existe no ZIP final'%d if any(x.startswith(d) for x in bn) else '   FALHOU  pasta %s sumiu'%d)
F+=sum(1 for d in pa if not any(x.startswith(d) for x in bn))
md=lambda z:next((z.read(n).decode('utf-8-sig') for n in z.namelist() if n.lower()=='moddesc.xml'),'')
src=lambda t:re.findall(r'<sourceFile\s+filename="([^"]+)"',t)
for s in src(md(a)):
    ok=s in src(md(b));print('   %s modDesc ainda carrega %s'%('ok     ' if ok else 'FALHOU ',s));F+=0 if ok else 1
novos=[s for s in src(md(b)) if s not in src(md(a))]
for s in novos:print('   +       script do conversor acrescentado: %s (%s)'%(s,'arquivo presente' if s in bn else 'ARQUIVO FALTANDO'));F+=0 if s in bn else 1
print();print('RESULTADO: '+('TUDO PRESERVADO' if F==0 else '%d PROBLEMA(S)'%F));sys.exit(F)
EOF
