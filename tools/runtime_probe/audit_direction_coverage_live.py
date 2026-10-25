"""Validate raw live inputs, ordered RNG, mutated observations and post-detach bytes."""
import json,struct,subprocess,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'penalty_oracle'))
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
from prepare_direction_collector import prepare,original_bytes

def main():
 assert len(sys.argv)in (3,4),'trace path, Wine PID and optional report path required'
 trace=Path(sys.argv[1]);raw=Path(str(trace)+'.cases.bin');table=Path(str(trace)+'.table.bin')
 _,sites=prepare();events=[json.loads(s)for s in trace.read_text().splitlines()];end=next(e for e in events if e['event']=='finished');coverage=next(e for e in events if e['event']=='coverage');assert not any(e['event']=='exception'for e in events) and end['exceptions_seen']==0
 assert end['restored']==len(sites)and end['detached']and end['error']==0
 b=bytearray(raw.read_bytes());magic,count,size=struct.unpack_from('<3I',b);assert magic==0x314c4446 and 0<count<=32 and size==133874
 run([ODIN,'build','tools/check_direction_complete_live','-o:speed','-out:build/check_direction_complete_live'])
 cmd=[str(ROOT/'build/check_direction_complete_live'),str(raw),str(table)];output=run(cmd)[0]
 assert 'mismatches=0'in output
 mutations={}
 def add(label,at,mask=1):mutations.setdefault(label,(at,mask))
 draws=0;commands={};pcs=set();suffix=0
 for k in range(count):
  p=12+k*size;v=struct.unpack_from('<40I',b,p);draws+=v[35];pcs.add(v[1]);commands[str(v[7]&255)]=commands.get(str(v[7]&255),0)+1
  for j in range(15,27):add('output-state-'+str(j),p+j*4)
  add('CW',p+39*4);add('TOP',p+37*4+1,8)
  for side in range(2):
   for j in (0,0x14,0x24,0x27,0x31,0x102,0x103,0x1a2):add('player-'+str(side)+'-'+str(j),p+1052+side*446+j)
  for j in (0,0x475a,0x4761,0x8ed0,0xf5ba,0xffff):add('match-'+str(j),p+67480+j)
  if v[35]:
   for j in range(0,40,4):add('RNG-'+str(j),p+133234+j)
 mutant=ROOT/'build/direction-live-mutant.bin'
 for label,(at,mask)in mutations.items():
  b[at]^=mask;mutant.write_bytes(b);b[at]^=mask
  result=subprocess.run([cmd[0],str(mutant),cmd[2]],cwd=ROOT,capture_output=True)
  assert result.returncode!=0,label
 mutant.unlink(missing_ok=True)
 source=(ROOT/'tools/runtime_probe/risk_process_state.c').read_text();start=source.index('const uint32_t sites[]');finish=source.index(';',start)
 source=source[:start]+'const uint32_t sites[]={'+','.join(hex(s)for s in [0x90c510,*sites])+'}'+source[finish:]
 (ROOT/'build/direction_process_state.c').write_text(source)
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wno-misleading-indentation','-Itools/runtime_probe','build/direction_process_state.c','-lpsapi','-o','build/direction_process_state.exe'])
 output_state=run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/direction_process_state.exe',sys.argv[2]])[0];process=json.loads(output_state)
 assert process['debugger_present']is False and process['exit_code']==259
 for row in process['bytes']:assert bytes.fromhex(row['hex'])==original_bytes(row['address'],8),hex(row['address'])
 protected=['game/cm0102.exe','build/runtime-game/cm0102.exe','build/runtime-game/test.sav','build/test-before-autonomous-recovery.sav'];hashes={p:digest(ROOT/p)for p in protected}
 assert hashes[protected[0]]==hashes[protected[1]]==TARGET
 assert hashes[protected[2]]==hashes[protected[3]]=='f24ab61ade0c0a438cd5c1233a1b4c9c39be6e45fbd24c6d71d65d21025de641'
 sources=['tools/runtime_probe/audit_direction_coverage_live.py','tools/runtime_probe/prepare_direction_coverage.py','tools/runtime_probe/prepare_direction_collector.py','tools/runtime_probe/trace_first_risk.c','tools/runtime_probe/direction_complete_live_capture.inc','tools/check_direction_complete_live/main.odin']
 sources+=[str(p.relative_to(ROOT))for part in ('geometry','numeric','random')for p in (ROOT/'src/sim'/part).glob('*.odin')]
 report=dict(target_sha256=TARGET,scope='Complete006CFC60/006E9820 observed invocations, raw input reconstruction',cases=count,RNG=draws,mismatches=0,checker_output=output,commands=commands,precisions=sorted(pcs),mutations_detected=len(mutations),mutation_classes=list(mutations),cleanup=end,post_process=process,instruction_ranges_verified=len(sites)+1,coverage=coverage,all_recorded_bytes_match_original_PE=True,protected_sha256=hashes,trace_sha256=digest(trace),corpus_sha256=digest(raw),table_sha256=digest(table),sources_sha256={p:digest(ROOT/p)for p in sources},limitations=['One fresh game process; no complete caller or full match equivalence.','Rare phase/discipline coverage is reported explicitly; a successful sample does not establish the earlier crash cause.'])
 (Path(sys.argv[3])if len(sys.argv)==4 else ROOT/'research/experiments/direction-coverage-retry-live-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:report[k]for k in ('cases','RNG','mutations_detected','instruction_ranges_verified','mismatches')}))
if __name__=='__main__':main()
