package match
import g "../geometry"
import date "../../legacy/date"

// Run the established actor port until it actually needs a story-registry
// query. A nil story input is never interpreted as a known empty registry.
loop_shot_actor_value :: proc(s:^Match_State,table:[]i32,p:int,player:[446]u8,code:i16)->(bool,Loop_Off_Ball) {
 a:=s.fixture.arena[:];side:=player[0x27];if side>1{return false,{subject=p}}
 input:=g.Commentary_Actor_Input{player=player,code=code,clock=i16(read_u16(a,0x8ED0)),
  marked=read_u32(a,4*(int(code)+int(side)*1000)-0x7AE2),precision=s.model.precision,
  assist_self=read_u32(a,0xF5AA)==FIXTURE_BASE+u32(p),assist_present=read_u32(a,0xF5A6)!=0,random=s.model.random}
 current,known:=loop_record(a,read_u32(a,0xFF01C),8)
 if !known{return false,{ok=true,subject=p,boundary=0x00717470}}
 copy(input.current[:],current)
 if pointer:=g.choice_u32(player,0x69);pointer!=0 {
  staff,staff_ok:=loop_record(a,pointer,0x42);count,count_ok:=loop_record(a,read_u32(a,0xFF018),4)
  if !staff_ok||!count_ok{return false,{ok=true,subject=p,boundary=0x00717470}}
  input.staff_present=true;input.staff_id=read_i32(staff,0);input.staff_count=read_i32(count,0)
  input.staff_date=date.Raw_Date{day=i16(read_u16(staff,0x3E)),year=read_u16(staff,0x40)}
 }
 result,valid:=g.commentary_actor(input,table);if !valid{return false,{subject=p}}
 s.model.random=result.random
 if code==0x21A0&&result.draws.count>0&&i32(g.choice_i16(player,0x35))>result.draws.records[0].result+7000 {
  return false,{ok=true,subject=p,boundary=0x00717860}
 }
 if result.queries!=0{return false,{ok=true,subject=p,boundary=0x007179E4}}
 return result.value,{ok=true,subject=p}
}
