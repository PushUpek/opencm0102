package geometry
import n "../numeric"

Pressure_Input :: struct {
 players:[40][446]u8, // Raw normalized roster; supplied ordered opposite-side cell.
 subject_index:u8,candidates:[11]u8,existing_count:u16,
 tactics:[2][11]u16,roles:[2][128]u8,
 count:i8,list_present:bool,precision:n.Precision,
}
Pressure_Result :: struct {count:i8,sum:i16,list_count:u16,appended_count:u8,payloads:[2][446]u8}
p_u16 :: proc(p:[446]u8,at:int)->u16 {return u16(p[at])|u16(p[at+1])<<8}
p_u32 :: proc(p:[446]u8,at:int)->u32 {return u32(p[at])|u32(p[at+1])<<8|u32(p[at+2])<<16|u32(p[at+3])<<24}

// 006BCBD0, logical successful-allocation outputs. Heap pointer identity is not
// part of this API; every copied payload byte is. Input uses 0=null, 1=match,
// Used subject links 1..40=player index+1. Unread link-slot bytes are opaque
// payload (the original can store packed flags there) and are copied unchanged.
pressure :: proc(input:Pressure_Input)->(result:Pressure_Result,ok:bool) {
 if input.subject_index>=40 || input.count>11 || input.existing_count>32765 || (input.existing_count!=0 && !input.list_present) {return {},false}
 for id in input.candidates {if id>=40 {return {},false}}
 if input.precision!=.Bits_24 && input.precision!=.Bits_53 && input.precision!=.Bits_64 {return {},false}
 for p in input.players {
  if p[0x27]>1 || p_u32(p,0x19e)>1 {return {},false}
 }
 subject:=input.players[input.subject_index];link_count:=i8(subject[0x101]);if link_count>4 {return {},false}
 for k in 0..<int(max(i8(0),link_count)) {if p_u32(subject,0x1ae+k*4)>40 {return {},false}}
 first,second:=-1,-1;best,runner_up:i16=-1000,-1000
 result.list_count=input.existing_count
 for i in 0..<int(max(i8(0),input.count)) {
  candidate:=int(input.candidates[i]);p:=input.players[candidate];slot:=i8(p[0x19]);if slot<0 {continue}
  linked:=false
  for k in 0..<int(max(i8(0),link_count)) {if p_u32(subject,0x1ae+k*4)==u32(candidate+1) {linked=true;break}}
  rank:i16
  if linked {
   if p_u32(p,0x19e)==0 {return {},false}
   selected:=i8(p[0x108]);if input.roles[p[0x27]][slot]&2!=0 {selected=i8(p[0x10a])}
   value:=i32(selected)+i32(i8(p[0x10a]))-i32(i16(p_u16(subject,0x19c)))/20-i32(i8(subject[0x107]))
   contribution,valid:=n.truncated_pressure_ratio(value,1,input.precision);if !valid {return {},false}
   result.count=i8(u8(result.count)+2);result.sum=i16(i32(result.sum)+contribution);rank=i16(contribution*2)
  } else {
   busy:=i8(p[0x2b]);if busy<0 {continue}
   word:u16;if slot<11 && p_u32(p,0x19e)!=0 {word=input.tactics[p[0x27]][slot]}
   if word==1 || (p[0x10a]==0 && p_u16(p,0x198)&0x100==0) {continue}
   value:=i32(i8(p[0x10a]))-i32(i16(p_u16(subject,0x19c)))/20-i32(i8(subject[0x107]))
   contribution,valid:=n.truncated_pressure_ratio(value,u32(busy)+1,input.precision);if !valid {return {},false}
   result.count=i8(u8(result.count)+1);result.sum=i16(i32(result.sum)+contribution);rank=i16(contribution)
  }
  if input.list_present && rank>5 {
   if rank>best {if first>=0 {second=first;runner_up=best};first=candidate;best=rank} else if rank>runner_up {second=candidate;runner_up=rank}
  }
 }
 if input.list_present {for index in ([2]int{first,second}) {if index>=0 {result.payloads[result.appended_count]=input.players[index];result.appended_count+=1;result.list_count+=1}}}
 return result,true
}
