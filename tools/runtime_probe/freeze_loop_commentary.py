#!/usr/bin/env python3
"""Freeze independently passing raw commentary/continuous loop scenarios."""
import hashlib,json,zipfile
from run import ROOT,TARGET,digest

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    reports=sorted((ROOT/'research/experiments').glob('loop-commentary-paused-v[23]-20261027-*-result.json'))
    reports+=sorted((ROOT/'research/experiments').glob('loop-choice-live-20261027-*-result.json'))
    labels=[];results={}
    for path in reports:
        result=json.loads(path.read_text());label=path.name[:-len('-result.json')]
        if result.get('exit')!=0 or not result.get('repeat_identical') or not result.get('neighbor_baseline_observer_identical'):continue
        if label.startswith('loop-choice-live-') and not label.endswith(('-special-gate','-action-classify','-action-message')):continue
        labels.append(label);results[label]=result
    assert len(labels)>=20
    entries={'random-table.bin':(ROOT/'build/random-table.bin').read_bytes()}
    numeric_report=json.loads((ROOT/'research/experiments/dispatch-phase-cost-result.json').read_text())
    numeric=ROOT/'build/dispatch-phase-cost-original.bin'
    assert numeric_report['mismatches']==0 and numeric_report['repeat_identical'] and digest(numeric)==numeric_report['corpus_sha256']
    entries[numeric.name]=numeric.read_bytes()
    for label in labels:
        for suffix in ['input.json','output.json','jsonl','identity.json','cleanup.json','choice.json','instruction-proof.json','dispatch.bin']:
            name=label+'.'+suffix;entries[name]=(ROOT/'build'/name).read_bytes()
    for label in ['loop-commentary-paused-v2-20261027','loop-commentary-paused-v3-20261027']:
        labels.append(label)
        for suffix in ['input.json','jsonl','identity.json','cleanup.json','choice.json']:
            name=label+'.'+suffix;entries[name]=(ROOT/'build'/name).read_bytes()
    archive=ROOT/'research/fixtures/loop-commentary-2026-10-27.zip';temporary=archive.with_suffix('.zip.tmp')
    with zipfile.ZipFile(temporary,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as z:
        for name,data in sorted(entries.items()):
            info=zipfile.ZipInfo(name);info.compress_type=zipfile.ZIP_DEFLATED;z.writestr(info,data)
    temporary.replace(archive)
    manifest=dict(format='cm-loop-raw-fixtures-v1',archive=archive.name,archive_sha256=digest(archive),target_sha256=TARGET,labels=labels,entries_sha256={name:hashlib.sha256(data).hexdigest()for name,data in sorted(entries.items())},provenance='V2/V3: synthetic root invocations from stable paused raw snapshots, not new live entries. Continuous cases retain one native process and one Odin Match_State; completed/requested/attempted counts remain explicit. Earlier live source has only its measured prefix; no G2/G3 or 55-unit acceptance.')
    (archive.with_suffix('.json')).write_text(json.dumps(manifest,indent=2)+'\n')
    path=ROOT/'tools/audit/checks.json';checks=json.loads(path.read_text());existing={x['id']for x in checks['checks']}
    for label,result in results.items():
        name=label.replace('-','_')
        if name in existing:continue
        prefix='build/'+label;arguments=[prefix+'.'+suffix for suffix in ['table.bin','rng.bin','dispatch.bin','choice.json']]
        checks['checks'].append(dict(id=name,checker='tools/check_loop_prefix',corpus=prefix+'.corpus.bin',args=arguments,inputs=arguments,expect='cases=1 guards=4 .*full_arena=true boundary_latch=true mismatches=0',profile='core',optimization='speed',report='research/experiments/'+label+'-result.json',validation='Private original execution from explicitly classified raw input; full 1 MiB state, ordered RNG and initialized caller ABI. Continuous invocation budget and actual completions are encoded in the corpus; no live/full-match acceptance.'))
    if 'dispatch_phase_cost' not in existing:
        checks['checks'].append(dict(id='dispatch_phase_cost',checker='tools/check_dispatch_phase_cost',corpus='build/dispatch-phase-cost-original.bin',args=[],expect='phase-cost rows=1536 supported=1036 explicit_rejections=500 mismatches=0',profile='core',report='research/experiments/dispatch-phase-cost-result.json'))
    path.write_text(json.dumps(checks,indent=2)+'\n')
    print('Frozen',len(entries),'raw files,',len(labels),'labels;',len(checks['checks']),'checks')
if __name__=='__main__':main()
