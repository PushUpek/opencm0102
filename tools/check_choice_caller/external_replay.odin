package main
import rec "../../src/sim/records"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
import r "../../src/sim/random"

arena_offset :: proc(input:[]u8,pointer:u32,size:int,k:int)->int {
 if pointer<0x20000000 || u64(pointer)-0x20000000+u64(size)>u64(len(input)) {fail(k,"external pointer domain")}
 return int(pointer-0x20000000)
}
check_external :: proc(input,events,checkpoints,numerics,draws:[]u8,k:int,precision:n.Precision,initial:Initial_Replay,random_table:[]i32,source_x,source_y,selector:i8)->(gates:[40]g.Choice_Attribute_Gate_Result) {
 generated_case:=k/3>=164 && k/3<196
 clubs:[98]rec.External_Club;competitions:[2]rec.External_Competition;availability:[17][2]u8;mapping:[96]u32;entries:[96][2]i32
 for &club,i in clubs {
  club.competition= -1
  if !generated_case && i>=2 {continue}
  at:=0x16000+i*581;if i>=2 {at=0x20000+(i-2)*581}
  club.id=i32(u32le(input[at:]));parent:=u32le(input[at+0x53:]);if parent!=0 {club.parent_id=i32(u32le(input[arena_offset(input,parent,4,k):]))}
  cp:=u32le(input[at+0xcf:]);if cp!=0 {
   if !generated_case || cp<0x20018100 || cp>0x20018130 || (cp-0x20018100)%0x30!=0 {fail(k,"competition identity")}
   club.competition=i32((cp-0x20018100)/0x30)
  }
 }
 for &v,i in mapping {v=u32(i)+2}
 if generated_case {
  for &c,i in competitions {
   at:=0x18100+i*0x30;c.year=i32(u32le(input[at:]));owner:=u32le(input[at+0x24:]);c.has_owner=owner!=0
   if owner!=0 {owner_at:=arena_offset(input,owner,0x57,k);score:=u32le(input[owner_at+0x53:]);c.owner_score=i32(u32le(input[arena_offset(input,score,0x8c,k)+0x88:]))}
  }
  calendar:=u32le(input[0x18000:]);if u32le(input[0x18004:])!=17 {fail(k,"availability count")}
  at:=arena_offset(input,calendar,17*0xa6ef,k)
  for &v,i in availability {v={input[at+i*0xa6ef+0x9a05],input[at+i*0xa6ef+0x9a06]}}
 }
 table:=arena_offset(input,u32le(input[0x10801:]),96*145,k)
 for &v,i in entries {v={i32(u32le(input[table+i*145+0x56:])),i32(u32le(input[table+i*145+0x5a:]))}}
 for j in 0..<len(events)/36 {
  e:=events[j*36:];site:=u32le(e);candidate:=u32le(e[4:]);club:=u32le(e[8:]);selector:=i8(i32(u32le(e[12:])));mode:=i32(u32le(e[16:]))
  if (site!=0x6c7032 && site!=0x6c707e && site!=0x6c70bd) || candidate>=40 || club>=2 || u32le(e[24:])>3 || u32le(e[28:])>1 || u32le(e[32:])>1 {fail(k,"external event domain")}
  player_side:=input[0x4796+int(candidate)*446+0x27];if player_side>1 {fail(k,"external player side")}
  expected_club:=u32le(input[0x1001c+int(player_side)*4:]);if expected_club!=0x20016000+club*581 || selector!=(site==0x6c707e?i8(1):i8(0)) || mode!=(input[0x10040+int(player_side)]==0?i32(1):i32(0)) {fail(k,"external caller arguments")}
  input_model:=rec.External_Input{clubs=clubs[:2],competitions=competitions[:0],availability=availability[:0],generated=mapping[:0],entries=entries[:],record_count=40,base_count=64,generated_count=8,year=2026,subject=club,selector=selector,mode=mode}
  if generated_case {input_model.clubs=clubs[:];input_model.competitions=competitions[:];input_model.availability=availability[:];input_model.generated=mapping[:]}
  out,ok:=rec.external_lookup(input_model);if !ok || out.token!=u32le(e[20:]) {fail(k,"external query replay")}
 }

 // Independently select queries and scores from arena inputs, then compare
 // the actually reached query sequence and final checkpoint.
 subject:=arena_offset(input,u32le(input[0xf582:]),446,k);subject_side:=input[subject+0x27];if subject_side>1 {fail(k,"manager subject side")}
 roster:=arena_offset(input,u32le(input[0x9032+int(subject_side)*208+0x23:]),20*446,k)
 record_token :: proc(input:[]u8,pointer:u32,k:int)->u32 {
  if pointer==0 {return 0};if pointer<0x20014000 || (pointer-0x20014000)%110!=0 || (pointer-0x20014000)/110>=40 {fail(k,"manager record identity")};return (pointer-0x20014000)/110+1
 }
 records:[20]u32;slots:[20]i8
 for i in 0..<20 {records[i]=record_token(input,u32le(input[roster+i*446+0x69:]),k);slots[i]=i8(input[roster+i*446+0x19])}
 meta:=arena_offset(input,u32le(input[0x4792:]),0x42,k);context_ptr:=u32le(input[meta+0x14:]);word:i16
 if context_ptr!=0 {at:=arena_offset(input,context_ptr,0x6b,k);word=i16(u16(input[at+0x69])|u16(input[at+0x6a])<<8)}
 event_cursor:=0
 for j in 0..<len(checkpoints)/440 {
  e:=checkpoints[j*440:];candidate:=u32le(e);at:=0x4796+int(candidate)*446;side:=input[at+0x27];if side>1 {fail(k,"manager candidate side")}
  club_ptr:=u32le(input[meta+0x1c+int(side)*4:]);if club_ptr<0x20016000 || (club_ptr-0x20016000)%581!=0 || (club_ptr-0x20016000)/581>=2 {fail(k,"manager club identity")}
  model:=rec.External_Input{clubs=clubs[:2],competitions=competitions[:0],availability=availability[:0],generated=mapping[:0],entries=entries[:],record_count=40,base_count=64,generated_count=8,year=2026,subject=(club_ptr-0x20016000)/581,mode=i32(input[meta+0x40+int(side)]==0)}
  if generated_case {model.clubs=clubs[:];model.competitions=competitions[:];model.availability=availability[:];model.generated=mapping[:]}
  out,ok:=g.choice_manager_context({external=model,candidate_record=record_token(input,u32le(input[at+0x69:]),k),roster_records=records,roster_slots=slots,has_context=context_ptr!=0,context_word=word,quality_score=initial.goals[candidate].quality_score,field_f1=u32le(input[at+0xf1:]),precision=precision})
  if !ok || out.context_score!=i32(u32le(e[36:])) || out.context_score_times_minus_four!=i32(u32le(e[40:])) || out.numeric_adjustment!=i32(u32le(e[44:])) || out.quality_score!=i32(u32le(e[48:])) {fail(k,"independent manager context")}
  if u32(out.roster_called)!=u32le(e[52:]) || transmute(u32)out.roster_index!=u32le(e[56:]) {fail(k,"manager first roster identity")}
  sites:=[3]u32{0x6c7032,0x6c707e,0x6c70bd}
  for q in 0..<int(out.query_count) {
   if event_cursor>=len(events)/36 {fail(k,"missing manager query")};event:=events[event_cursor*36:];event_cursor+=1
   if u32le(event)!=sites[q] || u32le(event[4:])!=candidate || u32le(event[20:])!=out.tokens[q] {fail(k,"manager query ordering")}
  }
  found:=false
  for t in 0..<len(numerics)/26 {
   event:=numerics[t*26:];if u32le(event)!=0x6c7107 || u32le(event[4:])!=candidate {continue}
   raw,valid:=f80_fixed(event[8:18],80)
   if found || !out.numeric_called || !valid || raw!=out.numeric.raw || i32(u32le(event[18:]))!=out.numeric.score {fail(k,"manager raw arithmetic")};found=true
  }
  if found!=out.numeric_called {fail(k,"manager numeric branch")}
  subject_slot:=i8(input[subject+0x19]);flags_at:=0xaa6d+int(subject_side)*0x18e3+int(subject_slot)*8
  position,position_ok:=g.choice_position_adjust({manager=out,candidate_side=side,candidate_x=i8(input[at+0x102]),candidate_y=i8(input[at+0x103]),subject_side=subject_side,subject_y=i8(input[subject+0x103]),subject_flags=u64le(input[flags_at:]),match_tactic=u32le(input[0x9766+int(input[0x8eae])*0x18e3:]),field99=u32le(input[at+0x99:]),field_e5=u32le(input[at+0xe5:]),field_c1=u32le(input[at+0xc1:]),precision=precision})
  if !position_ok || position.context_score!=i32(u32le(e[60:])) || position.context_times_minus_four!=i32(u32le(e[64:])) || position.numeric_adjustment!=i32(u32le(e[68:])) || u32(position.box)!=u32le(e[72:]) {fail(k,"independent position adjustment")}
  numeric_mask:u8
  for t in 0..<len(numerics)/26 {
   event:=numerics[t*26:];site:=u32le(event);if u32le(event[4:])!=candidate || (site!=0x6c7146 && site!=0x6c7157) {continue}
   mask:=u8(1);expected_raw:=position.numeric.product_raw;expected_score:=position.numeric.product_score
   if site==0x6c7157 {mask=2;expected_raw=position.numeric.square_raw;expected_score=position.numeric.square_score}
   raw,valid:=f80_fixed(event[8:18],48)
   if !position.box || mask==2 && numeric_mask!=1 || numeric_mask&mask!=0 || !valid || raw!=expected_raw || i32(u32le(event[18:]))!=expected_score {fail(k,"position raw arithmetic")};numeric_mask|=mask
  }
  if numeric_mask!=(position.box?u8(3):u8(0)) {fail(k,"position numeric branch")}
  gate,gate_ok:=g.choice_attribute_gate(initial.results[candidate].tactic,i8(input[at+0x104]),i8(input[at+0x105]),i8(input[subject+0x10b]),initial.goals[candidate].bound_score,precision)
  gate_after:r.State
  draw_count:=0
  for t in 0..<len(draws)/44 {
   event:=draws[t*44:];if u32le(event)!=0x6c7293 || u32le(event[8:])!=candidate {continue};draw_count+=1
   before:=state(event[20:]);value,draw_ok:=r.bounded(&before,random_table,gate.bound,precision)
   if !gate.called || !draw_ok || i32(u32le(event[12:]))!=gate.bound || i32(u32le(event[16:]))!=value || i32(u32le(e[88:]))!=value || before!=state(event[32:]) {fail(k,"independent gate draw")}
   gate.neighbor_called=g.choice_attribute_gate_passes(gate,value);gate_after=before
  }
  if draw_count!=int(gate.called) {fail(k,"gate draw presence")}
  threshold_bits:=u64le(e[92:]);significand:=i128((threshold_bits&0xfffffffffffff)|(u64(1)<<52));exponent:=int((threshold_bits>>52)&2047)-1023-52+56
  raw:i128;if threshold_bits&0x7fffffffffffffff!=0 {if exponent<0 || exponent>63 {fail(k,"gate double domain")};raw=significand<<uint(exponent);if threshold_bits>>63!=0 {raw= -raw}}
  if !gate_ok || u32(gate.called)!=u32le(e[76:]) || gate.product!=i32(u32le(e[80:])) || gate.bound!=i32(u32le(e[84:])) || gate.threshold_raw!=raw || u32(gate.neighbor_called)!=u32le(e[100:]) {fail(k,"independent attribute gate")}
  gates[candidate]=gate
  check_neighbor_step(input,e,draws,numerics,k,precision,initial,gate,gate_after,random_table,out.quality_score,position.context_times_minus_four,position.numeric_adjustment,position.context_score,source_x,source_y,selector)


 }
 if event_cursor!=len(events)/36 {fail(k,"extra manager query")}
 return gates
}
