package match
import g "../geometry"
import n "../numeric"
import r "../random"

// 006C41B0: opposing players on the cell or strictly ahead in this column.
loop_receive_clear :: proc(a:[]u8,p:int)->bool {
 side:=a[p+0x27];x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 if side==0&&y>8 || side!=0&&y<3{return false}
 for j in int(side==0)*20..<int(side==0)*20+20 {
  q:=PLAYERS+j*STRIDE;if i8(a[q+0x19])<0{continue}
  if i8(a[q+0x102])==x&&i8(a[q+0x103])==y{return false}
  if role_query(a,0,q)==1{continue}
  if ((side==1&&i8(a[q+0x103])<y)||(side==0&&i8(a[q+0x103])>y))&&i8(a[q+0x102])==x{return false}
 }
 return true
}

loop_receive_choice :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;side:=a[p+0x27];x,y:=i8(a[p+0x102]),i8(a[p+0x103]);phase:=i8(s.loop_arrival_values[5])
 command:=u8(0);skill:=i16(0);own_box:=g.position_box_target(side,x,y)
 if !own_box||role_query(a,0,p)!=1 {
  staff,ok:=loop_record(a,read_u32(a,p+0x69),110);if !ok{return {subject=p}}
  draw,valid:=r.bounded(&s.model.random,table,i32(own_box)*500+100+i32(i8(staff[0x5C]))*200,pc);if !valid{return {subject=p}}
  if draw==0{command=0x25;skill=i16(read_u16(a,p+0x164))}
 }
 if command==0 {
  if phase<2{command=0x0D;skill=i16(read_u16(a,p+0x134))
  }else if phase<4{
   s.loop_receive_mid_seen=true
   if s.loop_checkpoint==0x006F7109{return {ok=true,subject=p,boundary=0x006F7109}}
   mid_ok:bool;command,skill,mid_ok=loop_receive_mid(s,table,p);if !mid_ok{return {subject=p}}
  }else if !g.position_box_target(u8(side==0),x,y)&&i32(i16(s.loop_arrival_args[0]))>(20-i32(i8(a[p+0x10C])))*7&&loop_receive_clear(a,p){
   s.loop_receive_clear_seen=true
   command=12;skill=i16(u16(read_u16(a,p+0x132))+u16((i32(i8(a[p+0x10C]))-20)*10));a[0x8EA9]=2;phase=2
  }else {
   distance,ok:=n.sb_f32(read_u32(a,p+0x1A2));if !ok{return {subject=p}}
   value:=n.sb_add(n.sb_mul(distance,n.sb_f64(0x3F847AE147AE147B),pc),n.sb_f64(0x3FE8000000000000),pc)
   value=n.sb_mul(value,n.sb_int(i32(i8(a[p+0xFF]))),pc)
   bound:=i32(i8(n.sb_ftol(n.sb_mul(n.sb_add(value,n.sb_int(5),pc),n.sb_f64(0x3FE0000000000000),pc))))
   first,valid:=r.bounded(&s.model.random,table,i32(i8(a[p+0x24]))*80+70+i32(own_box)*1500,pc);if !valid{return {subject=p}}
   second,good:=r.bounded(&s.model.random,table,bound,pc);if !good{return {subject=p}}
   if first<second{command=0x2E;skill=i16(read_u16(a,p+0x176))}else{command=0x15;skill=i16(read_u16(a,p+0x144))}
  }
 }
 s.loop_arrival_args[2]=u32(command);s.loop_arrival_values[5]=u32(u8(phase));s.loop_arrival_values[6]=u32(command);s.loop_arrival_values[7]=u32(u16(skill))
 if loop_receive_checkpoint(s,0x006F71E8){return {ok=true,subject=p,boundary=0x006F71E8}}
 return loop_receive_score(s,table,p)
}
