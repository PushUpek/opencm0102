package match
import g "../geometry"
import r "../random"

Loop_Event_Result :: struct {ok,event:bool,values:[2]u8}

// Complete raw-state adapter for 006CFCA0 -> 006E9540, shared by real callers.
loop_event :: proc(s:^Match_State,table:[]i32,p:int,command:i16)->Loop_Event_Result {
 a:=s.fixture.arena[:];pc:=s.model.precision;out:Loop_Event_Result
 blocked,valid:=commentary_gate(a);if !valid{return {}}
 own_box:=g.position_box_target(a[p+0x27],i8(a[p+0x102]),i8(a[p+0x103]))
 if !blocked&&!(role_query(a,0,p)&1!=0&&own_box) {
  allow:=true;other:=read_u32(a,0xF5B6)
  if other!=0 {
   record,ok:=loop_record(a,other,0x29);if !ok{return {}}
   draw,good:=r.bounded(&s.model.random,table,i32(i8(record[0x28]))+15,pc);if !good{return {}}
   if draw==0{put_u16(a,0xF5BA,read_u16(a,0xF5BA)-250);allow=false}
  }
  if allow&&own_box{draw,ok:=r.bounded(&s.model.random,table,4,pc);if !ok{return {}};allow=draw==0}
  if allow {
   put_u16(a,0xF5BA,read_u16(a,0xF5BA)+175)
   draw,ok:=r.bounded(&s.model.random,table,command==0x25?i32(20):i32(155),pc);if !ok{return {}}
   selected:=command==0x25?draw!=0:(draw==0&&i8(a[0x8EA9])>=2)
   if selected {
    value,good:=r.bounded(&s.model.random,table,i32(a[p+0x14]),pc);if !good{return {}}
    out.event=true;out.values={4,u8(value)+1}
   }
  }
 }
 out.ok=true;return out
}

loop_receive_event :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 event:=loop_event(s,table,p,i16(i8(s.loop_arrival_values[6])));if !event.ok{return {subject=p}}
 s.loop_receive_event=event.event;if event.event{s.loop_receive_event_values=event.values}
 if loop_receive_checkpoint(s,0x006F724E){return {ok=true,subject=p,boundary=0x006F724E}}
 if s.loop_receive_event{return {ok=true,subject=p,boundary=0x006F7256}}
 put_u32(a,0xF582,FIXTURE_BASE+u32(p))
 return loop_receive_selector(s,table,p)
}
