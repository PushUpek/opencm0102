#!/usr/bin/env python3
"""Original renderer, file-mode resource lookup and translated formatting."""
import json,subprocess
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_crt_heap import FLAGS

def win(p):return 'Z:'+str(p).replace('/','\\')
def main():
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run([CC,*FLAGS,'tools/penalty_oracle/render3013_translated.c','-o','build/render3013_translated_oracle.exe'])
 run([ODIN,'build','tools/check_render3013_translated','-out:build/check_render3013_translated'])
 paths=[ROOT/f'build/render3013-translated-{s}.bin'for s in ['original','repeat']];db=ROOT/'game/Data/language.ldb'
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/render3013_translated_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p),win(db)])
 raw=paths[0].read_bytes();assert len(raw)==12+162*1120 and raw==paths[1].read_bytes()
 checker=ROOT/'build/check_render3013_translated';out,_=run([str(checker),str(paths[0]),str(db)])
 bad=ROOT/'build/render3013-translated-mutated.bin';bad.write_bytes(raw)
 tests=[12+k*1120+off for k in [0,89,161]for off in [32,40,48,52,60,64,96,1119]]
 for pos in tests:
  with bad.open('r+b')as f:f.seek(pos);f.write(bytes([raw[pos]^1]))
  p=subprocess.run([str(checker),str(bad),str(db)],capture_output=True);assert p.returncode==3,(pos,p.returncode,p.stdout,p.stderr)
  with bad.open('r+b')as f:f.seek(pos);f.write(raw[pos:pos+1])
 bad.unlink();paths[1].unlink()
 sources=['tools/penalty_oracle/run_render3013_translated.py','tools/penalty_oracle/render3013_translated.c','tools/penalty_oracle/render3013.c','tools/penalty_oracle/render3013_relocations.inc','tools/penalty_oracle/localization_relocations.inc','tools/penalty_oracle/localization_lookup_relocations.inc','tools/check_render3013_translated/main.odin','src/sim/records/render3013_translated.odin','src/sim/records/render3013.odin','src/sim/records/localization_plain.odin','src/sim/records/language_ldb.odin']
 report=dict(date='2026-10-24',target_sha256=TARGET,language_ldb_sha256=digest(db),cases=162,languages=9,templates=6,mismatches=0,repeat_identical=True,mutations_detected=len(tests),checker_output=out,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p)for p in sources},limitations=['Three selected render plans per each of six one-name templates and nine resource languages.','Name resolution and GUI text/link constructors are capture adapters; file I/O and allocation host adapters.','Multi-argument templates and full multilingual grammar remain open.'])
 (ROOT/'research/experiments/render3013-translated-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
if __name__=='__main__':main()
