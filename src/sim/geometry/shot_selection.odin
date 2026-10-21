package geometry
import r "../random"

Shot_Selection_Input :: struct {players:[40][446]u8,tactics:[2][11]u16,cached:[2]u32,subject:u8,action:u8,message:u16,match_state:i8,target_angle:i16,random:r.State,precision:r.Precision}
Shot_Selection_Result :: struct {keeper:Keeper_Lookup_Result,action:u8,message:u16,early:bool,score:i16,adjustment:i8,distance_bits:u32,random:r.State,draws:[64]r.Draw_Record,draw_count:int}
shot_draw :: proc(out:^Shot_Selection_Result,input:^Shot_Selection_Input,table:[]i32,bound:i32,site:u32)->(value:i32,ok:bool) {
 trace:r.Draw_Trace;draw,valid:=r.bounded_traced(&out.random,table,bound,input.precision,&trace,site)
 if !valid || out.draw_count+int(trace.count)>len(out.draws) {return 0,false}
 for j in 0..<int(trace.count) {out.draws[out.draw_count]=trace.records[j];out.draw_count+=1}
 return draw,true
}
shot_keeper_role :: proc(keeper:[446]u8,tactics:[2][11]u16)->bool {
 slot:=i8(keeper[0x19]);side:=i8(keeper[0x27]);return choice_u32(keeper,0x19e)!=0 && slot>=0 && slot<11 && side>=0 && side<2 && tactics[side][slot]==1
}
// Actual shot action selection 00700BD0..00701311, including early returns.
// This is a prefix of the full shot helper; scoring after 00701311 is separate.
shot_selection :: proc(config:Shot_Selection_Input,table:[]i32)->(out:Shot_Selection_Result,ok:bool) {
 input:=config;if input.subject>=40 || !r.valid(input.random,table,input.precision) {return {},false}
 source:=input.players[input.subject];side:=source[0x27];x:=i8(source[0x102]);y:=i8(source[0x103]);trait:=i8(source[0x10b]);if side>1 {return {},false}
 keeper,valid:=keeper_lookup({players=input.players,tactics=input.tactics,cached=input.cached,side=i8(side==0)});if !valid || keeper.selected==0 {return {},false}
 source=keeper.players[input.subject];k:=keeper.players[keeper.selected-1];role:=shot_keeper_role(k,input.tactics)
 out.keeper=keeper;out.random=input.random;out.action=input.action;out.message=input.message
 out.adjustment=i8((-5-i32(trait))*2)
 if k[0x103]!=0 && k[0x103]!=11 && role {out.adjustment=i8((i32(trait)+5)*2)}
 distance,distance_ok:=pitch_distance(x,y,i8(k[0x102]),i8(k[0x103]));if !distance_ok {return {},false}
 if distance<1 && role {out.adjustment-=trait}
 bits,goal_ok:=goal_distance_bits(side,x,y);if !goal_ok {return {},false};out.distance_bits=bits;goal:=transmute(f32)bits
 if out.action==0x33 {
  out.message=0x1f7f;draw,draw_ok:=shot_draw(&out,&input,table,i32(choice_i16(source,0x180))*5,0x700d30);if !draw_ok {return {},false}
  out.early=true;out.score=i16(draw+150);return out,true
 }
 if out.action==0x35 {return out,true}
 if choice_i16(source,0x198)==0x3b {out.action=0x39;return out,true}
 facing,facing_ok:=goal_facing(side,x,y,choice_i16(source,0x19a),input.target_angle);if !facing_ok {return {},false}
 if facing && input.match_state<3 {
  draw,draw_ok:=shot_draw(&out,&input,table,3,0x700dcb);if !draw_ok {return {},false}
  behind:=(side==0 && i8(k[0x103])<y) || (side==1 && y<i8(k[0x103]))
  if i32(trait)>i32(draw) || behind {
   chip:=true
   if i8(k[0x2b])<2 || !position_box_target(u8(side==0),x,y) {
    if role {
     keeper_goal,keeper_goal_ok:=goal_distance_bits(u8(k[0x27]==0),i8(k[0x102]),i8(k[0x103]));if !keeper_goal_ok {return {},false}
     if transmute(f32)keeper_goal<2 || distance<1 {
      left,left_ok:=shot_draw(&out,&input,table,i32(choice_i16(source,0x29)),0x700f26);if !left_ok {return {},false}
      right,right_ok:=shot_draw(&out,&input,table,2000,0x700f32);if !right_ok {return {},false}
      chip=i32(left)>i32(right) && goal<1.5
     }
    }
   }
   if chip {out.action=0x3a;return out,true}
  }
 }
 if out.action<=127 {return out,true}
 state:=input.match_state
 if state<0 || state>4 {
  out.action=0x16;out.message=0x1f81;out.score= -1000;out.early=true;return out,true
 }
 if !facing {
  if state==3 || state==4 {out.action=5;return out,true}
  out.action=0x16;out.message=0x1f81;out.score= -1000;out.early=true;return out,true
 }
 switch state {
 case 0:
  best,draw_ok:=shot_draw(&out,&input,table,i32(choice_i16(source,0x146)),0x700fd6);if !draw_ok {return {},false};out.action=0x16
  v,ok2:=shot_draw(&out,&input,table,i32(choice_i16(source,0x14e))+i32(out.adjustment)*20,0x700ff7);if !ok2 {return {},false};if i16(v)>i16(best) {out.action=0x1a;best=v}
  if goal>=1.5 {v,ok2=shot_draw(&out,&input,table,i32(choice_i16(source,0x152)),0x701023);if !ok2 {return {},false};if i16(v)>i16(best) {out.action=0x1c;best=v}}
  a,a_ok:=shot_draw(&out,&input,table,500,0x701042);if !a_ok {return {},false};b,b_ok:=shot_draw(&out,&input,table,150,0x701051);if !b_ok {return {},false}
  v,ok2=shot_draw(&out,&input,table,i32(choice_i16(source,0x154))-i32(a)+i32(b),0x701059);if !ok2 {return {},false};if i16(v)>i16(best) {out.action=0x1d;best=v}
  v,ok2=shot_draw(&out,&input,table,i32(choice_i16(source,0x148)),0x701074);if !ok2 {return {},false};if i16(v)>i16(best) {out.action=0x17}
 case 1:
  best,draw_ok:=shot_draw(&out,&input,table,i32(choice_i16(source,0x150))+i32(out.adjustment)*22,0x701128);if !draw_ok {return {},false};out.action=0x1b
  a,a_ok:=shot_draw(&out,&input,table,500,0x701145);if !a_ok {return {},false};b,b_ok:=shot_draw(&out,&input,table,150,0x701154);if !b_ok {return {},false}
  v,ok2:=shot_draw(&out,&input,table,i32(choice_i16(source,0x154))-i32(a)+i32(b),0x70115c);if !ok2 {return {},false};if i16(v)>i16(best) {out.action=0x1d;best=v}
  v,ok2=shot_draw(&out,&input,table,i32(choice_i16(source,0x146)),0x701176);if !ok2 {return {},false};if i16(v)>i16(best) {out.action=0x16;best=v}
  v,ok2=shot_draw(&out,&input,table,i32(choice_i16(source,0x14c)),0x701190);if !ok2 {return {},false};if i16(v)>i16(best) {out.action=0x19}
 case 2,3:
  best,draw_ok:=shot_draw(&out,&input,table,i32(choice_i16(source,0x150))+i32(out.adjustment)*22,0x7012d4);if !draw_ok {return {},false};out.action=0x1b
  v,ok2:=shot_draw(&out,&input,table,i32(choice_i16(source,0x14a)),0x7012e7);if !ok2 {return {},false};if i16(v)>i16(best) {out.action=0x18}
 case 4:out.action=3
 }
 return out,true
}
