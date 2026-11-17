#!/usr/bin/env python3
"""Opt-in119: preserve the captured main-league NULL-standings graph."""
import argparse,hashlib,json,struct
from pathlib import Path
from run import ROOT,digest

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');a=p.parse_args();assert a.label.replace('-','').isalnum()
 stem=ROOT/'build'/a.label;parent=ROOT/'research/experiments'/(a.label+'-coach118-context.json');proof=json.loads(parent.read_text())
 for key in ['inputs_sha256','outputs_sha256']:
  for name,expected in proof[key].items():assert digest(ROOT/name)==expected
 source=stem.with_suffix('.input.json');bundle=json.loads(source.read_text());scenario_path=ROOT/'research/experiments'/(a.label+'-scenario.json');scenario=json.loads(scenario_path.read_text())
 mapping={int(k):0x20000000+v for k,v in scenario['external_locations'].items()};rows={r['label']:r for r in bundle['records']};raw=lambda r:bytes.fromhex(r['hex']);u32=lambda b,at=0:struct.unpack_from('<I',b,at)[0]
 fixture=rows['restart-domestic-fixture'];assert (fixture['address'],fixture['hex'])==(rows['meta']['address'],rows['meta']['hex'])
 root=u32(raw(rows['restart-domestic-league-root']));slot=rows['restart-domestic-slot'];assert slot['address']==root+u32(raw(fixture))*4
 league=u32(raw(slot));assert league and rows['restart-domestic-league']['address']==league
 assert u32(raw(rows['restart-domestic-league']),8)==0,'Only captured NULL standings are supported by this adapter'
 corpus=stem.with_suffix('.coach118.corpus.bin');payload=corpus.read_bytes();arena=bytearray(payload[48:48+1048576]);assert u32(arena,0xff324)==118
 assert not any(arena[0xff700:0xff718]);assert u32(arena,0x4792)==mapping[fixture['address']]
 # This league aliases the captured direction-human-context; its+4
 # competition pointer already has the canonical typed normalization.
 expected=bytearray(raw(rows['restart-domestic-league']));competition=u32(expected,4)
 assert competition in mapping or not 0x20000000<=competition<0x20100000
 struct.pack_into('<I',expected,4,mapping.get(competition,competition))
 token=mapping[league];assert arena[token-0x20000000:token-0x20000000+64]==expected
 struct.pack_into('<6I',arena,0xff700,0x314d4f44,mapping[fixture['address']],token,0,0,0);struct.pack_into('<I',arena,0xff324,119)
 output=stem.with_suffix('.coach119.corpus.bin');encoded=payload[:48]+arena;assert not output.exists()or output.read_bytes()==encoded;output.write_bytes(encoded)
 old=stem.with_suffix('.loop-refresh-v118.json');ctx=json.loads(old.read_text());ctx['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode());new=stem.with_suffix('.loop-refresh-v119.json');encoded=(json.dumps(ctx,separators=(',',':'))+'\n').encode();assert not new.exists()or new.read_bytes()==encoded;new.write_bytes(encoded)
 report=dict(label=a.label,capability=119,metadata='DOM1 graph with actually captured NULL league+8 statistics pointer',inputs_sha256={str(f.relative_to(ROOT)):digest(f)for f in [parent,source,scenario_path,corpus,old]},outputs_sha256={str(f.relative_to(ROOT)):digest(f)for f in [output,new]},script_sha256=digest(Path(__file__)),scope='Input-only fixture/root/table-slot/league identity and raw NULL statistics. No standings query answer, registry answer, cross-match snapshot or terminal arena. Canonical114 and derived115..118 remain unchanged.')
 dest=ROOT/'research/experiments'/(a.label+'-coach119-context.json');assert not dest.exists();dest.write_text(json.dumps(report,indent=2)+'\n');print('goal119 NULL standings graph',hex(token))

if __name__=='__main__':main()
