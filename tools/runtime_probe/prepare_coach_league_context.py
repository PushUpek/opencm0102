#!/usr/bin/env python3
"""Opt-in116 raw held-entry league graph on top of a verified115 arena."""
import argparse,hashlib,json,struct
from pathlib import Path
from run import ROOT,digest

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');a=p.parse_args();assert a.label.replace('-','').isalnum()
 stem=ROOT/'build'/a.label;source=stem.with_suffix('.input.json');bundle=json.loads(source.read_text());parent=ROOT/'research/experiments'/(a.label+'-coach115-context.json');proof=json.loads(parent.read_text())
 for key in ['inputs_sha256','outputs_sha256']:
  for name,expected in proof[key].items():assert digest(ROOT/name)==expected
 corpus=stem.with_suffix('.coach115.corpus.bin');payload=corpus.read_bytes();arena=bytearray(payload[48:48+1048576]);assert struct.unpack_from('<I',arena,0xff324)[0]==115
 rows=bundle['records'];by={r['label']:r for r in rows};raw=lambda row:bytes.fromhex(row['hex']);u32=lambda b,o=0:struct.unpack_from('<I',b,o)[0]
 scenario=json.loads((ROOT/'research/experiments'/(a.label+'-scenario.json')).read_text());mapping={int(k):0x20000000+v for k,v in scenario['external_locations'].items()}
 def token(v):
  assert v in mapping or not 0x20000000<=v<0x20100000
  return mapping.get(v,v)
 def read(address,size):
  out=bytearray()
  while len(out)<size:
   at=address+len(out);parts=[r for r in rows if r['address']<=at<r['address']+r['size']];assert parts,('Missing raw league bytes',hex(at))
   row=max(parts,key=lambda r:r['address']+r['size']);data=raw(row)[at-row['address']:];out+=data[:size-len(out)]
  return out
 count=u32(arena,0xff810);cursor=(u32(arena,0xff80c)-0x20000000+count*36+255)//256*256;start=cursor
 def allocate(data):
  nonlocal cursor
  at=cursor;cursor+=(len(data)+15)//16*16;assert cursor<0xff000;arena[at:at+len(data)]=data;return 0x20000000+at
 def league_row(address):
  record=read(address,181);count=struct.unpack_from('<h',record,0x3e)[0];kind=record[0x43]
  if kind in [1,2] and count>0:
   field,stride=(0xa7,6)if kind==1 else(0xb1,59);pointer=u32(record,field)
   if pointer:
    assert count<=512;members=read(pointer,count*stride)
    for i in range(count):struct.pack_into('<I',members,i*stride,token(u32(members,i*stride)))
    struct.pack_into('<I',record,field,allocate(members))
  return record
 league=0;children=[]
 slot=by.get('coach-league-table-slot')
 if slot and u32(raw(slot)):
  address=u32(raw(slot));record=league_row(address);last=struct.unpack_from('<b',record,0x30)[0]
  if last>=0:
   entries=read(u32(record,0xc),(last+1)*4)
   for j in range(last+1):children.append(allocate(league_row(u32(entries,j*4))))
  league=allocate(record)
 child_table=allocate(b''.join(struct.pack('<I',x)for x in children))if children else 0
 special=u32(raw(by['coach-league-special-root']));secondary=u32(raw(by['coach-league-secondary-root']));comp=u32(raw(by['coach-league-main']),4)if league else 0
 secondary_comp=u32(raw(by['coach-league-secondary-header']),4)if secondary else 0
 comp_id=struct.unpack_from('<i',raw(by['coach-league-competition-id']))[0]if comp else 0
 words=[0x3145474c,bool(special),bool(secondary),token(comp),token(secondary_comp),comp_id,u32(raw(by['coach-league-competition-count']))]
 words += [u32(raw(by['coach-league-special-id-'+hex(v)]))for v in [0x9cf794,0x9cf684,0x9cf798,0x9cf6b0,0x9cf5d8,0x9cf548]]
 words += [league,child_table,len(children)];assert len(words)==16 and not any(arena[0xff828:0xff868])
 struct.pack_into('<16I',arena,0xff828,*(v&0xffffffff for v in words));struct.pack_into('<I',arena,0xff324,116)
 output=stem.with_suffix('.coach116.corpus.bin');data=payload[:48]+arena;assert not output.exists()or output.read_bytes()==data;output.write_bytes(data)
 old=stem.with_suffix('.loop-refresh-v115.json');ctx=json.loads(old.read_text());ctx['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode());new=stem.with_suffix('.loop-refresh-v116.json');data=(json.dumps(ctx,separators=(',',':'),allow_nan=False)+'\n').encode();assert not new.exists()or new.read_bytes()==data;new.write_bytes(data)
 report=dict(label=a.label,capability=116,appended_bytes=cursor-start,metadata='FF828 LGE1: manager presence, competition tokens/ID/count,6 special IDs, league/children tokens',inputs_sha256={str(p.relative_to(ROOT)):digest(p)for p in [source,parent,corpus,old]},outputs_sha256={str(p.relative_to(ROOT)):digest(p)for p in [output,new]},script_sha256=digest(Path(__file__)),scope='Input-only held-entry league graph, raw rows and typed membership pointer normalization. No original helper result; no old115/raw capture rewrite. Statistics path remains bounded in the port.')
 (ROOT/'research/experiments'/(a.label+'-coach116-context.json')).write_text(json.dumps(report,indent=2)+'\n');print('coach116 children',len(children),'appended',cursor-start)
if __name__=='__main__':main()
