import zipfile,json,base64
s6=open('t/s6.bin','rb').read()
b=lambda x:base64.b64encode(x if isinstance(x,bytes) else x.encode()).decode()
fs22={
 'shared/wheels/hubs/hub_n10_1.xml':'<hub>\n    <filename>$data/shared/wheels/hubs/hub_n10_1.i3d</filename>\n    <nodes left="0>0" right="0>1"/>\n</hub>',
 'shared/wheels/hubs/hub_n10_1.i3d':'<i3D name="hub"><Files><File fileId="1" filename="textures/hub_diffuse.dds"/><File fileId="2" filename="$data/shared/default_normal.dds"/></Files><Shapes externalShapesFile="hub_n10_1.i3d.shapes"/><Scene/></i3D>',
 'shared/wheels/hubs/hub_n10_1.i3d.shapes':s6,'shared/wheels/hubs/textures/hub_diffuse.dds':'DDS',
 'shared/wheels/tires/nokian/novo/710_70R42.xml':'<wheel><default><filename>$data/shared/wheels/tires/nokian/novo/tire.i3d</filename></default></wheel>',
 'shared/wheels/tires/nokian/novo/tire.i3d':'<i3D name="t"><Files/><Shapes externalShapesFile="tire.i3d.shapes"/><Scene/></i3D>','shared/wheels/tires/nokian/novo/tire.i3d.shapes':s6,
 'shared/assets/lights/frontLight.xml':'<light><filename>frontLight.i3d</filename></light>',
 'shared/assets/lights/frontLight.i3d':'<i3D name="l"><Files/><Shapes externalShapesFile="frontLight.i3d.shapes"/><Scene/></i3D>','shared/assets/lights/frontLight.i3d.shapes':s6,
 'shared/default_normal.dds':'DDS',
 'placeables/silo/silo.i3d':'<i3D name="silo"><Files><File fileId="1" filename="silo_diffuse.dds"/></Files><Shapes externalShapesFile="silo.i3d.shapes"/><Scene/></i3D>','placeables/silo/silo.i3d.shapes':s6,'placeables/silo/silo_diffuse.dds':'DDS',
 'maps/textures/terrain/grass_diffuse.dds':'DDS'}
fs19={'shared/wheels/hubs/hub_n10_1.xml':'<x/>','shared/wheels/hubs/hub_n8_1.xml':'<x/>','shared/wheels/tires/michelin/axiobib/650_85R38.xml':'<x/>','shared/default_normal.dds':'DDS'}
json.dump({'FS22':{'nome':'/storage/emulated/0/Download/Tudo FS22/data','f':{k:b(v) for k,v in fs22.items()}},
           'FS19':{'nome':'/storage/emulated/0/Download/FS19/data','f':{k:b(v) for k,v in fs19.items()}}},open('t/pastas.json','w'))
z=zipfile.ZipFile('t/mod.zip','a')
z.writestr('placeable.xml','<placeable type="silo"><base><filename>$data/placeables/silo/silo.i3d</filename></base></placeable>')
z.writestr('mapa.i3d','<i3D name="mapa" version="1.6"><Files><File fileId="1" filename="$data/maps/textures/terrain/grass_diffuse.dds"/><File fileId="2" filename="$data/shared/default_normal.dds"/></Files><Shapes externalShapesFile="mapa.i3d.shapes"/><Scene><TransformGroup name="m"/></Scene></i3D>')
z.writestr('mapa.i3d.shapes',s6);z.close()
