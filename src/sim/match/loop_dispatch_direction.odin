package match
import g "../geometry"
import n "../numeric"
import r "../random"

// 00712C91..00712D28, with the complete existing 00713E90 port.
loop_dispatch_direction :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];f:=s.loop_dispatch_frame[:];pc:=s.model.precision
 distance,ok:=n.sb_f32(read_u32(f,0x18));if !ok{return {subject=p}}
 state:=i8(a[0x8EA9]);if !(state<2||(state<4&&n.sb_compare(distance,n.sb_f64(0x3FF68F5C28F5C28F))>0)){return {ok=true,subject=p}}
 side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103]);ty:=side==0?i8(11):i8(0)
 index:=int(ty)-int(y)+(4-int(x))*24;if index< -203||index>203{return {subject=p}}
 argument,arg_ok:=n.action_risk_store(n.sb_add(distance,n.sb_int(1),pc));if !arg_ok{return {subject=p}}
 aux,aux_ok:=loop_record(a,read_u32(a,p+0x6D),70);if !aux_ok{return {subject=p}}
 result,valid:=g.action_direction({action=0x16,source_x=x,source_y=y,target_x=4,target_y=ty,current_angle=i16(read_u16(a,p+0x19A)),match_angle=i16(read_u16(a,0x8ED8)),table_angle=s.model.angles[index+203],argument=argument,field=read_u32(a,p+0xE5),state=a[p+0x2C],attribute_30=i8(aux[0x30]),attribute_3b=i8(aux[0x3B]),precision=pc})
 if !valid{return {subject=p}}
 put_u16(f,0xAA,u16(result.output))
 if result.value!=2&&result.value!=a[p+0x2C]&&f[0x68]==0{
  noise,noise_ok:=r.bounded(&s.model.random,table,i32(i8(a[p+0x2D]))*300,pc);if !noise_ok{return {subject=p}}
  put_u32(f,0x10,read_u32(f,0x10)-transmute(u32)noise)
 }
 return {ok=true,subject=p}
}
