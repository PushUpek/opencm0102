"""Verify current source/corpus manifests and preserve explicit unfinished work."""
import json, hashlib
from datetime import datetime,timezone
from run import ROOT,TARGET,digest

KINDS=['action-direction-power','action-direction-complete','action-post-direction','decision-execution-post-direction','commentary-queue','dispatcher-cleanup']

def main():
    reports={};files={};totals=dict(cases=0,RNG_events=0,mutations_detected=0)
    for kind in KINDS:
        path=ROOT/'research/experiments'/f'{kind}-result.json';r=json.loads(path.read_text())
        assert r['target_sha256']==TARGET and r['mismatches']==0 and r['repeat_identical']
        assert digest(ROOT/'build'/f'{kind}-original.bin')==r['corpus_sha256']
        assert digest(ROOT/'build'/f'{kind}-oracle.exe')==r['oracle_sha256']
        for source,expected in r['sources_sha256'].items():assert digest(ROOT/source)==expected,(kind,source)
        reports[kind]=dict(cases=r['cases'],RNG_events=r['RNG_events'],mutations_detected=len(r['mutations_detected']),report_sha256=digest(path))
        for name in totals:totals[name]+=reports[kind][name]
        files[str(path.relative_to(ROOT))]=digest(path)
    assert totals==dict(cases=134054,RNG_events=300955,mutations_detected=1905)
    assert digest(ROOT/'game/cm0102.exe')==digest(ROOT/'build/runtime-game/cm0102.exe')==TARGET
    save='f24ab61ade0c0a438cd5c1233a1b4c9c39be6e45fbd24c6d71d65d21025de641'
    assert digest(ROOT/'build/runtime-game/test.sav')==digest(ROOT/'build/test-before-autonomous-recovery.sav')==save
    for p in ('research/PROGRESS.md','research/STAGE-5-TODO.md','research/functions/decision-post-direction.md',str(__file__)):
        path=ROOT/p if not p.startswith('/') else __import__('pathlib').Path(p)
        files[str(path.relative_to(ROOT))]=digest(path)
    result=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,save_sha256=save,table_sha256=digest(ROOT/'build/random-table.bin'),status='points1-8 implemented in stated domain; points9-10 partial',points={str(i):'complete_in_stated_domain' if i<=8 else 'partial' for i in range(1,11)},reports=reports,totals=totals,mismatches=0,files_sha256=files,regressions={'previous_continuous_post_helpers':{'cases':422,'RNG':43446,'mismatches':0},'direction_prefix':{'cases':24576,'RNG':11442,'mismatches':0},'previous_controlled_post_helpers':{'cases':24576,'RNG':20217,'mismatches':0}},remaining=['Commentary filters006D60B0/006D5D80, replay snapshots and recursive message families.','Connect commentary and real dispatcher cleanup to the continuous caller.','Independent example for9-argument0070EF39 and later unported action helpers.','New direction-helper live acquisition remains open; separate first-risk live follow-up is available.'],stage5_complete=False,full_caller_complete=False,new_live_validated=False,first_risk_live_follow_up={'report':'first-risk-live-session-result.json','sha256':digest(ROOT/'research/experiments/first-risk-live-session-result.json'),'cases':32,'RNG':151,'mismatches':0})
    out=ROOT/'research/experiments/decision-post-direction-series-result.json';out.write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(dict(totals=totals,status=result['status'])))

if __name__=='__main__':main()
