package match
import r "../random"
import n "../numeric"

// Literal 006C54A0..006C56C1. No tactical helper result is supplied as input.
// The optional late-match commentary and tactical work remain explicit boundaries.
loop_restart_prefix :: proc(s:^Match_State,table:[]i32)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 s.loop_restart_changed={};s.loop_restart_previous={}
 words:=[10]int{0x4782,0x4786,0x477E,0xF5AA,0xF5A6,0xF576,0xF57A,0x91DE,0x4761,0x4765}
 for at in words {
  put_u32(a,at,0)
 }
 put_u16(a,0x8ED6,0)
 zero_bytes:=[6]int{0x1C5,0x8EAA,0x8EA9,0x1CD,0x4769,0x475A}
 for at in zero_bytes{a[at]=0}
 negative_bytes:=[8]int{0x8EA6,0x8EB9,0x475F,0x4760,0x475B,0x475C,0x475D,0x475E}
 for at in negative_bytes{a[at]=255}
 if a[0x1A8]!=0{return {ok=true}}
 clock:=i32(i16(read_u16(a,0x8ED0)))
 if a[0x8EB2]==8 {
  s.loop_restart_flags={true,true}
  put_u32(a,0x476A,0xC47A0000);put_u32(a,0x476E,0xC47A0000)
 }else{
  for side in 0..<2{s.loop_restart_flags[side]=clock-i32(i16(read_u16(a,0x1D2+side*2)))>165}
 }
 s.loop_restart_minute=i8(clock/11)
 if s.loop_restart_minute>60{
  if read_u32(a,0xFF324)<111||s.loop_checkpoint==0x006C55DB{return {ok=true,boundary=0x006C55DB}}
  draw,ok:=r.bounded(&s.model.random,table,6,s.model.precision);if !ok{return {}}
  if draw==0{
   if read_u32(a,0xFF324)<135||s.loop_checkpoint==0x006C55ED{return {ok=true,boundary=0x006C55ED}}
   for j in 0..<40{
    p:=PLAYERS+j*STRIDE;if i8(a[p+0x19])<0||a[p+0x10D]!=0{continue}
    energy,known:=n.sb_f32(read_u32(a,p+0x4D));if !known{return {subject=p}}
    if n.sb_compare(energy,n.sb_int(6750))<0{
     notice:=loop_commentary_apply(s,table,p,{0x21CF,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
     if !notice.ok||notice.boundary!=0{return notice}
     break
    }
   }
  }
 }
 if a[0x8EB2]==5{return {ok=true,boundary=0x006C56F1}}
 s.loop_restart_team=FIXTURE_BASE+0x9032
 if (s.loop_checkpoint==0x006DF460&&!s.loop_checkpoint_restart_team1)||read_u32(a,0xFF120)!=0x31545352{return {ok=true,boundary=0x006DF460}}
 first:=loop_restart_rating_entry(s,0x9032)
 if !first.ok||first.boundary!=0x006C56C6||s.loop_checkpoint!=0&&!s.loop_checkpoint_restart_team1{return first}
 previous:=a[0x1AB];value:=s.loop_restart_tactical_result
 if previous!=value||clock<2{s.loop_restart_changed[0]=true;s.loop_restart_previous[0]=previous;a[0x1AB]=value}
 s.loop_restart_team=FIXTURE_BASE+0x9102
 if s.loop_checkpoint==0x006DF460{return {ok=true,boundary=0x006DF460}}
 second:=loop_restart_rating_entry(s,0x9102)
 if !second.ok||second.boundary!=0x006C56C6||s.loop_checkpoint==0x006C56C6{return second}
 previous=a[0x1AC];value=s.loop_restart_tactical_result
 if previous!=value||clock<2{s.loop_restart_changed[1]=true;s.loop_restart_previous[1]=previous;a[0x1AC]=value}
 if s.loop_checkpoint==0x006C56F1{return {ok=true,boundary=0x006C56F1}}
 return loop_restart_coach_gate(s,table)
}
