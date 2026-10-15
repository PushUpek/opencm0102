package penalty

Refresh_Link :: struct {club_id:i32,packed_4f:u8}
// 0x0053CE90 + direct lookup 0x004CF5F0. Alias generation is external:
// on fallback, require a known resolved club ID rather than guess a result.
refresh_link_adjustment :: proc(has_club:bool,staff_id,club_id,staff_limit,club_limit:i32,
 first,second:int,links:[]Refresh_Link,alias_known:bool,resolved_club_id:i32)->(value:i8,ok:bool) {
 if !has_club || club_id>=club_limit || staff_id>=staff_limit || first<0 {return 0,true}
 if staff_id<0 || first>=len(links) {return 0,false}
 if links[first].club_id==club_id {return i8(links[first].packed_4f&15)-10,true}
 if second>=len(links) {return 0,false}
 if second>=0 && links[second].club_id==club_id {return i8(links[second].packed_4f&15)-10,true}
 if !alias_known {return 0,false}
 if links[first].club_id==resolved_club_id {return i8(links[first].packed_4f&15)-10,true}
 if second>=0 && links[second].club_id==resolved_club_id {return i8(links[second].packed_4f&15)-10,true}
 return 0,true
}

// Compose initial +0x3B with both decision paths ending at 0x006EC858.
// Link lookup is supplied as a separately verified result, not inferred here.
refresh_initial_modifier :: proc(player_05:i16,earlier,context_value:f32,modern_record:bool,
 database_byte:u8,field_100,player_21,field_17,field_118,field_119,correction,link_adjustment:i8,
 p:Precision)->(common:i16,modifier:f32,ok:bool) {
 common,ok=refresh_common_initial(player_05,earlier,context_value,modern_record,database_byte,field_100,p)
 if !ok {return 0,0,false}
 half:=rf_i(int(link_adjustment)/2)
 base:=rf_sub(rf_i(int(player_21)),rf_32(context_value),p)
 trigger:bool
 if modern_record {
  score:=rf_add(base,half,p)
  trigger=rf_sub(score,rf_i(int(field_118)),p).n>0
 } else {
  head:=rf_add(half,rf_i(int(field_17)/2-5),p)
  score:=rf_add(base,head,p)
  score=rf_add(score,rf_i(int(correction)),p)
  score=rf_add(score,rf_i(int(field_100)),p)
  trigger=rf_sub(score,rf_i(int(field_118)),p).n<0
 }
 if trigger {
  n:=rf_mul(rf_i(max(int(common),30)),rf_i(int(field_119)),p)
  n=rf_mul(n,rf_32(transmute(f32)u32(0x3b5a740e)),p)
  modifier=rf_store(n)
 }
 return common,modifier,true
}
