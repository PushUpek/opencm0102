#!/usr/bin/env python3
"""Opt-in140: alias the same held main-league standings into LGE1 and DOM1."""
import argparse,hashlib,json,struct
from pathlib import Path
from run import ROOT,digest

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');args=p.parse_args();assert args.label.replace('-','').isalnum()
 stem=ROOT/'build'/args.label;parent=ROOT/'research/experiments'/(args.label+'-coach139-context.json');proof=json.loads(parent.read_text())
 for group in ['inputs_sha256','outputs_sha256']:
  for name,expected in proof[group].items():assert digest(ROOT/name)==expected
 source=stem.with_suffix('.coach139.corpus.bin');ctx_source=stem.with_suffix('.loop-refresh-v139.json');packet=stem.with_suffix('.input.json');bundle=json.loads(packet.read_text())
 rows={r['label']:r for r in bundle['records']};raw=lambda name:bytes.fromhex(rows[name]['hex']);u=lambda b,at=0:struct.unpack_from('<I',b,at)[0]
 payload=source.read_bytes();arena=bytearray(payload[48:]);assert len(arena)==1048576 and u(arena,0xff324)==139
 assert u(arena,0xff828)==0x3145474c and u(arena,0xff700)==0x314d4f44
 coach=raw('coach-league-main');domestic=raw('restart-domestic-league');assert rows['coach-league-main']['address']==rows['restart-domestic-league']['address'] and coach[:64]==domestic
 league=u(arena,0xff85c)-0x20000000;assert 0<=league<=len(arena)-181
 stats=u(coach,8);assert u(arena,league+8)==stats
 if stats:
  header=raw('coach-league-stats');assert rows['coach-league-stats']['address']==stats and header==raw('restart-domestic-stats')
  n=u(header,0x14);assert n<=128 and header[0x18]==255 and u(header,0x566)==0
  ids=[]
  for j in range(n):
   row=raw('coach-league-standing-'+str(j));assert row==raw('restart-domestic-row-'+str(j))
   assert rows['coach-league-standing-'+str(j)]['address']==u(header,0xc)+j*0x76
   ids.append(struct.unpack_from('<i',row)[0]);at=u(arena,0xff718+j*4)-0x20000000;assert arena[at:at+0x76]==row
  assert all(a<b for a,b in zip(ids,ids[1:]))
  struct.pack_into('<I',arena,league+8,u(arena,0xff70c))
 struct.pack_into('<I',arena,0xff324,140)
 dest=stem.with_suffix('.coach140.corpus.bin');out=payload[:48]+arena;assert not dest.exists() or dest.read_bytes()==out;dest.write_bytes(out)
 ctx=json.loads(ctx_source.read_text());ctx['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode());ctx_dest=stem.with_suffix('.loop-refresh-v140.json');ctx_dest.write_text(json.dumps(ctx,separators=(',',':'))+'\n')
 report=dict(label=args.label,capability=140,inputs_sha256={str(x.relative_to(ROOT)):digest(x) for x in [parent,source,ctx_source,packet]},outputs_sha256={str(x.relative_to(ROOT)):digest(x) for x in [dest,ctx_dest]},script_sha256=digest(Path(__file__)),scope='Only alias normalization of raw league+8 from this held entry. LGE1 and DOM1 league address, raw statistics header and every raw standing row proven identical; sorted signed IDs and NULL cache. No native query answer or later session input.')
 (ROOT/'research/experiments'/(args.label+'-coach140-context.json')).write_text(json.dumps(report,indent=2)+'\n');print('coach140 same-held standings alias verified')
if __name__=='__main__':main()
