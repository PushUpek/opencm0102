#!/usr/bin/env python3
"""Add opt-in115 raw coach context without rewriting any114 or capture file."""
import argparse,hashlib,json,struct
from pathlib import Path
from run import ROOT,digest
from audit_coach_history_graph import audit

def main():
 parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('label');args=parser.parse_args();assert args.label.replace('-','').isalnum()
 p=ROOT/'build'/args.label;source=p.with_suffix('.input.json');before=json.loads(source.read_text());scenario_path=ROOT/'research/experiments'/(args.label+'-scenario.json');scenario=json.loads(scenario_path.read_text())
 corpus=p.with_suffix('.corpus.bin');assert scenario['corpus_sha256']==digest(corpus)
 assert audit(args.label)['complete_for_captured_roster']
 refresh_path=p.with_suffix('.refresh-input.json');assert before['refresh_context']['sha256']==digest(refresh_path)
 refresh=json.loads(refresh_path.read_text());records=before['records'];locations={int(k):v for k,v in scenario['external_locations'].items()};mapping={k:0x20000000+v for k,v in locations.items()}
 data=corpus.read_bytes();assert len(data)>=48+1048576;arena=bytearray(data[48:48+1048576]);assert struct.unpack_from('<I',arena,0xFF324)[0]==114
 rows=records+before['readonly_records'];sizes={}
 for r in rows:sizes[r['address']]=max(sizes.get(r['address'],0),r['size'])
 cursor=(max(at+max(128,sizes.get(address,0))for address,at in locations.items())+255)//256*256
 def allocate(raw):
  nonlocal cursor
  at=cursor;cursor+=(len(raw)+15)//16*16;assert cursor<0xFF000;arena[at:at+len(raw)]=raw;return 0x20000000+at
 groups={r['label']:r for r in refresh['groups'][2]};by_label={r['label']:r for r in records}
 raw=lambda r:bytes.fromhex(r['hex'])
 u32=lambda b,at=0:struct.unpack_from('<I',b,at)[0]
 i32=lambda b,at=0:struct.unpack_from('<i',b,at)[0]
 count=i32(raw(by_label['coach-history-player-count']));manager=by_label['coach-history-manager'];assert u32(raw(by_label['coach-history-manager-root']))==manager['address']
 entries=[];provenance=[]
 for staff in (r for r in records if r['label'].startswith('staff-')):
  staff_raw=raw(staff);staff_id=i32(staff_raw);info=u32(staff_raw,0x61);info_row=next(r for r in records if r['address']==info and r['size']>=70);player=i32(raw(info_row))
  database=groups.get('database_'+str(staff_id));db=allocate(raw(database))if database else 0
  first=i32(raw(database))if database else -1;link=groups.get('link_'+str(first))if first>=0 else None
  assert first<0 or link is not None
  link_token=allocate(raw(link))if link else 0
  index=by_label.get('coach-history-index-'+str(player))if player<count else None
  if player<count:assert index is not None
  indices=[i32(raw(index),k*4)if index else -1 for k in [0,5]]
  history=[]
  for ordinal in indices:
   row=by_label.get('coach-history-record-'+str(ordinal))if ordinal>=0 else None
   assert ordinal<0 or row is not None
   history.append(mapping[row['address']]if row else 0)
  entries.append([staff_id,db,first,link_token,mapping[index['address']]if index else 0,indices[0],history[0],indices[1],history[1]])
  provenance.append(dict(staff=staff['label'],staff_id=staff_id,database=database['address']if database else None,link=link['address']if link else None,history_player=player,history_indices=indices))
 table=allocate(b''.join(struct.pack('<9I',*(v&0xffffffff for v in row))for row in entries))
 assert arena[0xFF800:0xFF818]==bytes(24)
 struct.pack_into('<6I',arena,0xFF800,0x31524343,count,mapping[manager['address']],table,len(entries),bool(u32(raw(groups['links_root']))))
 base=before['entry']['match'];match=b''.join(raw(r)for r in records if r['label'].startswith('match-'));fields=[]
 for side in range(2):
  for off in [6,10,14]:
   at=0x9032+side*0xd0+off;value=u32(match,at);normalized=mapping.get(value,value)
   assert value in mapping or not 0x20000000<=value<0x20100000
   struct.pack_into('<I',arena,at,normalized);fields.append(dict(offset=at,original=value,normalized=normalized))
 struct.pack_into('<I',arena,0xFF324,115)
 output=p.with_suffix('.coach115.corpus.bin');payload=struct.pack('<3I',0x31504d43,1,1048576)+data[12:48]+arena
 assert not output.exists()or output.read_bytes()==payload;output.write_bytes(payload)
 old_refresh=p.with_suffix('.loop-refresh-v114.json');ctx=json.loads(old_refresh.read_text());ctx['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode('ascii'));new_refresh=p.with_suffix('.loop-refresh-v115.json');encoded=(json.dumps(ctx,separators=(',',':'),allow_nan=False)+'\n').encode();assert not new_refresh.exists()or new_refresh.read_bytes()==encoded;new_refresh.write_bytes(encoded)
 report=dict(label=args.label,capability=115,appended_bytes=cursor-(min(row[1]-0x20000000 for row in entries if row[1])if any(row[1]for row in entries)else cursor),metadata='FF800 CCR1: count, manager, row table, row count, database present',rows=provenance,typed_team_fields=fields,inputs_sha256={str(f.relative_to(ROOT)):digest(f)for f in [source,refresh_path,scenario_path,corpus,old_refresh]},outputs_sha256={str(f.relative_to(ROOT)):digest(f)for f in [output,new_refresh]},script_sha256=digest(Path(__file__)),scope='Derived input-only replay arena. Raw entry DB/link bytes come from the same held refresh graph; history from the same entry. No114 artifact, raw capture, terminal arena or native rating answer is rewritten or invented. Header pointer bases in the preserved history manager remain opaque; per-player raw index/record locations are mapped explicitly.')
 (ROOT/'research/experiments'/(args.label+'-coach115-context.json')).write_text(json.dumps(report,indent=2)+'\n');print('coach115 entries',len(entries),'cursor',hex(cursor),'input-only derived corpus')
if __name__=='__main__':main()
