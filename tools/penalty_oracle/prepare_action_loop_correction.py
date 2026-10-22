"""Fingerprint the original correction bytes, tables and absolute operands."""
import json,re,struct,subprocess
from run import ROOT,TARGET,digest
CONSTANTS={0x967880:0x3fb999999999999a,0x968a98:0x3f947ae147ae147b,0x96d450:0x3fde79e79e79e79e,0x96d448:0x3fb0000000000000,0x96afd8:0x3fe1c71c71c71c72,0x968fd0:0x3fc0000000000000,0x9689c0:0x3ff199999999999a,0x96d440:0x3fa2492492492492,0x96d438:0x3fb1111111111111,0x96d430:0x3fb745d1745d1746,0x968918:0x3fc999999999999a,0x968950:0x4000000000000000}
TARGETS=[0x6d0320,0x6d033c,0x6d026a,0x6d032e,0x6d02e0,0x6d0312,0x6d027b,0x6d02af,0x6d02c0,0x6d028c,0x6d034a]
MAPPING=[0,10,10,10,10,10,10,10,10,10,10,1,10,10,10,10,10,10,2,10,3,10,10,10,10,10,10,10,10,10,10,10,2,4,10,10,10,10,10,10,5,6,7,8,2,2,9]
def prepare():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 raw=(ROOT/'game/cm0102.exe').read_bytes();pe=struct.unpack_from('<I',raw,60)[0];sh=pe+24+struct.unpack_from('<H',raw,pe+20)[0]
 def read(a,n):
  for k in range(struct.unpack_from('<H',raw,pe+6)[0]):
   va,sz,off=struct.unpack_from('<III',raw,sh+k*40+12)
   if va<=a-0x400000 and a-0x400000+n<=va+sz:return raw[off+a-0x400000-va:off+a-0x400000-va+n]
  raise AssertionError(hex(a))
 items={int(x['address'],16):x for x in json.loads((ROOT/'research/functions/action-event-selection-static.json').read_text())['function']['items'] if 0x6d0221<=int(x['address'],16)<0x6d038f}
 out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16','--start-address=0x6d0221','--stop-address=0x6d038f',str(ROOT/'game/cm0102.exe')],text=True)
 fresh={int(m[1],16):m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))};assert fresh=={a:x['bytes'] for a,x in items.items()}
 pairs=set()
 for a,x in items.items():
  b=bytes.fromhex(x['bytes']);assert read(a,len(b))==b
  if x['instruction'].startswith(('CALL','J')) and 'ptr [' not in x['instruction']:continue
  for v in re.findall(r'0x([0-9a-f]+)',x['instruction']):
   v=int(v,16)
   if 0x400000<=v<0xe00000:
    offset=b.find(struct.pack('<I',v))
    if offset>=0:pairs.add((a+offset,v))
 for a,v in CONSTANTS.items():assert read(a,8)==struct.pack('<Q',v)
 assert read(0x968a78,4)==struct.pack('<f',10)
 assert read(0x6d0884,44)==struct.pack('<11I',*TARGETS) and read(0x6d08b0,47)==bytes(MAPPING)
 pairs.update((0x6d0884+4*i,t) for i,t in enumerate(TARGETS))
 text=''.join('{0x%08x,0x%08x},\n'%x for x in sorted(pairs));path=ROOT/'tools/penalty_oracle/action_loop_correction_relocations.inc'
 if path.exists():assert path.read_text()==text
 else:path.write_text(text)
 for a,v in pairs:assert read(a,4)==struct.pack('<I',v)
 # The present-player CFG must reach the boundary with unchanged stack/f80
 # depth. The null-current path at 006D0227 is outside this private entry.
 todo=[(0x6d0221,0,0)];seen={};stops={}
 while todo:
  a,sp,fp=todo.pop()
  if a in seen:assert seen[a]==(sp,fp);continue
  seen[a]=(sp,fp)
  if a==0x6d038f:stops[a]=(sp,fp);continue
  op=items[a]['instruction'];fall=a+len(bytes.fromhex(items[a]['bytes']))
  if op.startswith(('FLD ','FILD ')):fp+=1
  elif op.startswith(('FSTP ','FCOMP ')):fp-=1
  elif op.startswith('CALL '):assert op=='CALL 0x00945640';fp-=1
  assert fp>=0
  if a==0x6d0227:todo.append((fall,sp,fp));continue
  if a==0x6d0263:
   todo.extend((t,sp,fp) for t in TARGETS);continue
  if op.startswith('J'):
   todo.append((int(op.split()[-1],16),sp,fp))
   if op.startswith('JMP '):continue
  todo.append((fall,sp,fp))
 assert stops=={0x6d038f:(0,0)}
 report=dict(target_sha256=TARGET,start='006D0221',private_stop='006D038F',instructions=len(items),independent_decoder_matches=True,absolute_relocations=len(pairs),constants={f'{a:08X}':f'{v:016X}' for a,v in CONSTANTS.items()},dispatch_commands={str(i+1):f'{TARGETS[t]:08X}' for i,t in enumerate(MAPPING)},stack_delta=0,x87_depth_at_stop=0,limitations=['One present-player correction iteration, caller-provided risk locals.','No RNG, threshold selection, event effects/registration, next iteration or full return.'])
 (ROOT/'research/experiments/action-loop-correction-audit.json').write_text(json.dumps(report,indent=2)+'\n');return report
if __name__=='__main__':print(json.dumps(prepare()))
