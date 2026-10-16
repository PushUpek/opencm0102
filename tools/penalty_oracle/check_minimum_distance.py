#!/usr/bin/env python3
"""Compare the production minimum-distance port with its pre-existing original corpus."""
import json,subprocess
from datetime import datetime,timezone
from run import ROOT,TARGET,ODIN,digest,run

def main():
    corpus=ROOT/'build/minimum-distance-original.bin';source_report=ROOT/'research/experiments/minimum-distance-original-result.json'
    original=json.loads(source_report.read_text())
    assert original['target_sha256']==TARGET and original['output_sha256']==digest(corpus)
    assert original['cases']==2519424 and original['contract_mismatches']==0
    run([ODIN,'build','tools/check_minimum_distance','-o:speed','-out:build/check_minimum_distance'])
    command=[str(ROOT/'build/check_minimum_distance'),str(corpus)];output,_=run(command)
    assert output.strip()=='comparisons=2519424 rejected=982 skipped=5 mismatches=0'
    changed=bytearray(corpus.read_bytes());changed[0]^=1
    mutated=ROOT/'build/minimum-distance-mutated.bin';mutated.write_bytes(changed)
    bad=subprocess.run([command[0],str(mutated)],capture_output=True,text=True)
    assert bad.returncode==3 and 'minimum mismatch case=0' in bad.stderr
    sources=['src/sim/geometry/minimum_distance.odin','src/sim/geometry/distance.odin',
             'tools/check_minimum_distance/main.odin','tools/penalty_oracle/check_minimum_distance.py']
    result=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,
        comparisons=2519424,mismatches=0,invalid_coordinates_rejected=982,
        skipped_invalid_coordinate_paths_accepted=5,single_bit_mutation_detected=True,
        original_report_sha256=digest(source_report),corpus_sha256=digest(corpus),
        sources_sha256={p:digest(ROOT/p) for p in sources},
        limitations=['Resolved candidate tactical words are explicit API inputs; no pointer traversal in port',
            'Original corpus PC24/53/64; port compares stored finite float32 lookup values',
            'Invalid inputs exercised for port policy only, not executed in original',
            'No live invocation or whole-action equivalence claim'])
    (ROOT/'research/experiments/minimum-distance-port-result.json').write_text(json.dumps(result,indent=2)+'\n')
    print(output.strip()+' mutation=detected')

if __name__=='__main__':main()
