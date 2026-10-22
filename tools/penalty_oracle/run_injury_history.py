#!/usr/bin/env python3
"""Original successful history-list logic, real temporary-file CRT adapters."""
import json,re,subprocess
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run

def audit():
 d=json.loads((ROOT/'research/functions/injury-history-static.json').read_text());b=d['history']
 assert d['target_sha256']==TARGET==digest(ROOT/'game/cm0102.exe') and not b['has_more'] and b['total']==len(b['items'])==485
 out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16','--start-address=0x58e340','--stop-address=0x58e9a1',str(ROOT/'game/cm0102.exe')],text=True)
 decoded={f'{int(m[1],16):08x}':m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
 assert decoded=={i['address']:i['bytes'] for i in b['items']}
 relocs=[]
 for i in b['items']:
  if i['instruction'].startswith(('CALL','J')):continue
  raw=bytes.fromhex(i['bytes'])
  for target in re.findall(r'0x([0-9a-fA-F]+)',i['instruction']):
   v=int(target,16)
   if 0x400000<=v<0xe00000:
    offset=raw.find(v.to_bytes(4,'little'))
    if offset>=0:relocs.append((int(i['address'],16)+offset,v))
 assert ''.join('{0x%08x,0x%08x},\n'%x for x in relocs)==(ROOT/'tools/penalty_oracle/injury_history_relocations.inc').read_text()
 return dict(instructions=485,independent_decoder_matches=True,relocations=len(relocs),CRT_adapters=['fopen','fseek','ftell','fwrite','fread','fclose'],diagnostics='Fatal if reached; success paths only.')
def main():
 a=audit();run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/injury_history.c','-o','build/injury_history_oracle.exe'])
 paths=[ROOT/'build'/f'injury-history-{suffix}.bin' for suffix in ['original','repeat']];temp=ROOT/'build/injury-history-temp.dat';assert not temp.exists();win=lambda p:'Z:'+str(p).replace('/','\\');native=[]
 for p in paths:
  output,_=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/injury_history_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p),win(temp)]);native.append(output);assert not temp.exists()
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+1024*496 and native[0]==native[1]
 run([ODIN,'build','tools/check_injury_history','-o:none','-out:build/check_injury_history']);checker=ROOT/'build/check_injury_history';output,_=run([str(checker),str(paths[0])])
 bad=ROOT/'build/injury-history-mutated.bin';mutations={}
 for scenario in range(4):
  target=[0,104,104,52][scenario]
  for name,offset in [('head',20),('tail',24),('length',28),('payload',288+target),('next_link',288+target+48)]:
   at=12+scenario*256*496+offset;mutated=bytearray(raw);mutated[at]^=1;bad.write_bytes(mutated)
   p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(scenario,name,p.stdout,p.stderr);mutations[f'{scenario}_{name}']=True
 sources=['src/sim/records/injury_history.odin','src/sim/records/recovery_refresh.odin','tools/check_injury_history/main.odin','tools/penalty_oracle/injury_history.c','tools/penalty_oracle/injury_history_relocations.inc','tools/penalty_oracle/run_injury_history.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/injury-history-static.json']
 report=dict(target_sha256=TARGET,cases=1024,mismatches=0,repeat_identical=True,scenarios={'empty_append':256,'tail_append_and_link':256,'reuse_next_node':256,'overwrite_head_with_missing_tail':256},all_payload_byte_encodings=True,audit=a,native_io_counts=native[0],checker_output=output,mutations_detected=mutations,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,payload_unchanged=True,original_helper_to_RET12=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['48-byte payload, aligned 52-byte nodes, bounded 208-byte successful files.','Original list control flow and actual files; six CRT entrypoints adapted to harness CRT, not original game CRT equivalence.','I/O errors and original diagnostics excluded; no continuous composition with 0062E700 or notifications/full refresh/live.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/injury-history-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps(report,indent=2))
if __name__=='__main__':main()
