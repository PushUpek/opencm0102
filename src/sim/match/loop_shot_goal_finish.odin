package match
import g "../geometry"
import r "../random"

//00708D16..00708E81 after an ordinary goal: score reactions and kickoff.
// The enclosing extras path already excludes aggregate/golden/late goals.
loop_shot_goal_finish :: proc(s:^Match_State,table:[]i32,p:int,before_goal:g.Score_Context_Result)->Loop_Off_Ball {
 a:=s.fixture.arena[:];side:=a[p+0x27]
 meta,known:=loop_record(a,read_u32(a,0x4792),0x50);if !known{return {subject=p}}
 //0070847E increments the old local12 byte. Re-running score_context
 // after publication would wrongly anticipate another aggregate goal.
 score:=before_goal;score.values[0]+=1
 own,other:=i32(i8(score.values[0])),i32(i8(score.values[1]))
 draw,ok:=r.bounded(&s.model.random,table,5,s.model.precision);if !ok{return {subject=p}}
 code:=u32(0)
 if own-other>draw+2 {
  notice,valid:=r.bounded(&s.model.random,table,2,s.model.precision);if !valid{return {subject=p}}
  if notice==0{code=0x2117}
 }
 if code==0&&(own==other||own-1==other||score.values[2]!=0) {
  minute:=i32(i16(read_u16(a,0x8ED0)))/11
  late,valid:=r.bounded(&s.model.random,table,minute,s.model.precision);if !valid{return {subject=p}}
  threshold,found:=r.bounded(&s.model.random,table,50,s.model.precision);if !found{return {subject=p}}
  if late>threshold{code=0x2116}
 }
 if code!=0 {
  club,valid:=loop_record(a,read_u32(meta,0x1C+int(side)*4),0x57);if !valid{return {subject=p}}
  if token:=read_u32(club,0x53);token!=0 {
   nation,found:=loop_record(a,token,0x78);if !found{return {subject=p}}
   if nation[0x77]==8 {
    notice:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,255,u32(side),255,255,0,1})
    if !notice.ok||notice.boundary!=0{return notice}
   }
  }
 }
 a[0x8EAE]=u8(side==0);put_u32(a,0xF582,0);a[0x8EB2]=8;a[0x1CA]=0
 return loop_dispatch_finish(s,p)
}
