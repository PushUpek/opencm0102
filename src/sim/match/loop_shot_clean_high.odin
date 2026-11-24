package match
import n "../numeric"
import r "../random"

// 007092D0..007097A4: the clean-save branch above the ratio 51 keeps the ball
// with the keeper. The explanation chain (00717470) runs first, the notice
// 0020 is skipped when match+4782 stays below 1680, then the switch on the
// 00702050 argument 4 either returns, re-enters (5/6) or records the save.
// Flags measured in 00702050: Stack[-67F] is zeroed at 007020DC and never
// written again, Stack[-67B] is set to one at 0070243A and Stack[-67A] holds
// player+10D from 00703394; Stack[-683] (the 006CC540 query) stays non-zero
// here, so the 0020 notice is not emitted.
Loop_Shot_High :: struct { code: u8 }

// 00717470 gate for the explanation codes: the per-side counter must be clear
// and a player without a staff record is required.
loop_commentary_gate :: proc(s:^Match_State,p:int,code:i32) -> (available:bool, known:bool) {
 a:=s.fixture.arena[:]
 if code<8000||code>0x21E4 {return false,true}
 side:=int(i8(a[p+0x27]))
 match_pointer:=read_u32(a,p+0x19E)
 if match_pointer<FIXTURE_BASE {return false,false}
 // 00717470: the counter is a 4-byte entry per side and code, indexed from
 // match-0x7AE2. The index scales by four, so most entries land inside the
 // captured arena.
 at:=int(match_pointer-FIXTURE_BASE)+(int(code)+side*1000)*4-0x7AE2
 if at<0||at+4>len(a) {return false,false}
 if read_u32(a,at)!=0 {return false,true}
 // 00717470 compares the staff word with the runtime limit at 00ae2364
 // (15893, read from the live process); a smaller word passes the gate.
 if staff:=read_u32(a,p+0x69);staff!=0 {
  record,known_staff:=loop_record(a,staff,4);if !known_staff {return false,false}
  if read_i32(record,0)>=0x3E15 {return false,true}
 }
 return true,true
}

// 00717470 cases 0021A1/0021A2: both reject before their story lookup, so only the
// checks up to the draw and the two thresholds are needed here.
loop_explanation_reject :: proc(s:^Match_State,table:[]i32,p:int,code:i32) -> (reject:bool, ok:bool) {
 a:=s.fixture.arena[:];pc:=s.model.precision
 if read_u32(a,0xF5AA)!=FIXTURE_BASE+u32(p) {return true,true}
 if read_u32(a,0xF5A6)==0 {return true,true}
 width:=i32(a[p+0x0A])
 switch code {
 case 0x21A1:
  if width<5 {return true,true}
  if i16(read_u16(a,p+0x39))<0xFB {return true,true}
  clock:=i32(i16(read_u16(a,0x8ED0)))
  draw,ok_draw:=r.bounded(&s.model.random,table,6,pc);if !ok_draw {return false,false}
  elapsed:=clock/11-i32(i8(a[p+0x1F]))
  if draw+12<=elapsed/width {return true,true}
 case 0x21A2:
  if width>2||width==0 {return true,true}
  clock:=i32(i16(read_u16(a,0x8ED0)))
  draw,ok_draw:=r.bounded(&s.model.random,table,25,pc);if !ok_draw {return false,false}
  if clock/11<=draw+50 {return true,true}
  if (clock/11-i32(i8(a[p+0x1F])))/width<31 {return true,true}
 }
 // The story lookup 00757DA0 decides the rest; it is not ported yet.
 return false,false
}

loop_shot_clean_high :: proc(s:^Match_State,table:[]i32,p,keeper:int,low_flag:bool=true)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 // 007094BC: the 00210F notice carries the keeper's slot and side (ebx).
 code:=u32(0x210F)
 if read_u32(a,0xFF324)>=137&&!low_flag{code=0x1FE4}
 message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[keeper+0x2E]),u32(a[keeper+0x27]),255,255,0,1})
 if !message.ok||message.boundary!=0 {return message}
 // 0070950F: 0021A1 then 0021A2.
 if read_u32(a,0xFF324)>=157 {
  actor:=loop_shot_save_actor(s,table,p);if !actor.ok||actor.boundary!=0{return actor}
 } else {
  for code in ([2]i32{0x21A1,0x21A2}) {
   available,known:=loop_commentary_gate(s,p,code);if !known {return {subject=p}}
   if !available {continue}
   reject,rejected:=loop_explanation_reject(s,table,p,code);if !rejected {return {subject=p}}
   if !reject {return {ok=true,subject=p,boundary=0x0070950F}}
  }
 }
 //00709579..95B8: non-penalty pressure above1680 emits2020 before
 //the keeper reward and corner notice. Lower-pressure stack-flag gates
 //remain outside this extension.
 if read_u32(a,0xFF324)>=142&&read_i32(a,0x4782)>1680{
  notice:=loop_commentary_apply(s,table,p,{0x2020,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
  if !notice.ok||notice.boundary!=0{return notice}
 }
 // 0070971A: the first actor's stat grows by 200 for this action.
 if read_u32(a,0xFF324)>=137{
  //007095D0..5EA: non-penalty keeper reward =1000-880=120.
  put_u16(a,keeper+0x35,read_u16(a,keeper+0x35)+120)
 }else{put_u16(a,p+0x35,read_u16(a,p+0x35)+200)}
 // 00709617..0070963E: the save is recorded and the 001F75 notice emitted.
 side:=a[p+0x27]
 if side>1 {return {subject=p}}
 a[0x8EA8]=side==1?0xFF:0x0C
 a[0x8EAE]=side
 put_u32(a,0xF582,0)
 a[0x8EB2]=3
 notice:=loop_commentary_apply(s,table,p,{0x1F75,FIXTURE_BASE,255,u32(side),255,255,0,1})
 if !notice.ok||notice.boundary!=0 {return notice}
 return loop_dispatch_finish(s,p)
}
