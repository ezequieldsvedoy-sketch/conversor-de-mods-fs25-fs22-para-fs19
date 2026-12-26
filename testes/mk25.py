import zipfile
s6=open('t/s10.bin','rb').read()
veh='''<?xml version="1.0" encoding="utf-8" standalone="no" ?>
<vehicle type="tractor">
    <storeData><image>store_trator.png</image></storeData>
    <base>
        <filename>trator.i3d</filename>
        <schemaOverlay attacherJointPosition="0 0" name="VEHICLE"/>
    </base>
    <motorized>
        <motorConfigurations>
            <motorConfiguration name="150cv">
                <motor torqueScale="1" maxRpm="2100" maxForwardSpeed="50" maxBackwardSpeed="20"/>
                <transmission autoGearChangeTime="1"><forwardGear maxSpeed="5"/><forwardGear maxSpeed="50"/><backwardGear maxSpeed="20"/></transmission>
            </motorConfiguration>
        </motorConfigurations>
    </motorized>
    <lights><sharedLight linkNode="0>1" filename="$data/shared/assets/lights/frontLight.xml"/></lights>
    <wheels>
        <hubs>
            <hub linkNode="wheelLeftFront" filename="$data/shared/wheels/hubs/hub_n10_1.xml" isLeft="true" scale="0.6 0.6 0.6"/>
            <hub linkNode="wheelRightFront" filename="$data/shared/wheels/hubs/hub_n10_1.xml" isLeft="false" scale="0.6 0.6 0.6"/>
            <hub linkNode="wheelLeftBack" filename="$data/shared/wheels/hubs/hub_n8_3.xml" isLeft="true"/>
        </hubs>
        <wheelConfigurations><wheelConfiguration name="padrao" price="0"><wheels>
            <wheel filename="$data/shared/wheels/tires/michelin/axiobib2/650_85R38.xml" isLeft="true"/>
            <wheel filename="$data/shared/wheels/tires/nokian/novo/710_70R42.xml" isLeft="true"/>
            <wheel filename="$data/shared/wheels/tires/nokian/xyz/999_99R99.xml" isLeft="true"/>
        </wheels></wheelConfiguration></wheelConfigurations>
    </wheels>
</vehicle>
'''
with zipfile.ZipFile('t/mod.zip','w') as z:
    z.writestr('modDesc.xml','<modDesc descVersion="72"><storeItems><storeItem xmlFilename="trator.xml"/></storeItems></modDesc>')
    z.writestr('trator.xml',veh)
    z.writestr('store_trator.png','x');z.writestr('store_trator.dds','x')
    z.writestr('trator.i3d','<i3D name="t" version="1.6"><Files/><Materials/><Shapes externalShapesFile="trator.i3d.shapes"/><Scene><TransformGroup name="a" translation="0 0 0"/></Scene></i3D>')
    z.writestr('trator.i3d.shapes',s6)
with zipfile.ZipFile('t/orig.zip','w') as z:   # como se fosse a pasta hubs + algumas peças do FS22
    z.writestr('hubs/hub_n10_1.xml','<?xml version="1.0"?>\n<hub>\n    <filename>$data/shared/wheels/hubs/hub_n10_1.i3d</filename>\n    <nodes left="0>0" right="0>1"/>\n</hub>\n')
    z.writestr('hubs/hub_n10_1.i3d','<i3D name="hub" version="1.6"><Files><File fileId="1" filename="textures/hub_diffuse.dds"/><File fileId="2" filename="$data/shared/default_normal.dds"/></Files><Shapes externalShapesFile="hub_n10_1.i3d.shapes"/><Scene><Shape name="hubL"/></Scene></i3D>')
    z.writestr('hubs/hub_n10_1.i3d.shapes',s6)
    z.writestr('hubs/textures/hub_diffuse.dds','DDS')
    z.writestr('tires/nokian/novo/710_70R42.xml','<wheel><default><filename>$data/shared/wheels/tires/nokian/novo/tire.i3d</filename></default></wheel>')
    z.writestr('tires/nokian/novo/tire.i3d','<i3D name="tire" version="1.6"><Files/><Shapes externalShapesFile="tire.i3d.shapes"/><Scene/></i3D>')
    z.writestr('tires/nokian/novo/tire.i3d.shapes',s6)
    z.writestr('assets/lights/frontLight.xml','<light><filename>frontLight.i3d</filename></light>')
    z.writestr('assets/lights/frontLight.i3d','<i3D name="l" version="1.6"><Files/><Shapes externalShapesFile="frontLight.i3d.shapes"/><Scene/></i3D>')
    z.writestr('assets/lights/frontLight.i3d.shapes',s6)
with zipfile.ZipFile('t/shared.zip','w') as z:   # FS20
    for n in ['shared/wheels/hubs/hub_n10_1.xml','shared/wheels/hubs/hub_n8_1.xml','shared/wheels/tires/michelin/axiobib/650_85R38.xml','shared/default_normal.ast']:
        z.writestr(n,'<x/>')
