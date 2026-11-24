#!/usr/bin/env python3
"""Opt-in149: continue variant2 shot continuation without score publication."""
import argparse,hashlib,json,struct
from pathlib import Path
from run import ROOT,digest

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');a=p.parse_args();assert a.label.replace('-','').isalnum()
 stem=ROOT/'build'/a.label;parent=ROOT/'research/experiments'/(a.label+'-coach148-context.json');proof=json.loads(parent.read_text())
 for group in ['inputs_sha256','outputs_sha256']:
  for name,expected in proof[group].items():assert digest(ROOT/name)==expected
 source=stem.with_suffix('.coach148.corpus.bin');ctx_source=stem.with_suffix('.loop-refresh-v148.json');payload=source.read_bytes();arena=bytearray(payload[48:]);assert len(arena)==1048576 and struct.unpack_from('<I',arena,0xff324)[0]==148
 struct.pack_into('<I',arena,0xff324,149)
 dest=stem.with_suffix('.coach149.corpus.bin');out=payload[:48]+arena;assert not dest.exists() or dest.read_bytes()==out;dest.write_bytes(out)
 ctx=json.loads(ctx_source.read_text());ctx['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode());ctx_dest=stem.with_suffix('.loop-refresh-v149.json');ctx_dest.write_text(json.dumps(ctx,separators=(',',':'))+'\n')
 report=dict(label=a.label,capability=149,inputs_sha256={str(x.relative_to(ROOT)):digest(x)for x in [parent,source,ctx_source]},outputs_sha256={str(x.relative_to(ROOT)):digest(x)for x in [dest,ctx_dest]},script_sha256=digest(Path(__file__)),scope='Only capability148-to149 word changes. Raw TLE1 graph retained byte-for-byte; variant2 shot continuation without score publication computed by port from own match state. No original helper answer, later data or replaced raw input.')
 (ROOT/'research/experiments'/(a.label+'-coach149-context.json')).write_text(json.dumps(report,indent=2)+'\n');print('coach149 unchanged held input enables variant2 shot continuation without score publication')
if __name__=='__main__':main()
