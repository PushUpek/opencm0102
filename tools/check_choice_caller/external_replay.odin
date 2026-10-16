package main
import rec "../../src/sim/records"

arena_offset :: proc(input:[]u8,pointer:u32,size:int,k:int)->int {
 if pointer<0x20000000 || u64(pointer)-0x20000000+u64(size)>u64(len(input)) {fail(k,"external pointer domain")}
 return int(pointer-0x20000000)
}
check_external :: proc(input,events:[]u8,k:int) {
 generated_case:=k/3>=164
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
}
