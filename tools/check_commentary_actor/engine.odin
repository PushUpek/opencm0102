package main
import m "../../src/sim/match"
import g "../../src/sim/geometry"

actor_engine_state:^m.Match_State
actor_engine_calls,actor_engine_queries,actor_engine_scans:int
check_actor_engine :: proc(k:int,input:g.Commentary_Actor_Input,b:[]u8) {
 switch input.code {
 case 0x219E,0x219F,0x21A0,0x21A1,0x21A2,0x21B0,0x21B1,0x21B2,0x21B3,0x21B4,0x21B5:
 case:return
 }
 if actor_engine_state==nil{actor_engine_state=new(m.Match_State)}
 s:=actor_engine_state;a:=s.fixture.arena[:];p:=m.PLAYERS
 s.model.random=input.random;s.model.precision=input.precision
 player:=input.player;side:=player[0x27]
 if side>1{fail(k,"actor engine side")}
 m.put_u16(a,0x8ED0,u16(input.clock));m.put_u32(a,0xF5AA,input.assist_self?m.FIXTURE_BASE+u32(p):0)
 m.put_u32(a,0xF5A6,u32(input.assist_present))
 m.put_u32(a,4*(int(input.code)+int(side)*1000)-0x7AE2,input.marked)
 m.put_u32(a,0xFF018,m.FIXTURE_BASE+0xA0100);m.put_u32(a,0xA0100,u32(input.staff_count))
 current:=input.current
 m.put_u32(a,0xFF01C,m.FIXTURE_BASE+0xA0200);copy(a[0xA0200:0xA0208],current[:])
 m.put_u32(player[:],0x69,input.staff_present?m.FIXTURE_BASE+0xA0000:0)
 m.put_u32(a,0xA0000,u32(input.staff_id));m.put_u16(a,0xA003E,u16(input.staff_date.day));m.put_u16(a,0xA0040,input.staff_date.year)
 value,result:=m.loop_shot_actor_value(s,engine_table[:],p,player,input.code)
 if !result.ok||s.model.random!=state(b[64:]){fail(k,"actor engine RNG/domain")}
 scan:=input.code==0x21A0&&u32le(b[84:])>0&&i32(g.choice_i16(input.player,0x35))>i32(u32le(b[2034:]))+7000
 if scan {
  if result.boundary!=0x00717860{fail(k,"actor engine missing scan registry")}
  actor_engine_scans+=1
 }else if u32le(b[88:])>0 {
  if result.boundary!=0x007179E4{fail(k,"actor engine missing query registry")}
  actor_engine_queries+=1
 }else if result.boundary!=0||u32(value)!=u32le(b[76:]){fail(k,"actor engine return")}
 actor_engine_calls+=1
}

engine_table:[51000]i32
