#!/usr/bin/env python3
"""Byte/decode audit of the five newly inventoried cold-refresh dependencies."""
import hashlib,json,re,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def audit():
 path=ROOT/'research/functions/recovery-cold-static.json';d=json.loads(path.read_text())
 assert hashlib.sha256((ROOT/'game/cm0102.exe').read_bytes()).hexdigest()==d['target_sha256']
 report={}
 for start,block in d['functions'].items():
  assert not block['has_more'] and block['offset']==0 and block['total']==len(block['items'])
  items=block['items'];end=max(int(i['address'],16)+len(bytes.fromhex(i['bytes'])) for i in items)
  out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address=0x{start}',f'--stop-address={end:#x}',str(ROOT/'game/cm0102.exe')],text=True)
  decoded={f'{int(m[1],16):08x}':m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
  assert decoded=={i['address']:i['bytes'] for i in items},start
  calls={i['address']:i['instruction'].split()[-1] for i in items if i['instruction'].startswith('CALL')}
  report[start]=dict(instructions=len(items),calls=calls)
 helper=d['functions']['0076e040']['items']
 assert len(helper)==14 and not report['0076e040']['calls']
 assert helper[0]['bytes']=='0fbe442408' and helper[-1]['bytes']=='c20800'
 return dict(target_sha256=d['target_sha256'],independent_decoder_matches=True,functions=report,
             scope='Five direct dependencies inventoried; their transitive closure remains open.')
if __name__=='__main__':
 result=audit();(ROOT/'research/experiments/recovery-cold-audit.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
