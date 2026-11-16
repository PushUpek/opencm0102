#!/usr/bin/env python3
"""Opt-in117 typed raw name pointers, derived from a verified116 entry only."""
import argparse,hashlib,json,struct
from pathlib import Path
from run import ROOT,digest

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');args=p.parse_args();assert args.label.replace('-','').isalnum()
 stem=ROOT/'build'/args.label;parent=ROOT/'research/experiments'/(args.label+'-coach116-context.json');proof=json.loads(parent.read_text())
 for key in ['inputs_sha256','outputs_sha256']:
  for name,expected in proof[key].items():assert digest(ROOT/name)==expected
 source=stem.with_suffix('.input.json');bundle=json.loads(source.read_text());scenario_path=ROOT/'research/experiments'/(args.label+'-scenario.json');scenario=json.loads(scenario_path.read_text())
 corpus=stem.with_suffix('.coach116.corpus.bin');payload=corpus.read_bytes();arena=bytearray(payload[48:48+1048576]);assert struct.unpack_from('<I',arena,0xff324)[0]==116
 mapping={int(k):0x20000000+v for k,v in scenario['external_locations'].items()};rows=bundle['records'];by={r['label']:r for r in rows}
 raw=lambda row:bytes.fromhex(row['hex']);u32=lambda b,at=0:struct.unpack_from('<I',b,at)[0]
 typed=[]
 for row in rows:
  if not row['label'].startswith('shot-name-staff-')or '-string-'in row['label']:continue
  staff=raw(row);at=mapping[row['address']]-0x20000000
  for field in [4,8,12]:
   pointer=u32(staff,field);normalized=0
   if pointer:
    string=by[row['label']+'-string-'+str(field)];data=raw(string)
    assert string['address']==pointer and data[-1:]==b'\0' and b'\0'not in data[:-1] and len(data)<=256
    normalized=mapping[pointer];offset=normalized-0x20000000;assert arena[offset:offset+len(data)]==data
   struct.pack_into('<I',arena,at+field,normalized)
   typed.append(dict(staff=row['address'],field=field,original=pointer,normalized=normalized))
 literal=by['shot-name-special-literal'];data=raw(literal);assert data[-1:]==b'\0'and b'\0'not in data[:-1]and len(data)<=256
 token=mapping[literal['address']];offset=token-0x20000000;assert arena[offset:offset+len(data)]==data
 assert not any(arena[0xff868:0xff874]);struct.pack_into('<3I',arena,0xff868,0x314d414e,token,len(data));struct.pack_into('<I',arena,0xff324,117)
 output=stem.with_suffix('.coach117.corpus.bin');encoded=payload[:48]+arena;assert not output.exists()or output.read_bytes()==encoded;output.write_bytes(encoded)
 old=stem.with_suffix('.loop-refresh-v116.json');ctx=json.loads(old.read_text());ctx['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode());new=stem.with_suffix('.loop-refresh-v117.json');encoded=(json.dumps(ctx,separators=(',',':'))+'\n').encode();assert not new.exists()or new.read_bytes()==encoded;new.write_bytes(encoded)
 report=dict(label=args.label,capability=117,typed_fields=typed,metadata='FF868 NAM1: raw literal token and byte length including NUL',
  inputs_sha256={str(f.relative_to(ROOT)):digest(f)for f in [parent,source,scenario_path,corpus,old]},outputs_sha256={str(f.relative_to(ROOT)):digest(f)for f in [output,new]},script_sha256=digest(Path(__file__)),
  scope='Input-only raw name bytes and typed staff4/8/12 pointers from the same held root. No supplied comparison boolean, copied native decision, terminal arena, or rewrite of116/raw artifacts.')
 destination=ROOT/'research/experiments'/(args.label+'-coach117-context.json');assert not destination.exists();destination.write_text(json.dumps(report,indent=2)+'\n');print('goal117 typed_name_fields',len(typed),'literal_bytes',len(data))

if __name__=='__main__':main()
