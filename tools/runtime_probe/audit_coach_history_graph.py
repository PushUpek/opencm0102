#!/usr/bin/env python3
"""Verify the saved history graph needed by the captured player roster."""
import argparse
import json
import struct
from pathlib import Path
from run import ROOT,digest

def audit(label):
 source=ROOT/'build'/(label+'.input.json');bundle=json.loads(source.read_text())
 rows=bundle['records'];history=[r for r in rows if r['label'].startswith('coach-history-')]
 def find(address,size):
  matches=[bytes.fromhex(r['hex'])[address-r['address']:address-r['address']+size]for r in history if r['address']<=address and address+size<=r['address']+r['size']]
  assert matches and all(v==matches[0]for v in matches),'Missing or inconsistent saved history bytes at '+hex(address)
  return matches[0]
 u32=lambda b,at=0:struct.unpack_from('<I',b,at)[0]
 i32=lambda b,at=0:struct.unpack_from('<i',b,at)[0]
 count=i32(find(0xae236c,4));manager=u32(find(0xb74350,4));assert 0<=count<=1000000 and manager
 header=find(manager,0x34);records_base,index_base=u32(header,4),u32(header,0x30)
 assert index_base or count==0
 infos=set();indices=set();records=set();kinds=[0]*6;staffs=0;outside=0
 for row in rows:
  if not row['label'].startswith('staff-'):continue
  staffs+=1;pointer=u32(bytes.fromhex(row['hex']),0x61)
  if not pointer:continue
  infos.add(pointer);info=find(pointer,70);player=i32(info);assert player>=0
  if player>=count:outside+=1;continue
  address=index_base+player*39;indices.add(address);index=find(address,39)
  for kind in range(6):
   ordinal=i32(index,kind*4)
   if ordinal<0:continue
   assert ordinal<1000000 and records_base
   address=records_base+ordinal*32;find(address,32);records.add(address);kinds[kind]+=1
 return dict(label=label,entry=bundle['entry'],history_count=count,history_rows=len(history),staff_rows=staffs,unique_info_rows=len(infos),unique_index_rows=len(indices),unique_record_rows=len(records),history_references_per_kind=kinds,out_of_range_player_indices=outside,complete_for_captured_roster=True,input_sha256=digest(source),script_sha256=digest(Path(__file__)),scope='Offline byte coverage and consistent raw links for the captured roster only. No later snapshot, fabricated record, computed score or port equality. The acquisition collector separately enforces a repeated physical read while the root is held.')
def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');args=p.parse_args();assert args.label.replace('-','').isalnum()
 report=audit(args.label);out=ROOT/'research/experiments'/(args.label+'-coach-history-graph.json');out.write_text(json.dumps(report,indent=2)+'\n');print(json.dumps({k:v for k,v in report.items()if k not in ['entry','scope','script_sha256','input_sha256']}))
if __name__=='__main__':main()
