package geometry

Action_Assign_Carrier_Input :: struct {match:[65536]u8,base:u32,subject:u8,tactics_override:^([2][11]u16)}
Action_Assign_Carrier_Result :: struct {match:[65536]u8,called:bool}
@(private)
carrier_index :: proc(token,base:u32)->(int,bool){if token<base+0x4796{return 0,false};d:=token-base-0x4796;return int(d/446),d%446==0&&d/446<40}
@(private)
carrier_role :: proc(m:[]u8,base:u32,index:int,override:^([2][11]u16)=nil)->(u16,bool){
 at:=0x4796+index*446;slot:=i8(m[at+0x19]);if slot<0||slot>10{return 0,true};side:=i8(m[at+0x27]);if side<0||side>1{return 0,false};if override!=nil{return override[side][slot],true}
 token:=choice_u32_from_slice(m,0x8ebc+int(side)*4);if token<base||u64(token)-u64(base)+22>65536{return 0,false};offset:=int(token-base)+int(slot)*2;return u16(m[offset])|u16(m[offset+1])<<8,true
}
// Complete006F0630 in one normalized match, with real pointer aliasing.
action_assign_carrier :: proc(input:Action_Assign_Carrier_Input)->(o:Action_Assign_Carrier_Result,ok:bool){
 i:=input;if i.subject>=40||u64(i.base)+65536>0xffffffff{return {},false};o.match=i.match;m:=o.match[:];subject:=0x4796+int(i.subject)*446;token:=choice_u32_from_slice(m,subject+0x19e)
 if token==0{return o,true};if token!=i.base{return {},false};o.called=true
 side:=m[subject+0x27];if side>1{return {},false}
 old_token:=choice_u32_from_slice(m,0xf582)
 if old_token!=0{old,valid:=carrier_index(old_token,i.base);if !valid{return {},false};at:=0x4796+old*446;if choice_u32_from_slice(m,at+0x19e)!=i.base{return {},false};event_put32(m,0x4786,0);m[0x8eae]=255;event_put32(m,0xf582,0);m[0x1a7]=0;event_put16(m[at:at+446],0x29,0);event_put16(m[at:at+446],0x19c,0)}
 m[0x1a4]=0;m[0x1a7]=0;m[0x1cd]=0;event_put32(m,0x4786,0)
 previous_token:=choice_u32_from_slice(m,0xf576)
 if previous_token!=0 {
  previous,valid:=carrier_index(previous_token,i.base);if !valid{return {},false};at:=0x4796+previous*446
  if m[at+0x27]==side {
   m[at+2]+=1;role,role_ok:=carrier_role(m,i.base,int(i.subject),i.tactics_override);if !role_ok{return {},false};amount:=u16(120);y:=i8(m[subject+0x103])
   if role==1{amount=108}else if position_half(side,y){amount=96}else if position_end(side,y){amount=150}
   event_put16(m[at:at+446],0x35,u16(commentary_word(m[at:at+446],0x35))+amount)
   event_put32(m,0x4782,choice_u32_from_slice(m,0x4782)+240);event_put32(m,0xf5aa,i.base+u32(subject));event_put32(m,0xf5a6,previous_token)
  }
 }
 event_put32(m,0xf576,0);event_put32(m,0xf57a,0);event_put32(m,0x477e,0)
 role,role_ok:=carrier_role(m,i.base,int(i.subject),i.tactics_override);if !role_ok{return {},false}
 x,y:=i8(m[subject+0x102]),i8(m[subject+0x103])
 if role==1&&position_box_target(side,x,y)&&m[0x1a5+int(side)]==0{event_put16(m[subject:subject+446],0x19a,side==0?0:180);m[0x8ea9]=255}
 if position_half(side,y){m[0x8eb1]=0}
 m[0x1a5+int(side)]=1;m[0x1a5+int(side==0)]=0;m[0x8ea7]=u8(x);m[0x8ea8]=u8(y);m[0x8eae]=side;event_put32(m,0xf582,i.base+u32(subject));event_put16(m,0x8ed8,u16(commentary_word(m[subject:subject+446],0x19a)));m[0x8eaa]=0
 if m[0x8eab]!=side{event_put32(m,0x4782,0)};m[0x8eab]=side;m[0x8d46+int(side)]+=1
 other:=int(side==0);if i8(m[0x8d46+other])>0{m[0x8d46+other]-=10}
 event_put16(m[subject:subject+446],0x29,0);event_put16(m[subject:subject+446],0x19c,0)
 return o,true
}
