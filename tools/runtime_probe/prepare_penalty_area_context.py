#!/usr/bin/env python3
"""Opt-in157: continue computed penalty-area foul continuation."""
import argparse,hashlib,json,struct
from pathlib import Path
from run import ROOT,digest

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');p.add_argument('--parent-capability',type=int,choices=[151,156],default=156);a=p.parse_args();assert a.label.replace('-','').isalnum()
 stem=ROOT/'build'/a.label;parent=ROOT/'research/experiments'/(a.label+'-coach156-context.json');parent=ROOT/'research/experiments'/(a.label+'-coach'+str(a.parent_capability)+'-context.json');proof=json.loads(parent.read_text())
 for group in ['inputs_sha256','outputs_sha256']:
  for name,expected in proof[group].items():assert digest(ROOT/name)==expected
 source=stem.with_suffix('.coach'+str(a.parent_capability)+'.corpus.bin');ctx_source=stem.with_suffix('.loop-refresh-v'+str(a.parent_capability)+'.json');payload=source.read_bytes();arena=bytearray(payload[48:]);assert len(arena)==1048576 and struct.unpack_from('<I',arena,0xff324)[0]==a.parent_capability
 struct.pack_into('<I',arena,0xff324,157)
 dest=stem.with_suffix('.coach157.corpus.bin');out=payload[:48]+arena;assert not dest.exists() or dest.read_bytes()==out;dest.write_bytes(out)
 ctx=json.loads(ctx_source.read_text());ctx['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode());ctx_dest=stem.with_suffix('.loop-refresh-v157.json');ctx_dest.write_text(json.dumps(ctx,separators=(',',':'))+'\n')
 report=dict(label=a.label,capability=157,inputs_sha256={str(x.relative_to(ROOT)):digest(x)for x in [parent,source,ctx_source]},outputs_sha256={str(x.relative_to(ROOT)):digest(x)for x in [dest,ctx_dest]},script_sha256=digest(Path(__file__)),scope='Only capability156-to157 word changes. Raw TLE1 graph retained byte-for-byte; computed penalty-area foul continuation computed by port from own match state. No original helper answer, later data or replaced raw input.')
 (ROOT/'research/experiments'/(a.label+'-coach157-context.json')).write_text(json.dumps(report,indent=2)+'\n');print('coach157 unchanged held input enables computed penalty-area foul continuation')
if __name__=='__main__':main()
