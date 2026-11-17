package match
import g "../geometry"
import date "../../legacy/date"

//118 carries the exact held-entry story table. Earlier inputs still stop
// when a query is reached; absent context is never a known empty registry.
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
 story_known:=read_u32(a,0xFF324)>=118&&read_u32(a,0xFF874)==0x32525453&&read_u32(a,0xFF878)!=0
 if story_known {
  count:=int(read_u32(a,0xFF880));if count>len(a)/23{return false,{subject=p}}
  if count>0 {
   rows,valid:=loop_record(a,read_u32(a,0xFF87C),count*23);if !valid{return false,{subject=p}}
   input.registry=([^][23]u8)(raw_data(rows))[:count]
  }
  parent,found:=loop_record(a,g.choice_u32(player,0xF9),4)
  if !found{story_known=false}else{input.parent_id=read_i32(parent,0)}
 }
 result,valid:=g.commentary_actor(input,table);if !valid{return false,{subject=p}}
 s.model.random=result.random
 if !story_known&&code==0x21A0&&result.draws.count>0&&i32(g.choice_i16(player,0x35))>result.draws.records[0].result+7000 {
  return false,{ok=true,subject=p,boundary=0x00717860}
 }
 if result.queries!=0&&!story_known{return false,{ok=true,subject=p,boundary=0x007179E4}}
 if result.flag_written&&read_u32(a,0xFF324)>=118{put_u32(a,0xBF2+int(side)*4000,1)}
 return result.value,{ok=true,subject=p}
}
