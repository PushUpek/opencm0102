package match
import g "../geometry"

// Continue the first reception direction with the established unknown-context
// contract. A result depending on the human graph still stops explicitly.
loop_receive_direction_power :: proc(s:^Match_State,table:[]i32,p:int,prefix:g.Action_Direction_Prefix_Input,after_shot:bool=false)->Loop_Off_Ball {
 a:=s.fixture.arena[:];target:=s.loop_receive_selected[0]
 q,qok:=loop_record(a,target,STRIDE);if !qok{return {subject=p}}
 staff,staff_ok:=loop_record(a,read_u32(a,p+0x69),0x5E);if !staff_ok{return {subject=p}}
 before_context:=s.loop_checkpoint==0x006E9B8A
 context_known:=read_u32(a,0xFF100)==0x31524944
 i:=g.Action_Direction_Complete_Input{prefix=prefix,tokens={target,FIXTURE_BASE+u32(p)},outputs=s.loop_receive_direction_values,argument4= -1,staff5c=i8(staff[0x5C]),staff5d=i8(staff[0x5D]),match_penalty={i8(a[0x1AD]),i8(a[0x1AE])},team_counter={a[0xF5C9],a[0xF5FF]}}
 copy(i.players[0][:],q);copy(i.players[1][:],a[p:p+STRIDE])
 if pointer:=read_u32(a,0xF5B6);pointer!=0{official,ok:=loop_record(a,pointer,0x29);if !ok{return {subject=p}};i.referee25=i8(official[0x25]);i.referee27=i8(official[0x27])}
 if !before_context&&context_known {
  i.club_count=i32(read_u32(a,0xFF108));context_token:=read_u32(a,0xFF104);i.human_context=context_token!=0
  if context_token!=0{record,ok:=loop_record(a,context_token,8);if !ok{return {subject=p}};i.context_club=read_u32(record,4)}
  if fixture:=read_u32(a,0x4792);fixture!=0{record,ok:=loop_record(a,fixture,0x18);if !ok{return {subject=p}};i.club_token=read_u32(record,0x14);i.fixture_club=i.club_token!=0
   if i.club_token!=0{club,ok:=loop_record(a,i.club_token,4);if !ok{return {subject=p}};i.club_id=i32(read_u32(club,0))}}
 }
 if !before_context{for side in 0..<2{if token:=read_u32(a,0x8EBC+side*4);token!=0{record,ok:=loop_record(a,token,22);if !ok{return {subject=p}};for j in 0..<11{i.tactics[side][j]=read_u16(record,j*2)}}}}
 result,ok:=g.action_direction_complete(i,table,before_context=before_context,context_unknown=!context_known);if !ok{return {subject=p}}
 copy(q,result.players[0][:]);copy(a[p:p+STRIDE],result.players[1][:])
 copy(a[0x475A:0x476A],result.prefix.phase[:]);put_u16(a,0xF5BA,u16(result.prefix.balance));s.model.random=result.random
 s.loop_receive_direction_values=result.outputs;s.loop_receive_direction_result=result.value
 s.loop_receive_direction_factor=result.factor_bits;s.loop_receive_direction_adjustment=result.adjustment
 if result.prefix.boundary!=0{return {ok=true,subject=p,boundary=result.prefix.boundary}}
 if after_shot{return {ok=true,subject=p,boundary=0x007024F9}}
 if result.suffix_called&&s.loop_checkpoint==0x006F7974{return {ok=true,subject=p,boundary=0x006F7974}}
 return loop_receive_owner(s,table,p)
}
