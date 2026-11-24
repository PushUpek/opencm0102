#!/usr/bin/env python3
"""Prepare139 league using only raw inputs captured at the same held entry."""
from pathlib import Path
import argparse,json,struct,hashlib
from run import ROOT,digest
parser=argparse.ArgumentParser(description='Raw held publication inputs for opt-in139 league. No final capture is read.');parser.add_argument('label');args=parser.parse_args();assert args.label.replace('-','').isalnum()
root=ROOT;stem=root/'build'/args.label;sha=digest
parent=root/'research/experiments'/(args.label+'-coach137-context.json');manifest=json.loads(parent.read_text())
for group in ('inputs_sha256','outputs_sha256'):
 for name,expected in manifest[group].items():assert sha(root/name)==expected
source=stem.with_suffix('.coach137.corpus.bin');refresh_source=stem.with_suffix('.loop-refresh-v137.json')
before=json.loads(stem.with_suffix('.input.json').read_text());refresh=json.loads(stem.with_suffix('.refresh-input.json').read_text());packet_path=stem.with_suffix('.publication-input.json');packet=json.loads(packet_path.read_text())
assert sha(packet_path)==before['publication_context']['sha256'] and packet['entry']==before['entry'] and packet['reread_equal']
rows=before['records']+before['readonly_records']+[r for group in refresh['groups'] for r in group]+packet['records']
def raw(address,size):
 values=[bytes.fromhex(r['hex'])[address-r['address']:address-r['address']+size] for r in rows if r['address']<=address and address+size<=r['address']+r['size']]
 assert values and all(v==values[0] for v in values),(hex(address),size)
 return values[0]
u=lambda b,at=0:struct.unpack_from('<I',b,at)[0]
initial=b''.join(bytes.fromhex(r['hex']) for r in before['records'] if r['label'].startswith('match-'));assert len(initial)==65536
meta=raw(u(initial,0x4792),80);list_pointer=u(initial,0x478e);header=raw(list_pointer,14);assert header==bytes(14) and meta[0x40] in (0,1) and meta[0x3a]<8
switch=u(raw(0xb67dc8,4));assert switch!=0
staff=u(raw(0xae2364,4));clubs=u(raw(0xae235c,4));extra=u(raw(0xae2350,4));session_root=u(raw(0xb63c98,4));session_table,count=struct.unpack('<II',raw(session_root,8));assert 1<=count<=16
values=[0x32425550,staff,clubs,extra,count]
for side in range(2):
 club=raw(u(meta,0x1c+4*side),581);human=u(club,0xcf)
 if not human:values.extend([0,0,0]);continue
 human_id=u(raw(human,110));index=human_id-staff+16
 if index<0:
  values.extend([human_id,0,0]);continue
 assert 0<=index<count
 session=session_table+index*42735
 blocked=u(raw(session+0x9a01,4));excluded=u(raw(session+0x9ace,4));values.extend([human_id,excluded,blocked])
payload=source.read_bytes();arena=bytearray(payload[48:]);assert len(arena)==1048576 and u(arena,0xff324)==137 and arena[0xff368:0xff3a0]==bytes(56)
allocated=json.loads((root/'research/experiments'/(args.label+'-coach134-context.json')).read_text())['allocated'];at=(allocated[1]+15)//16*16;assert at+16<0xff000 and arena[at:at+16]==bytes(16)
arena[at:at+14]=header;token=0x20000000+at;struct.pack_into('<I',arena,0x478e,token);values.extend([token,switch]);struct.pack_into('<13I',arena,0xff368,*values)
# Additional league inputs are raw bytes from this held entry only.
assert packet['kind']=='raw-final-publication-context-v2'
league_globals=[0xB74318,0x9CF79C,0x9CF7A0,0x9CF7A4,0x9CF7A8,0x9CF7AC,0x9CF790,0x9CF8A0,0x9CF78C,0x9CF964]
world,*classification=[u(raw(address,4)) for address in league_globals]
cursor=at+16
raw_links_root=u(raw(0xAE1050,4));quality_base=u(raw(raw_links_root,4))
raw_database=u(raw(0xAE2D0C,4))
def allocate(data):
 global cursor
 size=(len(data)+15)//16*16;assert cursor+size<0xff000 and not any(arena[cursor:cursor+size])
 location=cursor;arena[location:location+len(data)]=data;cursor+=size;return 0x20000000+location
quality_rows=[]
for j in range(40):
 staff_pointer=u(initial,0x4796+j*446+0x69)
 if not staff_pointer:continue
 staff_id=u(raw(staff_pointer,110))
 if staff_id>=staff:continue
 db=raw(raw_database+staff_id*79,79);first,second=struct.unpack_from('<2i',db)
 first_token=allocate(raw(quality_base+first*80,80)) if first>=0 and (quality_base+first*80)&0xffffffff else 0
 second_token=allocate(raw(quality_base+second*80,80)) if first_token and second>=0 and (quality_base+second*80)&0xffffffff else 0
 quality_rows.append([staff_id,allocate(db),first_token,second_token])
quality_table=allocate(b''.join(struct.pack('<4I',*row) for row in quality_rows))
assert not any(arena[0xff884:0xff8c0])
competition_id=u(raw(u(meta,0x14),4))
struct.pack_into('<15I',arena,0xff884,0x33425550,world,competition_id,*classification,quality_table,len(quality_rows),quality_base)
scenario=json.loads((root/'research/experiments'/(args.label+'-scenario.json')).read_text())
# Optional terminal graph must also originate at this exact held entry.
# Captures without it keep an explicit FT boundary; no later read is used.
terminal_present=any(r['label']=='league-terminal-match-pointers' for r in rows)
if terminal_present:
 assert raw(before['entry']['match']+0x478e,8)==initial[0x478e:0x4796]
 terminal_id=struct.unpack_from('<i',meta)[0];assert 0<=terminal_id<65536
 competition_base=u(raw(0xae23d0,4));terminal_competition=allocate(raw(competition_base+terminal_id*107,107))
 league_table=u(raw(0xadadfc,4));league_pointer=u(raw(league_table+terminal_id*4,4))
 terminal_league=terminal_first=terminal_members=terminal_count=0
 if league_pointer:
  head=raw(league_pointer,218);terminal_league=allocate(head)
  terminal_count=struct.unpack_from('<h',head,0x3e)[0];assert 0<=terminal_count<=512
  members_pointer=u(head,0xb1)
  if head[0x43]==2 and terminal_count and members_pointer:
   members=bytearray(b''.join(raw(members_pointer+j*59,59) for j in range(terminal_count)))
   terminal_first=allocate(raw(u(members),107))
   for j in range(terminal_count):
    pointer=u(members,j*59);normalized=0x20000000+scenario['external_locations'][str(pointer)] if str(pointer) in scenario['external_locations'] else pointer
    struct.pack_into('<I',members,j*59,normalized)
   terminal_members=allocate(members)
 assert not any(arena[0xff8c0:0xff8dc])
 struct.pack_into('<7I',arena,0xff8c0,0x31454c54,terminal_competition,terminal_league,terminal_first,terminal_members,terminal_count,terminal_id)
# Verify existing pointer normalization preserves every identity comparison.
normalized_meta=u(arena,0x4792)-0x20000000;comp_token=u(arena,normalized_meta+0x14);normalized_comp=comp_token-0x20000000;raw_comp=raw(u(meta,0x14),0x6b)
country=u(raw_comp,0x5d);mapped_country=0x20000000+scenario['external_locations'][str(country)] if str(country) in scenario['external_locations'] else country
struct.pack_into('<I',arena,normalized_comp+0x5d,mapped_country)
for j in range(40):
 p=0x4796+j*446;staff_token=u(initial,p+0x69)
 if not staff_token:continue
 raw_staff=raw(staff_token,110);own_raw=raw(u(meta,0x1c+(j//20)*4),581);st=u(arena,p+0x69)-0x20000000;own=u(arena,normalized_meta+0x1c+(j//20)*4)-0x20000000
 assert (u(raw_staff,0x1a)==u(own_raw,0x53))==(u(arena,st+0x1a)==u(arena,own+0x53))
 assert (u(raw_staff,0x1a)==u(raw_comp,0x5d))==(u(arena,st+0x1a)==u(arena,normalized_comp+0x5d))
for side in range(2):
 team=0x9032+side*208;manager=u(initial,team+0x1b)
 if not manager:continue
 raw_manager=raw(manager,110);norm=u(arena,team+0x1b)-0x20000000;own_raw=raw(u(meta,0x1c+4*side),581);own=u(arena,normalized_meta+0x1c+4*side)-0x20000000
 assert u(arena,norm+0x69)==u(arena,team+0x1f)
 assert (u(raw_manager,0x1a)==u(own_raw,0x53))==(u(arena,norm+0x1a)==u(arena,own+0x53))
 assert (u(raw_manager,0x1a)==u(raw_comp,0x5d))==(u(arena,norm+0x1a)==u(arena,normalized_comp+0x5d))
# Club+69 is a typed stadium pointer; compare it in the same normalized space
# as fixture+18. The old context left this particular club field raw.
scenario=json.loads((root/'research/experiments'/(args.label+'-scenario.json')).read_text())
for side in range(2):
 own_raw=raw(u(meta,0x1c+4*side),581);own=u(arena,normalized_meta+0x1c+4*side)-0x20000000
 stadium=u(own_raw,0x69);mapped=0x20000000+scenario['external_locations'][str(stadium)] if str(stadium)in scenario['external_locations'] else stadium
 struct.pack_into('<I',arena,own+0x69,mapped)
 assert (u(meta,0x18)==stadium)==(u(arena,normalized_meta+0x18)==mapped)
struct.pack_into('<I',arena,0xFF324,139)
out=stem.with_suffix('.coach139.corpus.bin');encoded=payload[:48]+arena;assert not out.exists()or out.read_bytes()==encoded;out.write_bytes(encoded)
context=json.loads(refresh_source.read_text());context['initial_arena_sha256']=list(hashlib.sha256(arena).hexdigest().encode());ctx=stem.with_suffix('.loop-refresh-v139.json');ctx.write_text(json.dumps(context,separators=(',',':'))+'\n')
proof=dict(label=args.label,capability=139,inputs_sha256={str(p.relative_to(root)):sha(p) for p in [stem.with_suffix('.input.json'),stem.with_suffix('.refresh-input.json'),packet_path,parent,source,refresh_source]},script_sha256=sha(Path(__file__)),outputs_sha256={str(p.relative_to(root)):sha(p) for p in [out,ctx]},terminal_graph_present=terminal_present,league_world=world,classification_ids=classification,quality_rows=quality_rows,allocated=[at,cursor],raw_switch=switch,list_pointer=list_pointer,allocated_list=at,session_count=count,scope='PUB3 league extension from same held raw input, nine classification IDs and raw database/first/second links; no selected link or classification answer. PUB2 adapter solely from the same held input. Empty list, switch, classification counts and human session words are raw input. No final packet, native helper answer or17a backfill. Country identities preserved. Club+69 is a typed captured stadium pointer normalized consistently with fixture+18; equality verified from raw held inputs.')
(root/'research/experiments'/(args.label+'-coach139-context.json')).write_text(json.dumps(proof,indent=2)+'\n');print('PUB3 league raw held input bound; quality rows',len(quality_rows),'no native final input')
