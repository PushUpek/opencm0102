"""Union checked original post-risk loop and real event dependencies."""
import re,json,subprocess,struct
from run import ROOT,TARGET,digest
from prepare_action_loop_correction import prepare as correction
from prepare_action_loop_selection import prepare as selection

def prepare():
 correction();selection();subprocess.run(['python3','tools/choice_audit/action_event.py'],cwd=ROOT,check=True,capture_output=True,text=True)
 pairs=set()
 for name in ['choice_relocations.inc','action_loop_correction_relocations.inc','action_loop_selection_relocations.inc','action_event_relocations.inc']:
  pairs.update(tuple(int(x,16) for x in m) for m in re.findall(r'\{0x([0-9a-f]+),0x([0-9a-f]+)\}',(ROOT/'tools/penalty_oracle'/name).read_text()))
 reg={int(m,16) for m in re.findall(r'\{0x([0-9a-f]+),',(ROOT/'tools/penalty_oracle/event_registration_relocations.inc').read_text())};assert not reg&{a for a,b in pairs}
 text=''.join('{0x%08x,0x%08x},\n'%x for x in sorted(pairs));path=ROOT/'tools/penalty_oracle/action_loop_events_relocations.inc'
 if path.exists():assert path.read_text()==text
 else:path.write_text(text)
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 raw=(ROOT/'game/cm0102.exe').read_bytes();pe=struct.unpack_from('<I',raw,60)[0];sh=pe+24+struct.unpack_from('<H',raw,pe+20)[0]
 def read(a,n):
  for i in range(struct.unpack_from('<H',raw,pe+6)[0]):
   va,sz,off=struct.unpack_from('<III',raw,sh+i*40+12)
   if va<=a-0x400000 and a-0x400000+n<=va+sz:return raw[off+a-0x400000-va:off+a-0x400000-va+n]
  raise AssertionError(hex(a))
 items=[i for i in json.loads((ROOT/'research/functions/action-event-selection-static.json').read_text())['function']['items'] if 0x6d01fc<=int(i['address'],16)<=0x6d084d]
 for x in items:assert read(int(x['address'],16),len(bytes.fromhex(x['bytes'])))==bytes.fromhex(x['bytes'])
 for a,v in pairs:assert read(a,4)==struct.pack('<I',v)
 report=dict(target_sha256=TARGET,entry='006D01FC',original_instructions=len(items),absolute_relocations=len(pairs),real_helpers=['006D0980','0062BE00','007160E0','0090CFC0','00945640'],limitations=['Complete post-risk loop; prefix/risk locals supplied as input.','Successful allocations/private CRT heap mode zero; seeded four-node lists contain ID111, ID222 may append.','No full 006CFE10 prefix, caller action/epilogue or live.'])
 (ROOT/'research/experiments/action-loop-events-audit.json').write_text(json.dumps(report,indent=2)+'\n');return report
if __name__=='__main__':print(json.dumps(prepare()))
