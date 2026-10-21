package geometry
import n "../numeric"
import r "../random"
import rec "../records"
import "core:mem"

Action_Event_Input :: struct {
 player:[446]u8,
 source_token,other_token:u32,
 other31:i16,
 info2d:i8,
 counter:i16,
 match_flag:u8,
 code,severity:u32, // Original stack arguments consume their low signed byte.
 precision:n.Precision,
 random:r.State,
}
Action_Event_Result :: struct {
 player:[446]u8,
 other31:i16,
 counter:i16,
 match_flag:u8,
 random:r.State,
 draws:r.Draw_Trace,
 entered:bool,
 setter_calls:u32,
 registration_called:bool,
 registry_steps:u32,
}
action_event_fixed :: proc(raw:u32)->(i128,bool){
 a:=raw&0x7fffffff;if a==0 {return 0,true}
 if a<0x37800000||a>0x47000000 {return 0,false}
 v:=i128(a&0x7fffff|0x800000)<<uint(int(a>>23)-102)
 if raw>>31!=0 {v= -v};return v,true
}

// Negative-code entry preserves the original standalone API/domain.
action_event :: proc(input:Action_Event_Input,table:[]i32)->(Action_Event_Result,bool){
 return action_event_registered(input,table,nil,0)
}

// Positive-code extension executes real owned-list registration between the
// admission draws and numeric writes. record_id is raw metadata behind +69.
// Positive reached calls require finite +4D/+D5 and valid +69/+6D references
// before mutating the owned graph; failed allocation is not transactional.
action_event_registered :: proc(input_value:Action_Event_Input,table:[]i32,registry:^^rec.Event_Registry,record_id:i32,allocator:=context.allocator)->(out:Action_Event_Result,ok:bool){
 input:=input_value
 if !r.valid(input.random,table,input.precision) {return {},false}
 out.player=input.player;out.other31=input.other31;out.counter=input.counter
 out.match_flag=input.match_flag;out.random=input.random
 if input.counter>3 {
  first,valid:=r.bounded_traced(&out.random,table,i32(input.counter),input.precision,&out.draws,0x6d099d);if !valid {return {},false}
  if first!=0 {
   second,valid2:=r.bounded_traced(&out.random,table,500,input.precision,&out.draws,0x6d09ae);if !valid2 {return {},false}
   if second!=0 {return out,true}
  }
 }
 if input.counter>6 {return out,true}
 if input.source_token==0 {return {},false}
 severity_byte:=i8(u8(input.severity))
 if i8(u8(input.code))>=0 {
  if registry==nil || choice_u32(input.player,0x69)==0 || choice_u32(input.player,0x6d)==0 {return {},false}
  _,ok4:=action_event_fixed(choice_u32(input.player,0x4d));_,ok5:=action_event_fixed(choice_u32(input.player,0xd5));if !ok4||!ok5 {return {},false}
  code_byte:=i8(u8(input.code))
  registration,err:=rec.register_event(registry,record_id,&code_byte,&severity_byte,allocator);if err!=nil {return {},false}
  out.registration_called=true;out.registry_steps=registration.iterator_calls
 }
 out.entered=true
 event_put32(out.player[:],0x55,input.other_token)
 if input.other_token!=0 {
  if input.other_token==input.source_token {
   old:=choice_i16(out.player,0x31);next:=i16(u16(old)-u16(10))
   event_put16(out.player[:],0x31,u16(next));out.other31=next
  }else{out.other31=i16(u16(input.other31)-u16(10))}
 }
 value,value_ok:=action_event_fixed(choice_u32(out.player,0x4d));if !value_ok {return {},false}
 scale::n.NEIGHBOR_SCALE
 severity:=i32(severity_byte);square:=severity*severity;reduction:i32
 if severity<=50 {
  first,valid:=r.bounded_traced(&out.random,table,square/2,input.precision,&out.draws,0x6d0a41);if !valid {return {},false}
  reduction=first
  value=n.round_dyadic(value-i128(first)*scale,input.precision)
  value=n.round_dyadic(value,.Bits_24)
  second,valid2:=r.bounded_traced(&out.random,table,first/2,input.precision,&out.draws,0x6d0a6c);if !valid2 {return {},false}
  event_put32(out.player[:],0x59,n.neighbor_f32_bits(i128(second)*scale))
  raw:=choice_u32(out.player,0xd5);d5,d5_ok:=action_event_fixed(raw);if !d5_ok {return {},false}
  next:=n.neighbor_f32_bits(n.round_dyadic(d5/2,input.precision))
  if raw==0x80000000 {next=raw};event_put32(out.player[:],0xd5,next)
 }else{
  out.player[0x1c]=1
  value=n.round_dyadic(value-i128(square)*scale,input.precision)
  value=n.round_dyadic(value,.Bits_24)
 }
 if value<5000*scale {
  out.match_flag=1;out.player[0x1d]=1;out.player[0x1c]=1
 }else{
  if choice_u32(out.player,0x6d)==0 {return {},false}
  threshold:=i128(i32(input.info2d)*25+7100)*scale
  out.setter_calls=1
  if value<threshold {
   out.player[0x2b]=5;out.match_flag=1;out.player[0x1d]=1
  }else{
   out.player[0x2b]=3
   if reduction>=500 && out.player[0x1c]!=0 {out.match_flag=1;out.player[0x1d]=1}
  }
 }
 value=clamp(value,scale,10000*scale)
 event_put32(out.player[:],0x4d,n.neighbor_f32_bits(value))
 if out.match_flag!=0 {out.counter=i16(u16(out.counter)+u16(1))}
 return out,true
}

event_put16 :: proc(b:[]u8,at:int,v:u16){b[at]=u8(v);b[at+1]=u8(v>>8)}
event_put32 :: proc(b:[]u8,at:int,v:u32){event_put16(b,at,u16(v));event_put16(b,at+2,u16(v>>16))}
