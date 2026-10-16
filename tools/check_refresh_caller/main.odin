package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
import d "../../src/legacy/date"
import m "../../src/legacy/match"
import rng "../../src/sim/random"
signed :: proc(v:int)->i8 {return transmute(i8)u8(v&255)}
word :: proc(v:int)->i16 {return transmute(i16)u16(v&65535)}
main :: proc() {
 if len(os.args)!=3 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 table_bytes,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil || len(table_bytes)!=51000*4 {os.exit(1)};defer delete(table_bytes)
 table:[51000]i32;for &v,i in table {at:=i*4;v=transmute(i32)(u32(table_bytes[at])|u32(table_bytes[at+1])<<8|u32(table_bytes[at+2])<<16|u32(table_bytes[at+3])<<24)}
 if len(data)!=3*32*4*256*1443 {os.exit(2)}
 bases:=[8]i16{-32768,-1,0,79,80,124,125,32767}
 database:=[4]u8{8,9,128,255}
 strengths:=[8]i16{3749,3750,3751,4249,4250,4251,32767,-32768}
 current_qualities:=[12]i8{-128,0,1,4,5,6,9,10,14,15,16,127}
 flag_cases:=[24]u32{0,1,2,4,0x10,8,0x80,0x2000,0x200,0x800,0x1000,0x4000,0x8000,0x80000,0x100000,0x200000,0x17,0x2088,0x38da00,0x38fa9f,0x20000,0x40,0x20040,0x60040}
 trait_d:=[4]i8{9,10,4,127}
 trait_strengths:=[6]i16{-32768,5249,5250,5251,32767,0}
 record_flags:=[4]u8{0,1,128,255}
 current_ages:=[32]i8{-128,0,17,18,19,20,21,22,23,24,29,30,31,32,33,34,35,36,37,38,39,40,127,19,20,23,24,29,30,33,35,38}
 ages:=[14]i8{-128,17,19,20,21,22,23,24,36,37,38,39,40,127};qualities:=[8]i8{-128,-1,0,9,10,11,20,127}
 states:[32]m.Human_Control_State
 ids:[32]i32;rows:[132]m.Source_Row;index:=0
 categories:=[6]i16{4,5,8,9,12,-1}
 match_modes:=[4]i8{0,1,8,32}
 first_masks:=[8]u16{0,1,0x880,0x8a0,0x8c0,0x8e0,0x8ac,0x898}
 second_masks:=[8]u16{0,0x880,0x8a0,0x8c0,0x8e0,0x884,0x888,0x20}
 for &id,j in ids {id=i32(j*101-500)}
 for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for profile in 0..<32 {for pattern in 0..<4 {for raw in 0..<256 {
  club_id:i32=3;if profile%4<2 {club_id=95}
  route:=raw%4;a:i32=2;b:i32=4;if route==0 {a=club_id};if route==1 {b=club_id};if route==3 {a=4;b=2}
  link_records:=[2]p.Refresh_Link{{a,u8(raw)},{b,u8((raw*7+profile)&255)}}
  link_rows:[16]m.Club_Link_Range;for &r in link_rows {r={0,1}}
  alias_ids:[132]i32;for &id,i in alias_ids {id=i32(i)}
  alias_pairs:[82]m.Club_Alias_Pair;for &pair,i in alias_pairs {pair={u32(1000+i*2),u32(1001+i*2)}};alias_pairs[0]={2,transmute(u32)club_id}
  alias_club:=m.Club_Alias_Record{id=transmute(u32)club_id,has_country=true,country=11,flag244=1}
  link_db:=m.Club_Link_Database{16,link_rows[:],link_records[:],alias_ids[:],{11,22,33},alias_pairs[:]}
  link_index,link_ok:=m.lookup_club_link(&link_db,true,i32(profile%16),&alias_club)
  adjustment,adjust_ok:=m.club_link_adjustment(&link_db,i32(profile%16),&alias_club,{32,100,5})
  if !link_ok || !adjust_ok || link_index<0 {os.exit(3)}
  packed:=link_records[link_index].packed_4f;link44:=signed(profile*23+link_index*7)
  human_id:=16+profile%16;if pattern==3 {human_id=15}
  alternate:=profile%2!=0 || record_flags[raw%4]==0
  row_index:=3;if alternate && (pattern==1 || pattern==2) {row_index=115-profile%16}
  if club_id==95 {row_index=95}
  if human_id>=16 {ex:i32=0;if pattern==2 {ex=1};states[human_id-16]={ex,0}}
  r:=&rows[row_index];r.target_id=ids[profile]
  for &v,slot in r.staff_indices {v = -1;if pattern==0&&slot==profile%20 {v=i32(profile)};if pattern==2&&(slot==profile%20||slot==19) {v=i32(profile)};if pattern==3&&slot==0 {v=0}}
  if pattern==3 {r.target_id=ids[0]}
  x:m.Refresh_Pipeline_Input
  x.side=u8(profile%2);x.club={id=club_id,has_human=pattern!=0,human_staff_id=i32(human_id)};x.alternate=alternate;x.limits={32,100,5};x.rows=rows[:];x.staff_ids=ids[:]
  graph_clubs:[132]m.Resolver_Club;for &c,i in graph_clubs {c.id=i32(i)}
  graph_humans:=[2]m.Resolver_Human{{i32(human_id),false,0},{31,false,0}}
  graph_states:[32]m.Resolver_Session;for &s,i in graph_states {s.excluded_9ace=states[i].excluded_9ace;s.blocked_9a01=states[i].blocked_9a01}
  graph_states[15]={0,0,1,1}
  graph_clubs[3]={club_id,u32(pattern!=0),true,11};graph_clubs[101]={3,2,false,0}
  graph:=m.Refresh_Graph{graph_clubs[:],graph_humans[:],graph_states[:],{4,4}};x.graph=&graph
  for side in 0..<2 {for slot_index in 0..<20 {
   j:=side*20+slot_index;sp:=&x.players[side][slot_index]
   sp.source.link_adjustment=adjustment;sp.source.player_0d=bases[(profile+j)%8];sp.source.club_80=word(profile*4703-32768)
   sp.source.modern_club=club_id>=90;sp.source.has_link=true;sp.source.link_44=link44;sp.source.packed_4f=packed;sp.source.player_2f=signed(raw)
   sp.source.date_difference=d.difference({i16(profile*31),u16(2001+profile%3)},{i16(j*11),u16(1997+j%7)})
   sp.player_05=word(profile*4003+j*1001);sp.player_39=signed(profile*17+j*7);sp.player_44=signed(profile*13+j*11)
   sp.age=ages[(profile+j)%14];sp.staff_59=signed(profile*17+j);sp.staff_5b=qualities[(profile+j)%8]
   if slot_index<11 {sp.first_mask=first_masks[(profile+side+pattern)%8]}
  }}
  current:=&x.current;current.database_byte=database[pattern]
  current.player_05=bases[profile%8];current.player_07=word(profile*5309-32768);if profile%16==15 {current.player_07=32767}
  current.player_0d=word(profile*3109-32768);current.player_21=signed(profile*19);current.player_0f=0;if profile%4==0 || pattern%2!=0 {current.player_0f=20}
  current.field_17=signed(profile*17);current.field_100=signed(profile*29);current.field_118=signed(255-profile*13);current.field_119=signed(profile*31)
  current.link_adjustment=adjustment;current.has_record=true;current.has_competition=true;current.record_type=8;if pattern%2!=0 {current.record_type=6}
  current.competition_value=categories[profile%6]
  current.related_modern=pattern%2!=0;current.staff_age=current_ages[profile];current.staff_5a=signed(profile*13)
  current.first_mask=first_masks[(profile+profile%2+pattern)%8]
  x.field_33=word(profile*2701-32768);x.field_31=word(profile*4703-32768);x.team_field_1ce=word(profile*2003-32768)
  x.staff_58=signed(profile*17);x.staff_5b=current_qualities[profile%12];x.player_2c=signed(profile*23);x.counter=signed(profile*17)
  w:m.Working_Attribute_Input;w.skill=signed(raw+profile*7);w.human_states=states[:]
  w.player={side=i8(profile%2),slot=i8(profile%11)}
  positions:m.Position_Context
  for side in 0..<2 {for sl in 0..<11 {
   positions.tactics[side].first[sl]=first_masks[(profile+side+pattern)%8]
   positions.tactics[side].second[sl]=second_masks[(raw+side)%8]
  }}
  for side in 0..<2 {w.managers[side]={present=profile%4!=0 && pattern!=3,field_04=word(profile*4003+side*1001-32768),field_21=signed(255-raw+side*17)}}
  player12:u8=20;if profile%4<2 {player12=9}
  seed:=u32(raw)*2654435761+u32(profile);cursor:=(raw*199+profile*17)%51000;if raw%4<3 {cursor=50999-raw%4}
  state:=rng.State{seed,cursor,seed&32767}
  post_context:=p.Working_After_F5_Input{staff_id=i32(profile%16),staff_limit=16,database_0a=database[pattern],staff_5b=x.staff_5b,staff_5a=current.staff_5a,age=current.staff_age,has_link=club_id<90,link_flags=0,link_44=link44,has_other=pattern%3!=0 || flag_cases[raw%24]&0x2088!=0,other_44=i8(15-raw%2),other_0b=strengths[raw%8],club_80=word(profile*4703-32768)}
  if current.staff_5a<5 && x.staff_5b<6 && trait_d[(raw+profile)%4]<10 && flag_cases[raw%24]&0x20040!=0 {post_context.has_other=true}
  post_context.link_flags=flag_cases[raw%24];if pattern%2!=0 {post_context.link_flags|=0x40000}
  relation_slots:[12]u32
  for g in 0..<4 {for j in 0..<3 {if raw%5!=0 {relation_slots[g*3+j]=u32((raw+g+j+pattern)%44+1)}}}
  relation_record:=p.Working_Relations{[3]u32{relation_slots[0],relation_slots[1],relation_slots[2]},[3]u32{relation_slots[3],relation_slots[4],relation_slots[5]},[3]u32{relation_slots[6],relation_slots[7],relation_slots[8]},[3]u32{relation_slots[9],relation_slots[10],relation_slots[11]}}
  rp:=&relation_record;if raw%7==0 {rp=nil}
  relation_input:=p.Working_Relation_Context{relations=rp,side=u8(profile%2),staff59=0,staff5b=x.staff_5b,managers={3,4}}
  relation_input.clubs[profile%2]=1;relation_input.clubs[1-profile%2]=2
  if profile%4==0 {relation_input.managers={}}
  identities:[2][20]u32;for side in 0..<2 {for slot in 0..<20 {identities[side][slot]=u32(5+side*20+slot)}}
  denominators:=[16]i32{-2147483648,-1,0,1,39,40,41,100,3999,4000,4001,100000,2147483647,16777215,16777216,16777217}
  numerators:=[12]i32{-2147483648,-1,0,1,2,100,101,102,2147483647,16777215,16777216,16777217}
  balance_input:=p.Working_Final_Balance_Input{present=true,denominator=denominators[profile%16],negative=numerators[raw%12],positive=numerators[(raw/12+pattern)%12]}
  if club_id>=90 {balance_input.present=false;balance_input.denominator=0;balance_input.negative=0;balance_input.positive=0}
  penalty_context:=p.Position_Penalty_Context{tactical_flag=raw&2!=0,update_state=raw%2!=0,team_counter=u8((254+profile*23)&255)}
  penalty_context.attributes[0]=u8(current.player_0f);penalty_context.attributes[2]=u8(9+int(pattern!=0));penalty_context.attributes[3]=player12
  penalty_context.attributes[4]=u8(14+int(raw%3!=0));penalty_context.attributes[5]=u8(9+int(profile%3!=0));penalty_context.attributes[6]=u8(9+int(pattern!=0))
  field4d_values:=[8]f32{0,0.25,50,100,10000,-128,65536,-65536}
  caller,valid:=m.refresh_caller(&x,&w,&positions,signed(raw*7+profile),signed(raw*11+profile*3),signed(raw*13-profile*5),signed(raw*17+profile*7),signed(raw*19+profile*11),signed(raw*23-profile*13),signed(raw*29+profile*17),signed(raw*31-profile*19),signed(raw*37-profile*23),signed(raw*41+profile*29),signed(raw*43-profile*31),signed(raw*47+profile*37),signed(raw*53-profile*41),signed(raw*59-43*profile),signed(raw*61+47*profile),signed(raw*67-53*profile),i16(profile*3109-32768),player12,signed(profile*7+(profile%2)*5),signed(raw*71+profile*59),p.Working_71_Input{mode=match_modes[profile%4],skill1b=signed(raw*73-profile*61),player44=signed(raw*79+profile*67),player3d=signed(raw*83-profile*71+pattern)},signed(raw*89-73*profile),signed(raw*97+79*profile),signed(raw*101-83*profile),signed(raw*103+89*profile),signed(raw*107-97*profile),signed(raw*109+profile*101),signed(raw*113-profile*103),signed(raw*127+profile*107),signed(raw*131-profile*109),p.Working_D5_Input{skill3c=signed(raw*137+profile*113),competition_matches=pattern&1!=0,category=categories[profile%6]},signed(raw*139-profile*127),signed(raw*149+profile*131),signed(raw*151-profile*137),p.Working_F5_Context{special_competition=profile%2==0,player11=i8(9+int(pattern!=0)),player13=i8(14+int(raw%3!=0)),player14=i8(9+int(profile%3!=0)),player15=i8(9+int(pattern!=0))},post_context,&state,table[:],signed(raw*7-profile*3),trait_d[(raw+profile)%4],trait_strengths[raw%6],record_flags[raw%4],relation_input,identities,0,balance_input,penalty_context,field4d_values[raw%8],precision)
  with_aux:=caller.previous
  integrated:=with_aux.previous
  all:=integrated.previous
  positional_penalty:=integrated.penalty
  opening:=all.previous
  head:=opening.previous
  complete:=head.previous
  selected_result:=complete.previous
  relations_result:=selected_result.previous
  traits:=relations_result.previous
  flags:=traits.previous
  earlier_state:=rng.State{seed,cursor,seed&32767}
  if post_context.has_link && post_context.link_flags&0x40000!=0 {_,_ = rng.bounded(&earlier_state,table[:],50,rng.Precision(precision))}
  before_roll_state:=earlier_state
  for j in 0..<traits.traits.draw_count {_,_=rng.bounded(&before_roll_state,table[:],i32(traits.traits.draw_bounds[j]),rng.Precision(precision))}
  post:=flags.previous
  f5:=post.previous
  ed:=f5.previous
  e5:=ed.previous
  e1:=e5.previous
  d5:=e1.previous
  d9:=d5.previous
  c1:=d9.previous
  ad:=c1.previous
  a1:=ad.previous
  v_9d:=a1.previous
  v_89:=v_9d.previous
  v_85:=v_89.previous
  v_81:=v_85.previous
  v_75:=v_81.previous
  v_79:=v_75.previous
  v_71:=v_79.previous
  f1:=v_71.previous
  e9:=f1.previous
  dd:=e9.previous
  d1:=dd.previous
  cd:=d1.previous
  c9:=cd.previous
  c5:=c9.previous
  bounded:=c5.previous
  spatial:=bounded.previous
  curved:=spatial.previous
  shot:=curved.previous
  headed:=shot.previous
  handled:=headed.previous
  newest:=handled.previous
  full:=newest.previous
  completed:=full.previous
  extended:=completed.masked
  combined:=extended.previous
  result:=combined.prefix
  if !valid||result.slot!=transmute(i8)data[index]||result.source!=transmute(i8)data[index+1] {fmt.eprintf("Pipeline source mismatch p=%d profile=%d pattern=%d raw=%d\n",precision,profile,pattern,raw);os.exit(3)}
  index+=2
  for value,part in result.locals {
   bits:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24
   if transmute(u32)value!=bits {fmt.eprintf("Pipeline mismatch p=%d profile=%d pattern=%d raw=%d part=%d actual=%x expected=%x\n",precision,profile,pattern,raw,part,transmute(u32)value,bits);os.exit(3)}
   index+=4
  }
  expected:=transmute(i16)(u16(data[index])|u16(data[index+1])<<8)
  if result.common!=expected {fmt.eprintf("Pipeline common mismatch p=%d profile=%d pattern=%d raw=%d actual=%d expected=%d\n",precision,profile,pattern,raw,result.common,expected);os.exit(3)}
  index+=2
  expected_working:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  expected_high:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)combined.working!=expected_working || u32(combined.high)!=expected_high {fmt.eprintf("Through +7D mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x high=%v expected_high=%d\n",precision,profile,pattern,raw,transmute(u32)combined.working,expected_working,combined.high,expected_high);os.exit(3)}
  expected_8d:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)completed.value!=expected_8d {fmt.eprintf("Through final +8D mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)completed.value,expected_8d);os.exit(3)}
  for actual,field in ([2]f32{full.decisions,full.field_95}) {
   expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
   if transmute(u32)actual!=expected {fmt.eprintf("Through +95 mismatch p=%d profile=%d pattern=%d raw=%d field=%d actual=%x expected=%x\n",precision,profile,pattern,raw,field,transmute(u32)actual,expected);os.exit(3)}
  }
  expected_99:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)newest.field_99!=expected_99 {fmt.eprintf("Through +99 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)newest.field_99,expected_99);os.exit(3)}
  expected_handling:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)handled.handling!=expected_handling {fmt.eprintf("Handling mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)handled.handling,expected_handling);os.exit(3)}
  expected_heading:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)headed.heading!=expected_heading {fmt.eprintf("Heading mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)headed.heading,expected_heading);os.exit(3)}
  expected_longshots:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)shot.longshots!=expected_longshots {fmt.eprintf("LongShots mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)shot.longshots,expected_longshots);os.exit(3)}
  expected_b5:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)curved.field_b5!=expected_b5 {fmt.eprintf("B5 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)curved.field_b5,expected_b5);os.exit(3)}
  expected_b9:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)spatial.b9.value!=expected_b9 {fmt.eprintf("B9 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)spatial.b9.value,expected_b9);os.exit(3)}
  expected_bd:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)bounded.field_bd!=expected_bd {fmt.eprintf("BD mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)bounded.field_bd,expected_bd);os.exit(3)}
  expected_c5:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)c5.field_c5!=expected_c5 {fmt.eprintf("C5 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)c5.field_c5,expected_c5);os.exit(3)}
  expected_c9:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)c9.field_c9!=expected_c9 {fmt.eprintf("C9 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)c9.field_c9,expected_c9);os.exit(3)}
  expected_cd:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)cd.cd.value!=expected_cd {fmt.eprintf("CD mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)cd.cd.value,expected_cd);os.exit(3)}
  expected_d1:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)d1.field_d1!=expected_d1 {fmt.eprintf("D1 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)d1.field_d1,expected_d1);os.exit(3)}
  expected_dd:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)dd.field_dd!=expected_dd {fmt.eprintf("DD mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)dd.field_dd,expected_dd);os.exit(3)}
  expected_e9:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)e9.field_e9!=expected_e9 {fmt.eprintf("E9 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)e9.field_e9,expected_e9);os.exit(3)}
  expected_f1:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)f1.field_f1!=expected_f1 {fmt.eprintf("F1 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)f1.field_f1,expected_f1);os.exit(3)}
  expected_71:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)v_71.field_71!=expected_71 {fmt.eprintf("71 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)v_71.field_71,expected_71);os.exit(3)}
  expected_79:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)v_79.field_79!=expected_79 {fmt.eprintf("79 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)v_79.field_79,expected_79);os.exit(3)}
  expected_75:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)v_75.field_75!=expected_75 {fmt.eprintf("75 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)v_75.field_75,expected_75);os.exit(3)}
  expected_81:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)v_81.field_81!=expected_81 {fmt.eprintf("81 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)v_81.field_81,expected_81);os.exit(3)}
  expected_85:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)v_85.field_85!=expected_85 {fmt.eprintf("85 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)v_85.field_85,expected_85);os.exit(3)}
  expected_89:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)v_89.field_89!=expected_89 {fmt.eprintf("89 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)v_89.field_89,expected_89);os.exit(3)}
  expected_9d:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)v_9d.field_9d!=expected_9d {fmt.eprintf("9D mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)v_9d.field_9d,expected_9d);os.exit(3)}
  expected_a1:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)a1.field_a1!=expected_a1 {fmt.eprintf("A1 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)a1.field_a1,expected_a1);os.exit(3)}
  expected_ad:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)ad.field_ad!=expected_ad {fmt.eprintf("AD mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)ad.field_ad,expected_ad);os.exit(3)}
  expected_c1:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)c1.field_c1!=expected_c1 {fmt.eprintf("C1 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)c1.field_c1,expected_c1);os.exit(3)}
  expected_d9:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)d9.field_d9!=expected_d9 {fmt.eprintf("D9 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)d9.field_d9,expected_d9);os.exit(3)}
  expected_d5:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)d5.field_d5!=expected_d5 {fmt.eprintf("D5 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)d5.field_d5,expected_d5);os.exit(3)}
  expected_e1:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)e1.field_e1!=expected_e1 {fmt.eprintf("E1 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)e1.field_e1,expected_e1);os.exit(3)}
  expected_e5:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)e5.field_e5!=expected_e5 {fmt.eprintf("E5 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)e5.field_e5,expected_e5);os.exit(3)}
  expected_ed:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)ed.field_ed!=expected_ed {fmt.eprintf("ED mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)ed.field_ed,expected_ed);os.exit(3)}
  expected_f5:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)f5.field_f5!=expected_f5 {fmt.eprintf("F5 mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)f5.field_f5,expected_f5);os.exit(3)}
  for offset in ([11]int{0x9d,0xf1,0x95,0x91,0x7d,0xad,0xa9,0xdd,0xb9,0xcd,0xc5}) {
   expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
   actual:=transmute(u32)f5.corrected[(offset-0x71)/4]
   if actual!=expected {fmt.eprintf("Correction mismatch p=%d profile=%d pattern=%d raw=%d offset=%x actual=%x expected=%x\n",precision,profile,pattern,raw,offset,actual,expected);os.exit(3)}
  }
  for value,j in post.after.values {
   expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
   if transmute(u32)value!=expected {fmt.eprintf("Post mismatch p=%d profile=%d pattern=%d raw=%d offset=%x actual=%x expected=%x\n",precision,profile,pattern,raw,0x71+j*4,transmute(u32)value,expected);os.exit(3)}
  }
  draw:i32=-2147483648;if post.after.random_drawn {draw=post.after.random_value}
  for value,j in ([5]u32{u32(post.after.continues),earlier_state.crt,u32(earlier_state.index),earlier_state.bias,transmute(u32)draw}) {
   expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
   if value!=expected {fmt.eprintf("Post state mismatch p=%d profile=%d pattern=%d raw=%d part=%d actual=%x expected=%x\n",precision,profile,pattern,raw,j,value,expected);os.exit(3)}
  }
  expected_flags:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if transmute(u32)flags.field_f5!=expected_flags {fmt.eprintf("Full flags mismatch p=%d profile=%d pattern=%d raw=%d actual=%x expected=%x\n",precision,profile,pattern,raw,transmute(u32)flags.field_f5,expected_flags);os.exit(3)}
  for value,j in traits.traits.values {
   expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
   if transmute(u32)value!=expected {fmt.eprintf("Full trait mismatch p=%d profile=%d pattern=%d raw=%d offset=%x actual=%x expected=%x\n",precision,profile,pattern,raw,0x71+j*4,transmute(u32)value,expected);os.exit(3)}
  }
  observed:=[9]u32{before_roll_state.crt,u32(before_roll_state.index),before_roll_state.bias,u32(traits.traits.draw_count),u32(traits.traits.draw_bounds[0]),u32(traits.traits.draw_bounds[1]),transmute(u32)traits.traits.draw_values[0],transmute(u32)traits.traits.draw_values[1],u32(traits.continues)}
  for value,j in observed {
   expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
   if value!=expected {fmt.eprintf("Full trait state mismatch p=%d profile=%d pattern=%d raw=%d part=%d actual=%x expected=%x\n",precision,profile,pattern,raw,j,value,expected);os.exit(3)}
  }
  for value,j in relations_result.values {
   expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
   if transmute(u32)value!=expected {fmt.eprintf("Full relation mismatch p=%d profile=%d pattern=%d raw=%d offset=%x actual=%x expected=%x\n",precision,profile,pattern,raw,0x71+j*4,transmute(u32)value,expected);os.exit(3)}
  }
  for value,j in selected_result.values {
   expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
   if transmute(u32)value!=expected {fmt.eprintf("Selected relation mismatch p=%d profile=%d pattern=%d raw=%d offset=%x actual=%x expected=%x\n",precision,profile,pattern,raw,0x71+j*4,transmute(u32)value,expected);os.exit(3)}
  }
  expected_slot:=transmute(i32)(u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24);index+=4
  if i32(selected_result.selected_slot)!=expected_slot {fmt.eprintf("Selected slot mismatch p=%d profile=%d pattern=%d raw=%d actual=%d expected=%d\n",precision,profile,pattern,raw,selected_result.selected_slot,expected_slot);os.exit(3)}
  for value,j in complete.values {
   expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
   if transmute(u32)value!=expected {fmt.eprintf("Complete mismatch p=%d profile=%d pattern=%d raw=%d offset=%x actual=%x expected=%x\n",precision,profile,pattern,raw,0x71+j*4,transmute(u32)value,expected);os.exit(3)}
  }
  for value,j in ([4]u32{u32(balance_input.present),transmute(u32)balance_input.denominator,transmute(u32)balance_input.negative,transmute(u32)balance_input.positive}) {
   expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
   if value!=expected {fmt.eprintf("History mismatch p=%d profile=%d pattern=%d raw=%d part=%d actual=%x expected=%x\n",precision,profile,pattern,raw,j,value,expected);os.exit(3)}
  }
  expected_seed:=transmute(i32)(u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24);index+=4
  if i32(head.goalkeeper_seed)!=expected_seed {fmt.eprintf("Head seed mismatch p=%d profile=%d pattern=%d raw=%d\n",precision,profile,pattern,raw);os.exit(3)}
  for phase in 0..<2 {
   values:=head.initial;if phase==1 {values=head.final}
   for value,j in values {expected:=transmute(i16)(u16(data[index])|u16(data[index+1])<<8);index+=2;if value!=expected {fmt.eprintf("Integrated head mismatch p=%d profile=%d pattern=%d raw=%d phase=%d field=%d actual=%d expected=%d\n",precision,profile,pattern,raw,phase,j,value,expected);os.exit(3)}}
  }
  expected_penalty:=transmute(i16)(u16(data[index])|u16(data[index+1])<<8);index+=2
  if positional_penalty!=expected_penalty {os.exit(3)}
  for phase in 0..<2 {
   values:=opening.initial;if phase==1 {values=opening.final}
   offsets:=p.DERIVED_OPENING_OFFSETS
   for value,j in values {expected:=transmute(i16)(u16(data[index])|u16(data[index+1])<<8);index+=2;if value!=expected {fmt.eprintf("Opening mismatch p=%d profile=%d pattern=%d raw=%d phase=%d offset=%x actual=%d expected=%d\n",precision,profile,pattern,raw,phase,offsets[j],value,expected);os.exit(3)}}
  }
  for phase in 0..<2 {
   values:=all.initial;if phase==1 {values=all.final}
   for value,j in values {expected:=transmute(i16)(u16(data[index])|u16(data[index+1])<<8);index+=2;if value!=expected {fmt.eprintf("All derived mismatch p=%d profile=%d pattern=%d raw=%d phase=%d offset=%x actual=%d expected=%d\n",precision,profile,pattern,raw,phase,0x11a+j*2,value,expected);os.exit(3)}}
  }
  expected_counter:=data[index];index+=1
  if integrated.team_counter!=expected_counter {fmt.eprintf("Counter mismatch profile=%d raw=%d got=%d expected=%d\n",profile,raw,integrated.team_counter,expected_counter);os.exit(3)}
  for value,j in with_aux.auxiliary {expected:=data[index];index+=1;if value!=expected {fmt.eprintf("Aux mismatch p=%d profile=%d pattern=%d raw=%d offset=%x actual=%d expected=%d\n",precision,profile,pattern,raw,0x10e+j,value,expected);os.exit(3)}}
  for value,j in caller.rolls.values {expected:=data[index];index+=1;if value!=expected {fmt.eprintf("Roll byte mismatch p=%d profile=%d raw=%d offset=%x got=%d expected=%d\n",precision,profile,raw,0x104+j,value,expected);os.exit(3)}}
  for value in ([3]u32{state.crt,u32(state.index),state.bias}) {expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4;if value!=expected {fmt.eprintln("Roll state mismatch");os.exit(3)}}
  for phase in 0..<2 {values:=caller.rolls.bounds;if phase==1 {values=caller.rolls.draws};for value,j in values {expected:=transmute(i32)(u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24);index+=4;if value!=expected {fmt.eprintf("Roll draw mismatch p=%d raw=%d phase=%d draw=%d got=%d expected=%d\n",precision,raw,phase,j,value,expected);os.exit(3)}}}
 }}}}
 if index!=len(data) {os.exit(2)}
 fmt.println(index/1443)
}
