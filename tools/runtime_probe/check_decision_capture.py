#!/usr/bin/env python3
"""Normalize complete raw debugger observations and replay decision trace v3."""
import argparse,json,struct,subprocess
from datetime import datetime,timezone
from pathlib import Path
from run import ROOT,TARGET,digest
from decision_step_trace import validate_trace,first_difference,events,changes
from check_decision_step_trace import decode

def u32(b,o=0):return struct.unpack_from('<I',b,o)[0]
def i16(b,o=0):return struct.unpack_from('<h',b,o)[0]
def index(pointer,match):
    if not pointer:return -1
    d=pointer-match-0x4796
    assert d>=0 and d%446==0 and d//446<40,('foreign player',hex(pointer))
    return d//446

def payload(raw,match):
    b=bytearray(raw);m=u32(b,0x19e);assert m in (0,match),('foreign match',hex(m))
    struct.pack_into('<I',b,0x19e,int(m!=0))
    used=struct.unpack_from('<b',b,0x101)[0];assert used<=4
    for k in range(4):
        pointer=u32(b,0x1ae+k*4);delta=pointer-match-0x4796
        if pointer==0 or (delta>=0 and delta%446==0 and delta//446<40):
            struct.pack_into('<I',b,0x1ae+k*4,index(pointer,match)+1)
        else:
            assert k>=max(0,used),('foreign used player link',hex(pointer))
            # Unread slots can contain packed role flags; preserve every byte.
    return list(b)
def frame(raw):
    b=bytearray.fromhex(raw);count=i16(b,0x78);assert 0<=count<=64
    struct.pack_into('<I',b,0,0);struct.pack_into('<I',b,0x7a,int(count!=0));struct.pack_into('<I',b,0x7e,count)
    return list(b)
def random(v):return dict(zip(('crt','index','bias'),v))
def convert(entry,exit):
    assert entry['call']==exit['call'] and entry['esp']==exit['esp'] and entry['subject']==exit['subject'] and entry['match']==exit['match']
    assert entry['cw']==exit['cw'] and (entry['status']^exit['status'])&0x3800==0
    assert entry['cw']&0xc00==0
    precision={0:24,2:53,3:64}[(entry['cw']>>8)&3]
    match=entry['match'];before=bytes.fromhex(entry['match_hex']);after=bytes.fromhex(exit['match_hex']);subject=index(entry['subject'],match)
    assert subject>=0
    expected=bytearray(before);expected[0x4796+subject*446+0x29:0x4796+subject*446+0x2b]=after[0x4796+subject*446+0x29:0x4796+subject*446+0x2b]
    assert bytes(expected)==after,'unexpected match write'
    assert entry['fixture_hex']==exit['fixture_hex'] and entry['tactics_hex']==exit['tactics_hex']
    fixture=bytes.fromhex(entry['fixture_hex']);tactics=bytes.fromhex(entry['tactics_hex'])
    players=[payload(before[0x4796+i*446:0x4796+(i+1)*446],match) for i in range(40)]
    s=players[subject];side=s[0x27];assert side in (0,1) and entry['bl']==side
    x=struct.unpack_from('<b',bytes(s),0x102)[0];y=struct.unpack_from('<b',bytes(s),0x103)[0];assert 0<=x<9 and 0<=y<12
    cell=0x215e+(y+x*12)*90;other=1-side;count=struct.unpack_from('<b',before,cell+0x58+other)[0];assert count<=11
    candidates=[]
    for k in range(11):
        id=index(u32(before,cell+other*44+k*4),match)
        if k<max(0,count):assert id>=0
        candidates.append(max(0,id)) # Explicit null in unused fixed cell slots; never substituted for a used pointer.
    before_list=[payload(bytes.fromhex(p),match) for p in entry['list']]
    after_list=[payload(bytes.fromhex(p),match) for p in exit['list']]
    inp=dict(pressure=dict(players=players,subject_index=subject,candidates=candidates,existing_count=len(before_list),tactics=[list(struct.unpack_from('<11H',tactics,s*22)) for s in range(2)],roles=[list(before[0x9796+s*0x18e3:0x9816+s*0x18e3]) for s in range(2)],count=count,list_present=True,precision=precision),score=dict(side=side,mode=0,home=before[0xf5bd],away=before[0xf5f3],previous_home=fixture[0x4b],previous_away=fixture[0x4c],fixture_type=i16(fixture,0x30),flags=struct.unpack_from('<H',fixture,0x38)[0],period=i16(before,0x8ed4)),match_flag=before[0x8ea9],cached=index(entry['cached'],match),frame=frame(entry['frame_hex']),random=random(entry['rng']))
    added=len(after_list)-len(before_list);assert 0<=added<=2 and after_list[:len(before_list)]==before_list
    draws=[];raw=bytes.fromhex(exit['draws_hex'])
    for k in range(8):
        site,depth,bound,result,*states=struct.unpack_from('<IIii6I',raw,k*40)
        draws.append(dict(site=site,depth=depth,bound=bound,result=result,before=random(states[:3]),after=random(states[3:])))
    out=dict(exit_id=exit['exit_id'],player_29=struct.unpack_from('<H',after,0x4796+subject*446+0x29)[0],cached_after=index(exit['cached'],match),bl=exit['bl'],pressure_called=exit['pressure_called'],pressure_count=exit['pressure_count'],pressure_sum=exit['pressure_sum'],frame=frame(exit['frame_hex']),random=random(exit['rng']),draws=dict(count=exit['draw_count'],records=draws),list_count=len(after_list),appended_count=added,payloads=(after_list[len(before_list):]+[[0]*446]*2)[:2])
    return dict(id=entry['call'],input=inp,before_list=before_list,events=events(inp,out),changes=changes(inp,out),output=out,after_list=after_list)
def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('label');parser.add_argument('--self-test',action='store_true');a=parser.parse_args();assert a.label.replace('-','').isalnum()
    prefix=ROOT/'build'/a.label;rows=[json.loads(s) for s in prefix.with_suffix('.jsonl').read_text().splitlines()]
    assert rows[-1]['event']=='finished' and rows[-1]['error']==rows[-1]['exit_code']==0
    entries=[r for r in rows if r['event']=='decision_entry'];exits=[r for r in rows if r['event']=='decision_exit'];assert len(entries)==len(exits)==rows[-1]['completed']>0
    if not a.self_test:
        identity=json.loads(prefix.with_suffix('.identity.json').read_text());cleanup=json.loads(prefix.with_suffix('.cleanup.json').read_text())
        assert identity['target_sha256']==TARGET and identity['instruction_bytes_before']==cleanup['restored_instructions']
        assert rows[0]['pid']==identity['probe']['pid']==cleanup['probe']['pid']
        assert rows[0]['tid']==identity['probe']['threads'][0]['tid']
        for source,h in identity['sources_sha256'].items():
            # Converter is not executed by acquisition. Its current hash is
            # recorded below; tracer, runner and original-byte identity stay strict.
            if source!='tools/runtime_probe/check_decision_capture.py':assert digest(ROOT/source)==h,source
        assert identity['table_sha256']==digest(ROOT/'build/random-table.bin')
    records=[convert(e,x) for e,x in zip(entries,exits)]
    trace=dict(schema_version=3,target_sha256=TARGET,entry='0x007110BB',exits_before=['0x007111F9','0x00711339'],records=records);validate_trace(trace)
    if a.self_test:
        raw=(ROOT/'build/decision-tracer-fixture.bin').read_bytes();assert digest(ROOT/'build/decision-tracer-fixture.bin')==json.loads((ROOT/'research/experiments/decision-step-result.json').read_text())['corpus_sha256'];reference=[decode(raw[8+i*8926:8+(i+1)*8926],i) for i in range(len(records))]
        # Original fixture creates all 11 candidate slots even when count is zero/negative.
        for r,ref in zip(records,reference):
            found=first_difference(ref,r);assert found is None,found
    original=prefix.with_suffix('.original.json');input_path=prefix.with_suffix('.input.json');actual_path=prefix.with_suffix('.odin.json');repeat=prefix.with_suffix('.repeat.json')
    original.write_text(json.dumps(trace));input_path.write_text(json.dumps([{k:r[k] for k in ('id','input','before_list')} for r in records]))
    subprocess.run(['/opt/homebrew/bin/odin','build','tools/run_decision_step','-out:build/run_decision_step'],cwd=ROOT,check=True)
    for path in (actual_path,repeat):subprocess.run([str(ROOT/'build/run_decision_step'),str(input_path),str(path),str(ROOT/'build/random-table.bin')],cwd=ROOT,check=True)
    actual=json.loads(actual_path.read_text());validate_trace(actual);found=first_difference(trace,actual);assert found is None,found
    assert actual_path.read_bytes()==repeat.read_bytes()
    sources=['tools/runtime_probe/trace_decision.c','tools/runtime_probe/run_decision_trace.py','tools/runtime_probe/check_decision_capture.py','src/sim/geometry/decision_step.odin','src/sim/geometry/pressure.odin','src/sim/geometry/score_context.odin','src/sim/random/traced.odin','src/sim/random/stream.odin','tools/run_decision_step/main.odin']
    report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,entry="007110BB",exits_before=["007111F9","00711339"],calls=len(records),trace_mismatches=0,odin_repeat_identical=True,controlled_original_fixture=a.self_test,live=not a.self_test,adapter_changed_since_capture=not a.self_test and identity['sources_sha256']['tools/runtime_probe/check_decision_capture.py']!=digest(ROOT/'tools/runtime_probe/check_decision_capture.py'),rng_calls=sum(r['output']['draws']['count'] for r in records),recursive_calls=sum(d['depth']>0 for r in records for d in r['output']['draws']['records'][:r['output']['draws']['count']]),mode4=sum(r['output']['exit_id']==1 for r in records),nonempty_before_lists=sum(bool(r['before_list']) for r in records),appended_copies=sum(r['output']['appended_count'] for r in records),whole_match_unchanged_outside_subject_29=True,fixture_tactics_unchanged=True,x87_control_top_preserved=True,sources_sha256={p:digest(ROOT/p) for p in sources},artifacts_sha256={ext:digest(prefix.with_suffix(ext)) for ext in ('.jsonl','.original.json','.input.json','.odin.json')},limitations=['Net changes, not individual instruction writes.','Self-test uses relocated original code with existing oracle observers; live uses original fixed return sites.','Only measured branches covered; no full-match equality.'])
    (ROOT/'research/experiments'/f'{a.label}-result.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report))
if __name__=='__main__':main()
