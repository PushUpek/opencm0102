package records

Injury_History :: struct {
 bytes:[208]u8,
 length:int,
 head,tail:i32,
}
// Successful 0058E340 with 48-byte data and 4-byte next links. Filesystem
// errors/diagnostics are outside this in-memory serialization operation.
injury_history_add :: proc(input_value:Injury_History,payload_value:[48]u8)->(out:Injury_History,ok:bool){
 input:=input_value;payload:=payload_value
 out=input
 if input.length<0||input.length>208||input.length%52!=0 {return out,false}
 valid:=proc(offset:i32,length:int)->bool{return offset>=0&&int(offset)%52==0&&int(offset)+52<=length}
 if input.head== -1&&input.tail== -1 {
  if input.length+52>208 {return out,false}
  offset:=input.length;out.head=i32(offset);out.tail=i32(offset)
  copy(out.bytes[offset:offset+48],payload[:]);recovery_put32(out.bytes[offset+48:],0xffff_ffff);out.length+=52
  return out,true
 }
 if input.tail== -1 {
  if !valid(input.head,input.length) {return out,false}
  copy(out.bytes[int(input.head):int(input.head)+48],payload[:]);out.tail=input.head
  return out,true
 }
 if !valid(input.tail,input.length) {return out,false}
 next:=i32(recovery_u32(input.bytes[int(input.tail)+48:]))
 if next<0 {
  if input.length+52>208 {return out,false}
  offset:=input.length;copy(out.bytes[offset:offset+48],payload[:]);recovery_put32(out.bytes[offset+48:],0xffff_ffff)
  recovery_put32(out.bytes[int(input.tail)+48:],u32(offset));out.tail=i32(offset);out.length+=52
 }else{
  if !valid(next,input.length) {return out,false}
  copy(out.bytes[int(next):int(next)+48],payload[:]);out.tail=next
 }
 return out,true
}
