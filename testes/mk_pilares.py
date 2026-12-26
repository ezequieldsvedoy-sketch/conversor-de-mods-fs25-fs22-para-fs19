# Monta t/pilares.zip: um trator do FS22 para testar os pilares 2 (shaders) e 3 (nós/i3dMapping).
import zipfile
s6=open('t/s6.bin','rb').read()
xml='''<?xml version="1.0" encoding="utf-8" standalone="no" ?>
<vehicle type="tractor">
    <base>
        <filename>trator.i3d</filename>
    </base>
    <wheels>
        <wheelConfigurations>
            <wheelConfiguration name="padrao">
                <wheels>
                    <wheel filename="$data/shared/wheels/tires/nokian/novo/710_70R42.xml" isLeft="true">
                        <physics repr="0>0|0" driveNode="rodaFL" restLoad="1"/>
                        <steering node="0>0|5"/>
                    </wheel>
                    <wheel filename="$data/shared/wheels/tires/nokian/novo/710_70R42.xml" isLeft="false">
                        <physics repr="0>0|1" restLoad="1"/>
                    </wheel>
                </wheels>
            </wheelConfiguration>
        </wheelConfigurations>
    </wheels>
    <i3dMappings>
        <i3dMapping id="trator_root" node="0>"/>
        <i3dMapping id="rodaFL" node="0>0|9"/>
        <i3dMapping id="sumiu" node="0>3|3"/>
    </i3dMappings>
</vehicle>
'''
i3d='''<?xml version="1.0" encoding="iso-8859-1"?>
<i3D name="t" version="1.6">
  <Files>
    <File fileId="1" filename="$data/shaders/vehicleShader.xml"/>
  </Files>
  <Materials>
    <Material name="pintura" materialId="1" customShaderId="1" customShaderVariation="vmaskUV2_colorMask">
      <CustomParameter name="RDT" value="1 1 0 0"/>
      <CustomParameter name="lightIds0" value="0 0 0 0"/>
    </Material>
    <Material name="vidro" materialId="2" customShaderId="1" customShaderVariation="fooBarInexistente"/>
    <Material name="aro" materialId="3" customShaderId="1" customShaderVariation="colormask"/>
  </Materials>
  <Shapes externalShapesFile="trator.i3d.shapes"/>
  <Scene>
    <TransformGroup name="trator_root" translation="0 0 0">
      <TransformGroup name="rodas">
        <TransformGroup name="rodaFLrepr"/>
        <TransformGroup name="rodaFRrepr"/>
        <TransformGroup name="rodaFL"/>
      </TransformGroup>
    </TransformGroup>
  </Scene>
</i3D>
'''
z=zipfile.ZipFile('t/pilares.zip','w')
z.writestr('modDesc.xml','<?xml version="1.0" encoding="utf-8" standalone="no" ?>\n<modDesc descVersion="66">\n    <storeItems>\n        <storeItem xmlFilename="trator.xml"/>\n    </storeItems>\n</modDesc>\n')
z.writestr('trator.xml',xml);z.writestr('trator.i3d',i3d);z.writestr('trator.i3d.shapes',s6);z.close()
