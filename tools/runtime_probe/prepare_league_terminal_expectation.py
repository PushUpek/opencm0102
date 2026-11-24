#!/usr/bin/env python3
"""Build a terminal comparison corpus; native final bytes are comparison data only."""
import argparse,json,struct
from pathlib import Path
from run import ROOT,digest
from prepare_loop_entry_replay import pack_event_registry

parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('label');parser.add_argument('--capability',type=int,default=141);args=parser.parse_args();assert 141<=args.capability<=255;assert args.label.replace('-','').isalnum()
stem=ROOT/'build'/args.label
scenario_path=ROOT/'research/experiments'/(args.label+'-scenario.json');scenario=json.loads(scenario_path.read_text())
context_path=ROOT/'research/experiments'/(args.label+'-coach'+str(args.capability)+'-context.json');derived=json.loads(context_path.read_text());publication_path=ROOT/'research/experiments'/(args.label+'-coach139-context.json');proof=json.loads(publication_path.read_text())
for group in ('inputs_sha256','outputs_sha256'):
 for p,h in derived[group].items():assert digest(ROOT/p)==h
for group in ('inputs_sha256','outputs_sha256'):
 for p,h in proof[group].items():assert digest(ROOT/p)==h
before_path=stem.with_suffix('.input.json');after_path=stem.with_suffix('.output.json');before=json.loads(before_path.read_text());after=json.loads(after_path.read_text())
assert not after.get('readonly_changes'), 'Re-audit changed readonly inputs'
rawbase=before['entry']['match'];base=0x20000000
mapping={int(p):base+v for p,v in scenario['external_locations'].items()};mapping[proof['list_pointer']]=base+proof['allocated_list']
name_context_path=ROOT/'research/experiments'/(args.label+'-coach115-context.json');name_context=json.loads(name_context_path.read_text())
for group in ('inputs_sha256','outputs_sha256'):
 for p,h in name_context[group].items():assert digest(ROOT/p)==h
pointer_fields=set(scenario['pointer_fields'])|{0x478E}|{row['offset'] for row in name_context['typed_team_fields']}
#006BA18D uses8F7E+4*index; repeated actors extend this typed pointer queue.
# The reached extra slot40 was omitted by the old40-slot normalizer.
# Its uninitialized entry bytes remain opaque until the queue writes it.
extra_queue_fields={0x901E}
pointer_fields|=extra_queue_fields

def normalized_match(packet):
 raw=bytearray(b''.join(bytes.fromhex(r['hex'])for r in packet['records']if r['label'].startswith('match-')));assert len(raw)==65536
 for at in pointer_fields:
  if at+4>len(raw):continue
  value=struct.unpack_from('<I',raw,at)[0]
  if at in extra_queue_fields and packet is after:
   original=b''.join(bytes.fromhex(r['hex'])for r in before['records']if r['label'].startswith('match-'))
   if value!=struct.unpack_from('<I',original,at)[0]:assert value==0 or rawbase+0x4796<=value<rawbase+0x4796+40*446 and (value-rawbase-0x4796)%446==0
  mapped=base+value-rawbase if rawbase<=value<rawbase+65536 else mapping.get(value,value)
  struct.pack_into('<I',raw,at,mapped)
 return raw

source=stem.with_suffix('.coach'+str(args.capability)+'.corpus.bin');payload=source.read_bytes();initial=payload[48:];assert len(initial)==1048576 and initial[:65536]==normalized_match(before)
assert initial[0xFF818:0xFF824]==bytes(12), 'Lookup diagnostics belong to Match_State in138'
expected=bytearray(initial);expected[:65536]=normalized_match(after)
old={r['label']:r for r in before['records']};changes=[];writes={}
for row in after['records']:
 if row['label'].startswith('match-'):continue
 previous=old[row['label']];assert(row['address'],row['size'])==(previous['address'],previous['size'])
 x=bytes.fromhex(previous['hex']);y=bytes.fromhex(row['hex']);delta=[j for j,(a,b)in enumerate(zip(x,y))if a!=b]
 if not delta:continue
 if row['label']in ['meta','restart-domestic-fixture','coach-league-fixture','league-terminal-fixture']:assert set(delta)<=set(range(0x43,0x47))
 else:assert row['label'].startswith('commentary-queue-'), 'Re-audit newly changed external type'
 at=scenario['external_locations'][str(row['address'])]
 for j in delta:
  target=at+j
  if target in writes:assert writes[target]==y[j]
  writes[target]=y[j];expected[target]=y[j]
 changes.append(dict(label=row['label'],address=row['address'],offset=at,changed_bytes=len(delta)))
packet_path=stem.with_suffix('.publication-output.json');packet=json.loads(packet_path.read_text());assert packet['reread_equal']and after['publication_context']['sha256']==digest(packet_path)
header=next(r for r in packet['records']if r['address']==proof['list_pointer']);assert bytes.fromhex(header['hex'])==bytes(14)
expected_path=stem.with_suffix('.coach'+str(args.capability)+'.terminal-arena.bin');expected_path.write_bytes(expected)
full=stem.with_suffix('.coach'+str(args.capability)+'.full.corpus.bin');full.write_bytes(struct.pack('<3I',0x504C4D43,1,1048576)+payload[12:48]+initial+expected)
start=pack_event_registry(before['event_registry']);end=pack_event_registry(after['event_registry']);registry=stem.with_suffix('.registry-full.bin');registry.write_bytes(struct.pack('<2I',0x31474552,len(start))+start+end)
rows=[dict(root=e['root'],clock=e['clock'],period=e['period'],value=e['value'],state=e['state'])for e in map(json.loads,stem.with_suffix('.jsonl').open())if e['event']=='root_return']
half_time=[r for r in rows if r['value']==4];assert len(rows)>=700 and len(half_time)==1 and rows[-1]['value']==2 and rows[-1]['period']==0
inputs=[source,context_path,publication_path,name_context_path,scenario_path,before_path,after_path,packet_path,stem.with_suffix('.jsonl')]
r=dict(label=args.label,capability=args.capability,roots=len(rows),half_time=half_time[0],full_time=rows[-1],arena_bytes=1048576,native_match_bytes=65536,mutable_external_records=len(after['records'])-16,readonly_records_reread_unchanged=len(before['readonly_records']),changed_external_records=changes,typed_queue_tail_fields=sorted(extra_queue_fields),initial_match_normalization_verified=True,source_sha256=digest(Path(__file__)),inputs_sha256={str(p.relative_to(ROOT)):digest(p)for p in inputs},outputs_sha256={str(p.relative_to(ROOT)):digest(p)for p in [expected_path,full,registry]},scope='Terminal comparison expectation only. Full1MiB adapter arena consists of entire native64KiB match, all mapped mutable record changes, reread-unchanged readonly inputs and immutable adapter context. Changed external rows are only explicitly scalar fixture43..46 and raw queue bytes. All other bytes retain the same held initial normalized value. Lookup diagnostics138 live outside the arena; no offsets are masked during comparison. Native final arena and registry are consumed only by checker after replay, never as simulation inputs.')
(ROOT/'research/experiments'/(args.label+'-coach'+str(args.capability)+'-terminal-expectation.json')).write_text(json.dumps(r,indent=2)+'\n')
print('terminal comparison',len(rows),'roots,1MiB, complete event registry; inputs unchanged')
