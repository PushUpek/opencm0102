package match
import g "../geometry"
import n "../numeric"
import r "../random"

// Ranking includes the consumed phase power cost in its validated x87 domain.
loop_dispatch_rank :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:];pc:=s.model.precision
 phase_cost,phase_ok:=n.dispatch_phase_cost(i8(a[0x8EA9]),pc)
 if !phase_ok{return {ok=true,subject=p,boundary=0x007130A9}}
 side:=a[p+0x27];if side>1{return {subject=p}}
 put_u32(f,0x20,transmute(u32)i32(i8(a[0x8EA9])))
 energy,ok:=n.sb_f32(read_u32(a,p+0x4D));if !ok{return {subject=p}}
 coefficient,_:=n.sb_f32(0xBE4CCCCD)
 cost:=n.sb_ftol(n.sb_mul(n.sb_sub(n.sb_int(10000),energy,pc),coefficient,pc))
 rank:=(i32(i16(read_u16(a,p+0x19C)))* -10-i32(i16(read_u16(a,p+0x29))))*10-cost-phase_cost
 chosen:=i32(read_u32(f,0x30));action:=f[0x8C]
 if read_u32(f,0x58)!=0&&chosen>0&&(action==0x5E||action==8||action==7||action==6){rank+=chosen
 }else{
  at:=0xAA6D+int(side)*0x18E3+int(i8(a[p+0x19]))*8;flags:=u64(read_u32(a,at))|u64(read_u32(a,at+4))<<32
  put_u32(f,0x9C,u32(flags))
  if flags&0x400000000!=0&&role_query(a,0,p)&0x880!=0{
   legacy,valid:=loop_record(a,read_u32(a,0x8EC4+int(side)*4),22);if !valid{return {subject=p}}
   slot:=int(i8(a[p+0x19]));if slot>=0&&slot<11&&read_u16(legacy,slot*2)&0x880!=0{
    x,y:=i8(a[p+0x102]),i8(a[p+0x103])
    if y==0||y==11{rank+=500}else if x<2||x>6{
     if g.position_end(side,y){put_u32(f,0x14,read_u32(f,0x14)+2000)}else if transmute(f32)read_u32(f,0x18)<5{put_u32(f,0x14,read_u32(f,0x14)+6000)}
    }
   }
  }
 }
 action_score:=i32(read_u32(f,0x10))
 if read_u32(f,0x4C)==0&&action_score>2000&&i16(read_u16(a,p+0x29))> -50{
  noise,valid:=r.bounded(&s.model.random,table,action_score,pc);if !valid{return {subject=p}};rank+=noise
 }
 if a[p+0x106]==0{value,valid:=r.bounded(&s.model.random,table,rank,pc);if !valid{return {subject=p}};rank=value}
 if g.position_half(side,i8(a[p+0x103])){rank=max(0,rank)}
 s.loop_dispatch_rank=rank
 // The caller stores its rank-adjusted movement score before the end-line gate.
 put_u32(f,0x14,read_u32(f,0x14)-transmute(u32)rank)
 x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 if g.position_wide(x)&&i8(a[0x8EA9])<3&&((side==0&&y==11)||(side==1&&y==0)){
  if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x007132CB{return {ok=true,subject=p,boundary=0x007132CB}}
  if read_u32(f,0x58)!=0&&(action==6||action==7||action==8) {
   at:=0xAA6D+int(side)*0x18E3+int(i8(a[p+0x19]))*8
   bonus:=u32(1500);if read_u32(a,at+4)&4!=0{bonus+=1500}
   put_u32(f,0x30,read_u32(f,0x30)+bonus)
  }else{
   draw,valid:=r.bounded(&s.model.random,table,10,pc);if !valid{return {subject=p}}
   if draw!=0{return loop_selection_target(s,table,p,a[0x8EA9],0,0x007134CE)}
  }
 }
 return {ok=true,subject=p}
}
