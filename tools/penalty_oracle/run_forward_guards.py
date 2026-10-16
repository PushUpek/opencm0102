#!/usr/bin/env python3
"""Repeat original forward guards, compare every outcome and inject mutations."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    exe=ROOT/'build/forward_guards_oracle.exe';run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wl,--image-base,0x10000000','tools/penalty_oracle/forward_guards.c','-o',str(exe)])
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    original=ROOT/'build/forward-guards-original.bin';repeat=ROOT/'build/forward-guards-repeat.bin'
    for path in (original,repeat):run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
    assert original.read_bytes()==repeat.read_bytes();run(['/opt/homebrew/bin/odin','build','tools/check_forward_guards','-o:speed','-out:build/check_forward_guards']);checker=ROOT/'build/check_forward_guards';output,_=run([str(checker),str(original)]);print(output.strip())
    raw=original.read_bytes();assert struct.unpack_from('<III',raw)==(0x31444746,55296,468);bad=ROOT/'build/forward-guards-mutated.bin';mutations={}
    def mutate(name,index,offset,mask=1):
        changed=bytearray(raw);changed[12+index*468+offset]^=mask;bad.write_bytes(changed);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3 and f'case={index} ' in p.stderr,(name,p.stderr);mutations[name]=True
    for name,index,offset,mask in [('neighbor',0,466,1),('roster_clear',0,467,1),('sole_open_neighbor',128,121,1),('current_cell',0,108,1),('mode_bypass',2,461,1),('signed_slot',9,316,128),('tactical_word',9,438,1),('null_match',14,320,1),('same_column',9,318,1),('strict_forward_y',9,319,1)]:mutate(name,index,offset,mask)
    neighbor_true=clear_true=0;pcs={24:0,53:0,64:0};modes={0:0,1:0,2:0,255:0}
    for i in range(55296):
        b=raw[12+i*468:12+(i+1)*468];neighbor_true+=b[466];clear_true+=b[467];pcs[struct.unpack_from('<I',b,462)[0]]+=1;modes[b[461]]+=1
    sources=['src/sim/geometry/forward_guards.odin','src/sim/geometry/role_cache_step.odin','tools/check_forward_guards/main.odin','tools/penalty_oracle/forward_guards.c','tools/penalty_oracle/run_forward_guards.py','tools/penalty_oracle/main.c','research/functions/choice-dependencies-static.json']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,functions=['006CBAD0','006BD5B0'],original_dependencies=['00714D30','00717410','006C38C0'],cases=55296,comparisons=110592,mismatches=0,repeat_identical=True,neighbor_true=neighbor_true,roster_clear_true=clear_true,control_word_samples=pcs,mode_samples=modes,mutations_detected=mutations,whole_match_tactics_unchanged=True,rng_globals_unchanged=True,x87_cw_top_preserved=True,corpus_sha256=digest(original),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Subject pitch coordinates and side 0/1; scanned candidates retain arbitrary signed-byte coordinates.','Match identity is null/current match; other match pointers outside domain.','All occupancy masks for available forward neighbors; nonzero byte values remain occupied.','Control words rotate per fixture; these functions execute no x87 or RNG instructions.','No full 006C6A30 or live-match equality.'])
    (ROOT/'research/experiments/forward-guards-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
