package geometry
import n "../numeric"
import r "../random"

Action_Target_Cell_Context :: struct {
 players:[40][446]u8,source_index:u8,roster_base:u32,
 candidate_indices:[]i8,x,y,phase:i8,
 flags,team_flags:u32,match_byte:u8,
 world:Action_Target_Common_Context,keeper:Decision_Execution_Flags_Context,
 staff5c:[40]i8,relations:[40]i16,
 match_intensity:i8,match_angle:i16,carrier_token:u32,
 random:r.State,precision:r.Precision,
}
Action_Target_Cell_Result :: struct {
 winner:Action_Target_Winner,random:r.State,
 draws:[1024]r.Draw_Record,draw_count:int,
 visits,admitted,scored:u32,flag,output1,output2:u8,
 cover:Action_Target_Cover_Result,ahead:u8,common_cached:bool,
 players:[40][446]u8,effect_called:bool,
}
cell_append_draws :: proc(out:^Action_Target_Cell_Result,trace:r.Draw_Trace)->bool {
 if out.draw_count+int(trace.count)>len(out.draws){return false}
 for j in 0..<int(trace.count){out.draws[out.draw_count]=trace.records[j];out.draw_count+=1};return true
}
// Full kind16 candidate body and ordered reduction for ONE externally selected
// pitch cell. Cell traversal/initialization and non-kind16 contexts are excluded.
// NULL indices are diagnostic failures; negative slots/status>=2 skip the body.
action_target_select_cell :: proc(i:Action_Target_Cell_Context,table:[]i32)->(out:Action_Target_Cell_Result,ok:bool){
 out.players=i.players;out.random=i.random
 if i.source_index>=40||len(i.candidate_indices)>11||!r.valid(i.random,table,i.precision){return out,false}
 source:=i.players[i.source_index];source_side:=source[0x27]
 if source_side>1{return out,false}
 source_token:=i.roster_base+u32(i.source_index)*446
 source_role:u16;ss:=i8(source[0x19]);if ss>=0&&ss<=10{source_role=i.world.roles[source_side][ss]}
 for index in i.candidate_indices {
  out.visits+=1
  if index<0||index>=40{return out,false}
  candidate:=i.players[index];slot:=i8(candidate[0x19]);side:=candidate[0x27]
  if slot<0||i8(candidate[0x2b])>=2{continue};if side>1{return out,false}
  role:u16;if slot<=10{role=i.world.roles[side][slot]}
  admitted,valid:=action_target_admission({source=source,candidate=candidate,source_token=source_token,x=i.x,y=i.y,phase=i.phase,flags=i.flags,team_flags=i.team_flags,tactic=role,match_byte=i.match_byte,random=out.random,precision=i.precision},source_role,table)
  if !valid{return out,false}
  if !cell_append_draws(&out,admitted.factor.draws)||!cell_append_draws(&out,admitted.gate.draws){return out,false}
  out.random=admitted.gate.random
  if !admitted.gate.accepted{continue};out.admitted+=1
  variant_trace:r.Draw_Trace
  variant,variant_ok:=r.bounded_traced(&out.random,table,4,i.precision,&variant_trace,0x6c8dec)
  if !variant_ok||variant<0||variant>3||!cell_append_draws(&out,variant_trace){return out,false}
  if !out.common_cached {
   sx,sy:=i8(source[0x102]),i8(source[0x103]);if sx<0||sx>8||sy<0||sy>11{return out,false}
   angle_index:=203+(4-int(sx))*24+((source_side==0?11:0)-int(sy))
   out.cover,valid=action_target_cover({source=source,players=i.players,roles=i.world.roles,goal_angle=i.world.angles[angle_index],bucket_count=i.world.bucket_counts[int(sx)*12+int(sy)][int(source_side==0)],precision=i.precision})
   if !valid{return out,false}
   for j in int(source_side)*20..<int(source_side)*20+20 {p:=i.players[j];if i8(p[0x19])<0{continue};py:=i8(p[0x103]);if (source_side==1&&py<sy)||(source_side==0&&py>sy){out.ahead+=1}}
   out.common_cached=true
  }
  ky:=i.keeper.keeper_y;if i.keeper.keeper_present&&i.keeper.keeper_index>=0{if i.keeper.keeper_index>=40{return out,false};ky=i8(i.players[i.keeper.keeper_index][0x103])}
  flags,flags_ok:=action_target_flags({candidate=candidate,cover=out.cover.value,ahead=out.ahead,flag=out.flag,keeper_present=i.keeper.keeper_present,keeper_y=ky,role=role,random=out.random,precision=i.precision},table)
  if !flags_ok||!cell_append_draws(&out,flags.draws){return out,false};out.flag=flags.flag;out.random=flags.random
  score,score_ok:=action_target_score({candidate=candidate,source=source,source_present=true,source_matches=choice_u32(candidate,0x1a6)==source_token,flag=out.flag,command=44,relation=i.relations[index],random=out.random,precision=i.precision},table)
  if !score_ok||!cell_append_draws(&out,score.draws){return out,false};out.random=score.random;out.scored+=1
  cx,cy:=i8(candidate[0x102]),i8(candidate[0x103]);if cx<0||cx>8||cy<0||cy>11{return out,false}
  dx:=abs(int(cx)-4);dy:=abs(int(cy)-(side==1?11:0));distances:=DISTANCE_BITS
  codes:=[4]u8{42,45,43,46}
  tail,tail_ok:=action_target_tail({classify={candidate=candidate,base_score=score.score,context_action=16,side=u8(source_side==0),first_command=codes[variant],second_command=0,fallback_command=33,bonus_command=score.command,flag=out.flag,match_state=u8(i.phase),staff5c=i.staff5c[index],role=role,distance_bits=admitted.factor.distance,random=out.random,precision=i.precision},final={match_state=i.phase,match_intensity=i.match_intensity,match_angle=i.match_angle,role=role,distance_bits=distances[dy*9+dx],carrier_present=i.carrier_token!=0,carrier_self=i.carrier_token==i.roster_base+u32(index)*446},current=out.winner,candidate_token=i.roster_base+u32(index)*446},table)
  if !tail_ok||!cell_append_draws(&out,tail.classify.draws)||!cell_append_draws(&out,tail.final.draws)||!cell_append_draws(&out,tail.draws){return out,false}
  out.random=tail.random;out.winner=tail.winner
  if tail.final_called {out.output1=tail.final.output1;out.output2=tail.final.output2}
 }
 if out.winner.player!=0 {
  winner:=int((out.winner.player-i.roster_base)/446);player:=&out.players[winner]
  raw,valid:=n.action_selection_effect(choice_u32(player^,0x4d),choice_u32(player^,0xd5),0xbf800000,i16(i8(out.winner.command)),n.Precision(i.precision));if !valid{return out,false}
  for j in 0..<4 {player[0x4d+j]=u8(raw>>uint(j*8))};out.effect_called=true
 }
 return out,true
}
