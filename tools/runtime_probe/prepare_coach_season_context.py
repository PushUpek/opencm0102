#!/usr/bin/env python3
"""Opt-in152: continue bounded season preference bonus."""
import argparse,hashlib,json,struct
from pathlib import Path
from run import ROOT,digest

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');a=p.parse_args();assert a.label.replace('-','').isalnum()
 stem=ROOT/'build'/a.label;parent=ROOT/'research/experiments'/(a.label+'-coach151-context.json');proof=json.loads(parent.read_text())
 for group in ['inputs_sha256','outputs_sha256']:
  for name,expected in proof[group].items():assert digest(ROOT/name)==expected
 source=stem.with_suffix('.coach151.corpus.bin');ctx_source=stem.with_suffix('.loop-refresh-v151.json');payload=source.read_bytes();arena=bytearray(payload[48:]);assert len(arena)==1048576 and struct.unpack_from('<I',arena,0xff324)[0]==151
 packet=stem.with_suffix('.coach-season-input.json');entry=stem.with_suffix('.input.json');bundle=json.loads(entry.read_text());manifest=bundle['coach_season_context'];assert manifest['file']==packet.name and manifest['sha256']==digest(packet)
 captured=json.loads(packet.read_text());assert captured['reread_equal'] and captured['stride']==14
 rows=sorted((int(r['label'].removeprefix('coach-season-player-flags-')),bytes.fromhex(r['hex']))for r in captured['records']if r['label'].startswith('coach-season-player-flags-'))
 assert len(rows)<=40 and len({row[0]for row in rows})==len(rows) and all(len(row[1])==8 for row in rows)
 publication=json.loads((ROOT/'research/experiments'/(a.label+'-coach139-context.json')).read_text());cursor=(publication['allocated'][1]+31)//16*16
 raw=b''.join(struct.pack('<I',index)+flags for index,flags in rows);assert cursor+len(raw)<0xff000 and not any(arena[cursor:cursor+len(raw)]) and not any(arena[0xff8f4:0xff900])
 arena[cursor:cursor+len(raw)]=raw;struct.pack_into('<3I',arena,0xff8f4,0x31534553,0x20000000+cursor,len(rows))
 struct.pack_into('<I',arena,0xff324,152)
 dest=stem.with_suffix('.coach152.corpus.bin');out=payload[:48]+arena;assert not dest.exists() or dest.read_bytes()==out;dest.write_bytes(out)
 ctx=json.loads(ctx_source.read_text());ctx['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode());ctx_dest=stem.with_suffix('.loop-refresh-v152.json');ctx_dest.write_text(json.dumps(ctx,separators=(',',':'))+'\n')
 report=dict(label=a.label,capability=152,inputs_sha256={str(x.relative_to(ROOT)):digest(x)for x in [parent,source,ctx_source,packet,entry]},outputs_sha256={str(x.relative_to(ROOT)):digest(x)for x in [dest,ctx_dest]},script_sha256=digest(Path(__file__)),scope='Same-held raw8B season flags appended with original staff IDs. Existing raw TLE1 graph retained; season bonus computed by port from raw80B links. Set flag20 stays unknown. No original helper answer or later mutable state supplied.')
 (ROOT/'research/experiments'/(a.label+'-coach152-context.json')).write_text(json.dumps(report,indent=2)+'\n');print('coach152 unchanged held input enables bounded season preference bonus')
if __name__=='__main__':main()
