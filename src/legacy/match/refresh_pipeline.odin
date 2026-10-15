package legacy_match
import p "../../sim/penalty"
Source_Player :: struct {
 source:p.Refresh_Source_Input,
 player_05:i16,
 player_39,player_44,age,staff_59,staff_5b:i8,
 first_mask:u16,
}
Refresh_Pipeline_Input :: struct {
 side:u8,
 club:Source_Club,
 alternate:bool,
 limits:Source_Limits,
 rows:[]Source_Row,
 staff_ids:[]i32,
 players:[2][20]Source_Player,
 current:p.Refresh_Section_Input,
 field_33,field_31,team_field_1ce:i16,
 staff_58,staff_5b,player_2c,counter:i8,
 match_phase:u8,
}
Refresh_Pipeline_Result :: struct {slot,source:i8,locals:[5]f32,common:i16}
// Prefix 0x006EC010..0x006ECA83. Source selection uses a stable snapshot. All records
// are explicit value inputs; general parent/alias resolution remains external.
refresh_pipeline :: proc(x:^Refresh_Pipeline_Input,precision:p.Precision)->(r:Refresh_Pipeline_Result,ok:bool) {
 if x.side>1 {return {},false}
 r.slot,ok=select_source_slot(x.club,x.alternate,false,x.limits,x.rows,x.staff_ids)
 if !ok || r.slot<0 || r.slot>=20 {return {},false}
 selected:=x.players[int(x.side)][int(r.slot)]
 r.source,ok=p.refresh_source(selected.source,precision)
 if !ok {return {},false}
 _,r.locals[1],r.locals[2],ok=p.refresh_source_locals(r.source,selected.player_05,selected.player_39,selected.player_44,selected.age,selected.staff_59,selected.staff_5b,selected.source.date_difference,selected.first_mask,precision)
 if !ok {return {},false}
 // locals[0] is the scaled value, not refresh_earlier's middle output.
 _,_,r.locals[0],ok=p.refresh_earlier(r.source,selected.age,selected.staff_59,selected.staff_5b,selected.source.date_difference,x.team_field_1ce,precision)
 if !ok {return {},false}
 current:=x.current
 current.earlier=r.locals[0]
 r.locals[3],ok=p.refresh_context_float(x.counter,x.staff_5b,x.player_2c,current.record_type,x.match_phase,current.competition_value,current.earlier,current.first_mask,precision)
 if !ok {return {},false}
 current.context_value=r.locals[3]
 current.correction=p.refresh_adjustment(x.field_33,x.field_31,x.staff_58,current.staff_5a,x.staff_5b,true,current.first_mask)
 r.common,r.locals[4],ok=p.refresh_common_section(current,precision)
 return
}
