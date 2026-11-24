package geometry
import r "../random"

Goal_Team_Late_Input :: struct {
 early:Goal_Team_Early_Input,
 standing_present:bool,
 standing:[0x76]u8,
}
Goal_Team_Late_Result :: struct {
 random:r.State,draws:r.Draw_Trace,qualification,value:bool,boundary:u32,
}
//006D4B70 complete time/RNG gates. A reached qualification requests the
//separate raw league/story model; no supplied qualification answer is accepted.
goal_team_late :: proc(input:Goal_Team_Late_Input,table:[]i32)->(o:Goal_Team_Late_Result,ok:bool){
 standing:=input.standing;i:=input.early;if i.clock<0{return {},false}
 actual_clock:=i.clock;if i.clock>330{i.clock=330}
 prefix,valid:=goal_team_early(i,table);if !valid{return {},false}
 o.random=prefix.random;o.draws=prefix.draws;o.qualification=prefix.qualification;o.boundary=prefix.boundary;ok=true
 if i.marked!=0||!i.competition_present{return}
 if i.code==0x21A4||i.code==0x21A8{if !i.club_league_matches{return}}else if !i.club_competition_matches{return}
 minute:=i32(actual_clock/11);score:=score_context(i.scores);difference:=i32(i8(score.returned))
 draw:=i32(0);if o.draws.count>0{draw=o.draws.records[0].result}
 switch i.code{
 case 0x21A6,0x21A7,0x21A9:o.qualification=minute>30&&difference<draw
 case 0x21AA:o.qualification=minute>30&&difference>draw
 }
 if o.qualification{o.boundary=0x0048F150;return}
 if minute<=30{return}
 wins,losses:=false,false
 switch i.code{
 case 0x21AB:wins=draw+1<difference
 case 0x21AC:losses=difference< -1-draw
 case 0x21AD:losses=draw+1<difference
 case 0x21AE:wins=difference<draw&&(minute<76||difference> -2)
 case 0x21AF:wins=difference== -1&&minute>80||difference== -2&&minute>70+draw
 }
 if !(wins||losses)||!input.standing_present{return}
 count_field,streak_field,site:=0x19,0x41,u32(0x006D5882)
 if losses{count_field=0x2D;streak_field=0x55;site=0x006D5717}
 gate,good:=r.bounded_traced(&o.random,table,3,i.precision,&o.draws,site);if !good{return {},false}
 count:=i32(choice_u32_from_slice(standing[:],count_field))
 if gate+1>=count{return}
 streak:=i32(choice_u32_from_slice(standing[:],streak_field))
 final,found:=r.bounded_traced(&o.random,table,5,i.precision,&o.draws,0x006D5897);if !found{return {},false}
 o.value=final+8<streak
 return
}
