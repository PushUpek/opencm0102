package main
import "core:mem"
import "core:fmt"
import g "../../src/sim/geometry"
import m "../../src/sim/match"
import r "../../src/sim/random"
import rec "../../src/sim/records"
import h "../event_registry_check"

Engine_Draw :: struct {before:r.State,bound:i32,precision:r.Precision}
engine_draws:[16]Engine_Draw
engine_draw_count:int
engine_state:^m.Match_State
engine_events:int
observe_engine_event :: proc "contextless" (before:r.State,bound:i32,precision:r.Precision){
 if engine_draw_count<len(engine_draws){engine_draws[engine_draw_count]={before,bound,precision}}
 engine_draw_count+=1
}

// Exercise the match adapter against native whole-loop outputs, rather than
// comparing it only with the same geometry function it calls.
check_engine_events :: proc(k:int,input:g.Action_Loop_Events_Input,b:[]u8,table:[]i32)->bool {
 if input.tokens[0]==0||input.tokens[1]!=0{return false}
 if g.choice_u32(input.players[0],0x4D)<0x457A0000{return false}
 if engine_state==nil{engine_state=new(m.Match_State)}
 s:=engine_state;a:=s.fixture.arena[:]
 p:=int(input.tokens[0]-m.FIXTURE_BASE)
 if p<0||p+m.STRIDE>len(a){fail(k,"engine source pointer")}
 player:=input.players[0];copy(a[p:p+m.STRIDE],player[:])
 staff:=int(m.read_u32(a,p+0x69)-m.FIXTURE_BASE)
 aux:=int(m.read_u32(a,p+0x6D)-m.FIXTURE_BASE)
 if staff<0||staff+4>len(a)||aux<0||aux+0x2E>len(a){fail(k,"engine metadata pointers")}
 m.put_u32(a,staff,u32(input.record_ids[0]));a[aux+0x2D]=u8(input.info2d[0])
 m.put_u32(a,0xF582,input.designated);a[0x8EA9]=input.match_mode
 m.put_u16(a,0xF639,u16(input.counter));a[0x8EB5]=input.match_flag
 s.model.random=input.random;s.model.precision=input.precision
 s.loop_first_risk.factor_bits=input.factors;s.loop_first_risk.injury_kind=input.kind;s.loop_first_risk.severity=input.severity
 t:=h.Tracking{backing=context.allocator};allocator:=mem.Allocator{procedure=h.track,data=&t}
 owner,nodes:=h.seed(&t,allocator,b[3176:3434]);t.phase=true
 s.loop_event_registry=&owner
 old_allocator:=context.allocator;context.allocator=allocator
 defer {context.allocator=old_allocator;s.loop_event_registry=nil;r.bounded_entry_observer=nil}
 engine_draw_count=0;r.bounded_entry_observer=observe_engine_event
 result:=m.loop_post_risk_events(s,table,p,input.commands[0])
 r.bounded_entry_observer=nil
 if !result.ok||result.boundary!=0{fmt.eprintln(result);fail(k,"engine event-loop return")}
 if s.model.random!=state(b[100:])||m.read_u16(a,0xF639)!=u16(u32le(b[76:]))||a[0x8EB5]!=u8(u32le(b[84:])){fail(k,"engine state/counter/flag")}
 for byte,j in a[p:p+m.STRIDE]{if byte!=b[1004+j]{fmt.eprintln("engine player",j,byte,b[1004+j]);fail(k,"engine player writes")}}
 if engine_draw_count!=int(u32le(b[1928:])){fail(k,"engine draw count")}
 for j in 0..<engine_draw_count {
  actual:=engine_draws[j];expected:=b[2536+j*40:]
  if actual.before!=state(expected[16:])||actual.bound!=i32(u32le(expected[8:]))||actual.precision!=input.precision{fail(k,"engine ordered RNG")}
 }
 snap:=h.snapshot(&t,owner,&nodes)
 for byte,j in snap{if byte!=b[3434+j]{fail(k,"engine registry effects")}}
 if err:=rec.delete_event_registry(&owner,allocator);err!=nil||t.free_count!=t.n{fail(k,"engine registry cleanup")}
 engine_events+=int(u32le(b[1896:]))
 return true
}
