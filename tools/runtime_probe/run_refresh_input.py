#!/usr/bin/env python3
"""Run the full Odin refresh API with captured inputs; no original comparison yet."""
import json
import sys
from datetime import datetime, timezone
from run import ROOT, digest, run


def main():
    run([sys.executable, 'tools/runtime_probe/build_refresh_input.py'])
    run(['/opt/homebrew/bin/odin', 'build', 'tools/run_live_refresh', '-o:speed', '-out:build/run_live_refresh'])
    source = ROOT / 'build/live-refresh-input.json'
    output = ROOT / 'build/live-refresh-api-output.json'
    second = ROOT / 'build/live-refresh-api-repeat.json'
    command = [str(ROOT / 'build/run_live_refresh'), str(source)]
    result = run(command + [str(output)]).strip()
    assert result == 'players=22 API_calls=132 rejected=0'
    assert run(command + [str(second)]).strip() == result
    assert output.read_bytes() == second.read_bytes()
    results = json.loads(output.read_text())
    assert len(results) == 132
    keys = {(r['player_index'], r['precision'], r['update_state']) for r in results}
    assert len(keys) == 132
    for r in results:
        assert len(r['value_bits']) == 34 and all(bits & 0x7f800000 != 0x7f800000 for bits in r['value_bits'])
        assert len(r['initial']) == len(r['final']) == 63
        assert len(r['auxiliary']) == len(r['rolls']['values']) == 10
        assert len(r['rolls']['bounds']) == len(r['rolls']['draws']) == 14
        assert 0 <= r['random']['index'] < 51000 and 0 <= r['random']['bias'] <= 32767
    paths = ['tools/runtime_probe/run_refresh_input.py', 'tools/runtime_probe/build_refresh_input.py',
             'tools/runtime_probe/run.py', 'tools/run_live_refresh/main.odin']
    for folder in ('src/legacy/match', 'src/legacy/date', 'src/legacy/tactics',
                   'src/sim/penalty', 'src/sim/random', 'src/sim/numeric'):
        paths.extend(str(p.relative_to(ROOT)) for p in sorted((ROOT / folder).glob('*.odin')))
    input_report = ROOT / 'research/experiments/live-refresh-input-result.json'
    report = {'date': datetime.now(timezone.utc).isoformat(), 'input_report_sha256': digest(input_report),
              'input_sha256': digest(source), 'output_sha256': digest(output), 'players': 22,
              'api_calls': 132, 'rejected': 0, 'repeat_output_identical': True,
              'source_adapter_checks_against_original': 93,
              'precisions': [24, 53, 64], 'update_state': [False, True],
              'sources_sha256': {p: digest(ROOT / p) for p in paths},
              'limitations': ['API ingestion/execution and repeatability only; no comparison with original full refresh',
                              'Each call resets inputs and PRNG to the same observed pre-kickoff snapshot',
                              'Explicit precision/update arguments are test variants, not traced actual arguments',
                              '34 floats stored as raw bits; 63 derived inputs/outputs, auxiliary/roll bytes and PRNG retained locally',
                              'No in-match x87 or PRNG call-order trace']}
    (ROOT / 'research/experiments/live-refresh-api-result.json').write_text(json.dumps(report, indent=2) + '\n')
    print(result)


if __name__ == '__main__':
    main()
