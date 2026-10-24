package records

Player_Record_Node :: struct {payload,next:u32}
Player_Record_Row :: struct {id,club:u32,kind:u8}
Player_Record_Gate_Input :: struct {
 source_id:u32,flags:u8,
 list_present,output_present:bool,
 head,cursor,output_token:u32,
 nodes:[8]Player_Record_Node,rows:[8]Player_Record_Row,
}
Player_Record_Gate_Result :: struct {
 found:bool,flags:u8,cursor,output_token,matched,lookup_calls,iterator_calls:u32,
}
// Full008C5450→004CCA30→0068D1B0. Tokens0=null,1..8 identify nodes/rows;
// club tokens1..4 identify four canonical club rows, preserving a supplied sentinel.
player_record_gate :: proc(input:Player_Record_Gate_Input)->(out:Player_Record_Gate_Result,ok:bool){
 out.flags=input.flags;out.cursor=input.cursor;out.output_token=input.output_token
 if input.flags&0x40==0 {return out,true}
 out.lookup_calls=1
 if input.list_present {
  out.cursor=input.head;visited:u32=0
  for _ in 0..<9 {
   out.iterator_calls+=1
   if out.cursor==0 {break}
   if out.cursor>8 {return out,false}
   bit:=u32(1)<<(out.cursor-1);if visited&bit!=0 {return out,false};visited|=bit
   node:=input.nodes[out.cursor-1];out.cursor=node.next
   if node.payload==0 {break}
   if node.payload>8 {return out,false}
   row:=input.rows[node.payload-1]
   if row.id==input.source_id && row.kind==2 {out.matched=node.payload;break}
  }
 }
 if out.matched==0 {out.flags &= 0xbf;return out,true}
 out.found=true
 if input.output_present {
  index:=input.rows[out.matched-1].club
  if index>3 {return out,false}
  out.output_token=index+1
 }
 return out,true
}
