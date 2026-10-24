"""Verify manifests and report the bounded ten-point milestone."""
import json
from run import ROOT,TARGET,ODIN,digest,run

def main():
 paths=[ROOT/'research/experiments'/f'{name}-result.json'for name in ('commentary-filter','commentary-weather','commentary-replay','commentary-run','action-direction-rare','action-assign-carrier','action-direction-apply','action-begin-phase','decision-execution-commentary','decision-execution-cleanup','direction-complete-live')]
 reports={}
 for path in paths:
  data=json.loads(path.read_text());assert data['target_sha256']==TARGET and data['mismatches']==0
  for source,hash_ in data['sources_sha256'].items():assert digest(ROOT/source)==hash_,source
  assert data['corpus_sha256']==digest(ROOT/'build'/((path.stem[:-7]+'-original.bin')if path.stem!='direction-complete-live-result'else'direction-complete-live.jsonl.cases.bin'))
  if path.stem!='direction-complete-live-result':assert data['repeat_identical']
  reports[str(path.relative_to(ROOT))]=digest(path)
 native=json.loads((ROOT/'research/experiments/commentary-series-result.json').read_text())
 for p,h in native['reports_sha256'].items():assert digest(ROOT/p)==h
 live=json.loads(paths[-1].read_text());assert live['cleanup']['restored']==56 and live['cleanup']['detached']and live['instruction_ranges_verified']==56 and not live['post_process']['debugger_present']
 self_path=ROOT/'research/experiments/direction-complete-tracer-self-test.json';self_=json.loads(self_path.read_text());assert self_['normal_child_exit']and self_['cases']==32 and self_['cleanup']['restored']==56 and self_['cleanup']['detached']and self_['cleanup']['error']==0
 for p,h in self_['sources_sha256'].items():assert digest(ROOT/p)==h,p
 reports[str(self_path.relative_to(ROOT))]=digest(self_path)
 cleanup=json.loads((ROOT/'research/experiments/decision-execution-cleanup-result.json').read_text());assert cleanup['cleanup_cases']==12 and cleanup['owned_list_free_events']==24
 rare=json.loads((ROOT/'research/experiments/action-direction-rare-result.json').read_text());assert rare['nine_argument_cases']==147
 regression={}
 for package in ('geometry','numeric','random','records'):run([ODIN,'check','src/sim/'+package,'-no-entry-point']);regression[package]='passed'
 for checker,args in [('check_commentary_queue',['build/commentary-queue-original.bin','build/random-table.bin']),('check_dispatcher_cleanup',['build/dispatcher-cleanup-original.bin'])]:
  run([ODIN,'build','tools/'+checker,'-o:speed','-out:build/'+checker]);regression[checker]=run([str(ROOT/'build'/checker),*args])[0]
 result=dict(target_sha256=TARGET,status='ten points completed in stated finite-input domains and explicit boundaries',points={str(k):'complete_in_stated_domain'for k in range(1,11)},native_comparisons=native['cases'],native_RNG=native['RNG'],native_mutations_detected=native['mutations_detected'],live_cases=live['cases'],live_RNG=live['RNG'],live_mutations_detected=live['mutations_detected'],self_test_cases=32,self_test_RNG=32,mismatches=0,cleanup_cases=12,owned_list_free_events=24,nine_argument_cases=147,reports_sha256=reports,regressions=regression,stage5_complete=False,full_caller_complete=False,full_match_validated=False,remaining=['Actor/date helper717470 for commentary2153;96 bounded cases in isolated commentary run.','Integrate subsequent separately ported helpers into the continuous caller beyond commentary CALLs.','Live phase reset and rare discipline paths absent from this capture.','Persistent multiple-decision sequence and full-match comparison remain open.'],sources_sha256={'tools/penalty_oracle/summarize_commentary_series.py':digest(ROOT/'tools/penalty_oracle/summarize_commentary_series.py')})
 (ROOT/'research/experiments/commentary-cleanup-live-series-result.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps({k:v for k,v in result.items()if k not in ('reports_sha256','sources_sha256','points')},indent=2))
if __name__=='__main__':main()
