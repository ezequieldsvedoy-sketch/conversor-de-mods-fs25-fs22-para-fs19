#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
fix_rodas_fs19.py - corrige as rodas de mods do FS22 para o FS19/FS20 (o "cubo espetado").

No FS22, uma peça de roda com o nó vazio, por exemplo
    <innerRim filename="wheelsa/Rodas.i3d" nodeLeft="" nodeRight="" />
quer dizer "nenhuma peça". No FS19 ela vira o .i3d INTEIRO (todas as rodas, gaiolas e
pneus juntos na roda). O script tira só essas linhas; o resto do arquivo fica igual,
byte por byte.

Uso:
    python fix_rodas_fs19.py MOD.zip            # cria MOD_corrigido.zip
    python fix_rodas_fs19.py pasta_do_mod       # corrige a pasta (guarda .bak dos originais)
    python fix_rodas_fs19.py MOD.zip --testar   # só mostra o que mudaria

Só usa a biblioteca padrão do Python 3 (funciona no Termux e no PC).
"""
import os
import re
import sys
import zipfile

USO = """Uso:
    python fix_rodas_fs19.py MOD.zip            # cria MOD_corrigido.zip
    python fix_rodas_fs19.py pasta_do_mod       # corrige a pasta (guarda .bak dos originais)
    python fix_rodas_fs19.py MOD.zip --testar   # só mostra o que mudaria"""

# atributos de uma tag; aceita ">" dentro das aspas (ex.: node="0>0|1")
ATT = r'(?:\s+[^\s=/>]+\s*=\s*"[^"]*")*'
PECA = re.compile(r'[ \t]*<(tire|outerRim|innerRim|additional)(' + ATT + r')\s*(/>|>\s*</\1>)[ \t]*\r?\n?')
NOS = re.compile(r'\snode(?:Left|Right)?="([^"]*)"')


def peca_vazia(atributos):
    """Tem arquivo, não usa widthAndDiam e todos os nós (node/nodeLeft/nodeRight) estão vazios."""
    if not re.search(r'\sfilename="[^"]+"', atributos) or re.search(r'\swidthAndDiam=', atributos):
        return False
    nos = [v.strip() for v in NOS.findall(atributos)]
    return bool(nos) and all(v == '' for v in nos)


def corrigir(dados):
    """Recebe os bytes de um XML. Devolve (bytes corrigidos, linhas tiradas)."""
    texto = dados.decode('latin-1')            # latin-1 guarda cada byte como está (UTF-8 também passa intacto)
    if '<vehicle' in texto or not re.search(r'<wheel\b', texto):
        return dados, []                       # só arquivos de roda; o XML do veículo não é mexido
    tiradas = []

    def troca(m):
        if peca_vazia(m.group(2)):
            tiradas.append(m.group(0).strip())
            return ''
        return m.group(0)

    novo = PECA.sub(troca, texto)
    return (novo.encode('latin-1'), tiradas) if tiradas else (dados, [])


def mostrar(nome, tiradas):
    print('%s: %d linha(s) tirada(s)' % (nome, len(tiradas)))
    for t in tiradas:
        print('    - ' + t.encode('latin-1').decode('utf-8', 'replace'))


def fazer_zip(caminho, testar):
    base, _ = os.path.splitext(caminho)
    saida = base + '_corrigido.zip'
    total = arquivos = 0
    with zipfile.ZipFile(caminho) as zin:
        zout = None if testar else zipfile.ZipFile(saida, 'w', zipfile.ZIP_DEFLATED)
        try:
            for info in zin.infolist():
                dados = zin.read(info)
                if not info.is_dir() and info.filename.lower().endswith('.xml'):
                    novo, tiradas = corrigir(dados)
                    if tiradas:
                        mostrar(info.filename, tiradas)
                        total += len(tiradas)
                        arquivos += 1
                        dados = novo
                if zout is not None:
                    zi = zipfile.ZipInfo(info.filename, info.date_time)   # mesmo nome e data do original
                    zi.external_attr = info.external_attr
                    zi.compress_type = zipfile.ZIP_STORED if info.is_dir() else zipfile.ZIP_DEFLATED
                    zout.writestr(zi, dados)
        finally:
            if zout is not None:
                zout.close()
    return total, arquivos, (None if testar else saida)


def fazer_pasta(pasta, testar):
    total = arquivos = 0
    for raiz, _, nomes in os.walk(pasta):
        for n in sorted(nomes):
            if not n.lower().endswith('.xml'):
                continue
            arq = os.path.join(raiz, n)
            with open(arq, 'rb') as f:
                dados = f.read()
            novo, tiradas = corrigir(dados)
            if not tiradas:
                continue
            mostrar(os.path.relpath(arq, pasta), tiradas)
            total += len(tiradas)
            arquivos += 1
            if not testar:
                bak = arq + '.bak'
                if not os.path.exists(bak):           # o .bak guarda sempre o original (não é sobrescrito)
                    with open(bak, 'wb') as f:
                        f.write(dados)
                with open(arq, 'wb') as f:
                    f.write(novo)
    return total, arquivos


def main(args):
    testar = '--testar' in args
    alvos = [a for a in args if not a.startswith('--')]
    if len(alvos) != 1:
        print(USO)
        return 2
    alvo = alvos[0]
    if os.path.isdir(alvo):
        total, arquivos = fazer_pasta(alvo, testar)
        saida = None if testar else alvo
    elif os.path.isfile(alvo) and zipfile.is_zipfile(alvo):
        total, arquivos, saida = fazer_zip(alvo, testar)
    else:
        print('Não achei a pasta ou o ZIP: ' + alvo)
        return 1
    print()
    if not total:
        print('Nada para corrigir: nenhuma peça de roda com nó vazio.')
        if saida and saida.endswith('_corrigido.zip'):
            print('(o ZIP %s foi criado igual ao original)' % saida)
    elif testar:
        print('Modo --testar: %d linha(s) em %d arquivo(s) seriam tiradas. Nada foi alterado.' % (total, arquivos))
    elif saida.endswith('_corrigido.zip'):
        print('Pronto: %d linha(s) tiradas em %d arquivo(s). Mod corrigido: %s' % (total, arquivos, saida))
    else:
        print('Pronto: %d linha(s) tiradas em %d arquivo(s). Os originais ficaram com .bak do lado.' % (total, arquivos))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
