package match
import g "../geometry"
import r "../random"

// 00707FE7..708027, the type8 arm of006BAC40, and7083A6..708977.
// Other delayed foul types and an opposite-side pending player stay explicit.
loop_shot_pending_offside :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];token:=read_u32(a,0x4761)
 pending,known:=loop_record(a,token,STRIDE);if !known{return {subject=p}}
 side:=a[p+0x27]
 if a[0x475A]!=8||a[0x8EB2]!=0||pending[0x27]!=side{return {ok=true,subject=p,boundary=0x00707FE7}}
 notice:=loop_commentary_apply(s,table,p,{0x20ED,FIXTURE_BASE,255,u32(side),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
 notice=loop_commentary_apply(s,table,p,{0x20EE,FIXTURE_BASE,u32(pending[0x2E]),u32(side),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
 a[0xF5CA+int(side)*54]+=1;pending[0x13]+=1
 a[0x8EA7]=a[0x475B];a[0x8EA8]=a[0x475C];a[0x8EB2]=7;a[0x8EAE]=u8(side==0);put_u32(a,0xF582,0)
 clear_commentary_slot(a)
 meta,valid:=loop_record(a,read_u32(a,0x4792),0x50);if !valid{return {subject=p}}
 score:=g.score_context({side=side,mode=1,home=a[0xF5BD],away=a[0xF5F3],previous_home=meta[0x4B],previous_away=meta[0x4C],fixture_type=i16(read_u16(meta,0x30)),flags=read_u16(meta,0x38),period=i16(read_u16(a,0x8ED4))})
 // 006BBA50 returns the beneficiary side, the opposite of the stored
 // offender. With a same-side offender,708021 therefore enters7083A6.
 own,other:=i32(i8(score.values[0])),i32(i8(score.values[1]))
 if own==other||own-1==other {
  draw,ok:=r.bounded(&s.model.random,table,40,s.model.precision);if !ok{return {subject=p}}
  if draw==0 {
   notice=loop_commentary_apply(s,table,p,{0x20D9,FIXTURE_BASE,255,u32(side),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
  }
 }
 scaled:=loop_foul_scale_team(s,table,p,p,0x3FB9999A);if !scaled.ok||scaled.boundary!=0{return scaled}
 // Local17 was set when the clear-trajectory goal counters were incremented.
 for offset in ([5]int{0x3D,0x3F,0x41,0x43,0x45}){put_u16(a,p+offset,read_u16(a,p+offset)-1)}
 a[p+0x0C]-=1
 return loop_dispatch_finish(s,p)
}
