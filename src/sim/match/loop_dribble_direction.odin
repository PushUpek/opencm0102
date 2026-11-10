package match
import g "../geometry"

// Raw context shared with the complete direction module; no helper outcome.
loop_dribble_direction_input :: proc(s:^Match_State,p:int)->(g.Action_Direction_Complete_Input,bool){
 return loop_pair_direction_input(s,p,s.loop_dribble_direction_args)
}

// Same raw direction context for callers with an opponent as the first actor.
loop_pair_direction_input :: proc(s:^Match_State,p:int,args:[5]u32,allow_missing_context:bool=false)->(g.Action_Direction_Complete_Input,bool){
 a:=s.fixture.arena[:];target:=args[0]
 q,qok:=loop_record(a,target,STRIDE);if !qok{return {},false}
 prefix:=g.Action_Direction_Prefix_Input{match_present=read_u32(a,0xF5B2)!=0,balance=i16(read_u16(a,0xF5BA)),x=i8(q[0x102]),y=i8(q[0x103]),command=i8(args[2]),clock=i16(read_u16(a,0x8ED0)),ball_y=i8(a[0x8EA8]),random=s.model.random,precision=s.model.precision}
 copy(prefix.phase[:],a[0x475A:0x476A])
 if pending:=read_u32(a,0x4761);pending!=0{record,ok:=loop_record(a,pending,STRIDE);if !ok{return {},false};prefix.phase_player_side=i8(record[0x27])}
 if carrier:=read_u32(a,0xF582);carrier!=0{record,ok:=loop_record(a,carrier,STRIDE);if !ok{return {},false};prefix.carrier_present=true;prefix.carrier_side=i8(record[0x27])}
 if pointer:=read_u32(a,0xF5B6);pointer!=0{official,ok:=loop_record(a,pointer,0x29);if !ok{return {},false};prefix.referee_present=true;prefix.referee24=i8(official[0x24]);prefix.referee28=i8(official[0x28])}
 staff,staff_ok:=loop_record(a,read_u32(a,p+0x69),0x5E);if !staff_ok{return {},false}
 i:=g.Action_Direction_Complete_Input{prefix=prefix,tokens={target,FIXTURE_BASE+u32(p)},outputs={0,0,u8(args[4])},argument4= -1,staff5c=i8(staff[0x5C]),staff5d=i8(staff[0x5D]),match_penalty={i8(a[0x1AD]),i8(a[0x1AE])},team_counter={a[0xF5C9],a[0xF5FF]}}
 copy(i.players[0][:],q);copy(i.players[1][:],a[p:p+STRIDE])
 if pointer:=read_u32(a,0xF5B6);pointer!=0{official,ok:=loop_record(a,pointer,0x29);if !ok{return {},false};i.referee25=i8(official[0x25]);i.referee27=i8(official[0x27])}
  for side in 0..<2{if token:=read_u32(a,0x8EBC+side*4);token!=0{record,ok:=loop_record(a,token,22);if !ok{return {},false};for j in 0..<11{i.tactics[side][j]=read_u16(record,j*2)}}}
 {
  if read_u32(a,0xFF100)!=0x31524944{return i,allow_missing_context}
  i.club_count=i32(read_u32(a,0xFF108));context_token:=read_u32(a,0xFF104);i.human_context=context_token!=0
  if context_token!=0{record,ok:=loop_record(a,context_token,8);if !ok{return {},false};i.context_club=read_u32(record,4)}
  if fixture:=read_u32(a,0x4792);fixture!=0{record,ok:=loop_record(a,fixture,0x18);if !ok{return {},false};i.club_token=read_u32(record,0x14);i.fixture_club=i.club_token!=0
   if i.club_token!=0{club,ok:=loop_record(a,i.club_token,4);if !ok{return {},false};i.club_id=i32(read_u32(club,0))}}

 }
 return i,true
}

// Actual0070EE2E call; untouched output28 is not observed for AL=0.
loop_dribble_direction_return :: proc(s:^Match_State,table:[]i32,p:int) -> Loop_Off_Ball {

 i,input_ok:=loop_dribble_direction_input(s,p);if !input_ok{return {subject=p}}
 a:=s.fixture.arena[:];q,qok:=loop_record(a,s.loop_dribble_direction_args[0],STRIDE);if !qok{return {subject=p}}
 result,ok:=g.action_direction_complete(i,table);if !ok{return {subject=p}}
 copy(q,result.players[0][:]);copy(a[p:p+STRIDE],result.players[1][:])
 copy(a[0x475A:0x476A],result.prefix.phase[:]);put_u16(a,0xF5BA,u16(result.prefix.balance));s.model.random=result.random
 s.loop_dribble_direction_values={u32(result.value),u32(result.outputs[1]),u32(result.outputs[2]),u32(result.outputs[0])}
 return {ok=true,subject=p,boundary=0x0070EE33}
}
