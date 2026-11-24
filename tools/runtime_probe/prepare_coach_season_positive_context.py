#!/usr/bin/env python3
"""Opt-in156: continue positive season EU qualification."""
import argparse,hashlib,json,struct
from pathlib import Path
from run import ROOT,digest

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');a=p.parse_args();assert a.label.replace('-','').isalnum()
 stem=ROOT/'build'/a.label;parent=ROOT/'research/experiments'/(a.label+'-coach155-context.json');proof=json.loads(parent.read_text())
 for group in ['inputs_sha256','outputs_sha256']:
  for name,expected in proof[group].items():assert digest(ROOT/name)==expected
 source=stem.with_suffix('.coach155.corpus.bin');ctx_source=stem.with_suffix('.loop-refresh-v155.json');payload=source.read_bytes();arena=bytearray(payload[48:]);assert len(arena)==1048576 and struct.unpack_from('<I',arena,0xff324)[0]==155
 packet=stem.with_suffix('.coach-season-input.json');entry=stem.with_suffix('.input.json');bundle=json.loads(entry.read_text());manifest=bundle['coach_season_context'];assert manifest['file']==packet.name and manifest['sha256']==digest(packet) and manifest['held_entry']==bundle['entry']
 captured=json.loads(packet.read_text());assert captured['reread_equal'];records={r['label']:r for r in captured['records']};raw=lambda name:bytes.fromhex(records[name]['hex']);u32=lambda b,at=0:struct.unpack_from('<I',b,at)[0]
 table,count=struct.unpack('<II',raw('coach-season-table-header'));assert count<=200000
 body=b''.join(raw('coach-season-table-'+str(j))for j in range(0,count,100));assert len(body)==count*14
 assert all(struct.unpack_from('<i',body,j*14)[0]>=0 and(j==0 or struct.unpack_from('<i',body,(j-1)*14)[0]<=struct.unpack_from('<i',body,j*14)[0])for j in range(count))
 nations=[]
 for name,row in sorted(records.items()):
  if not name.startswith('coach-season-nationality-')or not name.removeprefix('coach-season-nationality-').isdigit():continue
  staff=int(name.removeprefix('coach-season-nationality-'));primary,secondary=struct.unpack('<II',bytes.fromhex(row['hex']));assert primary
  primary_id=u32(raw('coach-season-nationality-id-'+hex(primary)));primary_class=raw('coach-season-nationality-class-'+hex(primary));assert len(primary_class)==1
  secondary_class=raw('coach-season-nationality-class-'+hex(secondary))if secondary else bytes(1);assert len(secondary_class)==1
  nations.append(struct.pack('<4I4B',staff,primary,secondary,primary_id,primary_class[0],secondary_class[0],1|2*bool(secondary),0))
 special=u32(raw('coach-season-special-nationality-id'));cursor=(u32(arena,0xff8f8)-0x20000000+u32(arena,0xff8fc)*12+15)//16*16
 def allocate(b):
  nonlocal cursor
  at=cursor;cursor+=(len(b)+15)//16*16;assert cursor<0xff000 and not any(arena[at:cursor]);arena[at:at+len(b)]=b;return 0x20000000+at
 table_token=allocate(body);nation_token=allocate(b''.join(nations));assert not any(arena[0xff920:0xff938])
 struct.pack_into('<6I',arena,0xff920,0x32534553,table_token,count,nation_token,len(nations),special)
 struct.pack_into('<I',arena,0xff324,156)
 dest=stem.with_suffix('.coach156.corpus.bin');out=payload[:48]+arena;assert not dest.exists() or dest.read_bytes()==out;dest.write_bytes(out)
 ctx=json.loads(ctx_source.read_text());ctx['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode());ctx_dest=stem.with_suffix('.loop-refresh-v156.json');ctx_dest.write_text(json.dumps(ctx,separators=(',',':'))+'\n')
 report=dict(label=a.label,capability=156,inputs_sha256={str(x.relative_to(ROOT)):digest(x)for x in [parent,source,ctx_source,packet,entry]},outputs_sha256={str(x.relative_to(ROOT)):digest(x)for x in [dest,ctx_dest]},script_sha256=digest(Path(__file__)),scope='Same-held raw14B season table and primary/secondary nationality IDs/class bytes appended; native pointers remain opaque provenance. Port computes lookup and bounded primary-class2 qualification and first-link cache effect. Other nationality routes stay unknown. No original helper answer, later data or replaced raw input.')
 (ROOT/'research/experiments'/(a.label+'-coach156-context.json')).write_text(json.dumps(report,indent=2)+'\n');print('coach156 unchanged held input enables positive season EU qualification')
if __name__=='__main__':main()
