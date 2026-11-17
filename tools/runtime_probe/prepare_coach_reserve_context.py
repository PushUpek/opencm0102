#!/usr/bin/env python3
"""Opt-in121: reserve refresh templates derived only from the same held-entry graph."""
import argparse,hashlib,json,struct
from pathlib import Path
from run import ROOT,digest
from build_refresh_input import make_bundle

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');args=p.parse_args();assert args.label.replace('-','').isalnum()
 stem=ROOT/'build'/args.label;parent=ROOT/'research/experiments'/(args.label+'-coach120-context.json');proof=json.loads(parent.read_text())
 for key in ['inputs_sha256','outputs_sha256']:
  for name,h in proof[key].items():assert digest(ROOT/name)==h
 entry=stem.with_suffix('.input.json');source=json.loads(entry.read_text());raw_path=stem.with_suffix('.refresh-input.json');metadata=source['refresh_context'];assert metadata['file']==raw_path.name and metadata['sha256']==digest(raw_path) and metadata['held_entry']==source['entry']
 captured=json.loads(raw_path.read_text());prefix=b''.join(bytes.fromhex(r['hex'])for r in source['records']if r['label'].startswith('match-'));assert len(prefix)==65536
 rebuilt=make_bundle(prefix,captured['groups'],captured['reports'],expected_cases=None);rebuilt['source_checks']=[];assert rebuilt==captured['bundle']
 corpus=stem.with_suffix('.coach120.corpus.bin');payload=corpus.read_bytes();arena=bytearray(payload[48:]);assert len(arena)==1048576 and struct.unpack_from('<I',arena,0xff324)[0]==120
 old=stem.with_suffix('.loop-refresh-v120.json');ctx=json.loads(old.read_text());assert ctx['bundle']==rebuilt
 expanded=make_bundle(prefix,captured['groups'],captured['reports'],expected_cases=None,include_bench=True);expanded['source_checks']=[]
 old_cases={v['index']:v for v in rebuilt['cases']};new_cases={v['index']:v for v in expanded['cases']};assert all(new_cases[k]==v for k,v in old_cases.items())
 assert {k:v for k,v in rebuilt.items()if k!='cases'}=={k:v for k,v in expanded.items()if k!='cases'}
 added=sorted(new_cases.keys()-old_cases.keys());assert added
 baseline={r['label']:r for r in captured['groups'][0]}
 for j in new_cases:
  assert ctx['present'][j] and new_cases[j]['post']['staff_id']==ctx['staff_record_ids'][j]
  for key,label,off in [('staff','staff',0x69),('player','aux',0x6d)]:
   row=baseline[f'{key}_{j}'];root_row=next(r for r in source['records']if r['label']==f'{label}-{j}');assert (row['address'],row['hex'])==(root_row['address'],root_row['hex'])
   assert struct.unpack_from('<I',prefix,0x4796+j*446+off)[0]==row['address']
 for j in added:assert struct.unpack_from('<b',prefix,0x4796+j*446+0x19)[0]==-1 and new_cases[j]['working']['player']['slot']==-1
 struct.pack_into('<I',arena,0xff324,121);ctx['bundle']=expanded;ctx['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode())
 output=stem.with_suffix('.coach121.corpus.bin');new=stem.with_suffix('.loop-refresh-v121.json')
 for path,data in [(output,payload[:48]+arena),(new,(json.dumps(ctx,separators=(',',':'),allow_nan=False)+'\n').encode())]:
  assert not path.exists()or path.read_bytes()==data;path.write_bytes(data)
 report=dict(label=args.label,capability=121,metadata='Same-entry raw reserve templates, no native slot assignment or helper result',added_indices=added,previous_cases=len(old_cases),cases=len(new_cases),deferred_fields=['x.current.first_mask','penalty.tactical_flag','working.player.slot and alternate_slot'],deferred_binding='loop_refresh_player rejects inactive callers and replaces these fields from actual active slot/tactics before invoking refresh',inputs_sha256={str(p.relative_to(ROOT)):digest(p)for p in [parent,entry,raw_path,corpus,old]},outputs_sha256={str(p.relative_to(ROOT)):digest(p)for p in [output,new]},script_sha256=digest(Path(__file__)),adapter_sha256=digest(ROOT/'tools/runtime_probe/build_refresh_input.py'))
 dest=ROOT/'research/experiments'/(args.label+'-coach121-context.json');encoded=json.dumps(report,indent=2)+'\n';assert not dest.exists()or dest.read_text()==encoded;dest.write_text(encoded);print('reserve121 templates',len(old_cases),'->',len(new_cases),'added',added)

if __name__=='__main__':main()
