#!/usr/bin/env python3
"""Verify nonnull 005409B0 closure and the two selector/address helpers."""
import hashlib,json,re,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def audit():
 d=json.loads((ROOT/'research/functions/club-date-selector-static.json').read_text())
 assert hashlib.sha256((ROOT/'game/cm0102.exe').read_bytes()).hexdigest()==d['target_sha256']
 old=json.loads((ROOT/'research/functions/recovery-cold-static.json').read_text())
 blocks={'005409b0':d['predicate'],**{k:old['functions'][k] for k in ['0076d780','0076e040']}}
 counts={};calls={}
 for start,block in blocks.items():
  assert not block['has_more'] and block['total']==len(block['items']) and block['offset']==0
  items={int(i['address'],16):i for i in block['items']};end=max(a+len(bytes.fromhex(i['bytes'])) for a,i in items.items())
  out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address=0x{start}',f'--stop-address={end:#x}',str(ROOT/'game/cm0102.exe')],text=True)
  decoded={int(m[1],16):m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
  assert decoded=={a:i['bytes'] for a,i in items.items()}
  seen=set();todo=[int(start,16)];reached_calls={}
  while todo:
   a=todo.pop()
   if a in seen:continue
   seen.add(a);i=items[a];op=i['instruction'];fall=a+len(bytes.fromhex(i['bytes']))
   if op.startswith('RET'):continue
   if a==0x5409bc:todo.append(0x540a2a);continue
   if op.startswith('CALL'):reached_calls[f'{a:08x}']=op.split()[-1]
   if op.startswith('J'):
    todo.append(int(op.split()[-1],16))
    if op.startswith('JMP'):continue
   todo.append(fall)
  counts[start]=dict(all=len(items),nonnull_reachable=len(seen));calls[start]=reached_calls
 assert not calls['005409b0'] and not calls['0076e040']
 assert calls['0076d780']=={'0076d785':'0x005409b0'}
 predicate={i['address']:i for i in d['predicate']['items']}
 assert predicate['00540a39']['bytes']=='2bca' and predicate['00540a40']['bytes']=='0f9dc2'
 assert predicate['00540a2a']['bytes']=='8b0d5c23ae00' and predicate['00540a30']['bytes']=='8b155023ae00'
 return dict(target_sha256=d['target_sha256'],independent_decoder_matches=True,instructions=counts,nonnull_calls=calls,relocations={'00540A2C':'00AE235C','00540A32':'00AE2350'},pruned_edge={'005409BC':'00540A2A'},limitations=['Nonnull record required; original null diagnostics are excluded.','Only selector and address composition, not dereferenced date or full cold refresh.'])
if __name__=='__main__':
 result=audit();(ROOT/'research/experiments/club-date-selector-audit.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
