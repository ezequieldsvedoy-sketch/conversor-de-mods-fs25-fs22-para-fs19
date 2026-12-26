# Monta 3 tratores do FS22 com rodas e cubos por NOME (i3dMapping), como o exemplo:
#   <physics repr="axisFrontLeft" driveNode="driveFrontLeft"/>  <hub linkNode="hubFrontLeft"/>
# t/cubos_certo.zip : os 3 nomes existem no .i3d nos índices do i3dMapping
# t/cubos_moveu.zip : o hubFrontLeft mudou de lugar no .i3d (o índice do i3dMapping não existe mais) -> conserta pelo nome
# t/cubos_sumiu.zip : não existe hubFrontLeft no .i3d -> avisa (não inventa)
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
                        <physics repr="axisFrontLeft"
                                 driveNode="driveFrontLeft"/>
                    </wheel>
                </wheels>
            </wheelConfiguration>
        </wheelConfigurations>
        <hubs>
            <hub linkNode="hubFrontLeft"/>
        </hubs>
    </wheels>
    <i3dMappings>
        <i3dMapping id="axisFrontLeft"
                    node="0>0|2|0"/>

        <i3dMapping id="driveFrontLeft"
                    node="0>0|2|0|0"/>

        <i3dMapping id="hubFrontLeft"
                    node="0>0|2|0|1"/>
    </i3dMappings>
</vehicle>
'''
def i3d(eixo,fora):
    return '''<?xml version="1.0" encoding="iso-8859-1"?>
<i3D name="t" version="1.6">
  <Shapes externalShapesFile="trator.i3d.shapes"/>
  <Scene>
    <TransformGroup name="trator_root">
      <TransformGroup name="vis">
        <TransformGroup name="a"/>
        <TransformGroup name="b">'''+fora+'''</TransformGroup>
        <TransformGroup name="rodas">
          <TransformGroup name="axisFrontLeft">'''+eixo+'''</TransformGroup>
        </TransformGroup>
      </TransformGroup>
    </TransformGroup>
  </Scene>
</i3D>
'''
casos={'certo':i3d('<TransformGroup name="driveFrontLeft"/><TransformGroup name="hubFrontLeft"/>',''),
       'moveu':i3d('<TransformGroup name="driveFrontLeft"/>','<TransformGroup name="hubFrontLeft"/>'),
       'sumiu':i3d('<TransformGroup name="driveFrontLeft"/>','')}
for k,v in casos.items():
    z=zipfile.ZipFile('t/cubos_'+k+'.zip','w')
    z.writestr('modDesc.xml','<?xml version="1.0" encoding="utf-8" standalone="no" ?>\n<modDesc descVersion="66">\n    <storeItems>\n        <storeItem xmlFilename="trator.xml"/>\n    </storeItems>\n</modDesc>\n')
    z.writestr('trator.xml',xml);z.writestr('trator.i3d',v);z.writestr('trator.i3d.shapes',s6);z.close()
