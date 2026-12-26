#!/bin/bash
# Roda todos os testes do conversor. Uso: bash testes/testar.sh   (precisa de node + playwright + python3)
# Cada linha "ok/FALHOU" confere uma coisa que já funcionou; se alguma FALHOU, a mudança quebrou algo.
cd "$(dirname "$0")"; mkdir -p t; F=0
ok(){ if echo "$2" | grep -qE -- "$3"; then echo "ok      $1"; else echo "FALHOU  $1  (esperado: $3)"; F=$((F+1)); fi; }
nao(){ if echo "$2" | grep -qE -- "$3"; then echo "FALHOU  $1  (não devia aparecer: $3)"; F=$((F+1)); else echo "ok      $1"; fi; }
node mkshapes.js && python3 -I mk2.py && python3 -I mk3.py && python3 -I mk_casos.py && python3 -I mk_bh.py || { echo "não consegui montar os testes"; exit 1; }
L=$(node run2.js igual 2>&1);      nao "sem erro na página" "$L" PAGEERROR; ok "FS22->FS19: marchas removidas" "$L" "^trator.xml: marchas removidas"; ok "FS22->FS19: ícone e foto da loja" "$L" "ícone do esquema no formato do FS19 \| foto da loja .dds"; ok "FS22->FS19: sons do FS19" "$L" "sons no formato do FS19"; ok "FS22->FS19: peças copiadas (sem as texturas do jogo)" "$L" "peças do FS22 copiadas para dentro do mod: 9 \| texturas do jogo apontadas para .data, sem copiar: 1"
X=$(python3 -I -c "import zipfile;print(zipfile.ZipFile('t/out.zip').read('trator.xml').decode())"); ok "cubo do FS22 vai junto" "$X" 'filename="pecas_FS22/hubs/hub_n10_1.xml"'; ok "câmbio contínuo" "$X" 'minForwardGearRatio="10.1"'
L=$(node run2.js scale 2>&1);      ok "cubo diminuído 50%" "$L" "cubos reduzidos para 50%: 3"
L=$(node run3.js scale 2>&1);      X=$(python3 -I -c "import zipfile;print(zipfile.ZipFile('t/out.zip').read('trator.xml').decode())"); ok "cubo com linkNode 0>... diminuído" "$X" 'linkNode="0>0\|1\|0" filename="\$data/shared/wheels/hubs/hub_n10_1.xml" isLeft="true" scale="0.3 0.3 0.3"'
L=$(node run3.js del 2>&1);        X=$(python3 -I -c "import zipfile;print(zipfile.ZipFile('t/out.zip').read('trator.xml').decode())"); nao "cubo com linkNode 0>... removido" "$X" '<hub '
L=$(node app.js 2>&1);             ok "app (pastas data simuladas): salvou" "$L" "Salvo: FS19_mod.zip"; ok "app: mapa e placeable pegam peças do FS22" "$L" "placeable.xml: peças do FS22 copiadas"
L=$(node real.js 2>&1);            ok "7515: 20 peças de roda vazias tiradas" "$L" "peças de roda vazias tiradas: 20"; ok "7515: resto do XML idêntico" "$L" "Arquivos XML preservados: 10 de 30 idênticos ao original \| 20 só com as mudanças previstas"
L=$(node real2.js 2>&1);           ok "7515: opções do FS22 aplicadas no .i3d" "$L" "54 peça\(s\) ajustada\(s\)"; ok "7515: engates no formato do FS19" "$L" 'engates da opção "300" no formato do FS19'
ok "7515: só mudanças previstas no XML" "$L" "Arquivos XML preservados: [0-9]+ de 30 idênticos ao original \| [0-9]+ só com as mudanças previstas"
X=$(python3 -I -c "import zipfile;print(zipfile.ZipFile('t/jd7515b_out.zip').read('wheelsa/Traseira.xml').decode('utf-8-sig')[:20])"); ok "Traseira.xml: <?xml version=0.9 vira 1.0" "$X" '<\?xml version="1.0"'
sed "s#t/jd7515.zip#t/jd7515c.zip#; s#t/jd7515_out.zip#t/jd7515c_out.zip#" real.js > t/real3.js; cp t/real3.js real3.js; L=$(node real3.js 2>&1); X=$(python3 -I compara_bh.py t/jd7515c_out.zip)
ok "7515 x BH: 28 arquivos de roda iguais aos do BH (aro node + configuração da direita)" "$X" "28 de 28 arquivos de roda iguais aos do BH"
ok "7515 x BH: rodas do trator iguais (isLeft da duplagem, configId da direita, offset sem inverter)" "$X" "iguais ao BH: True"
ok "7515 x BH: mesmas referências quebradas que o BH tirou" "$L" "translatingPart x1, part x4, objectChange x1, turnLightLeft x3, turnLightRight x3, movingPart x3"
ok "7515 x BH: verificação do XML sem falha" "$L" "Arquivos XML preservados: [0-9]+ de [0-9]+ idênticos ao original \| [0-9]+ só com"
L=$(node multi.js t/jd_pasta.zip 2>&1); ok "mod em pasta com ZIP dentro sai inteiro" "$L" "ZIP final: .* pastas: Adesivos/ Partes/ pecas_FS22/ scripts/ sounds/ \| modDesc.xml na raiz"; nao "ZIP de dentro não vira outro mod" "$L" "pecas_extra"
L=$(node multi.js t/dois.zip 2>&1);    ok "2 mods em pastas = 2 ZIPs" "$L" "RESUMO: 2 de 2 mods convertidos"
L=$(node multi.js t/pacote.zip 2>&1);  ok "pacote: ZIP sem modDesc fica de fora" "$L" "extras.zip não tem modDesc.xml"
L=$(node multi.js t/windows.zip 2>&1); ok "ZIP do Windows" "$L" "modDesc.xml na raiz"
L=$(node multi.js t/pasta.zip 2>&1);   ok "peça do FS25 dentro de mod do FS22 convertida" "$L" "v10 para v5"; ok "arquivo estragado não derruba o resto" "$L" "Arquivos NÃO convertidos \(1\): pecas/estragado.i3d.shapes"; ok "e o ZIP sai mesmo assim (com o script de proteção)" "$L" "ZIP final: 21 arquivos"
python3 -I mk25.py; L=$(node run2.js igual 25to22 2>&1); ok "FS25->FS22: peças v10 para v7" "$L" "v10 para v7"; X=$(python3 -I -c "import zipfile;print(zipfile.ZipFile('t/out.zip').read('trator.xml').decode())"); ok "FS25->FS22: marchas ficam" "$X" "<forwardGear"
python3 -I mk2.py; L=$(node bridge.js 2>&1); ok "salvar no Android (pedaços)" "$L" '"ok":true'
rm -f t/jd7515_corrigido.zip; L=$(python3 -I ../ferramentas/fix_rodas_fs19.py t/jd7515.zip --testar); ok "fix_rodas_fs19.py --testar: 20 linhas" "$L" "20 linha\(s\) em 18 arquivo\(s\) seriam tiradas"; [ -f t/jd7515_corrigido.zip ] && { echo "FALHOU  --testar não deve criar arquivo"; F=$((F+1)); } || echo "ok      --testar não cria arquivo"
L=$(python3 -I ../ferramentas/fix_rodas_fs19.py t/jd7515.zip); ok "fix_rodas_fs19.py: cria MOD_corrigido.zip" "$L" "Mod corrigido: t/jd7515_corrigido.zip"
J=t/java; rm -rf $J; mkdir -p $J; javac -nowarn -encoding UTF-8 -source 8 -target 8 -d $J ../src/com/conversorfs/app/WheelEditor.java java/TesteWheelEditor.java 2>/dev/null
L=$(java -Dfile.encoding=UTF-8 -Dstdout.encoding=UTF-8 -cp $J TesteWheelEditor dados 2>/dev/null); ok "WheelEditor (Java): parse, flipOffsets, fixXmlDeclaration" "$L" "^TUDO OK"
L=$(lua5.1 lua/teste_scripts.lua ../lua/ 2>&1); ok "scripts .lua (simulação do FS19): opções da loja e proteção" "$L" "^TUDO OK"
L=$(python3 -I ../ferramentas/embutir_lua.py --conferir 2>&1); ok "HTML tem a mesma versão dos scripts .lua" "$L" "HTML igual aos .lua"
L=$(node real3.js 2>&1); ok "7515: scripts do conversor colocados na pasta scripts/ do mod" "$L" "scripts do conversor colocados no mod: scripts/conversor_opcoes.lua, scripts/conversor_protecao.lua"
X=$(python3 -I -c "import zipfile;z=zipfile.ZipFile('t/jd7515c_out.zip');print(all(z.read('scripts/'+n).decode()==open('../lua/'+n,encoding='utf-8').read() for n in ['conversor_opcoes.lua','conversor_protecao.lua']), 'conversorOpcoes=\"true\"' in z.read('JohnDeere7515.xml').decode('utf-8-sig'))"); ok "7515: .lua iguais e trator marcado" "$X" "True True"
sed "s#t/jd7515.zip#t/jd7515d.zip#; s#t/jd7515_out.zip#t/jd7515d_out.zip#" real.js > real4.js; L=$(node real4.js 2>&1); X=$(python3 -I -c "import zipfile;print(zipfile.ZipFile('t/jd7515d_out.zip').read('modDesc.xml').decode())")
ok "modDesc com scripts próprios: os do mod continuam" "$X" 'Scripts/categorizer.lua"/>'; ok "modDesc com scripts próprios: os do conversor entram" "$X" 'conversor_protecao.lua"/>'; ok "modDesc com scripts próprios: conferência sem falha" "$L" "Arquivos XML preservados: [0-9]+ de [0-9]+ idênticos ao original \| [0-9]+ só com"
L=$(node real3.js 2>&1); X=$(python3 -I - <<'PYEOF'
import zipfile,re
z=zipfile.ZipFile('t/jd7515c_out.zip');x=z.read('JohnDeere7515.xml').decode('utf-8-sig');s=z.read('JohnDeere7515_fs19sounds.xml').decode()
print('passengerSeats' in x,'gearLevers' in x,'mapHotspot' in x,'displayType="TEXT"' in x,'unitTextOverride' in x,'poseId' in x,
      x.count('displayType="NUMBER"'),'HONK_FENDT511C' in x,'switchLight template="SWITCH_01"' in x,'DEFAULT_HYDRAULIC_SOUND' in x,
      'externalSoundFile="JohnDeere7515_fs19sounds.xml"' in x,'sounds/valtra_s.xml' in x,len(re.findall(r'<(motorStart|motorStop|motor)\b',s)))
PYEOF
)
ok "7515: o que só o FS22 tem saiu (banco, alavanca, ícone do mapa, texto, unitTextOverride, poseId)" "$X" "^False False False False False False"
ok "7515: painel de texto virou número (4)" "$X" "False 4 "
ok "7515: buzina, luz e engate com sons do FS19" "$X" "4 True True True"
ok "7515: som do motor no formato do FS19 (6 sons do próprio mod) e o do FS22 saiu" "$X" "True False 6$"
ok "7515: conferência do XML sem falha depois da limpeza" "$L" "Arquivos XML preservados: [0-9]+ de [0-9]+ idênticos ao original \| [0-9]+ só com"
X=$(python3 -I -c "import zipfile,re;x=zipfile.ZipFile('t/jd7515c_out.zip').read('JohnDeere7515.xml').decode('utf-8-sig');print(re.search(r'<vehicle[^>]*>',x).group(0))")
ok "7515: linha do <vehicle> igual à do BH (type primeiro, depois as 2 marcas dos scripts)" "$X" '^<vehicle type="tractor" conversorOpcoes="true" conversorProtecao="true">$'
python3 -I mk_pilares.py; L=$(node multi.js t/pilares.zip 2>&1); X=$(python3 -I -c "import zipfile;z=zipfile.ZipFile('t/o_FS19_pilares.zip');print(z.read('trator.i3d').decode('latin-1'));print(z.read('trator.xml').decode())")
nao "pilares: sem erro na página" "$L" PAGEERROR; ok "pilar 2: o .i3d ajustado é gravado no ZIP" "$L" "i3d ajustado: trator.i3d"
ok "pilar 2: variação do FS22 vira a do FS19 (vmaskUV2_colorMask -> secondUV_colorMask)" "$X" 'customShaderVariation="secondUV_colorMask"'
nao "pilar 2: variação sem equivalente sai" "$X" "fooBarInexistente"; ok "pilar 2: maiúscula/minúscula da variação" "$X" 'customShaderVariation="colorMask"'
nao "pilar 2: parâmetro que o FS19 não tem sai" "$X" "lightIds0"; ok "pilar 2: parâmetro que o FS19 tem fica" "$X" '<CustomParameter name="RDT"'
ok "pilar 3: i3dMapping quebrado consertado pelo nome do nó" "$X" 'id="rodaFL" node="0>0\|2"'; ok "pilar 3: i3dMapping sem nó com o nome fica e é avisado" "$L" 'i3dMapping "sumiu" aponta para 0>3\|3'
ok "pilar 3: nó de roda que não existe é avisado" "$L" 'nós de roda que não existem no trator.i3d: steering node="0>0\|5"'; ok "pilares: conferência do XML sem falha" "$L" "Arquivos XML preservados: [0-9]+ de [0-9]+ idênticos ao original \| [0-9]+ só com"
python3 -I mk2.py; L=$(node run2.js igual 2>&1); X=$(python3 -I -c "import zipfile;z=zipfile.ZipFile('t/out.zip');print(z.read('pecas_FS22/hubs/hub_n10_1.i3d').decode());print(z.namelist())")
ok "pilar 4: textura do jogo aponta para \$data (não copia)" "$X" 'filename="\$data/shared/wheels/hubs/textures/hub_diffuse.dds"'; nao "pilar 4: .dds do jogo não vai para dentro do mod" "$X" "pecas_FS22/hubs/textures/hub_diffuse.dds"
ok "pilar 4: o relatório conta as texturas apontadas" "$L" "texturas do jogo base apontadas para .data em vez de copiadas: 1"
L=$(TEX=copiar node run2.js igual 2>&1); X=$(python3 -I -c "import zipfile;print(zipfile.ZipFile('t/out.zip').namelist())"); ok "pilar 4: opção Copiar ainda copia a textura" "$X" "pecas_FS22/hubs/textures/hub_diffuse.dds"
python3 -I mk_scripts.py; L=$(node multi.js t/scripts.zip 2>&1); X=$(python3 -I -c "import zipfile,re;a=zipfile.ZipFile('t/scripts.zip');b=zipfile.ZipFile('t/o_FS19_scripts.zip');print(all(n in b.namelist() and a.read(n)==b.read(n) for n in a.namelist() if n.endswith('.lua')),re.search(r'<extraSourceFiles>[\s\S]*?</extraSourceFiles>',b.read('modDesc.xml').decode('utf-8-sig')).group(0).count('sourceFile '))")
ok "scripts do mod: .lua ficam na mesma pasta, iguais byte a byte, e continuam no modDesc" "$X" "^True 3$"
L=$(bash acompanhar_scripts.sh 2>&1); ok "caminho do APK (ponte do Android): pasta de scripts e .lua preservados no ZIP final" "$L" "RESULTADO: TUDO PRESERVADO"
L=$(NOME="John Deere-7515 (1) Ação.zip" node multi.js t/pilares.zip 2>&1); X=$(python3 -I -c "import zipfile,re;print(re.search(r'descVersion=\"(\d+)\"',zipfile.ZipFile('t/o_FS19_John_Deere_7515_1_Acao.zip').read('modDesc.xml').decode()).group(1))" 2>&1)
ok "nome do ZIP que o FS19 aceita (FS19_ na frente, sem espaço, hífen, parêntese ou acento)" "$L" "SAIDAS: t/o_FS19_John_Deere_7515_1_Acao.zip"; ok "modDesc com descVersion 42 (igual ao BH)" "$X" "^42$"
python3 -I mk_i3dver.py; for R in 22to19:FS19 25to22:FS22; do L=$(node multi.js t/i3dver.zip ${R%%:*} 2>&1); X=$(python3 -I -c "import zipfile,re;print(re.search(r'<i3D[^>]*>',zipfile.ZipFile('t/o_${R##*:}_i3dver.zip').read('trator.i3d').decode('latin-1')).group(0))" 2>&1)
ok "cabeçalho do .i3d version 1.7 vira 1.6 (${R##*:})" "$X" 'version="1.6".*i3d-1.6.xsd'; done
L=$(node real3.js 2>&1); ok "7515: .i3d que já é 1.6 não muda o cabeçalho" "$L" 'Cabeçalho dos .i3d: 0 passado'
python3 -I mk2.py; python3 -I mk3.py; L=$(TEX=copiar node app.js 2>&1); X=$(python3 -I -c "import zipfile,re;z=zipfile.ZipFile('t/out_app.zip');print(' '.join(n for n in z.namelist() if n.endswith('.dds')),re.findall(r'filename=\"([^\"]+)\"',z.read('mapa.i3d').decode('latin-1')))")
ok "celular, Texturas = Copiar: texturas da pasta data do FS22 vão para dentro do mod" "$X" "pecas_FS22/maps/textures/terrain/grass_diffuse.dds"; ok "celular, Texturas = Copiar: caminho no .i3d aponta para a cópia" "$X" "'pecas_FS22/maps/textures/terrain/grass_diffuse.dds'"
L=$(node real3.js 2>&1); ok "estrutura: 7515 com todos os arquivos no mesmo caminho e sons iguais" "$L" "Estrutura de pastas: 39 de 39 arquivos do original no mesmo caminho \| texturas, sons e scripts do mod idênticos ao original: 6 de 6"
L=$(node multi.js t/jd_pasta.zip 2>&1); ok "estrutura: mod em pasta (Adesivos, Partes, sounds) preservado" "$L" "Estrutura de pastas: 12 de 12 arquivos do original no mesmo caminho \| texturas, sons e scripts do mod idênticos ao original: 4 de 4"
L=$(node estrutura_falha.js t/jd_pasta.zip 2>&1); ok "estrutura: se sumir ou mudar arquivo, a conversão acusa" "$L" "SUMIRAM: sounds/x.ogg .* MUDARAM: store_trator.png"; ok "estrutura: e marca NÃO CONCLUÍDA" "$L" "Estado: NÃO CONCLUÍDA"
python3 -I mk2.py >/dev/null; python3 -I mk3.py; python3 -I mk_pasta_mod.py >/dev/null; L=$(node app_pasta.js 2>&1); X=$(python3 -I -c "import zipfile;print(sorted(n for n in zipfile.ZipFile('t/out_pasta.zip').namelist() if n.startswith(('Adesivos/','Partes/','sounds/','modDesc')) and not n.endswith('/')))")
nao "pasta do mod (sem ZIP): sem erro na página" "$L" PAGEERROR; ok "pasta do mod (sem ZIP): lê todos os arquivos com as subpastas" "$L" "pasta do mod: 12 arquivos lidos, com as subpastas"
ok "pasta do mod (sem ZIP): estrutura igual e salva o ZIP pronto" "$L" "Estrutura de pastas: 12 de 12 arquivos do original no mesmo caminho"; ok "pasta do mod: nome sem o FS22 da pasta" "$L" "Salvo: FS19_John_Deere_6J_7515.zip"
ok "pasta do mod: Adesivos, Partes e sounds no ZIP final" "$X" "'Adesivos/a.dds', 'Partes/pecas_extra.zip', 'modDesc.xml', 'sounds/x.ogg'"
L=$(node nos.js 2>&1); nao "nomes: sem erro na página" "$L" PAGEERROR
ok "nomes: repr/driveNode/linkNode pelo i3dMapping viram o índice (id e node em qualquer ordem)" "$L" "^\\[axisFrontLeft\\] -> 0>0\\|2\\|0$"; ok "nomes: node antes do id também" "$L" "^\\[driveFrontLeft\\] -> 0>0\\|2\\|0\\|0$"
ok "nomes: espaço no nome ou no índice não atrapalha" "$L" "^\\[ hubFrontLeft \\] -> 0>0\\|2\\|0\\|1$"; ok "nomes: índice e nome sem i3dMapping ficam iguais" "$L" "^\\[semMapa\\] -> semMapa$"
python3 -I mk_cubos.py
L=$(node multi.js t/cubos_certo.zip 2>&1); X=$(python3 -I -c "import zipfile;print(zipfile.ZipFile('t/o_FS19_cubos_certo.zip').read('trator.xml').decode('utf-8-sig'))")
ok "cubo por nome (hubFrontLeft) certo: nenhum aviso de nó" "$L" "nós de roda que não existem no .i3d: 0"; ok "cubo por nome: Estado CONCLUÍDA" "$L" "^Estado: CONCLUÍDA$"
ok "cubo por nome: physics e hub continuam com o nome (o FS19 lê pelo i3dMappings)" "$X" '<hub linkNode="hubFrontLeft"/>'; ok "cubo por nome: i3dMapping igual" "$X" 'id="hubFrontLeft"'
L=$(node multi.js t/cubos_moveu.zip 2>&1); X=$(python3 -I -c "import zipfile;print(zipfile.ZipFile('t/o_FS19_cubos_moveu.zip').read('trator.xml').decode('utf-8-sig'))")
ok "cubo por nome mudou de lugar no .i3d: i3dMapping consertado pelo nome" "$L" 'i3dMapping "hubFrontLeft": o nó 0>0\|2\|0\|1 não existe no trator.i3d; achei pelo nome em 0>0\|1\|0'
ok "cubo por nome mudou de lugar: novo índice gravado" "$X" 'node="0>0\|1\|0"'
L=$(node multi.js t/cubos_sumiu.zip 2>&1); ok "cubo por nome que não existe: avisa o hub" "$L" 'nós de roda que não existem no trator.i3d: hub linkNode="hubFrontLeft"'; ok "cubo por nome que não existe: não marca como pronto" "$L" "Estado: CONCLUÍDA COM INCOMPATIBILIDADES"
# aros e cubos (shader RIM do FS22): medida gravada nos vértices
node mk_aros.js && python3 -I mk_aros.py; L=$(node multi.js t/aros.zip 2>&1); X=$(node aros_check.js t/aros.zip t/o_FS19_aros.zip rodas/rodas.i3d 2>&1)
nao "aros: sem erro na página" "$L$X" "PAGEERROR|Error"; ok "aros: relatório conta 4 malhas corrigidas, 1 cópia, conferidas no ZIP final" "$L" "Aros e cubos \(shader RIM\): 4 malha\(s\) com a medida gravada nos vértices \(1 cópia\(s\) para medidas diferentes\) \| 2 material\(is\) sem RIM \| não corrigidos: 2 \| conferido no ZIP final: 4 de 4 com a medida certa"
ok "aros: 12x40 vira 30,48 cm de largura e 101,60 cm de diâmetro (rimScaleM)" "$X" "^aroA: shapeId 1 \| materiais 1 -> 5:colorMask \| parte 0: largura 30.48 cm, diâmetro 101.60 cm"
ok "aros: mesma malha com outra medida (15x30) vira cópia com novo shapeId" "$X" "^aroB: shapeId 1 -> 7 \| materiais 2 -> 2:colorMask \| parte 0: largura 38.10 cm, diâmetro 76.20 cm"
ok "aros: widthAndDiam do XML de roda (18.5x26) manda sobre o do .i3d" "$X" "^aroC: shapeId 3 \| materiais 1 -> 5:colorMask \| parte 0: largura 46.99 cm, diâmetro 66.04 cm"
ok "aros: malha com aro e disco: só a parte do aro estica" "$X" "^aroMisto: .*parte 0: largura 30.48 cm, diâmetro 101.60 cm .*parte 1: largura 10.00 cm, diâmetro 50.00 cm \(escala 1.0000 1.0000\)"
ok "aros: nó com 2 medidas no XML fica como no original (RIM)" "$X" "^aroD: shapeId 4 \| materiais 1 -> 1:RIM_colorMask wd=12x40 \| parte 0: largura 103.80 cm"; ok "aros: o motivo aparece no relatório" "$L" "o mesmo nó é usado com medidas diferentes \(12 40 / 20 38\)"
ok "aros: variação numberOfStatics não é mexida" "$X" "^aroEstatico: shapeId 5 \| materiais 4 -> 4:RIM_numberOfStatics_colorMask"; ok "aros: pneu (sem RIM) não muda" "$X" "^pneu: .*escala 1.0000 1.0000"
nao "aros: normais pela inversa transposta, tangentes e lado certos" "$X" "normais \(erro máx\) [0-9.]+e-[1-6]\b|tangentes [0-9.]+e-[1-6]\b|lado mudou [1-9]"; nao "aros: UV, cores e triângulos iguais; esfera cobre a malha" "$X" "iguais: NÃO|cobre todos: NÃO"
nao "aros: posição, rotação, escala e filhos dos nós iguais" "$X" "NÓ MUDOU|NÓS NOVOS|FALTA"; ok "aros: material copiado sem RIM e sem widthAndDiam; o original continua para o aro não corrigido" "$(python3 -I -c "import zipfile,re;t=zipfile.ZipFile('t/o_FS19_aros.zip').read('rodas/rodas.i3d').decode('latin-1');print(re.search(r'<Material name=\"aro_mat\" materialId=\"5\"[^>]*>[\s\S]*?</Material>',t).group(0).replace(chr(10),' '),'|',t.count('widthAndDiam'))")" 'customShaderVariation="colorMask">.*colorMat0.*</Material> \| 2$'
ok "aros: .shapes final convertido para v5 e validado" "$L" "v7 para v5 \(7 peças, geometria idêntica ao original\)"
L=$(AROS=nao node multi.js t/aros.zip 2>&1); X=$(node aros_check.js t/aros.zip t/o_FS19_aros.zip rodas/rodas.i3d 2>&1); ok "aros: opção desligada não mexe em nada" "$L" "correção desligada em Configurações"; ok "aros: desligada, o aro fica com o shader RIM" "$X" "^aroA: shapeId 1 \| materiais 1 -> 1:RIM_colorMask"
L=$(node multi.js t/aros.zip 25to22 2>&1); ok "aros: rota para o FS22 não mexe (o FS22 tem o shader RIM)" "$L" "não se aplica ao FS22"
if [ -f dados/bh_aros/Rodas_v5.i3d.shapes ]; then node mk_aros_real.js && python3 -I -c "
import zipfile
a=zipfile.ZipFile('t/jd7515.zip');z=zipfile.ZipFile('t/aros_7515.zip','w')
for n in a.namelist():z.writestr(n,a.read(n))
z.writestr('wheelsa/Rodas.i3d.shapes',open('t/Rodas_v7.i3d.shapes','rb').read());z.close()
z=zipfile.ZipFile('t/aros_rim001.zip','w');z.writestr('modDesc.xml','<?xml version=\"1.0\"?>\n<modDesc descVersion=\"66\"/>\n')
z.writestr('rodas/rim001.i3d',open('dados/bh_aros/rim001.i3d','rb').read());z.writestr('rodas/rim001.i3d.shapes',open('t/rim001_v7.i3d.shapes','rb').read());z.close()"
L=$(node multi.js t/aros_7515.zip 2>&1); X=$(node aros_check.js t/aros_7515.zip t/o_FS19_aros_7515.zip wheelsa/Rodas.i3d 2>&1)
ok "7515 real: aro 12x40 (malha 2) com a medida gravada, conferido no ZIP final" "$L" "conferido no ZIP final: 2 de 2 com a medida certa"; ok "7515 real: os 26 nós de aro com 30,48 x 101,60 cm" "$(echo "$X" | grep -c 'shapeId 2 | materiais 3[789] -> 3[789]:colorMask | parte 0: largura 30.48 cm, diâmetro 101.60 cm')" "^13$"
ok "7515 real: as 575 peças do Rodas.i3d com UV, cores e triângulos iguais" "$(echo "$X" | grep -c 'iguais: sim')" "^575$"; nao "7515 real: nenhum nó mudou" "$X" "NÓ MUDOU|NÓS NOVOS|FALTA|Error|lado mudou [1-9]|cobre todos: NÃO"
L=$(node multi.js t/aros_rim001.zip 2>&1); X=$(node aros_check.js t/aros_rim001.zip t/o_FS19_aros_rim001.zip rodas/rim001.i3d 2>&1)
ok "rim001 do FS22 (1254 vértices, igual ao shapeId 7 do 6135J): 12x40 -> 30,48 x 101,60 cm" "$X" "^shape: shapeId 2 \| materiais 1 -> 1:colorMask \| parte 0: largura 30.48 cm, diâmetro 101.60 cm"; ok "rim001: 8 malhas conferidas no ZIP final" "$L" "conferido no ZIP final: 8 de 8"
else echo "pulado: testes com as malhas reais (dados/bh_aros não está aqui)"; fi
python3 -I mk_casos.py >/dev/null; python3 -I mk2.py >/dev/null; L=$(node app_salvar.js 2>&1)
nao "salvar na pasta do conversor: sem erro na página" "$L" PAGEERROR; nao "salvar na pasta: nunca abre o Salvar como nem mistura 2 arquivos" "$L" "ERRO"
ok "salvar na pasta: 1º mod gravado" "$L" "^gravou FS19_TratorA.zip [0-9]+$"; ok "salvar na pasta: 2º mod gravado depois" "$L" "^gravou FS19_TratorB.zip [0-9]+$"
ok "salvar na pasta: a tela mostra onde salvou" "$L" "TELA: ✔ Salvo em Download/Conversor de Mods/FS19_TratorA.zip✔ Salvo em Download/Conversor de Mods/FS19_TratorB.zip"
ok "salvar na pasta: é o padrão" "$L" "OPCAO: pasta"
L=$(FALHA=1 node app_salvar.js 2>&1); ok "salvar na pasta: se não gravar, diz como tentar de novo" "$L" 'Não salvou FS19_TratorA.zip na pasta do conversor .*Perguntar onde salvar'
L=$(RENOMEIA=1 node app_salvar.js 2>&1); ok "salvar na pasta: se o Android renomear para (1), avisa para renomear" "$L" 'salvou como "FS19_TratorB \(1\).zip". Renomeie para FS19_TratorB.zip'
python3 -I mk2.py
echo; [ $F -eq 0 ] && echo "TUDO OK" || echo "$F TESTE(S) FALHARAM"; exit $F
