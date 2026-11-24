#!/usr/bin/env python3
"""Opt-in143: raw WORD manager selection, empty alias header, coach name bytes."""
import argparse,hashlib,json,struct
from pathlib import Path
from run import ROOT,TARGET,digest

def read_va(pe,address,size):
 nt=struct.unpack_from('<I',pe,60)[0]
 sh=nt+24+struct.unpack_from('<H',pe,nt+20)[0]
 for j in range(struct.unpack_from('<H',pe,nt+6)[0]):
  va,length,offset=struct.unpack_from('<III',pe,sh+j*40+12)
  if va<=address-0x400000 and address-0x400000+size<=va+length:
   start=offset+address-0x400000-va
   return pe[start:start+size]
 raise AssertionError(hex(address))

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('label');a=p.parse_args();assert a.label.replace('-','').isalnum()
 stem=ROOT/'build'/a.label;parent=ROOT/'research/experiments'/(a.label+'-coach142-context.json');proof=json.loads(parent.read_text())
 for group in ['inputs_sha256','outputs_sha256']:
  for name,expected in proof[group].items():assert digest(ROOT/name)==expected
 source=stem.with_suffix('.coach142.corpus.bin');old=stem.with_suffix('.loop-refresh-v142.json');packet=stem.with_suffix('.input.json');bundle=json.loads(packet.read_text());rows={r['label']:r for r in bundle['records']};raw=lambda name:bytes.fromhex(rows[name]['hex']);u=lambda b,at=0:struct.unpack_from('<I',b,at)[0]
 selected=raw('restart-name-current-human');assert len(selected)==2,'Old one-byte capture cannot be repaired with later mutable state'
 index=struct.unpack('<h',selected)[0];assert 0<=index<32
 session=u(raw('restart-name-session-root'));human=0;alias=0
 if session:
  header=raw('restart-name-session-header');states,count=struct.unpack('<II',header);assert rows['restart-name-session-header']['address']==session
  slot=rows['restart-name-human-slot'];assert slot['address']==0xb74c26+index*0x300;human=u(bytes.fromhex(slot['hex']))
  if human:
   human_id=u(raw('restart-name-human-id'));staff=u(raw('restart-name-staff-count'));at=human_id-staff+16;assert 0<=at<count
   row=rows['restart-name-alias-header'];assert row['address']==states+at*42735+0xa6e3;alias=u(bytes.fromhex(row['hex']));assert alias==0,'Populated aliases remain unsupported'
 payload=source.read_bytes();arena=bytearray(payload[48:]);assert len(arena)==1048576 and u(arena,0xff324)==142
 scenario_path=ROOT/'research/experiments'/(a.label+'-scenario.json');scenario=json.loads(scenario_path.read_text());mapping={int(k):0x20000000+v for k,v in scenario['external_locations'].items()}
 for side in range(2):
  name='restart-name-coach-'+str(side)
  if name not in rows:continue
  coach=raw(name);target=mapping[rows[name]['address']]-0x20000000
  for field in [4,8,12]:
   pointer=u(coach,field);normalized=mapping[pointer] if pointer else 0
   if pointer:
    string=rows[name+'-string-'+str(field)];b=bytes.fromhex(string['hex']);assert string['address']==pointer and b[-1]==0 and len(b)<=256 and b'\0'not in b[:-1]
    assert arena[normalized-0x20000000:normalized-0x20000000+len(b)]==b
   struct.pack_into('<I',arena,target+field,normalized)
 publication=json.loads((ROOT/'research/experiments'/(a.label+'-coach139-context.json')).read_text());cursor=publication['allocated'][1];assert cursor%16==0 and not any(arena[cursor:cursor+16])
 exe=ROOT/'game/cm0102.exe';assert digest(exe)==TARGET;literal=read_va(exe.read_bytes(),0x9b63a8,12);assert literal==b'Ruud Gullit\0'
 arena[cursor:cursor+len(literal)]=literal;assert not any(arena[0xff8dc:0xff8f4])
 struct.pack_into('<6I',arena,0xff8dc,0x314D4E52,bool(session),bool(human),alias,0x20000000+cursor,len(literal));struct.pack_into('<I',arena,0xff324,143)
 dest=stem.with_suffix('.coach143.corpus.bin');b=payload[:48]+arena;assert not dest.exists()or dest.read_bytes()==b;dest.write_bytes(b)
 ctx=json.loads(old.read_text());ctx['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode());new=stem.with_suffix('.loop-refresh-v143.json');new.write_text(json.dumps(ctx,separators=(',',':'))+'\n')
 report=dict(label=a.label,capability=143,inputs_sha256={str(p.relative_to(ROOT)):digest(p)for p in [parent,source,old,packet,scenario_path,exe]},outputs_sha256={str(p.relative_to(ROOT)):digest(p)for p in [dest,new]},script_sha256=digest(Path(__file__)),selected_human=index,alias_table=alias,scope='Same-held signed WORD current manager and0x300 slot stride proven; raw empty selected alias header,raw first/last/common coach names and immutable EXE literal. No formatted name or comparison answer supplied; populated aliases and old one-byte captures rejected.')
 (ROOT/'research/experiments'/(a.label+'-coach143-context.json')).write_text(json.dumps(report,indent=2)+'\n');print('coach143 raw coach names and empty alias graph')
if __name__=='__main__':main()
