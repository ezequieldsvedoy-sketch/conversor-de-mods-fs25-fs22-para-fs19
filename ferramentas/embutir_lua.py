#!/usr/bin/env python3
# Copia lua/conversor_opcoes.lua e lua/conversor_protecao.lua para dentro do HTML do conversor
# (as linhas "const LUA_OPCOES=" e "const LUA_PROTECAO="). Rode depois de mudar um .lua.
# Uso: python3 ferramentas/embutir_lua.py            (atualiza o HTML)
#      python3 ferramentas/embutir_lua.py --conferir (só confere se o HTML está igual aos .lua)
import json, os, re, sys
raiz = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
html = os.path.join(raiz, 'Conversor_FS25_FS22_e_FS19.html')
s = open(html, encoding='utf-8').read()
novo = s
for const, arq in (('LUA_OPCOES', 'conversor_opcoes.lua'), ('LUA_PROTECAO', 'conversor_protecao.lua')):
    lua = open(os.path.join(raiz, 'lua', arq), encoding='utf-8').read()
    linha = 'const %s=%s;' % (const, json.dumps(lua, ensure_ascii=False).replace('</', '<\\/'))
    novo, n = re.subn(r'^const %s=.*;$' % const, lambda m: linha, novo, count=1, flags=re.M)
    if n != 1:
        sys.exit('não achei a linha const %s= no HTML' % const)
if '--conferir' in sys.argv:
    print('HTML igual aos .lua' if novo == s else 'HTML DESATUALIZADO: rode python3 ferramentas/embutir_lua.py')
    sys.exit(0 if novo == s else 1)
open(html, 'w', encoding='utf-8').write(novo)
print('ok: scripts .lua copiados para o HTML')
