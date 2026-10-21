#!/usr/bin/env python3
"""Original distance block and its power->double dependency vs independent Odin."""
import json,struct,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run

def main():
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    wine=[WINE,'--bottle','cm-analysis','--no-update','--no-gui'];win=lambda p:'Z:'+str(p).replace('/','\\')
    shared=(ROOT/'tools/penalty_oracle/choice_caller.c').read_text().split('int main(int argc,char **argv){',1)[0].replace('static Patch patches[128];','static Patch patches[192];').replace('if(patch_count>128)','if(patch_count>192)')
    (ROOT/'build/decision_choice_shared.h').write_text(shared)
    pipeline=(ROOT/'tools/penalty_oracle/decision_choice.c').read_text();bridge=pipeline[pipeline.index('__attribute__((naked)) static void execute_pipeline'):pipeline.index('static void normalize_pipeline_list')].replace('execute_pipeline','execute_distance').replace('mov eax,[_bridge_cached]','mov ebp,[_bridge_cached]\\n xor eax,eax')
    (ROOT/'build/decision_distance_bridge.inc').write_text(bridge)
    common=['-O2','-Wall','-Wextra','-Werror','-Wno-misleading-indentation','-Wno-unused-function','-Ibuild','-Itools/penalty_oracle','-Wl,--image-base,0x10000000']
    artifacts={};outputs={};mutations={};coverage={};raw_corpora={}
    for label,source,package,check in [('power','decision_distance_power.c','check_decision_distance_power','check_decision_distance_power'),('adjust','decision_distance_adjust.c','check_decision_distance_adjust','check_decision_distance_adjust')]:
        exe=ROOT/f'build/decision-distance-{label}.exe';run([CC,*common,'tools/penalty_oracle/'+source,'-o',str(exe)])
        paths=[ROOT/f'build/decision-distance-{label}-{part}.bin' for part in ('original','repeat')]
        for path in paths:run(wine+[str(exe),win(ROOT/'game/cm0102.exe'),win(path)])
        raw=paths[0].read_bytes();assert raw==paths[1].read_bytes();raw_corpora[label]=raw
        run([ODIN,'build','tools/'+package,'-out:build/'+check]);checker=ROOT/'build'/check
        args=[str(checker),str(paths[0])]+([str(ROOT/'build/random-table.bin')] if label=='adjust' else [])
        output,_=run(args);assert 'mismatches=0' in output;outputs[label]=output;print(output,flush=True)
        tests=[]
        if label=='power':
            tests=[('power_base',0),('power_precision',4),('power_flag',8),('power_stored_double',12)]
        else:
            assert struct.unpack_from('<4I',raw)==(0x31414444,12288,768,44)
            pos=16;rows=[];sites={};bound_signs={'negative':0,'zero':0,'positive':0};power_case=None;overlap_case=None
            for k in range(12288):
                start=pos;row=struct.unpack_from('<16I',raw,pos);assert row[0]==k;pos+=2492;draw=pos;pos+=44*row[7];rows.append((start,draw,row))
                found=[]
                for j in range(row[7]):
                    site,depth,candidate,bound,result=struct.unpack_from('<IIIii',raw,draw+j*44);sites[f'{site:08X}']=sites.get(f'{site:08X}',0)+1;found.append(site);bound_signs['negative' if bound<0 else 'zero' if bound==0 else 'positive']+=1
                if 0x7117bf in found and power_case is None:power_case=(start,draw,row)
                if 0x711896 in found and overlap_case is None:overlap_case=(start,draw,row)
            assert pos==len(raw) and power_case and overlap_case and all(bound_signs.values())
            assert all(sites.get(s,0) for s in ['007117BF','00711896','007118AF','0090D06E'])
            s,d,row=power_case;o,od,orow=overlap_case
            tests=[('frame14',s+832+0x14),('frame20',s+832+0x20),('frame28',s+832+0x28),('stored_power',s+832+0x9c),('overlap_flag',o+832+0x4c),('preserved_frame',s+832+0x24),('BL',s+24),('RNG_final',s+44),('RNG_site',d),('RNG_bound',d+12),('RNG_result',d+16),('RNG_before',d+20),('RNG_after',d+32)]
            coverage=dict(cases=12288,sites=sites,bound_signs=bound_signs)
        bad=ROOT/f'build/decision-distance-{label}-mutated.bin';bad.write_bytes(raw);mutations[label]={}
        for name,offset in tests:
            with bad.open('r+b') as f:f.seek(offset);f.write(bytes([raw[offset]^1]))
            try:
                result=subprocess.run([str(checker),str(bad)]+([str(ROOT/'build/random-table.bin')] if label=='adjust' else []),capture_output=True,text=True);assert result.returncode==3,(name,result.stdout,result.stderr);mutations[label][name]=True
            finally:
                with bad.open('r+b') as f:f.seek(offset);f.write(raw[offset:offset+1])
        artifacts[label]=digest(paths[0])
    sources=['tools/penalty_oracle/decision_distance_power.c','tools/penalty_oracle/decision_distance_adjust.c','tools/penalty_oracle/decision_choice.c','tools/penalty_oracle/choice_caller.c','tools/penalty_oracle/main.c','tools/penalty_oracle/choice_relocations.inc','tools/penalty_oracle/decision_distance_relocations.inc','tools/penalty_oracle/run_decision_distance.py','tools/check_decision_distance_adjust/main.odin','tools/check_decision_distance_power/main.odin']
    sources+= [str(p.relative_to(ROOT)) for folder in ('geometry','numeric','random','records') for p in (ROOT/'src/sim'/folder).glob('*.odin')]
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,start='00711761',end_exclusive='007118EA',cases=12288,power_cases=198,mismatches=0,repeat_identical=True,precision=[24,53,64],baseline_observer_mismatches=0,arena_write_mismatches=0,checker_output=outputs,coverage=coverage,mutations_detected=mutations,corpora_sha256=artifacts,bridge_sha256=digest(ROOT/'build/decision_distance_bridge.inc'),sources_sha256={p:digest(ROOT/p) for p in sorted(set(sources))},limitations=['Finite decoded f32 magnitude 0 or 2^-32..32768, valid pitch coordinates, masked nearest-even x87. Cube integer base 0..32 only; no generic CRT power or raw f80 equivalence promised.','Power comparison checks FSTP double for all 33 bases, three PCs and both CRT flags. Full block corpus compares complete final frame, BL and all RNG events; baseline/observer additionally compare tracked registers and no arena writes.','Full-block output uses low EAX of signed 64-bit __ftol for large results, not a saturating signed-i32 conversion.','Constructed isolated original-code corpus, not live or full-match validation.'])
    (ROOT/'research/experiments/decision-distance-adjust-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(dict(coverage=coverage,mutations={k:len(v) for k,v in mutations.items()})))
if __name__=='__main__':main()
