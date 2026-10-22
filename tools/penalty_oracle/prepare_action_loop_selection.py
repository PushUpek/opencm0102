"""Verify original selector bytes and dispatch pointers; emit rebase operands."""
import json,re,struct,subprocess
from run import ROOT,TARGET,digest
TABLES={0x6d08e0:[0x6d03f8]*3+[0x6d0405,0x6d0414],0x6d08f4:[0x6d05ec,0x6d0658,0x6d0610,0x6d0634,0x6d067c],0x6d0908:[0x6d048c,0x6d049b,0x6d049b,0x6d049b,0x6d04aa,0x6d04aa,0x6d04b9,0x6d04b9,0x6d04ca,0x6d048c,0x6d048c],0x6d0934:[0x6d06a0,0x6d0730,0x6d06d0,0x6d0700,0x6d0760,0x6d0790,0x6d07c0,0x6d07f0,0x6d0820],0x6d0958:[0x6d04fc,0x6d0507,0x6d0512,0x6d051d,0x6d0528,0x6d0533,0x6d053e,0x6d0549,0x6d0554]}
def prepare():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 raw=(ROOT/'game/cm0102.exe').read_bytes();pe=struct.unpack_from('<I',raw,60)[0];sh=pe+24+struct.unpack_from('<H',raw,pe+20)[0]
 def read(a,n):
  for k in range(struct.unpack_from('<H',raw,pe+6)[0]):
   va,sz,off=struct.unpack_from('<III',raw,sh+k*40+12)
   if va<=a-0x400000 and a-0x400000+n<=va+sz:return raw[off+a-0x400000-va:off+a-0x400000-va+n]
  raise AssertionError(hex(a))
 items={int(x['address'],16):x for x in json.loads((ROOT/'research/functions/action-event-selection-static.json').read_text())['function']['items'] if 0x6d038f<=int(x['address'],16)<=0x6d084d}
 out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16','--start-address=0x6d038f','--stop-address=0x6d0850',str(ROOT/'game/cm0102.exe')],text=True)
 fresh={int(m[1],16):m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))};assert fresh=={a:x['bytes'] for a,x in items.items()}
 pairs=set();calls={}
 for a,x in items.items():
  b=bytes.fromhex(x['bytes']);assert read(a,len(b))==b;op=x['instruction']
  if op.startswith('CALL '):calls[f'{a:08X}']=op.split()[-1];assert int(op.split()[-1],16) in {0x90cfc0,0x945640,0x6d0980}
  if op.startswith(('CALL','J')) and 'ptr [' not in op:continue
  for v in re.findall(r'0x([0-9a-f]+)',op):
   v=int(v,16)
   if 0x400000<=v<0xe00000:
    offset=b.find(struct.pack('<I',v))
    if offset>=0:pairs.add((a+offset,v))
 for a,targets in TABLES.items():
  assert read(a,4*len(targets))==struct.pack('<'+'I'*len(targets),*targets);pairs.update((a+4*i,t) for i,t in enumerate(targets))
 assert read(0x968a78,4)==struct.pack('<f',10)
 text=''.join('{0x%08x,0x%08x},\n'%x for x in sorted(pairs));path=ROOT/'tools/penalty_oracle/action_loop_selection_relocations.inc'
 if path.exists():assert path.read_text()==text
 else:path.write_text(text)
 for a,v in pairs:assert read(a,4)==struct.pack('<I',v)
 report=dict(target_sha256=TARGET,instructions=len(items),independent_decoder_matches=True,relocations=len(pairs),dispatch_tables={f'{a:08X}':[f'{t:08X}' for t in ts] for a,ts in TABLES.items()},calls=calls,double_event_fallthrough=['006D04C5','006D04CA','006D055F'],private_entry='006D038F',continuation_stop='006D0564',limitations=['Post-correction present-player selection only; outgoing event calls are recording boundaries.','No helper effects/registration, next-side increment, risk composition or full function equivalence.'])
 (ROOT/'research/experiments/action-loop-selection-audit.json').write_text(json.dumps(report,indent=2)+'\n');return report
if __name__=='__main__':print(json.dumps(prepare()))
