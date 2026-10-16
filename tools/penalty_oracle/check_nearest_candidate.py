#!/usr/bin/env python3
"""Compare the Odin predicate with the preserved independent original corpus."""
import json
import subprocess
from datetime import datetime, timezone
from run import ROOT, TARGET, ODIN, digest, run

def main():
    corpus=ROOT/'build/nearest-candidate-original.bin'
    original_report=ROOT/'research/experiments/nearest-candidate-original-result.json'
    report=json.loads(original_report.read_text())
    assert report['target_sha256']==TARGET and report['output_sha256']==digest(corpus)
    assert report['contract_mismatches']==0 and report['cases']==839808
    run([ODIN,'build','tools/check_nearest_candidate','-o:speed','-out:build/check_nearest_candidate'])
    command=[str(ROOT/'build/check_nearest_candidate'),str(corpus)]
    output,_=run(command)
    assert output.strip()=='comparisons=839808 rejected=1473 skipped=4 mismatches=0'
    mutation=bytearray(corpus.read_bytes());mutation[0]^=1
    path=ROOT/'build/nearest-candidate-mutated.bin';path.write_bytes(mutation)
    bad=subprocess.run([command[0],str(path)],capture_output=True,text=True)
    assert bad.returncode==3 and 'selection mismatch case=0' in bad.stderr
    sources=['src/sim/geometry/nearest_candidate.odin','src/sim/geometry/distance.odin',
             'tools/check_nearest_candidate/main.odin','tools/penalty_oracle/check_nearest_candidate.py']
    result=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,
        comparisons=839808,mismatches=0,invalid_coordinates_rejected=1473,
        skipped_invalid_coordinate_paths_accepted=4,single_bit_mutation_detected=True,
        original_report_sha256=digest(original_report),corpus_sha256=digest(corpus),
        sources_sha256={p:digest(ROOT/p) for p in sources},
        limitations=['Original corpus includes PC24/53/64; Odin compares only exact stored float32 distances',
                     'Invalid coordinates exercised only for Odin rejection, not executed in original',
                     'Opaque identities and tactical word are explicit resolved inputs; no pointer traversal in API',
                     'Synthetic cases, not live invocation evidence'])
    (ROOT/'research/experiments/nearest-candidate-port-result.json').write_text(json.dumps(result,indent=2)+'\n')
    print(output.strip()+' mutation=detected')

if __name__=='__main__':main()
