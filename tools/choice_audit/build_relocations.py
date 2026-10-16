#!/usr/bin/env python3
"""Fingerprint absolute operands from Ghidra instruction data, not byte scanning."""
import hashlib,json,re,struct
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def main():
    target='0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86'
    raw=(ROOT/'game/cm0102.exe').read_bytes();assert hashlib.sha256(raw).hexdigest()==target
    nt=struct.unpack_from('<I',raw,60)[0];optional=struct.unpack_from('<H',raw,nt+20)[0];count=struct.unpack_from('<H',raw,nt+6)[0]
    def read(address,size):
        for k in range(count):
            h=nt+24+optional+k*40;rva,n,offset=struct.unpack_from('<III',raw,h+12)
            if rva<=address-0x400000 and address-0x400000+size<=rva+n:return raw[offset+address-0x400000-rva:offset+address-0x400000-rva+size]
        raise AssertionError(hex(address))
    functions=json.loads((ROOT/'research/functions/choice-caller-helper-static.json').read_text())['functions']
    functions['006cb6c0']=json.loads((ROOT/'research/functions/choice-angle-lookup-static.json').read_text())
    external=json.loads((ROOT/'research/functions/external-lookup-static.json').read_text())['functions']
    for a,v in external.items():functions[a[2:]]=v['assembly']
    caller=json.loads((ROOT/'research/functions/corridor-choice-static.json').read_text())['functions']['0x006C6A30'];functions['006c6a30']={'items':caller['assembly']['items']+caller['assembly_tail']['items']}
    refs={}
    for name,v in functions.items():
        for ins in v['items']:
            address=int(ins['address'],16);code=bytes.fromhex(ins['bytes']);assert read(address,len(code))==code
            text=ins['instruction'];op=text.split()[0]
            if op=='CALL' or op.startswith('J') and '[' not in text:continue
            for match in re.finditer(r'0x([0-9a-f]{6,8})',text):
                old=int(match.group(1),16)
                if not 0x400000<=old<0xde7000:continue
                encoded=struct.pack('<I',old);assert code.count(encoded)==1,ins
                operand=address+code.index(encoded)
                value=dict(address=f'{operand:08x}',expected=f'{old:08x}',instruction=ins['address'],function=name)
                if operand in refs:assert refs[operand]['expected']==value['expected']
                refs[operand]=value
    for n in range(11):
        address=0x6c875c+n*4;value=int.from_bytes(read(address,4),'little');assert 0x6c6a30<=value<0x6c875c
        refs[address]=dict(address=f'{address:08x}',expected=f'{value:08x}',instruction=None,function='selector_jump_table')
    items=[refs[k] for k in sorted(refs)]
    (ROOT/'tools/penalty_oracle/choice_relocations.inc').write_text(''.join('{0x'+v['address']+',0x'+v['expected']+'},\n' for v in items))
    (ROOT/'research/functions/choice-caller-relocations.json').write_text(json.dumps(dict(target_sha256=target,scope='Instruction operands and eleven selector code pointers; fingerprint before any hook installation',count=len(items),items=items),indent=2)+'\n')
    print('fingerprinted_relocations='+str(len(items)))
if __name__=='__main__':main()
