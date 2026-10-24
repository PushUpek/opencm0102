"""Verify current evidence fingerprints and summarize the bounded TODO series."""
import json
from datetime import datetime, timezone
from run import ROOT, TARGET, digest


def main():
    names=['action-direction-prefix','action-post-helpers','decision-execution-post-helpers']
    reports={}
    evidence=[]
    for name in names:
        path=f'research/experiments/{name}-result.json'
        report=json.loads((ROOT/path).read_text())
        assert report['target_sha256']==TARGET and report['mismatches']==0
        for p,h in report['sources_sha256'].items():assert digest(ROOT/p)==h, p
        for p,h in report.get('generated_sha256',{}).items():assert digest(ROOT/p)==h, p
        assert digest(ROOT/'build'/f'{name}-original.bin')==report['corpus_sha256']
        assert digest(ROOT/'build/random-table.bin')==report['table_sha256']
        oracle_hash=report.get('oracle_sha256')
        if oracle_hash:assert digest(ROOT/'build'/f'{name}-oracle.exe')==oracle_hash
        reports[name]=report;evidence.append(path)
    acquisition='research/experiments/decision-execution-post-helpers-acquisition.json'
    acq=json.loads((ROOT/acquisition).read_text())
    assert acq['target_sha256']==TARGET
    assert acq['corpus_sha256']==reports[names[-1]]['corpus_sha256']
    assert digest(ROOT/'build/decision-execution-post-helpers-oracle.exe')==acq['oracle_exe_sha256']
    for p,h in acq['native_source_hashes'].items():assert digest(ROOT/p)==h,p
    evidence += [acquisition,'research/functions/decision-post-helpers-static.json',
                 'research/functions/decision-post-helpers.md','tools/penalty_oracle/audit_decision_post_helpers.py',
                 'tools/penalty_oracle/summarize_decision_post_helpers.py']
    unchanged={}
    for p in ['game/cm0102.exe','build/runtime-game/cm0102.exe']:
        assert digest(ROOT/p)==TARGET,p
        unchanged[p]=TARGET
    save='f24ab61ade0c0a438cd5c1233a1b4c9c39be6e45fbd24c6d71d65d21025de641'
    for p in ['build/runtime-game/test.sav','build/test-before-autonomous-recovery.sav']:
        assert digest(ROOT/p)==save,p
        unchanged[p]=save
    summary=dict(date=datetime.now(timezone.utc).isoformat(),
        completed_items=[1,3,4,5,6,7,8,9,10],partial_items=[2],all_ten_complete=False,
        direction_prefix_end='006E996E',full_direction_port_complete=False,
        cases=sum(r['cases'] for r in reports.values()),
        RNG_events=sum(r['RNG_events'] for r in reports.values()),mismatches=0,
        mutations_detected=sum(len(r['mutations_detected']) for r in reports.values()),
        continuous_helpers=reports[names[-1]]['helper_counts'],
        continuous_post=reports[names[-1]]['post_counts'],
        controlled_branches=reports[names[1]]['branches'],
        unchanged_artifacts=unchanged,
        sources_sha256={p:digest(ROOT/p) for p in evidence},
        regressions_verified_this_series={
            'post-route':'422 cases /43419 RNG /0 differences',
            'risk-loop':'24576 cases /180642 total RNG /0 differences',
            'loop-events':'12288 cases /48120 RNG /0 differences',
            'low-event':'24576 cases /163518 total RNG /0 differences',
            'odin_check':['geometry','numeric','random','records']},
        limitations=['Full006E9820 beyond006E996E is not implemented; TODO item2 remains partial.',
            'Continuous direction calls have null context; active prefix contexts are validated in separate controlled corpora.',
            'No execution beyond caller command-switch/commentary boundaries, dispatcher cleanup, or live/full-match proof.'])
    (ROOT/'research/experiments/decision-post-helpers-series-result.json').write_text(json.dumps(summary,indent=2)+'\n')
    print(json.dumps({k:v for k,v in summary.items() if k in ['cases','RNG_events','mismatches','mutations_detected','completed_items','partial_items']}))


if __name__=='__main__':
    main()
