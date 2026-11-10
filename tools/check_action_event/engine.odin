package main
import "core:fmt"
import g "../../src/sim/geometry"
import m "../../src/sim/match"
import r "../../src/sim/random"

Low_Engine_Draw :: struct{before:r.State,bound:i32}
low_engine_draws:[4]Low_Engine_Draw
low_engine_draw_count:int
low_engine_state:^m.Match_State
low_engine_cases:int
observe_low_engine :: proc "contextless" (before:r.State,bound:i32,precision:r.Precision){
 if low_engine_draw_count<4{low_engine_draws[low_engine_draw_count]={before,bound}}
 low_engine_draw_count+=1
}
check_low_engine :: proc(k:int,input:g.Action_Event_Input,b:[]u8,table:[]i32){
 field:=g.choice_u32(input.player,0x4D)
 if input.source_token==0||input.other_token!=0||u8(input.severity)!=0||field>=0x457A0000{return}
 if low_engine_state==nil{low_engine_state=new(m.Match_State)}
 s:=low_engine_state;a:=s.fixture.arena[:];p:=int(input.source_token-m.FIXTURE_BASE)
 if p<0||p+m.STRIDE>len(a){fail(k,"low engine pointer")}
 for caller in 0..<2 {
  player:=input.player;copy(a[p:p+m.STRIDE],player[:])
  m.put_u16(a,0xF639,u16(input.counter));a[0x8EB5]=input.match_flag
  s.model.random=input.random;s.model.precision=input.precision
  low_engine_draw_count=0;r.bounded_entry_observer=observe_low_engine
  boundary:u32;valid:bool
  if caller==0 {boundary,valid=m.loop_single_action(s,table,p)}else{
   result:=m.loop_post_risk_events(s,table,p,0x6C);boundary=result.boundary;valid=result.ok
  }
  r.bounded_entry_observer=nil
  if !valid||boundary!=(caller==0?u32(0x006F0B11):u32(0)){fail(k,"low engine continuation")}
  if s.model.random!=state(b[64:])||m.read_u16(a,0xF639)!=u16(u32le(b[32:]))||a[0x8EB5]!=u8(u32le(b[40:])){fail(k,"low engine RNG/counter/flag")}
  for byte,j in a[p:p+m.STRIDE]{if byte!=b[534+j]{fmt.eprintln("low engine byte",j,byte,b[534+j]);fail(k,"low engine player")}}
  if low_engine_draw_count!=int(u32le(b[84:])){fail(k,"low engine draws")}
  for j in 0..<low_engine_draw_count{
   actual:=low_engine_draws[j];expected:=b[980+j*40:]
   if actual.before!=state(expected[16:])||actual.bound!=i32(u32le(expected[8:])){fail(k,"low engine ordered RNG")}
  }
  low_engine_cases+=1
 }
}
