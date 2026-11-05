#!/usr/bin/env python3
"""Compare real relation helpers on raw graphs, preserve and challenge the corpus."""
import json,re,struct,subprocess,zipfile
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run


def main():
    original=ROOT/'game/cm0102.exe';assert digest(original)==TARGET
    exe=ROOT/'build/player-relation-oracle.exe';checker=ROOT/'build/check-player-rating'
    corpus=ROOT/'build/player-relation-original.bin';repeat=ROOT/'build/player-relation-repeat.bin'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/player_relation.c','-o',str(exe)])
    run([ODIN,'build','tools/check_player_rating','-o:speed','-out:'+str(checker)])
    command=[WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),str(original)]
    for path in (corpus,repeat):
        _,log=run(command+['Z:'+str(path).replace('/','\\')]);assert 'relation cases=4096 raw_graph=true unchanged=true' in log
    assert corpus.read_bytes()==repeat.read_bytes();repeat.unlink()
    output,_=run([str(checker),str(corpus)]);assert output=='relation cases=4096 unsupported_usa=true mismatches=0'
    old_output,_=run([str(checker),str(ROOT/'build/player-rating-original.bin')])
    assert old_output=='rating cases=63360 manager_calls=23220 relation_calls=15840 unsupported_rejected=true mismatches=0'
    raw=corpus.read_bytes();mutant=ROOT/'build/player-relation-mutant.bin';detected=[]
    # Target an actual signed-threshold transition, not an unused ID field.
    fallback=11+16*28+512
    mutations=[('result',0,30,1),('raw-relation-D',0,19,64),('raw-secondary-token',4,9,1),('staff-limit',fallback,15,64),('partner-ID',fallback,14,4),('club-rating',fallback,16,8)]
    try:
        for name,k,field,mask in mutations:
            changed=bytearray(raw);changed[12+k*128+field*4]^=mask;mutant.write_bytes(changed)
            result=subprocess.run([str(checker),str(mutant)],cwd=ROOT,capture_output=True,text=True)
            assert result.returncode==3,(name,result.returncode,result.stdout,result.stderr);detected.append(name)
    finally:
        mutant.unlink(missing_ok=True)
    fixture=ROOT/'research/fixtures/player-relation-2026-10-29.zip'
    with zipfile.ZipFile(fixture,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as archive:
        info=zipfile.ZipInfo(corpus.name);info.compress_type=zipfile.ZIP_DEFLATED;archive.writestr(info,raw)
    manifest=dict(format='cm-player-relation-fixture-v1',archive=fixture.name,archive_sha256=digest(fixture),target_sha256=TARGET,entries_sha256={corpus.name:digest(corpus)},provenance='Controlled raw records, full original 005407E0/005408C0 and non-USA 0053D980; NULL, identity, nationality groups, threshold and signed-half paths. USA/date route aborts if reached; never a supplied helper answer.')
    fixture.with_suffix('.json').write_text(json.dumps(manifest,indent=2)+'\n')
    sources=['tools/penalty_oracle/player_relation.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_player_relation.py','tools/check_player_rating/main.odin','src/sim/records/player_rating.odin']
    report=dict(cases=4096,mismatches=0,repeat_identical=True,raw_graph_preserved=True,unsupported_usa_rejected=True,mutations_detected=detected,checker_output=output,legacy_rating_output=old_output,corpus_sha256=digest(corpus),checker_sha256=digest(checker),oracle_sha256=digest(exe),sources_sha256={p:digest(ROOT/p) for p in sources},limitation='Controlled non-USA graphs; no new live root, complete loop or international date coverage.')
    (ROOT/'research/experiments/player-relation-result.json').write_text(json.dumps(report,indent=2)+'\n')
    audit_path=ROOT/'tools/audit/checks.json';audit=json.loads(audit_path.read_text())
    if not any(c['id']=='player_rating_relation' for c in audit['checks']):
        audit['checks'].append(dict(id='player_rating_relation',checker='tools/check_player_rating',corpus='build/player-relation-original.bin',args=[],expect='relation cases=4096 unsupported_usa=true mismatches=0',profile='core',optimization='speed',report='research/experiments/player-relation-result.json'))
        audit_path.write_text(json.dumps(audit,indent=2)+'\n')
    assert digest(original)==TARGET
    print(output+'; legacy rating=63360 PASS; corruptions='+str(len(detected)))


if __name__=='__main__':main()
