#!/usr/bin/env python3
"""Whole immediate club notification policy with real reached helpers."""
import json,re,subprocess,struct
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run

def audit():
 d=json.loads((ROOT/'research/functions/club-notify-static.json').read_text());assert d['target_sha256']==TARGET==digest(ROOT/'game/cm0102.exe');relocs=set();counts={}
 for start,block in d['functions'].items():
  assert not block['has_more'] and block['total']==len(block['items'])
  end=max(int(i['address'],16)+len(bytes.fromhex(i['bytes'])) for i in block['items'])
  out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address=0x{start}',f'--stop-address={end:#x}',str(ROOT/'game/cm0102.exe')],text=True)
  decoded={f'{int(m[1],16):08x}':m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))};assert decoded=={i['address']:i['bytes'] for i in block['items']};counts[start]=len(decoded)
  for i in block['items']:
   if i['instruction'].startswith(('CALL','J')):continue
   raw=bytes.fromhex(i['bytes'])
   for token in re.findall(r'0x([0-9a-fA-F]+)',i['instruction']):
    target=int(token,16)
    if 0x400000<=target<0xe00000:
     offset=raw.find(target.to_bytes(4,'little'))
     if offset>=0:relocs.add((int(i['address'],16)+offset,target))
 assert ''.join('{0x%08x,0x%08x},\n'%x for x in sorted(relocs))==(ROOT/'tools/penalty_oracle/club_notify_relocations.inc').read_text()
 return dict(independent_decoder_matches=True,instructions=counts,relocations=len(relocs),reached_helpers=['005FE040','0053B900','005409B0'],excluded_entrypoints_fatal=['0053B3D0','005FD480','005FD6B0','diagnostics'])
def main():
 a=audit();run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/club_notify.c','-o','build/club_notify_oracle.exe'])
 paths=[ROOT/'build'/f'club-notify-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/club_notify_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+4096*40
 run([ODIN,'build','tools/check_club_notify','-o:none','-out:build/check_club_notify']);checker=ROOT/'build/check_club_notify';output,_=run([str(checker),str(paths[0])]);counts=Counter()
 for k in range(4096):
  _,cid,present,mid,a0,b0,count,lo,hi,result=struct.unpack_from('<10I',raw,12+k*40)
  counts['scenario_'+str(k%8)]+=1;counts['notify_'+str(result)]+=1;counts['high_bit_manager_flags']+=bool((a0|b0)&0xffffff00);counts['manager_absent']+=not present;counts['manager_below_cutoff']+=present and mid<16
 assert counts['notify_1']==1536 and counts['notify_0']==2560
 bad=ROOT/'build/club-notify-mutated.bin';mutations={}
 for scenario in range(8):
  mutated=bytearray(raw);mutated[12+scenario*40+36]^=1;bad.write_bytes(mutated)
  p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(scenario,p.stdout,p.stderr);mutations['scenario_'+str(scenario)]=True
 sources=['src/sim/records/club_notify.odin','src/sim/records/club_date_selector.odin','tools/check_club_notify/main.odin','tools/penalty_oracle/club_notify.c','tools/penalty_oracle/club_notify_relocations.inc','tools/penalty_oracle/run_club_notify.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/club-notify-static.json']
 report=dict(target_sha256=TARGET,cases=4096,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,mutations_detected=mutations,original_policy_and_reached_helpers=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,club_and_manager_table_unchanged=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Actual expiry arguments (club,0,1,null,0), present club, immediate decisions only.','Native matrix uses count=32, globals2350=8/235C=32 and one allocated manager row; fallback club IDs below signed cutoff.','Parent-club traversal, other flags, diagnostics and 00630EE0 notification effects not executed or ported.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/club-notify-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'},indent=2))
if __name__=='__main__':main()
