#!/usr/bin/env python3
"""Opt-in118 exact raw story table from the same held entry, after117."""
import argparse,hashlib,json,struct
from pathlib import Path
from run import ROOT,digest

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');a=p.parse_args();assert a.label.replace('-','').isalnum()
 stem=ROOT/'build'/a.label;parent=ROOT/'research/experiments'/(a.label+'-coach117-context.json');proof=json.loads(parent.read_text())
 for key in ['inputs_sha256','outputs_sha256']:
  for name,expected in proof[key].items():assert digest(ROOT/name)==expected
 source=stem.with_suffix('.input.json');bundle=json.loads(source.read_text());packet=stem.with_suffix('.story-input.json');story=json.loads(packet.read_text())
 assert bundle['story_context']['sha256']==digest(packet)and bundle['story_context']['held_entry']==bundle['entry']
 by={r['label']:r for r in story['records']};raw=lambda row:bytes.fromhex(row['hex']);u32=lambda b,at=0:struct.unpack_from('<I',b,at)[0]
 manager=u32(raw(by['story-registry-root']));assert manager==story['manager']and story['stride']==23
 count=0;table=0;data=b''
 if manager:
  header=by['story-registry-manager'];assert header['address']==manager;table=u32(raw(header));count=struct.unpack_from('<i',raw(header),8)[0]
  assert 0<=count<=1000000 and count==story['count']
  for offset in range(0,count*23,4096):
   row=by['story-registry-table-'+str(offset)];assert row['address']==table+offset and row['size']==min(4096,count*23-offset);data+=raw(row)
 else:assert story['count']==0
 assert len(data)==count*23
 corpus=stem.with_suffix('.coach117.corpus.bin');payload=corpus.read_bytes();arena=bytearray(payload[48:48+1048576]);assert u32(arena,0xff324)==117 and u32(arena,0xff868)==0x314d414e
 #115 allocates its row table last;116 allocates league then child table last.
 #117 only types existing strings. No search for apparently empty arena space.
 ends=[u32(arena,0xff80c)-0x20000000+u32(arena,0xff810)*36]
 if token:=u32(arena,0xff85c):ends.append(token-0x20000000+181)
 if token:=u32(arena,0xff860):ends.append(token-0x20000000+u32(arena,0xff864)*4)
 cursor=(max(ends)+255)//256*256;assert 0x14000<=cursor<0xff000 and cursor+len(data)<=0xff000
 assert not any(arena[cursor:cursor+len(data)])and not any(arena[0xff874:0xff884])
 arena[cursor:cursor+len(data)]=data;struct.pack_into('<4I',arena,0xff874,0x32525453,bool(manager),0x20000000+cursor if data else 0,count);struct.pack_into('<I',arena,0xff324,118)
 output=stem.with_suffix('.coach118.corpus.bin');encoded=payload[:48]+arena;assert not output.exists()or output.read_bytes()==encoded;output.write_bytes(encoded)
 old=stem.with_suffix('.loop-refresh-v117.json');ctx=json.loads(old.read_text());ctx['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode());new=stem.with_suffix('.loop-refresh-v118.json');encoded=(json.dumps(ctx,separators=(',',':'))+'\n').encode();assert not new.exists()or new.read_bytes()==encoded;new.write_bytes(encoded)
 report=dict(label=a.label,capability=118,count=count,manager_present=bool(manager),appended_start=cursor,appended_bytes=len(data),table_sha256=hashlib.sha256(data).hexdigest(),metadata='FF874 STR2: manager present, raw table token, record count',inputs_sha256={str(f.relative_to(ROOT)):digest(f)for f in [parent,source,packet,corpus,old]},outputs_sha256={str(f.relative_to(ROOT)):digest(f)for f in [output,new]},script_sha256=digest(Path(__file__)),scope='Input-only exact23-byte story rows, original order and duplicates, from this held entry. No helper answer or native branch input. NULL manager remains unsupported for a reached query; known empty nonNULL table is separate. Terminal arena omitted, not fabricated.')
 dest=ROOT/'research/experiments'/(a.label+'-coach118-context.json');assert not dest.exists();dest.write_text(json.dumps(report,indent=2)+'\n');print('story118 count',count,'bytes',len(data),'at',hex(cursor))

if __name__=='__main__':main()
