package geometry
import n "../numeric"
Action_Target_Cover_Input :: struct {source:[446]u8,players:[40][446]u8,roles:[2][11]u16,goal_angle:i16,bucket_count:i8,precision:n.Precision}
Action_Target_Cover_Result :: struct {value:u8,threshold:u32,threshold_called:bool,role_calls,distance_calls:u32}
// Full006CB780 in the finite pitch domain. Goal angle is the actual selected
// runtime table word. This helper consumes no PRNG and returns AL0/1/2.
action_target_cover :: proc(i:Action_Target_Cover_Input)->(out:Action_Target_Cover_Result,ok:bool){
 if i.precision!=.Bits_24&&i.precision!=.Bits_53&&i.precision!=.Bits_64 {return out,false}
 side:=i.source[0x27];x,y:=i8(i.source[0x102]),i8(i.source[0x103]);if side>1||x<0||x>8||y<0||y>11 {return out,false}
 if (side==1&&y>=6)||(side==0&&y<6)||i.bucket_count!=0 {return out,true}
 d,valid:=pitch_distance(x,y,4,side==0?i8(11):i8(0));if !valid {return out,false};distance,_:=n.sb_f32(transmute(u32)d)
 out.threshold,ok=n.action_risk_store(n.sb_add(distance,n.sb_f64(0x3fe0000000000000),i.precision));if !ok {return out,false}
 angle:=i16(u16(i.source[0x19a])|u16(i.source[0x19b])<<8)
 aligned:=(y==(side==0?i8(11):i8(0))&&x>=3&&x<=5)||angle_passes(angle,i.goal_angle,75)
 if !aligned {out.threshold,ok=n.action_risk_store(n.sb_add(n.action_target_reload(out.threshold),n.sb_int(1),i.precision));if !ok {return out,false}}
 out.threshold_called=true
 for pass in 0..<2 {
  selected:=pass==0?int(side==0):int(side)
  for j in selected*20..<selected*20+20 {
   player:=i.players[j]
   slot:=i8(player[0x19]);if slot<0 {continue};out.role_calls+=1;role:u16
   if choice_u32(player,0x19e)!=0&&slot<=10 {if player[0x27]>1 {return out,false};role=i.roles[player[0x27]][slot]};if role==1 {continue}
   pd,pdok:=pitch_distance(i8(player[0x102]),i8(player[0x103]),4,side==0?i8(11):i8(0));if !pdok {return out,false};out.distance_calls+=1
   raw,_:=n.sb_f32(transmute(u32)pd);comparison:=n.sb_compare(raw,n.action_target_reload(out.threshold))
   if pass==0&&comparison<=0 {return out,true};if pass==1&&comparison<0 {out.value=2;return out,true}
  }
 };out.value=1;return out,true
}
