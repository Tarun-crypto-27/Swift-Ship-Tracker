"""Offline structural checks only; actual Salesforce compile/deploy still required."""
from pathlib import Path
import json
import re
import xml.etree.ElementTree as ET

root=Path(__file__).resolve().parents[1]
src=root/'force-app/main/default'
ai=root/'agentforce-metadata/main/default'
ns={'m':'http://soap.sforce.com/2006/04/metadata'}
def read(path): return ET.parse(path).getroot()
def field(node,name): return node.findtext('m:'+name,namespaces=ns)
xmls=list(root.rglob('*.xml'))
for p in xmls: read(p)
jsons=list(root.rglob('*.json'))
for p in jsons: json.loads(p.read_text())
objs={p.name for p in (src/'objects').iterdir()}
assert objs=={'Parcel__c','Sender__c','Receiver__c','Delivery__c'}
fields=set()
for p in src.glob('objects/*/fields/*.xml'):
    obj=p.parent.parent.name
    node=read(p)
    assert field(node,'fullName')==p.name.split('.field-meta')[0]
    fields.add(obj+'.'+field(node,'fullName'))
    target=field(node,'referenceTo')
    if target: assert target in objs,(p,target)
for p in src.glob('permissionsets/*.xml'):
    for node in read(p).findall('m:fieldPermissions',ns):
        assert field(node,'field') in fields,(p,field(node,'field'))
for p in src.glob('flows/*.xml'):
    node=read(p); v={field(a,'name'):a for a in node.findall('m:variables',ns)}
    for a in node.findall('m:actionCalls',ns):
        target=field(a,'actionName')
        apex=(src/'classes'/f'{target}.cls').read_text()
        for prm in a.findall('m:inputParameters',ns):
            n=field(prm,'name')
            assert n in v and field(v[n],'isInput')=='true' and re.search(r'\b'+n+r'\s*;',apex),(p,n)
        for prm in a.findall('m:outputParameters',ns):
            n=field(prm,'name')
            assert n in v and field(v[n],'isOutput')=='true' and re.search(r'\b'+n+r'\s*;',apex),(p,n)
for p in ai.glob('genAiFunctions/*/*.xml'):
    node=read(p)
    target=field(node,'invocationTarget')
    if field(node,'invocationTargetType')=='flow':
        vars={field(a,'name'):a for a in read(src/'flows'/f'{target}.flow-meta.xml').findall('m:variables',ns)}
        for io in ('input','output'):
            data=json.loads((p.parent/io/'schema.json').read_text())
            assert set(data['properties'])=={n for n,a in vars.items() if field(a,'isInput' if io=='input' else 'isOutput')=='true'},p
for p in src.glob('classes/*.cls'):assert Path(str(p)+'-meta.xml').exists(),p
config=json.loads((root/'sfdx-project.json').read_text())
for d in config['packageDirectories']:assert (root/d['path']).is_dir()
print(f'PASS: {len(xmls)} XML files, {len(jsons)} JSON files, {len(objs)} objects, {len(fields)} custom fields; Flow/Apex/action and permission references checked.')
print('NOT TESTED: Salesforce org compilation, Apex test execution, licenses, deployment, UI, Agentforce preview.')
