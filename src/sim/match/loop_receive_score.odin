package match
import n "../numeric"
import r "../random"

// 006F71E8..006F7237: the ordered ranking draws and actual energy effect.
loop_receive_score :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];v:=s.loop_arrival_values;pc:=s.model.precision
 bounds:=[4]i32{i32(i16(v[7])),i32(i16(v[0])),i32(i16(v[3])),i32(i16(s.loop_arrival_args[0]))}
 draws:[4]i32
 for &draw,j in draws{ok:bool;draw,ok=r.bounded(&s.model.random,table,bounds[j],pc);if !ok{return {subject=p}}}
 s.loop_arrival_values[0]=transmute(u32)(draws[0]-draws[1]-draws[2]+draws[3])
 command:=i16(i8(v[6]));s.loop_arrival_values[3]=(v[3]&0xFFFF0000)|u32(u16(command))
 value,ok:=n.action_selection_effect(read_u32(a,p+0x4D),read_u32(a,p+0xD5),0xBF800000,command,pc);if !ok{return {subject=p}}
 put_u32(a,p+0x4D,value)
 if loop_receive_checkpoint(s,0x006F7237){return {ok=true,subject=p,boundary=0x006F7237}}
 return loop_receive_event(s,table,p)
}
