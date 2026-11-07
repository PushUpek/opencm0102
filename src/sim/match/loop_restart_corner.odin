package match
import n "../numeric"
import r "../random"
import rec "../records"

// 006C4470: position both teams, select the corner taker, then take possession.
loop_restart_corner :: proc(s:^Match_State,table:[]i32)->Loop_Off_Ball {
 a:=s.fixture.arena[:];side:=a[0x8EAE];if side>1{return {}}
 a[0xF5C7+int(side)*0x36]+=1;a[0x8EB1]=3;a[0x8EAE]=255
 for team in 0..<2 {for slot in 0..<20 {
  p:=PLAYERS+(team*20+slot)*STRIDE;role:=i8(a[p+0x19]);if role<0{continue};if role>10{return {}}
  grid,valid:=loop_record(a,read_u32(a,0xF56E+team*4),2376);if !valid{return {}}
  own:=team==int(side)
  at:=(int(role)*2+int(own))*108+48+(side==0?11:0)
  target:=grid[at];x,y:=i8(target&15),i8(target>>4)
  filter:=own?tactic_filter_first(a,p):tactic_filter_second(a,p)
  switch filter {
  case 1,4:
   column,known:=restart_layout_column(s,table,4);if !known{return {}}
   edge,good:=r.bounded(&s.model.random,table,2,s.model.precision);if !good{return {}}
   x,y=i8(column),i8(side==0?11-edge:edge)
  case 2,3:
   column,known:=restart_layout_column(s,table,4);if !known{return {}}
   x,y=i8(column),team==0?i8(5):i8(6)
  }
  moved:=grid_move(a,p,x,y);if !moved.ok||moved.fatal{return {}}
  a[p+0x2B]=0
 }}
 best,selection:=loop_corner_taker(s,table,side);if !selection.ok||selection.boundary!=0{return selection}
 s.loop_restart_thrower=FIXTURE_BASE+u32(best)
 offset,known:=r.bounded(&s.model.random,table,2,s.model.precision);if !known{return {}}
 x:=i8(a[0x8EA7])>i8(4-offset)?i8(0):i8(8)
 moved:=grid_move(a,best,x,side==0?i8(11):i8(0));if !moved.ok||moved.fatal{return {}}
 if !set_carrier(a,best){return {}}
 put_u16(a,best+0x19C,200)
 if side==0{put_u16(a,best+0x19A,a[0x8EA7]==0?270:90)}
 return {ok=true}
}

// 006CED5B..006CEFC1: the corner preferences use manager selectors 2/3.
loop_corner_taker :: proc(s:^Match_State,table:[]i32,side:u8)->(int,Loop_Off_Ball) {
 a:=s.fixture.arena[:];meta,known:=loop_record(a,read_u32(a,0x4792),0x42);if !known{return 0,{}}
 query:=s.loop_choice_context.model.external[side];query.mode=i32(meta[0x40+int(side)]==0);query.selector=0
 row,found:=rec.external_lookup(query);if !found{return 0,{}}
 preferences:=[2]i32{-1,-1}
 left:=side==0&&i8(a[0x8EA7])<4||side==1&&i8(a[0x8EA7])>4
 if row.index>=0 {
  rows:=s.loop_choice_context.corner_takers
  if int(row.index)>=len(rows){return 0,{ok=true,boundary=0x00897990}}
  pair:=left?0:2;preferences={rows[row.index][pair],rows[row.index][pair+1]}
 }
 best:=-1;score:=i16(-1);keeper:=read_u32(a,0xF59E+int(side)*4);pc:=s.model.precision
 for slot in 0..<20 {
  p:=PLAYERS+(int(side)*20+slot)*STRIDE
  if i8(a[p+0x19])<0||FIXTURE_BASE+u32(p)==keeper{continue}
  if i8(a[p+0x19])>10||read_u32(a,p+0x6D)==0{a[p+0x19]=255;continue}
  staff,staff_ok:=loop_record(a,read_u32(a,p+0x69),4);if !staff_ok{return 0,{}}
  id:=i32(read_u32(staff,0));value:i16
  if preferences[0]>=0&&id==preferences[0] {
   value=10000
   if !left{noise,ok:=r.bounded(&s.model.random,table,1000,pc);if !ok{return 0,{}};value-=i16(noise)}
  }else if preferences[1]>=0&&id==preferences[1] {
   value=9000
   if !left{noise,ok:=r.bounded(&s.model.random,table,500,pc);if !ok{return 0,{}};value+=i16(noise)}
  }else{
   ability,ok:=n.sb_f32(read_u32(a,p+0x89));attr,good:=n.sb_f32(read_u32(a,p+0xAD));if !ok||!good{return 0,{}}
   value=i16(n.sb_ftol(n.sb_sub(ability,n.sb_mul(attr,n.sb_f64(0x3FE0000000000000),pc),pc)))
   if role_query(a,0,p)&0x40!=0 {
    factor:=value>0?n.sb_f64(0x3FE8000000000000):n.sb_f64(0x3FF4000000000000)
    value=i16(n.sb_ftol(n.sb_mul(n.sb_int(i32(value)),factor,pc)))
   }
  }
  if best<0||value>score{best=p;score=value}
 }
 if best<0{return 0,{ok=true,boundary=0x006CF66F}}
 return best,{ok=true}
}
