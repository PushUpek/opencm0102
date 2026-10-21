#!/usr/bin/env python3
"""Check the original dispatcher eligibility closure on raw normalized records."""
import json,re,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run
N=32768
SIZE=930
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run(['python3','tools/choice_audit/decision_eligibility.py'])
 exe=ROOT/'build/decision_eligibility_oracle.exe'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/decision_eligibility.c','-o',str(exe)])
 wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
 paths=[ROOT/'build'/f'decision-eligibility-{label}.bin' for label in ['original','observed','repeat']];counts=[]
 for i,path in enumerate(paths):
  _,stderr=run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)]+(['observed'] if i else []))
  counts.append({key:int(value) for key,value in re.findall(r'(parent_calls|availability05_calls|availability06_calls|block_calls)=(\d+)',stderr)})
 raw=paths[0].read_bytes();assert len(raw)==12+N*SIZE and all(raw==p.read_bytes() for p in paths[1:]);assert counts[1]==counts[2] and all(counts[1].values()),counts
 run(['/opt/homebrew/bin/odin','build','tools/check_decision_eligibility','-out:build/check_decision_eligibility']);checker=ROOT/'build/check_decision_eligibility'
 output,_=run([str(checker),str(paths[0])]);print(output)
 bad=ROOT/'build/decision-eligibility-mutated.bin';mutations={}
 tests={'eligible':[(922,1)],'allowed':[(926,1)],'side_domain':[(909,128)],'fixture_type':[(910,1)],'fixture_byte':[(911,255)],'side0_flags':[(915,64)],'side1_flags':[(919,64)],'side0_state':[(912,1)],'side1_state':[(913,1)],'owner_score':[(o,255) for o in (64,73,82,91)],'availability':[(96+i,255) for i in range(34)],'block9ace':[(130+i*8,1) for i in range(17)],'block9a01':[(134+i*8,1) for i in range(17)],'generated_identity':[(266+i*4+3,128) for i in range(160)]}
 for name,edits in tests.items():
  changed=bytearray(raw)
  for k in range(N):
   for offset,mask in edits:changed[12+k*SIZE+offset]^=mask
  bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
 rows=[raw[12+k*SIZE:12+(k+1)*SIZE] for k in range(N)];eligible=sum(struct.unpack_from('<I',r,922)[0]!=0 for r in rows);allowed=sum(struct.unpack_from('<I',r,926)[0]!=0 for r in rows);assert 0<eligible<N and 0<allowed<N
 sources=['src/sim/records/decision_eligibility.odin','tools/check_decision_eligibility/main.odin','tools/penalty_oracle/decision_eligibility.c','tools/penalty_oracle/external_lookup_relocations.inc','tools/penalty_oracle/run_decision_eligibility.py','tools/penalty_oracle/main.c','research/functions/decision-eligibility-static.json','tools/choice_audit/decision_eligibility.py']
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,function='00600A50(club,0,fixture_byte,0,0) -> 006D42A0',cases=N,comparisons=2*N,mismatches=0,baseline_observed_identical=True,repeat_identical=True,actual_helper_calls=counts[1],eligible=eligible,allowed=allowed,fixture_types=sorted(set(r[910] for r in rows)),fixture_bytes=sorted(set(r[911] for r in rows)),sides=[0,1],mutations_detected=mutations,input_records_tables_preserved=True,rng_and_x87_preserved=True,diagnostic_state_preserved=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Raw normalized non-null valid club graph, finite parent walks, valid calendar indices; diagnostics excluded without stubs.','Only caller arguments (club,0,fixture_byte,0,0); existing external lookup covers separate (club,1,1,0,0).','Four club/competition identities, 17 calendar entries and 160 generated mappings; base counts 32/64/128, generated count 4.','Only AL of 006D42A0 is its result; scratch high EAX is excluded.','Isolated original-code corpus, not live or complete dispatcher/match equivalence.'])
 (ROOT/'research/experiments/decision-eligibility-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items() if k!='sources_sha256'}))
if __name__=='__main__':main()
