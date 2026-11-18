package match
import g "../geometry"
import n "../numeric"

// Select the taker for a restart. Inside the 4.1-distance band, use the
// same captured set-piece preferences as the reception path.
// 006CF556: signed low-word FTOL(player+A1 - distance*float_spill(distance)).
loop_restart7_taker :: proc(s:^Match_State,table:[]i32)->Loop_Off_Ball {
 a:=s.fixture.arena[:];side:=u8(s.loop_restart_selection_args[0]);x,y:=i8(a[0x8EA7]),i8(a[0x8EA8]);pc:=s.model.precision
 mode:=read_u32(a,0xFF324);kind:=a[0x8EB2]
 wide:=x<2||x>6
 own_goal_line:=side==0&&y<=1||side==1&&y>=10
 full_kind7:=kind==7&&mode>=110
 // 006CEC77 admits the keeper for both kind 6 and 7 on the central
 // own goal line; both use the ordinary 006CF556 distance score below.
 wide_free:=kind==6&&mode>=135&&wide&&!own_goal_line
 defensive_free:=kind==6&&mode>=113&&own_goal_line&&!wide
 if side>1||x<0||x>8||((wide||own_goal_line)&&!full_kind7&&!defensive_free&&!wide_free)||(kind!=7&&(kind!=6||mode<93)){return {ok=true,boundary=0x006CEB90}}
 goal_distance,ok:=g.pitch_distance(x,y,4,side==0?i8(11):i8(0));if !ok{return {}}
 d,valid:=n.sb_f32(transmute(u32)goal_distance);if !valid{return {}}
 best:=-1
 if wide_free{
  taker,boundary,valid:=loop_kind7_select_taker(s,side)
  if !valid||boundary!=0{return {ok=valid,boundary=boundary}}
  if taker!=0{best=taker}
 }else if n.sb_compare(d,n.sb_f64(0x4010666666666666))<0 {
  if (!full_kind7&&!(kind==6&&mode>=110))||s.loop_checkpoint==0x006CF277{return {ok=true,boundary=0x006CF277}}
  taker,boundary,valid:=loop_kind7_select_taker(s,side)
  if !valid||boundary!=0{return {ok=valid,boundary=boundary}}
  if taker!=0{best=taker}
 }else{
  score:=i16(-1);keeper:=read_u32(a,0xF59E+int(side)*4)
  for slot in 0..<20{
   p:=PLAYERS+(int(side)*20+slot)*STRIDE
   if i8(a[p+0x19])<0||FIXTURE_BASE+u32(p)==keeper&&!(own_goal_line&&!wide){continue}
   if i8(a[p+0x19])>10||read_u32(a,p+0x6D)==0{a[p+0x19]=255;continue}
   distance,distance_ok:=g.pitch_distance(i8(a[p+0x102]),i8(a[p+0x103]),x,y);if !distance_ok{return {ok=true,boundary=0x006CF556}}
   raw,raw_ok:=n.sb_f32(transmute(u32)distance);ability,ability_ok:=n.sb_f32(read_u32(a,p+0xA1));if !raw_ok||!ability_ok{return {}}
   value:=i16(n.sb_ftol(n.sb_sub(ability,n.sb_mul(raw,raw,pc),pc)))
   if best<0||value>score{best=p;score=value}
  }
 }
 if best<0{return {ok=true,boundary=0x006CF66F}}
 s.loop_restart_thrower=FIXTURE_BASE+u32(best)
 if mode<49||(kind==6&&mode==93){return {ok=true,boundary=0x006C49E4}}
 a[0x8EA9]=0
 move:=grid_move(a,best,x,y);if !move.ok||move.fatal{return {}}
 if !set_carrier(a,best){return {}}
 if !loop_turn(s,table,best,4,side==0?i8(10):i8(1)){return {}}
 put_u16(a,best+0x19C,200)
 return {ok=true}
}
