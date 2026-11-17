#!/usr/bin/env python3
"""Opt-in133: enable the carrier advantage notice on the unchanged132 graph."""
import argparse, hashlib, json, struct
from pathlib import Path
from run import ROOT, digest

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');args=p.parse_args();assert args.label.replace('-','').isalnum()
 stem=ROOT/'build'/args.label;parent=ROOT/'research/experiments'/(args.label+'-coach132-context.json');proof=json.loads(parent.read_text())
 for key in ['inputs_sha256','outputs_sha256']:
  for name,expected in proof[key].items():assert digest(ROOT/name)==expected
 source=stem.with_suffix('.coach132.corpus.bin');payload=source.read_bytes();arena=bytearray(payload[48:]);assert len(arena)==1048576 and struct.unpack_from('<I',arena,0xff324)[0]==132
 struct.pack_into('<I',arena,0xff324,133)
 output=stem.with_suffix('.coach133.corpus.bin');encoded=payload[:48]+arena;assert not output.exists() or output.read_bytes()==encoded;output.write_bytes(encoded)
 old=stem.with_suffix('.loop-refresh-v132.json');ctx=json.loads(old.read_text());ctx['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode())
 new=stem.with_suffix('.loop-refresh-v133.json');encoded=(json.dumps(ctx,separators=(',',':'))+'\n').encode();assert not new.exists() or new.read_bytes()==encoded;new.write_bytes(encoded)
 report=dict(label=args.label,capability=133,metadata='Only capability132 to133; same raw input graph, no native team notice, random result or terminal state supplied',inputs_sha256={str(f.relative_to(ROOT)):digest(f)for f in [parent,source,old]},outputs_sha256={str(f.relative_to(ROOT)):digest(f)for f in [output,new]},script_sha256=digest(Path(__file__)))
 dest=ROOT/'research/experiments'/(args.label+'-coach133-context.json');encoded=json.dumps(report,indent=2)+'\n';assert not dest.exists() or dest.read_text()==encoded;dest.write_text(encoded);print('coach133 same input graph')

if __name__=='__main__':main()
