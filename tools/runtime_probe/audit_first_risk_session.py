"""Verify first-risk live evidence and post-detach bytes against the original PE."""
import json,struct,sys
from pathlib import Path
from datetime import datetime
from zoneinfo import ZoneInfo
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'penalty_oracle'))
from run import ROOT,TARGET,digest


def main():
    if len(sys.argv)!=6:raise SystemExit('trace process-json before.png observing.png paused.png')
    paths=[Path(p) for p in sys.argv[1:]];trace,process_file,*screens=paths
    replay_path=ROOT/'research/experiments/first-risk-live-result.json';replay=json.loads(replay_path.read_text())
    assert replay['trace_sha256']==digest(trace) and replay['cases']==32 and replay['mismatches']==0
    assert replay['cleanup']['restored']==17 and replay['cleanup']['detached'] and replay['cleanup']['error']==0
    process=json.loads(process_file.read_text());assert process['pid']==208 and process['debugger_present'] is False and process['exit_code']==259
    binary=(ROOT/'game/cm0102.exe').read_bytes();assert digest(ROOT/'game/cm0102.exe')==TARGET
    pe=struct.unpack_from('<I',binary,0x3c)[0];n=struct.unpack_from('<H',binary,pe+6)[0];optional=struct.unpack_from('<H',binary,pe+20)[0];sections=[]
    for j in range(n):
        offset=pe+24+optional+j*40
        virtual_size,rva,size,raw=struct.unpack_from('<4I',binary,offset+8);sections.append((rva,max(virtual_size,size),raw,size))
    for site in process['bytes']:
        address=site['address']-0x400000;actual=bytes.fromhex(site['hex'])
        section=next(s for s in sections if s[0]<=address<s[0]+s[1]);rva,_,raw,size=section
        assert address-rva+len(actual)<=size
        assert actual==binary[raw+address-rva:raw+address-rva+len(actual)],hex(site['address'])
    protected=['game/cm0102.exe','build/runtime-game/cm0102.exe','build/runtime-game/test.sav','build/test-before-autonomous-recovery.sav']
    hashes={p:digest(ROOT/p) for p in protected};assert hashes[protected[1]]==TARGET
    assert hashes[protected[2]]==hashes[protected[3]]=='f24ab61ade0c0a438cd5c1233a1b4c9c39be6e45fbd24c6d71d65d21025de641'
    for source,expected in replay['sources_sha256'].items():assert digest(ROOT/source)==expected,source
    assert len({digest(p) for p in screens})==3
    report=dict(date=datetime.now(ZoneInfo('Europe/Warsaw')).isoformat(),scope='first-player risk006CFE10 to006CFFBE only',cases=32,mismatches=0,RNG_calls=replay['RNG_calls'],mutations_detected=replay['mutations_detected'],post_process=process,instruction_ranges_verified=len(process['bytes']),all_recorded_bytes_match_original_PE=True,gui_review={'match':'St.Pauli0-1ManchesterUnited, friendly','before':'paused at16minutes','after':'paused at30minutes','images_visually_reviewed':True},protected_sha256=hashes,evidence_sha256={str(p.relative_to(ROOT) if p.is_absolute() else p):digest(p) for p in paths},replay_report_sha256=digest(replay_path),sources_sha256={'tools/runtime_probe/audit_first_risk_session.py':digest(Path(__file__))},limitations=['No full direction-helper, second-player risk, complete caller or full-match live equivalence.','No active injury/recovery transition in these32 cases; measured PC53 only.','GUI state visually reviewed by the agent; hashes preserve the reviewed images under ignored build/.'])
    (ROOT/'research/experiments/first-risk-live-session-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(dict(cases=32,RNG=replay['RNG_calls'],mismatches=0,restored_ranges=len(process['bytes']),debugger_present=False)))

if __name__=='__main__':main()
