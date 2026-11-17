package match
import r "../random"

//006E16A9..006E18D0: substitution announcements and the real ordered draws.
loop_coach_sub_notice :: proc(s:^Match_State,table:[]i32,incoming,outgoing:[]int,side:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:]
 code:=len(incoming)>2?u32(0x1F59):len(incoming)==2?u32(0x1F5C):u32(0x1F5A)
 notice:=loop_commentary_apply(s,table,0,{code,FIXTURE_BASE,255,u32(side),255,255,0,1})
 if !notice.ok||notice.boundary!=0{return notice}
 for j in 0..<len(incoming){
  off,on:=outgoing[j],incoming[j];reaction:=-1
  if a[0x8EBB]!=0{
   first,ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,off+0x31))),s.model.precision);if !ok{return {}}
   if first< -10{reaction=off}else{
    second,ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,on+0x31))),s.model.precision);if !ok{return {}}
    if second< -10{reaction=on}
   }
  }
  if reaction>=0{
   notice=loop_commentary_apply(s,table,0,{0x211D,FIXTURE_BASE,255,u32(a[reaction+0x27]==0),255,255,0,1})
   if !notice.ok||notice.boundary!=0{return notice}
  }
  reaction= -1
  if a[0x8EBB]!=0{
   bound:=i32(i16(read_u16(a,off+0x35)))/30+i32(i16(read_u16(a,off+0x33)))-233
   first,ok:=r.bounded(&s.model.random,table,bound,s.model.precision);if !ok{return {}}
   second,good:=r.bounded(&s.model.random,table,30,s.model.precision);if !good{return {}}
   if first>second{reaction=off}else{
    third,ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,on+0x33))),s.model.precision);if !ok{return {}}
    fourth,good:=r.bounded(&s.model.random,table,30,s.model.precision);if !good{return {}}
    if third>fourth{reaction=on}
   }
  }
  if reaction>=0{
   notice=loop_commentary_apply(s,table,0,{0x211E,FIXTURE_BASE,255,u32(a[reaction+0x27]),255,255,0,1})
   if !notice.ok||notice.boundary!=0{return notice}
  }
  code=i8(a[off+0x22])> -1?0x20D7:0x1F5B
  notice=loop_commentary_apply(s,table,0,{code,FIXTURE_BASE,u32(a[on+0x2E]),u32(a[on+0x27]),u32(a[off+0x2E]),u32(a[off+0x27]),0,1})
  if !notice.ok||notice.boundary!=0{return notice}
 }
 return loop_coach_captain(s,table,side)
}
