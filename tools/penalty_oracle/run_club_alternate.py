#!/usr/bin/env python3
"""82 ordered alternate pairs and safe real manager resolver composition."""
import json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_gate import audit as resolver_audit

def audit():
 base=resolver_audit();d=json.loads((ROOT/'research/functions/club-alternate-static.json').read_text());assert d['target_sha256']==TARGET;block=d['alternate'];assert not block['has_more'] and block['total']==len(block['items'])==1076
 out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16','--start-address=0x540a50','--stop-address=0x541e5c',str(ROOT/'game/cm0102.exe')],text=True)
 decoded={f'{int(m[1],16):08x}':m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))};assert decoded=={i['address']:i['bytes'] for i in block['items']}
 relocs=set()
 for i in block['items']:
  if i['instruction'].startswith(('CALL','J')):continue
  b=bytes.fromhex(i['bytes'])
  for t in re.findall(r'0x([0-9a-fA-F]+)',i['instruction']):
   v=int(t,16)
   if 0x400000<=v<0xe00000:
    offset=b.find(v.to_bytes(4,'little'))
    if offset>=0:relocs.add((int(i['address'],16)+offset,v))
 assert ''.join('{0x%08x,0x%08x},\n'%r for r in sorted(relocs))==(ROOT/'tools/penalty_oracle/club_alternate_relocations.inc').read_text()
 assert len(d['pair_globals'])==82 and ''.join('{0x%08x,0x%08x},\n'%tuple(r) for r in d['pair_globals'])==(ROOT/'tools/penalty_oracle/club_alternate_pairs.inc').read_text()
 return dict(alternate_instructions=1076,independent_decoder_matches=True,alternate_relocations=len(relocs),ordered_pairs=82,resolver_inventory=base['gate_instructions'],native_patches='Diagnostic and parent fallback guards only; actual alternate and manager resolver unchanged.')
def main():
 a=audit();run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/club_alternate.c','-o','build/club_alternate_oracle.exe'])
 paths=[ROOT/'build'/f'club-alternate-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/club_alternate_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==672+1312*72
 run([ODIN,'build','tools/check_club_alternate','-o:none','-out:build/check_club_alternate']);checker=ROOT/'build/check_club_alternate';output,_=run([str(checker),str(paths[0])]);counts=Counter()
 for k in range(1312):
  f=struct.unpack_from('<18I',raw,672+k*72);profile=f[2];counts['profile_'+str(profile)]+=1;counts['alternate_found']+=f[13];counts['flag_cleared']+=f[7]!=f[12];counts['resolver_composed']+=f[15];counts['resolver_manager']+=f[16]!=0
 assert all(counts['profile_'+str(p)]==82 for p in range(16)) and counts['resolver_composed']>0
 bad=ROOT/'build/club-alternate-mutated.bin';mutations={}
 for profile in range(16):
  k=16+profile
  offsets=[44,48,52,56]+([64,68] if struct.unpack_from('<I',raw,672+k*72+60)[0] else [])
  for offset in offsets:
   mutated=bytearray(raw);mutated[672+k*72+offset]^=1;bad.write_bytes(mutated);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(profile,offset,p.stdout,p.stderr);mutations[f'{profile}_{offset}']=True
 sources=['src/sim/records/club_alternate.odin','src/sim/records/club_date_selector.odin','tools/check_club_alternate/main.odin','tools/penalty_oracle/club_alternate.c','tools/penalty_oracle/club_alternate_relocations.inc','tools/penalty_oracle/club_alternate_pairs.inc','tools/penalty_oracle/notify_gate_relocations.inc','tools/penalty_oracle/run_club_alternate.py','tools/penalty_oracle/run_notify_gate.py','tools/penalty_oracle/run_club_notify.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/club-alternate-static.json','research/functions/notify-gate-static.json','research/functions/club-notify-static.json']
 report=dict(target_sha256=TARGET,cases=1312,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,mutations_detected=mutations,original_alternate_and_safe_resolver=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved_for_alternate=True,source_writes_restricted_to_flag244=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Synthetic initialized three nation globals and 82 pair globals; all pair slots activated, priority/negative-ID boundary profiles.','Alternate returns raw 32-bit offset; unsafe targets are never dereferenced.','Resolver composition only for safe allocated targets and lower-partition fallback; parent fallback excluded.','ABI/x87/SEH checked around standalone alternate; composition called normally, without separate ABI canaries.','Gate/message/queue composition and live remain open.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/club-alternate-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','mutations_detected']},indent=2));print('mutations_detected='+str(len(mutations)))
if __name__=='__main__':main()
