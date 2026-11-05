package match
import g "../geometry"
import r "../random"

loop_dispatch_forward_clear :: proc(s:^Match_State,p:int,ignore:u8)->(bool,bool){
 a:=s.fixture.arena[:];st:=arena_state(a);cells:=arena_cells(a);if !st.ok||!cells.ok{return false,false}
 counts:[2][108]i8;for side in 0..<2{for cell,j in cells.cells[side]{counts[side][j]=cell.count}}
 return g.forward_roster_clear({state=st.state,counts=counts,subject_index=u8((p-PLAYERS)/STRIDE),ignore_cell=ignore})
}

// 00713333..0071345C. Registers EDI/EBP carry scores independently of their
// earlier stack spills; only the choice and movement scores are stored here.
loop_dispatch_pick :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:];pc:=s.model.precision
 bound:=(20-i32(i8(a[p+0x106])))*50
 noise:[4]i32
 for &value in noise{valid:bool;value,valid=r.bounded(&s.model.random,table,bound,pc);if !valid{return {subject=p}}}
 put_u32(f,0x30,read_u32(f,0x30)+transmute(u32)noise[0])
 movement:=transmute(i32)(read_u32(f,0x14)+transmute(u32)noise[1]);put_u32(f,0x14,transmute(u32)movement)
 other:=transmute(i32)(read_u32(f,0x44)+transmute(u32)noise[2])
 selected:=transmute(i32)(read_u32(f,0x10)+transmute(u32)noise[3]);choice:=u8(3)
 state:=i8(a[0x8EA9]);side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103]);center_goal:=x==4&&y==(side==0?i8(11):i8(0))
 if selected<movement&&state!=4&&state!= -1&&!center_goal{selected=movement;choice=4}
 if selected<other&&state!=4&&state!= -1{
  clear,valid:=loop_dispatch_forward_clear(s,p,1);if !valid{return {subject=p}}
  if !clear&&(read_u16(a,p+0x198)!=0x10||i8(a[0x8D46+int(side)])<12){selected=other;choice=2}
 }
 s.loop_dispatch_rank=transmute(i32)((transmute(u32)s.loop_dispatch_rank&0xFFFFFF00)|u32(choice))
 s.loop_dispatch_selected_score=selected
 return {ok=true,subject=p}
}

loop_dispatch_action_route :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:]
 if read_u16(a,p+0x198)!=0x10&&i8(a[0x8EA9])== -1{
  if read_u32(a,0xFF324)<40{
   if read_u32(a,0xFF324)>=39{s.loop_dispatch_rank=transmute(i32)((transmute(u32)s.loop_dispatch_rank&0xFFFFFF00)|2);return {ok=true,subject=p,boundary=0x0071373A}}
   return {ok=true,subject=p,boundary=0x00713738}
  }
  choice:=u32(2);if read_u16(a,p+0x198)==0x3B||f[0x2BC]==4{choice=3}
  s.loop_dispatch_rank=transmute(i32)((transmute(u32)s.loop_dispatch_rank&0xFFFFFF00)|choice)
  if choice==3{return {ok=true,subject=p,boundary=0x00713769}}
  return {ok=true,subject=p,boundary=0x0071353C}
 }
 if s.loop_dispatch_selected_score>=i32(read_u32(f,0x30))||f[0x2BC]==4{return {ok=true,subject=p,boundary=0x0071353C}}
 if read_u32(f,0x58)==0{
  side,y:=a[p+0x27],i8(a[p+0x103]);if side>1{return {subject=p}}
  direct:=f[0x53]!=0&&((side==1&&y>=3)||(side==0&&y<=8))
  if direct||a[0x8EA9]==4{return loop_selection_target(s,table,p,a[0x8EA9],0,0x007137AC)}
  draw,ok:=r.bounded(&s.model.random,table,read_u16(a,p+0x198)==0x10?i32(10):i32(2),s.model.precision);if !ok{return {subject=p}}
  choice:=draw!=0?u32(4):u32(2)
  s.loop_dispatch_rank=transmute(i32)((transmute(u32)(-draw)&0xFFFFFF00)|choice)
  return {ok=true,subject=p,boundary=0x0071353C}
 }
 s.loop_dispatch_rank=transmute(i32)((transmute(u32)s.loop_dispatch_rank&0xFFFFFF00)|1)
 if read_u16(a,p+0x198)==0x3B{s.loop_dispatch_rank=transmute(i32)((transmute(u32)s.loop_dispatch_rank&0xFFFFFF00)|3);return {ok=true,subject=p,boundary=0x00713769}}
 return {ok=true,subject=p}
}
