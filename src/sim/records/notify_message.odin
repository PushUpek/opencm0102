package records

Notify_Message_Input :: struct {
 first,kind,route,extra,source_id:u32,
 names:[3]u32,
 source_word10,source_word12:u16,
 current:[8]u8,
 global_flag:u8,
}
notify_event_categories :: [128]u8{0,0,0,0,0,1,1,1,1,1,1,1,1,1,1,1,2,2,2,2,2,2,3,3,3,3,3,3,4,4,4,4,4,4,4,5,5,5,5,6,6,6,6,6,6,6,7,7,7,7,8,8,8,8,8,8,8,8,9,9,9,10,10,10,11,11,11,11,11,11,11,11,11,11,11,11,3,12,12,12,12,12,0,4,50,92,48,101,0,116,117,108,32,117,101,99,121,32,0,77,106,114,107,101,0,99,108,102,0,101,0,102,0,97,99,100,0,101,115,111,101,111,107,101,114,0,0,105}
// Preparation only: forced low-byte route !=0 bypasses the recipient gate.
// The queue dispatcher and event-category-12 reactions are outside this API.
notify_message_prepare :: proc(input:Notify_Message_Input)->(message:[222]u8,ok:bool){
 if u8(input.route)==0 {return message,false}
 return notify_message_payload(input)
}

// Shared preparation after the caller has passed its route-specific gate.
notify_message_payload :: proc(input:Notify_Message_Input)->(message:[222]u8,ok:bool){
 categories:=notify_event_categories
 if u8(input.kind)>=128||categories[u8(input.kind)]==12 {return message,false}
 recovery_put32(message[:],2001)
 values:=[11]u32{u32(i32(i8(u8(input.first)))),u32(i32(i8(u8(input.kind)))),input.source_id,input.names[0],input.names[1],input.names[2],u32(i32(i16(input.source_word10))),u32(input.source_word12),u32(i32(i16(u16(input.extra)))),0xffff_ffff,0}
 for value,j in values {recovery_put32(message[5+j*4:],value)}
 for j in 0..<8 {message[205+j]=input.current[j]}
 message[213]=input.global_flag
 return message,true
}
