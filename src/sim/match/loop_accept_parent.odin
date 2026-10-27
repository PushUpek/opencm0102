package match
import g "../geometry"
import r "../random"

// Continue 006FA250 after the real 006FAD40 return.
loop_accept_parent :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];args:=s.loop_action_args;side:=a[p+0x27];if side>1{return {subject=p}}
 if s.loop_action_accepted && args[2]!=0x36 {
  cell,lane:=i8(a[p+0x103]),i8(args[6])
  // This measured path returns in 006EA760 before reading the outside record.
  // Other paths require that record and the complete shared-RNG adapter.
  early:=(side==0&&(lane<=cell||lane<i8(a[0x8EAF])))||(side==1&&(lane>=cell||lane>i8(a[0x8EB0])))
  if a[0x475A]!=0 || !early{return {ok=true,subject=p,boundary=0x006CFD70}}
  distances:[108]f32;for bits,j in g.DISTANCE_BITS{distances[j]=transmute(f32)bits}
  lookup:=player_lookup(a,distances[:],{side=side,cell=cell,lane=lane,other_present=read_u32(a,0xF5B6)!=0},nil)
  if !lookup.ok||lookup.found{return {subject=p}}
 }
 if s.loop_action_accepted && a[0x8EB2]==0 && args[3]!=0 {
  put_u32(a,0xF57A,args[4]);a[0x8EAB]=side;a[0x8D46+int(side)]+=1
  if i8(a[0x8D46+int(side==0)])>0{a[0x8D46+int(side==0)]-=10}
  if args[4]!=0 {
   q,ok:=loop_record(a,args[4],STRIDE);if !ok{return {subject=p}}
   if q[0x2B]==0 {
    draw,valid:=r.bounded(&s.model.random,table,80,s.model.precision);if !valid{return {subject=p}}
    if i32(i8(q[0x105]))*i32(i8(q[0x107]))>draw{return {ok=true,subject=int(args[4]-FIXTURE_BASE),boundary=0x007103E0}}
   }
  }
 }
 s.loop_return_source=FIXTURE_BASE+u32(p)
 if s.loop_checkpoint==0x007137DF{return {ok=true,subject=p,boundary=0x007137DF}}
 return loop_dispatch_finish(s,p)
}
