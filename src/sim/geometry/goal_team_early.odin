package geometry
import r "../random"

Goal_Team_Early_Input :: struct {
 code:u32,marked:u32,competition_present,club_competition_matches,club_league_matches:bool,
 scores:Score_Context_Input,clock:i16,random:r.State,precision:r.Precision,
}
Goal_Team_Early_Result :: struct {
 random:r.State,draws:r.Draw_Trace,qualification:bool,boundary:u32,
}

// Rejecting paths of006D4B70 through minute30. Successful draw gates for
// 21A3/4/5/8 request the actual0048F150 dependency; they never assume it false.
goal_team_early :: proc(input:Goal_Team_Early_Input,table:[]i32)->(o:Goal_Team_Early_Result,ok:bool) {
 i:=input;o.random=i.random
 if i.clock<0||i.clock/11>30||i.scores.mode!=0||i.code<0x21A3||i.code>0x21AF{return {},false}
 if !r.valid(i.random,table,i.precision){return {},false}
 ok=true
 if i.marked!=0||!i.competition_present{return}
 if i.code==0x21A4||i.code==0x21A8{if !i.club_league_matches{return}}else if !i.club_competition_matches{return}
 score:=score_context(i.scores);difference:=i32(i8(score.returned))
 bound,site:=i32(3),u32(0)
 switch i.code {
 case 0x21A3:site=0x006D4CA2
 case 0x21A4:site=0x006D4E92;bound=i8(score.values[4])== -3?0:3
 case 0x21A5:site=0x006D4F6D
 case 0x21A6:site=0x006D5063;bound= -3
 case 0x21A7:site=0x006D515F;bound= -3
 case 0x21A8:site=0x006D530B;bound=i8(score.values[4])== -3?0:-3
 case 0x21A9:site=0x006D53E6;bound= -3
 case 0x21AA:site=0x006D552F
 case 0x21AB:site=0x006D5678;bound=2
 case 0x21AC:site=0x006D56D3;bound=2
 case 0x21AD:site=0x006D5759
 case 0x21AE:site=0x006D57B1;bound= -3
 case 0x21AF:
  if difference!= -2{return}
  site=0x006D5854;bound=10
 }
 draw,good:=r.bounded_traced(&o.random,table,bound,i.precision,&o.draws,site)
 if !good{return {},false}
 if i.code==0x21A3||i.code==0x21A4||i.code==0x21A5{o.qualification=difference>draw}
 if i.code==0x21A8{o.qualification=difference<draw}
 if o.qualification{o.boundary=0x0048F150}
 return
}
