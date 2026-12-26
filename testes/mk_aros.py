# Monta t/aros.zip: trator do FS22 com um .i3d de rodas cujos aros usam o shader RIM (widthAndDiam).
#  aroA  (malha 1, material 1 = 12x40)     e aroB (malha 1, material 2 = 15x30): mesma malha, medidas diferentes -> cópia
#  aroC  (malha 3, material 1, mas o XML de roda manda 18.5x26) -> usa a medida do XML; tem um parafuso filho
#  aroD  (malha 4, material 1) citado no XML com 12x40 e 20x38 -> conflito, fica como no original
#  aroMisto (malha 2: parte 0 aro com material 1, parte 1 disco com material 3 sem RIM) -> só a parte do aro estica
#  aroEstatico (malha 5, rim_numberOfStatics) -> não coberto, fica como no original; pneu (malha 6) não é aro
import zipfile
i3d='''<?xml version="1.0" encoding="iso-8859-1"?>
<i3D name="rodas" version="1.6">
  <Files>
    <File fileId="1" filename="$data/shaders/vehicleShader.xml"/>
  </Files>
  <Materials>
    <Material name="aro_mat" materialId="1" diffuseColor="0.5 0.5 0.5 1" customShaderId="1" customShaderVariation="rim_colorMask">
      <CustomParameter name="colorMat0" value="1 0.65 0 0"/>
      <CustomParameter name="widthAndDiam" value="12 40 0 0"/>
    </Material>
    <Material name="aro_mat2" materialId="2" diffuseColor="0.5 0.5 0.5 1" customShaderId="1" customShaderVariation="rim_colorMask">
      <CustomParameter name="colorMat0" value="0.05 0.05 0.05 0"/>
      <CustomParameter name="widthAndDiam" value="15 30 0 0"/>
    </Material>
    <Material name="disco_mat" materialId="3" diffuseColor="0.5 0.5 0.5 1" customShaderId="1" customShaderVariation="colorMask">
      <CustomParameter name="colorMat0" value="0.2 0.2 0.2 0"/>
    </Material>
    <Material name="aro_estatico" materialId="4" diffuseColor="0.5 0.5 0.5 1" customShaderId="1" customShaderVariation="rim_numberOfStatics_colorMask">
      <CustomParameter name="widthAndDiam" value="12 40 0 0"/>
    </Material>
  </Materials>
  <Shapes externalShapesFile="rodas.i3d.shapes"/>
  <Scene>
    <TransformGroup name="rodas" nodeId="1">
      <Shape name="aroA" shapeId="1" translation="0.1 0 0" scale="1.61 0.682 0.682" nodeId="2" materialIds="1"/>
      <Shape name="aroB" shapeId="1" rotation="0 180 0" nodeId="3" materialIds="2"/>
      <TransformGroup name="grupoC" nodeId="4">
        <Shape name="aroC" shapeId="3" nodeId="5" materialIds="1">
          <TransformGroup name="parafuso" translation="0.1 0.2 0" nodeId="6"/>
        </Shape>
      </TransformGroup>
      <Shape name="aroD" shapeId="4" nodeId="7" materialIds="1"/>
      <Shape name="aroMisto" shapeId="2" nodeId="8" materialIds="1, 3"/>
      <Shape name="aroEstatico" shapeId="5" nodeId="9" materialIds="4"/>
      <Shape name="pneu" shapeId="6" nodeId="10" materialIds="3"/>
    </TransformGroup>
  </Scene>
</i3D>
'''
roda='''<?xml version="1.0" encoding="utf-8" standalone="no" ?>
<wheel>
    <default>
        <outerRim filename="rodas/rodas.i3d" node="0|2" widthAndDiam="18.5 26"/>
        <innerRim filename="rodas/rodas.i3d" node="0|3" widthAndDiam="12 40"/>
        <additional filename="rodas/rodas.i3d" node="0|3" widthAndDiam="20 38"/>
    </default>
</wheel>
'''
veic='''<?xml version="1.0" encoding="utf-8" standalone="no" ?>
<vehicle type="tractor">
    <base>
        <filename>trator.i3d</filename>
    </base>
    <wheels>
        <wheelConfigurations>
            <wheelConfiguration name="padrao">
                <wheels>
                    <wheel filename="rodas/roda.xml" isLeft="true">
                        <physics repr="0>0" restLoad="1" driveNode="0>0|0"/>
                    </wheel>
                </wheels>
            </wheelConfiguration>
        </wheelConfigurations>
    </wheels>
</vehicle>
'''
tr='''<?xml version="1.0" encoding="iso-8859-1"?>
<i3D name="t" version="1.6">
  <Shapes externalShapesFile="trator.i3d.shapes"/>
  <Scene>
    <TransformGroup name="trator_root"><TransformGroup name="eixo"><TransformGroup name="roda"/></TransformGroup></TransformGroup>
  </Scene>
</i3D>
'''
z=zipfile.ZipFile('t/aros.zip','w')
z.writestr('modDesc.xml','<?xml version="1.0" encoding="utf-8" standalone="no" ?>\n<modDesc descVersion="66">\n    <storeItems>\n        <storeItem xmlFilename="trator.xml"/>\n    </storeItems>\n</modDesc>\n')
z.writestr('trator.xml',veic);z.writestr('trator.i3d',tr);z.writestr('trator.i3d.shapes',open('t/s6.bin','rb').read())
z.writestr('rodas/rodas.i3d',i3d);z.writestr('rodas/rodas.i3d.shapes',open('t/aros_rodas.shapes','rb').read());z.writestr('rodas/roda.xml',roda)
z.close()
