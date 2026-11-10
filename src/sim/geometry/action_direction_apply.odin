package geometry
import r "../random"
import n "../numeric"

Action_Direction_Apply_Input :: struct {
 players:[2][446]u8,tokens:[2]u32,flag,kind,special,extra:u8,score:i8,
 match_present:bool,match_mode:u8,clock:i16,counters:[2]u8,random:r.State,precision:r.Precision,
}
Action_Direction_Apply_Result :: struct {players:[2][446]u8,flag:u8,float_bits:u32,counters:[2]u8,random:r.State,draws:r.Draw_Trace}
// Compare both pure effects without emitting speculative observer entries.
// The caller still executes the common effect once on its actual stream.
action_direction_apply_agrees :: proc(input:Action_Direction_Apply_Input,alternative:i8,table:[]i32)->(same:bool,ok:bool){
 observer:=r.bounded_entry_observer;r.bounded_entry_observer=nil
 defer {r.bounded_entry_observer=observer}
 left,ok0:=action_direction_apply(input,table)
 other:=input;other.score=alternative
 right,ok1:=action_direction_apply(other,table)
 return left==right,ok0&&ok1
}
@(private)
direction_apply_alias :: proc(o:^Action_Direction_Apply_Result,i:^Action_Direction_Apply_Input){if i.tokens[0]==i.tokens[1]{o.players[1]=o.players[0]}}
@(private)
direction_apply_penalty :: proc(clock:i16,p:r.Precision)->(i32,bool){
 minute:=i32(clock)/11;value:=n.sb_int(1)
 if minute>45{ok:bool;value,ok=n.sb_div(n.sb_int(45),n.sb_int(minute),p);if !ok{return 0,false}}
 return n.sb_ftol(n.sb_mul(value,n.sb_int(-225),p)),true
}
// Complete006CFCD0 ->006EA4E0. Nonaliasing flag/float output pointers.
action_direction_apply :: proc(input:Action_Direction_Apply_Input,table:[]i32)->(o:Action_Direction_Apply_Result,ok:bool){
 i:=input;if !r.valid(i.random,table,i.precision)||i.tokens[0]==0||i.tokens[0]==i.tokens[1]&&i.players[0]!=i.players[1]{return {},false}
 o.players=i.players;o.flag=i.flag;o.float_bits=0x3fc00000;o.counters=i.counters;o.random=i.random
 if i8(o.players[0][0x19])<0{o.float_bits=0x41200000;return o,true}
 if i.flag!=7&&i.flag!=1{return o,true}
 if !i.match_present{return {},false};if i.flag==1&&i.match_mode!=0{return o,true}
 side:=o.players[0][0x27];if side>1||i.tokens[1]==0{return {},false};o.counters[side]+=1
 if i.flag==7{o.float_bits=0x3fa00000}else{
  card:=false
  if i.special!=0 {
   d,valid:=r.bounded_traced(&o.random,table,3000,i.precision,&o.draws,0x6ea582);if !valid{return {},false}
   if i16(d)>375{event_put16(o.players[0][:],0x35,u16(choice_i16(o.players[0],0x35))-750);o.flag=5;o.float_bits=0x40a00000;if o.players[0][0x24]!=0{o.players[0][0x26]=9}else{o.players[0][0x25]=9}}else{card=i16(d)>50||position_box_target(side,i8(o.players[0][0x102]),i8(o.players[0][0x103]))}
  }else{
   d,valid:=r.bounded_traced(&o.random,table,15,i.precision,&o.draws,0x6ea659);if !valid{return {},false}
   if i32(i.score)>d+7{event_put16(o.players[0][:],0x35,u16(choice_i16(o.players[0],0x35))-1000);o.flag=4;o.float_bits=0x40a00000;if o.players[0][0x24]!=0{o.players[0][0x26]=i.kind}else{o.players[0][0x25]=i.kind};if i.extra!=0{o.players[0][0x16]=1}}else{
    second,valid:=r.bounded_traced(&o.random,table,6,i.precision,&o.draws,0x6ea6ac);if !valid{return {},false};card=i32(i.score)>second
    if !card{event_put16(o.players[0][:],0x35,u16(choice_i16(o.players[0],0x35))-25)}
   }
  }
  if card{penalty,valid:=direction_apply_penalty(i.clock,i.precision);if !valid{return {},false};event_put16(o.players[0][:],0x35,u16(choice_i16(o.players[0],0x35))+u16(penalty));if o.players[0][0x24]!=0{o.players[0][0x24]+=1;o.players[0][0x26]=i.kind;o.flag=3;o.float_bits=0x40600000}else{o.players[0][0x24]=1;o.players[0][0x25]=i.kind;o.flag=2;o.float_bits=0x40000000}}
 }
 o.players[0][0x14]+=1;direction_apply_alias(&o,&i);o.players[1][0x15]+=1;if i.tokens[0]==i.tokens[1]{o.players[0]=o.players[1]}
 return o,true
}
Action_Begin_Phase_Input :: struct {phase:[16]u8,arguments:[9]u32}
// Complete006BB9A0; a non-null existing first token preserves all16 bytes.
action_begin_phase :: proc(input:Action_Begin_Phase_Input)->[16]u8{
 o:=input.phase;if choice_u32_from_slice(o[:],7)!=0{return o}
 a:=input.arguments;event_put16(o[:],5,u16(a[0]));event_put32(o[:],7,a[1]);event_put32(o[:],11,a[2]);o[15]=u8(a[3]);o[0]=u8(a[4]);o[1]=u8(a[5]);o[2]=u8(a[6]);o[3]=u8(a[7]);o[4]=u8(a[8]);return o
}
