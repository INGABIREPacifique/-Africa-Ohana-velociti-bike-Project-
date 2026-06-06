import glob
import os
import xml.etree.ElementTree as ET

base = os.path.join(os.path.dirname(__file__), '..', 'force-app', 'main', 'default', 'flows')
files = sorted(glob.glob(os.path.join(base, '*.flow-meta.xml')))
print('Flow summaries:')
for fp in files:
    tree = ET.parse(fp)
    root = tree.getroot()
    ns = {'md': 'http://soap.sforce.com/2006/04/metadata'}
    name = os.path.basename(fp).replace('.flow-meta.xml', '')
    status = root.find('md:status', ns)
    ptype = root.find('md:processType', ns)
    start = root.find('md:start', ns)
    recObj = ''
    recType = ''
    trigType = ''
    if start is not None:
        obj = start.find('md:object', ns)
        recObj = obj.text if obj is not None else ''
        recType = start.find('md:recordTriggerType', ns)
        recType = recType.text if recType is not None else ''
        trigType = start.find('md:triggerType', ns)
        trigType = trigType.text if trigType is not None else ''
    print(f'- {name}: status={status.text if status is not None else "?"}; type={ptype.text if ptype is not None else "?"}; object={recObj}; trigger={recType} {trigType}')
