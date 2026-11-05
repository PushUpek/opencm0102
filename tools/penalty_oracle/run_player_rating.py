#!/usr/bin/env python3
"""Full original rating and raw relation/coach helpers versus bounded Odin port."""
import hashlib,json,re,struct,subprocess,zipfile
from pathlib import Path
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run


def main():
    original=ROOT/'game/cm0102.exe';assert digest(original)==TARGET
    exe=ROOT/'build/player-rating-oracle.exe';checker=ROOT/'build/check-player-rating'
    corpus=ROOT/'build/player-rating-original.bin'
    run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/player_rating.c','-o',str(exe)])
    run([ODIN,'build','tools/check_player_rating','-o:speed','-out:'+str(checker)])
    command=[WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),str(original)]
    hashes=[]
    for _ in range(2):
        _,log=run(command+['Z:'+str(corpus).replace('/','\\')]);assert 'observer_identical=true raw_graph=true invariants=true' in log
        hashes.append(digest(corpus))
    assert hashes[0]==hashes[1]
    output,_=run([str(checker),str(corpus)])
    assert re.fullmatch(r'rating cases=63360 manager_calls=23220 relation_calls=15840 unsupported_rejected=true mismatches=0',output)
    raw=corpus.read_bytes();mutant=ROOT/'build/player-rating-mutant.bin'
    relation_case=next(j for j in range(63360) if struct.unpack_from('<I',raw,12+j*128+8*4)[0]==3 and struct.unpack_from('<i',raw,12+j*128+10*4)[0]<0)
    mutations=[('result',12+27*4),('manager-calls',12+28*4),('relation-calls',12+29*4),('raw-potential',12+12*4),('seed',12+2*4),('raw-primary-nationality',12+relation_case*128+25*4)]
    detected=[]
    try:
        for name,offset in mutations:
            data=bytearray(raw);data[offset]^=64 if name in ['raw-potential','seed'] else 1;mutant.write_bytes(data)
            result=subprocess.run([str(checker),str(mutant)],cwd=ROOT,capture_output=True,text=True)
            assert result.returncode==3,(name,result.returncode,result.stdout,result.stderr)
            detected.append(name)
    finally:
        mutant.unlink(missing_ok=True)
    fixture=ROOT/'research/fixtures/player-rating-2026-10-28.zip'
    with zipfile.ZipFile(fixture,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as archive:
        entry=zipfile.ZipInfo(corpus.name);entry.compress_type=zipfile.ZIP_DEFLATED;archive.writestr(entry,raw)
    manifest=dict(format='cm-player-rating-fixture-v1',archive=fixture.name,archive_sha256=digest(fixture),target_sha256=TARGET,entries_sha256={corpus.name:digest(corpus)},provenance='Controlled raw records. Whole original 006E86D0 and real 005407E0/005408C0/00544410. Relation traversal restricted to NULL, equal club/country, or equal primary nationality; not live match coverage.')
    fixture.with_suffix('.json').write_text(json.dumps(manifest,indent=2)+'\n')
    paths=['tools/penalty_oracle/player_rating.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_player_rating.py','tools/check_player_rating/main.odin','src/sim/records/player_rating.odin']
    paths += [str(p.relative_to(ROOT)) for base in ['src/sim/numeric','src/sim/penalty'] for p in sorted((ROOT/base).glob('*.odin'))]
    report=dict(target_sha256=TARGET,cases=63360,precisions=[24,53,64],mismatches=0,manager_calls=23220,relation_calls=15840,repeat_identical=True,observer_identical=True,arena_and_control_word_preserved=True,mutations_detected=detected,checker_output=output,corpus_sha256=digest(corpus),oracle_sha256=digest(exe),checker_sha256=digest(checker),sources_sha256={p:digest(ROOT/p)for p in paths},fixture_manifest_sha256=digest(fixture.with_suffix('.json')),limitations=['Controlled synthetic records, no live root or extra completed loop invocation.','International eligibility after differing primary nationality is rejected explicitly.','Integrated loop still stops at 006E86D0 pending complete raw context and integration.'])
    (ROOT/'research/experiments/player-rating-result.json').write_text(json.dumps(report,indent=2)+'\n')
    assert digest(original)==TARGET
    print(output+'; corruptions='+str(len(detected))+'/'+str(len(detected)))


if __name__=='__main__':main()
