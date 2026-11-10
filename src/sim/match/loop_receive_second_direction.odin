package match
import g "../geometry"

// Actual second006CFC60 call at006F7AC7: original source first, selected
// player second; shared output addresses stay at caller28/14/18. Output0's
// incoming byte is not observed because the first no-event helper leaves it.
loop_receive_second_direction :: proc(s:^Match_State,table:[]i32,p:int) -> Loop_Off_Ball {

 a:=s.fixture.arena[:];target:=s.loop_receive_selected[0];q:=int(target-FIXTURE_BASE)
 if read_u32(a,0xFF324)<19||s.loop_checkpoint==0x006F7AAD{return {ok=true,subject=p,boundary=0x006F7AAD}}
 s.loop_receive_second_args={FIXTURE_BASE+u32(p),target,u32(u16(s.loop_arrival_values[3])),255,0x28,0x14,0x18,u32(s.loop_receive_direction_values[1]),u32(s.loop_receive_direction_values[2])}
 if s.loop_receive_skipped{
  s.loop_receive_skip_args={FIXTURE_BASE+u32(p),target,u32(u16(s.loop_arrival_values[3])),255,u32(s.loop_receive_direction_values[2])}
  if read_u32(a,0xFF324)<67{return {ok=true,subject=p,boundary=0x006F7AC7}}
 }
 if read_u32(a,0xFF324)<20||(s.loop_checkpoint==0x006F7AC7&&(read_u32(a,0xFF324)<66||s.loop_receive_skipped)){return {ok=true,subject=p,boundary=0x006F7AC7}}
 if q<PLAYERS||q+STRIDE>len(a){return {subject=p}}
 prefix:=g.Action_Direction_Prefix_Input{match_present=read_u32(a,0xF5B2)!=0,balance=i16(read_u16(a,0xF5BA)),x=i8(a[p+0x102]),y=i8(a[p+0x103]),command=i8(s.loop_arrival_values[3]),clock=i16(read_u16(a,0x8ED0)),ball_y=i8(a[0x8EA8]),random=s.model.random,precision=s.model.precision}
 copy(prefix.phase[:],a[0x475A:0x476A])
 if pending:=read_u32(a,0x4761);pending!=0{record,ok:=loop_record(a,pending,STRIDE);if !ok{return {subject=p}};prefix.phase_player_side=i8(record[0x27])}
 if carrier:=read_u32(a,0xF582);carrier!=0{record,ok:=loop_record(a,carrier,STRIDE);if !ok{return {subject=p}};prefix.carrier_present=true;prefix.carrier_side=i8(record[0x27])}
 if pointer:=read_u32(a,0xF5B6);pointer!=0{official,ok:=loop_record(a,pointer,0x29);if !ok{return {subject=p}};prefix.referee_present=true;prefix.referee24=i8(official[0x24]);prefix.referee28=i8(official[0x28])}
 staff,staff_ok:=loop_record(a,read_u32(a,q+0x69),0x5E);if !staff_ok{return {subject=p}}
 i:=g.Action_Direction_Complete_Input{prefix=prefix,tokens={FIXTURE_BASE+u32(p),target},outputs=s.loop_receive_direction_values,argument4= -1,staff5c=i8(staff[0x5C]),staff5d=i8(staff[0x5D]),match_penalty={i8(a[0x1AD]),i8(a[0x1AE])},team_counter={a[0xF5C9],a[0xF5FF]}}
 copy(i.players[0][:],a[p:p+STRIDE]);copy(i.players[1][:],a[q:q+STRIDE])
 if pointer:=read_u32(a,0xF5B6);pointer!=0{official,ok:=loop_record(a,pointer,0x29);if !ok{return {subject=p}};i.referee25=i8(official[0x25]);i.referee27=i8(official[0x27])}
 context_known:=read_u32(a,0xFF100)==0x31524944
 if context_known {
 i.club_count=i32(read_u32(a,0xFF108));context_token:=read_u32(a,0xFF104);i.human_context=context_token!=0
 if context_token!=0{record,ok:=loop_record(a,context_token,8);if !ok{return {subject=p}};i.context_club=read_u32(record,4)}
 if fixture:=read_u32(a,0x4792);fixture!=0{record,ok:=loop_record(a,fixture,0x18);if !ok{return {subject=p}};i.club_token=read_u32(record,0x14);i.fixture_club=i.club_token!=0
  if i.club_token!=0{club,ok:=loop_record(a,i.club_token,4);if !ok{return {subject=p}};i.club_id=i32(read_u32(club,0))}}
 }
 for side in 0..<2{if token:=read_u32(a,0x8EBC+side*4);token!=0{record,ok:=loop_record(a,token,22);if !ok{return {subject=p}};for j in 0..<11{i.tactics[side][j]=read_u16(record,j*2)}}}
 result,ok:=g.action_direction_complete(i,table,before_context=s.loop_checkpoint==0x006E9B8A,context_unknown=!context_known);if !ok{return {subject=p}}
 copy(a[p:p+STRIDE],result.players[0][:]);copy(a[q:q+STRIDE],result.players[1][:])
 copy(a[0x475A:0x476A],result.prefix.phase[:]);put_u16(a,0xF5BA,u16(result.prefix.balance));s.model.random=result.random
 s.loop_receive_direction_values=result.outputs;s.loop_receive_direction_result=result.value
 s.loop_receive_direction_factor=result.factor_bits;s.loop_receive_direction_adjustment=result.adjustment
 if s.loop_receive_skipped{
  s.loop_receive_skip_values={u32(result.value),u32(result.outputs[1]),u32(result.outputs[2]),u32(result.outputs[0])}
  if read_u32(a,0xFF324)<68{return {ok=true,subject=p,boundary=0x006F7ACC}}
 }
 if result.prefix.boundary!=0{return {ok=true,subject=p,boundary=result.prefix.boundary}}
 if read_u32(a,0xFF324)<21||(s.loop_checkpoint==0x006F7ACC&&(read_u32(a,0xFF324)<66||s.loop_receive_skipped)){return {ok=true,subject=p,boundary=0x006F7ACC}}
 s.loop_arrival_args[1]=u32(result.value)
 if a[0x8EBB]!=0&&g.position_box_target(a[p+0x27],i8(a[p+0x102]),i8(a[p+0x103])){return {ok=true,subject=p,boundary=0x006F83BA}}
 if result.value!=0{return loop_receive_second_apply(s,table,p)}
 return loop_receive_after_direction(s,table,p)
}
