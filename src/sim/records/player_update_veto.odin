package records

Player_Update_Veto_Input :: struct {
 source_id:u32,
 source57,source59,source5a,source5b,source5d,morale,player4e:u8,
 aux_present,club_cf_is_source,club_d3_is_source:bool,
 aux_word:u16,
 flags,player40:u32,
}
Player_Update_Veto_Result :: struct {veto,saw_score:bool,score,count,exit:u8}
// Complete00866F60 for canonical nonnegative source IDs.
player_update_veto :: proc(input:Player_Update_Veto_Input)->(out:Player_Update_Veto_Result,ok:bool){
 if input.source_id>0x7fff_ffff {return out,false}
 if input.club_cf_is_source || input.club_d3_is_source || input.flags==0 {return out,true}
 score:=u8(input.source_id%7)+input.source59+input.source5a+input.source5b
 if input.source5a==1 {score-=2}
 if input.source59==1 {score-=3} else if i8(input.source59)<6 {score-=1}
 if input.source5b==1 {score-=3} else if i8(input.source5b)<6 {score-=1}
 if input.source5d==1 {score-=2}
 if i8(input.morale)>75 {score+=10} else if i8(input.morale)>50 {score+=5} else if i8(input.morale)>0 {score+=2}
 if input.aux_present {
  if i16(input.aux_word)>7250 {score-=5} else if i16(input.aux_word)>5750 {score-=3}
 }
 count:u8=0
 masks:=[6]u32{0x20000,0x40000,0x1000002,0x200600,0x2840,0x14}
 for mask in masks {if input.flags&mask!=0 {count+=1}}
 if input.player40&8!=0 || input.flags&0x4582208!=0 {count+=1}
 if count>1 {
  score-=3
  if i8(input.source5b)<6 {score-=count}
  if i8(input.source5d)<6 {score-=count}
  if input.source59==1 {score-=2*count} else if i8(input.source59)<6 {score-=count}
  if i8(input.source5a)<6 {score-=count}
 }
 out.saw_score=true;out.score=score;out.count=count
 reason:u8=0
 if i8(input.source59)<15 && input.player4e&1!=0 {reason=1
 } else if input.flags&0x1000002!=0 && i8(input.source59)<10 && i8(score)<25 {reason=2
 } else if input.flags&0x20020!=0 && i8(score)<25 {reason=3
 } else if input.flags&0x200!=0 && i8(score)<18 {reason=4
 } else if input.flags&4!=0 && i8(input.source57)>15 && i8(input.source5b)<10 {reason=5
 } else if input.flags&0x2808!=0 && i8(input.source59)<10 && i8(input.source5a)<6 && i8(score)<30 {reason=6
 } else if (input.flags&0x82200!=0 || input.player40&8!=0) && i8(input.source5b)<10 && i8(score)<20 {reason=7
 } else if input.flags&1!=0 {reason=8
 } else if input.flags&0x10!=0 {reason=9
 } else if input.flags&0x100!=0 {reason=10
 } else if i32(i8(input.morale))< -70-i32(i8(input.source59)) {reason=11}
 out.exit=reason;out.veto=reason!=0
 return out,true
}
