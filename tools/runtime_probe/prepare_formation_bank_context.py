#!/usr/bin/env python3
"""Opt-in134: bind raw formation banks/statistics/source indices from this same held entry."""
import argparse,hashlib,json,struct
from pathlib import Path
from run import ROOT,digest

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');args=p.parse_args();assert args.label.replace('-','').isalnum()
 stem=ROOT/'build'/args.label;parent=ROOT/'research/experiments'/(args.label+'-coach133-context.json');proof=json.loads(parent.read_text())
 for key in ['inputs_sha256','outputs_sha256']:
  for name,h in proof[key].items():assert digest(ROOT/name)==h
 entry_path=stem.with_suffix('.input.json');entry=json.loads(entry_path.read_text())
 formation_path=stem.with_suffix('.formation-input.json');formation=json.loads(formation_path.read_text())
 assert entry['formation_context']['sha256']==digest(formation_path)
 assert entry['entry']==formation['held_entry']==entry['formation_context']['held_entry']
 assert entry['formation_context']['repeated_records_equal']
 refresh_path=stem.with_suffix('.refresh-input.json');refresh=json.loads(refresh_path.read_text())
 assert entry['refresh_context']['sha256']==digest(refresh_path)
 corpus=stem.with_suffix('.coach133.corpus.bin');payload=corpus.read_bytes();arena=bytearray(payload[48:])
 assert len(arena)==1048576 and struct.unpack_from('<I',arena,0xFF324)[0]==133
 raw=lambda r:bytes.fromhex(r['hex'])
 records=formation['records'];counts=formation['counts'];default,custom=counts['default'],counts['custom'];assert default+custom<=128
 def chunks(prefix,size):
  rows=sorted((r for r in records if r['label'].startswith(prefix)),key=lambda r:int(r['label'][len(prefix):]))
  data=bytearray()
  for r in rows:assert int(r['label'][len(prefix):])==len(data);data+=raw(r)
  assert len(data)==size
  return bytes(data)
 default_bank=chunks('formation-default-bank-',default*6371)
 custom_bank=chunks('formation-custom-bank-',custom*6371)
 statistics=chunks('formation-statistics-',(default+custom)*40)
 assert [struct.unpack_from('<h',statistics,j*40)[0]for j in range(default+custom)]==list(range(default+custom))
 cursor=0x50000
 def allocate(data):
  nonlocal cursor
  at=cursor;end=at+len(data);cursor=(end+15)//16*16
  assert cursor<0xF0000 and not any(arena[at:cursor]),'Only unused arena storage may be allocated'
  arena[at:end]=data
  return 0x20000000+at
 first=allocate(default_bank);second=allocate(custom_bank);stats=allocate(statistics)
 session={r['label']:r for r in refresh['groups'][1]};selectors=refresh['reports']['session']['values']['selectors']
 rows={};provenance=[]
 for selector in selectors:
  side=int(selector['side']);alt=int(selector['alternate']);record=session[f'row_{side}_{alt}'];data=raw(record);assert len(data)==145
  index=selector['row'];assert index>=0 and (index not in rows or rows[index]==data)
  rows[index]=data
  formation_index=struct.unpack_from('<h',data)[0];assert 0<=formation_index<default+custom
  provenance.append(dict(side=side,alternate=bool(alt),source_row=index,address=record['address'],initial_formation=formation_index))
 raw_rows=b''.join(struct.pack('<i',index)+data for index,data in sorted(rows.items()));row_token=allocate(raw_rows)
 assert not any(arena[0xFF900:0xFF920])
 struct.pack_into('<8I',arena,0xFF900,0x31424D46,default,custom,first,second,stats,row_token,len(rows))
 struct.pack_into('<I',arena,0xFF324,134)
 old=stem.with_suffix('.loop-refresh-v133.json');ctx=json.loads(old.read_text());ctx['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode())
 output=stem.with_suffix('.coach134.corpus.bin');new=stem.with_suffix('.loop-refresh-v134.json')
 for path,data in [(output,payload[:48]+arena),(new,(json.dumps(ctx,separators=(',',':'))+'\n').encode())]:
  assert not path.exists()or path.read_bytes()==data;path.write_bytes(data)
 report=dict(label=args.label,capability=134,counts=counts,template_bytes=6371,statistics_bytes=40,allocated=[0x50000,cursor],metadata='FF900 FMB1: default/custom counts and normalized bank/statistics/raw145-byte source-row locations',source_rows=provenance,inputs_sha256={str(f.relative_to(ROOT)):digest(f)for f in [parent,entry_path,formation_path,refresh_path,corpus,old]},outputs_sha256={str(f.relative_to(ROOT)):digest(f)for f in [output,new]},script_sha256=digest(Path(__file__)),scope='Only raw banks/statistics and source rows from this exact held entry; no template score, selected formation, RNG result or later match state supplied. No other session is backfilled.')
 dest=ROOT/'research/experiments'/(args.label+'-coach134-context.json');encoded=json.dumps(report,indent=2)+'\n';assert not dest.exists()or dest.read_text()==encoded;dest.write_text(encoded)
 print('formation134',default+custom,'raw templates,source rows',len(rows),'end',hex(cursor))

if __name__=='__main__':main()
