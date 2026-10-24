package geometry
import r "../random"

Action_Direction_Prefix_Input :: struct {
 match_present:bool,
 // Match475A..4769, with pointer tokens resolved only to the read side bytes.
 phase:[16]u8,phase_player_side,carrier_side:i8,carrier_present:bool,ball_y:i8,
 referee_present:bool,referee24,referee28:i8,balance:i16,
 x,y:i8,command:i8,clock:i16,
 random:r.State,precision:r.Precision,
}
Action_Direction_Prefix_Result :: struct {
 phase:[16]u8,balance:i16,minute:i8,
 random:r.State,draws:r.Draw_Trace,
 // Zero means an actual AL=0 return. Nonzero is an unexecuted boundary.
 boundary:u32,phase_reset:bool,
}

// 006CFC60 -> 006E9820..006E996E. Later power/action/discipline logic is
// deliberately an explicit boundary; no captured return value is accepted.
action_direction_prefix :: proc(i:Action_Direction_Prefix_Input,table:[]i32)->(o:Action_Direction_Prefix_Result,ok:bool){
 if !r.valid(i.random,table,i.precision){return {},false}
 o.phase=i.phase;o.balance=i.balance;o.random=i.random
 if !i.match_present{return o,true}
 // Complete006BAB90. The non-null player token is phase[7..11].
 if i.phase[0]!=0&&choice_u32_from_slice(o.phase[:],7)!=0 {
  reset:=i.carrier_present&&i.carrier_side==i8(i.phase_player_side==0)&&((i.ball_y>i8(i.phase[2])&&i.phase_player_side==1)||(i.ball_y<i8(i.phase[2])&&i.phase_player_side==0))
  if !reset{return o,true}
  o.phase_reset=true;o.phase={0,255,255,255,255,255,255,0,0,0,0,0,0,0,0,0}
 }
 if i.referee_present {
  draw,valid:=r.bounded_traced(&o.random,table,i32(i.referee28)+15,i.precision,&o.draws,0x6e9880);if !valid{return {},false}
  if draw==0{o.balance=i16(u16(o.balance)-250);return o,true}
 }
 o.minute=i8(i.clock/11);o.balance=i16(u16(o.balance)+175)
 in_box:=position_box_target(0,i.x,i.y)||position_box_target(1,i.x,i.y)
 if i.referee_present&&(i.command==42||i.command==12||i.command==21)&&!in_box {
  draw,valid:=r.bounded_traced(&o.random,table,50-i32(i.referee24),i.precision,&o.draws,0x6e9909);if !valid{return {},false}
  if draw==0{o.balance=i16(u16(o.balance)+25);return o,true}
 }
 if in_box&&(i.command==42||i.command==12||i.command==46||i.command==21) {
  draw,valid:=r.bounded_traced(&o.random,table,3,i.precision,&o.draws,0x6e9956);if !valid{return {},false}
  if draw!=0{return o,true}
 }
 o.boundary=0x6e996e
 return o,true
}

@(private)
choice_u32_from_slice :: proc(p:[]u8,at:int)->u32{return u32(p[at])|u32(p[at+1])<<8|u32(p[at+2])<<16|u32(p[at+3])<<24}
