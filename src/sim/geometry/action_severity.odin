package geometry
import n "../numeric"
import r "../random"

Action_Severity_Result :: struct {
 severity:[2]i8,
 injury_kind:[2]i8,
 factor_bits:[2]u32,
 random:r.State,
 draws:[10]r.Draw_Record,
 draw_count:u32,
}

// 006CFE10..006CFEAC, before either player or match is dereferenced.
// These sites have bounds <=102, so bounded has no recursive RNG call.
action_severity_prefix :: proc(initial:r.State,table:[]i32,precision:n.Precision)->(out:Action_Severity_Result,ok:bool){
 if !r.valid(initial,table,precision) {return {},false}
 out.random=initial;out.injury_kind={-1,-1};out.factor_bits={0x40800000,0x40800000}
 sites:=[2][5]u32{{0x6cfe35,0x6cfe3b,0x6cfe50,0x6cfe5e,0x6cfe64},{0x6cfe74,0x6cfe7a,0x6cfe8c,0x6cfe9a,0x6cfea0}}
 for side in 0..<2 {
  bound,first_ok:=action_severity_draw(&out,table,102,precision,sites[side][0]);if !first_ok {return {},false}
  value,second_ok:=action_severity_draw(&out,table,bound,precision,sites[side][1]);if !second_ok {return {},false}
  out.severity[side]=i8(u8(value))
  if out.severity[side]>50 {
   reroll,third_ok:=action_severity_draw(&out,table,3,precision,sites[side][2]);if !third_ok {return {},false}
   if reroll!=0 {
    next_bound,fourth_ok:=action_severity_draw(&out,table,76,precision,sites[side][3]);if !fourth_ok {return {},false}
    replacement,fifth_ok:=action_severity_draw(&out,table,next_bound,precision,sites[side][4]);if !fifth_ok {return {},false}
    out.severity[side]=i8(u8(replacement))
   }
  }
 }
 return out,true
}

action_severity_draw :: proc(out:^Action_Severity_Result,table:[]i32,bound:i32,precision:n.Precision,site:u32)->(i32,bool){
 if out.draw_count>=10||bound<0||bound>102 {return 0,false}
 before:=out.random
 value,ok:=r.bounded(&out.random,table,bound,precision);if !ok {return 0,false}
 out.draws[out.draw_count]={site=site,bound=bound,result=value,before=before,after=out.random}
 out.draw_count+=1
 return value,true
}

// Complete 006CFE10 through its original RET20 when both players are null.
// Codes, flag and match pointer are ignored; the prefix RNG is still consumed.
action_event_empty :: proc(players:[2]u32,initial:r.State,table:[]i32,precision:n.Precision)->(Action_Severity_Result,bool){
 if players[0]!=0||players[1]!=0 {return {},false}
 return action_severity_prefix(initial,table,precision)
}
