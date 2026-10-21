package geometry
import r "../random"

Decision_Choice_Input :: struct {choice:Choice_Caller_Input,frame:[768]u8,pressure_count:i8,mode4:bool,roster_base:u32}
Decision_Choice_Result :: struct {frame:[768]u8,choice_called,corridor_called:bool,corridor:u8,choice:Choice_Caller_Result,random:r.State,player_29:u16,opponent_tactic:u32,next_tactic_branch:bool}
// Actual dispatcher continuation 007111F9..00711370, plus the mode-4
// entry 00711339. Stops before the next tactic-dependent branch.
decision_choice_followup :: proc(input:Decision_Choice_Input,table:[]i32)->(out:Decision_Choice_Result,ok:bool) {
 config:=input.choice;if config.subject>=40 {return {},false}
 state:=choice_role_state(&config);subject:=state.players[config.subject];data:=config.players[config.subject].data
 if subject.side<0 || subject.side>1 || subject.x<0 || subject.x>8 || subject.y<0 || subject.y>11 {return {},false}
 out.frame=input.frame;out.random=config.random;out.player_29=u16(choice_i16(data,0x29));out.corridor=input.frame[0x27]
 if input.mode4 {out.player_29=350}else{
  if !position_half(u8(subject.side),subject.y) {
   cells:[2][108]Corridor_Cell
   for side in 0..<2 {for cell,i in config.cells[side] {
    cells[side][i].count=cell.count
    for j in 0..<max(0,min(11,int(cell.count))) {id:=cell.ids[j];if id>=40 {return {},false};p:=state.players[id];cells[side][i].players[j]={p.slot,i8(p.busy)}}
   }}
   count,valid:=corridor_count({cells=cells,match_side=config.match_side,x=subject.x,y=subject.y,target_x=4,target_y=subject.side==0?i8(11):i8(0)});if !valid {return {},false}
   out.corridor_called=true;out.corridor=count;out.frame[0x27]=count
  }
  // Both original call sites use the same five output addresses and selector -1.
  config.source_x=subject.x;config.source_y=subject.y;config.selector= -1
  config.initial_outputs={out.frame[0x8c],out.frame[0x54],out.frame[0x94],out.frame[0x98]}
  selected,valid:=choice_caller(config,table);if !valid {return {},false}
  out.choice_called=true;out.choice=selected;out.random=selected.random
  d_put32(&out.frame,0x28,transmute(u32)selected.best.score)
  out.frame[0x8c]=selected.best.outputs[0];out.frame[0x54]=selected.best.outputs[1];out.frame[0x94]=selected.best.outputs[2];out.frame[0x98]=selected.best.outputs[3]
  pointer:u32;if selected.best.candidate_token!=0 {pointer=input.roster_base+(selected.best.candidate_token-1)*446}
  d_put32(&out.frame,0x58,pointer)
  attack:=position_box_target(u8(subject.side==0),subject.x,subject.y)
  constant:i32=4;if attack {constant=2}
  factor:=i32(input.pressure_count)+i32(i8(out.corridor))+constant
  product:=transmute(i32)(transmute(u32)factor*transmute(u32)selected.best.score)
  d_put32(&out.frame,0x30,transmute(u32)(product/5))
 }
 out.player_29+=70
 out.opponent_tactic=config.match_tactics[1-int(subject.side)]
 out.next_tactic_branch=out.opponent_tactic&0x400!=0
 return out,true
}
Decision_Choice_Step_Input :: struct {decision:Decision_Input,choice:Choice_Caller_Input,roster_base:u32}
Decision_Choice_Step_Result :: struct {decision:Decision_Result,followup:Decision_Choice_Result}
// Compose the existing pressure/context step with the real choice continuation.
decision_choice_step :: proc(input:Decision_Choice_Step_Input,table:[]i32)->(out:Decision_Choice_Step_Result,ok:bool) {
 config:=input.choice;if config.subject>=40 {return {},false}
 decision:=input.decision;subject:=config.players[config.subject].data
 if subject[0x27]>1 || subject[0x102]>8 || subject[0x103]>11 {return {},false}
 decision.pressure.subject_index=config.subject;decision.pressure.tactics=config.tactics;decision.pressure.precision=config.precision
 decision.pressure.list_present=true;decision.pressure.existing_count=d_get16(decision.frame,0x78)
 cell:=config.cells[1-int(subject[0x27])][int(subject[0x103])+int(subject[0x102])*12]
 decision.pressure.count=cell.count;decision.pressure.candidates=cell.ids
 decision.random=config.random;decision.match_flag=u8(config.state);decision.score.side=subject[0x27];decision.score.mode=0
 for &player,i in decision.pressure.players {
  player=config.players[i].data
  match_pointer:=choice_u32(player,0x19e);player[0x19e]=u8(match_pointer!=0);player[0x19f]=0;player[0x1a0]=0;player[0x1a1]=0
  for j in 0..<4 {
   at:=0x1ae+j*4;pointer:=choice_u32(player,at);token:u32
   if pointer!=0 {if pointer<input.roster_base || (pointer-input.roster_base)%446!=0 || (pointer-input.roster_base)/446>=40 {if j>=max(0,int(i8(player[0x101]))) {continue};return {},false};token=(pointer-input.roster_base)/446+1}
   player[at]=u8(token);player[at+1]=u8(token>>8);player[at+2]=u8(token>>16);player[at+3]=u8(token>>24)
  }
 }
 previous,valid:=decision_step(decision,table);if !valid {return {},false}
 config.random=previous.random;config.players[config.subject].data[0x29]=u8(previous.player_29);config.players[config.subject].data[0x2a]=u8(previous.player_29>>8)
 followup,followup_ok:=decision_choice_followup({choice=config,frame=previous.frame,pressure_count=i8(previous.bl),mode4=previous.exit_id==1,roster_base=input.roster_base},table);if !followup_ok {return {},false}
 return {previous,followup},true
}

Decision_Choice_Tactic_Result :: struct {step:Decision_Choice_Step_Result,gate:Decision_Tactic_Gate_Result}
// Continuous dispatcher 007110BB..00711442. The tactic gate consumes the
// preceding frame, BL and RNG state, including on the mode-4 path.
decision_choice_tactic_step :: proc(input:Decision_Choice_Step_Input,table:[]i32)->(out:Decision_Choice_Tactic_Result,ok:bool) {
 previous,valid:=decision_choice_step(input,table);if !valid {return {},false}
 subject:=input.choice.players[input.choice.subject].data
 gate,gate_ok:=decision_tactic_gate({opponent_tactic=previous.followup.opponent_tactic,side=subject[0x27],x=i8(subject[0x102]),y=i8(subject[0x103]),attribute=i8(subject[0x106]),bl=previous.decision.bl,frame=previous.followup.frame,random=previous.followup.random,precision=input.choice.precision},table)
 if !gate_ok {return {},false};return {previous,gate},true
}
