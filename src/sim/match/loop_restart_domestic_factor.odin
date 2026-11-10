package match
import n "../numeric"
import date "../../legacy/date"

// 006DF8A0..006DFB74, using only the captured DOM1 fixture/table graph.
// The reached sorted tables need no 004A4850 sorting writes. Its rank-power
// branch is intentionally left at its original instruction boundary.
loop_restart_domestic_factor :: proc(s:^Match_State,team:int,input:n.Shot_Binary)->(n.Shot_Binary,u32,bool) {
 a:=s.fixture.arena[:];pc:=s.model.precision;value:=input
 own,ok:=loop_record(a,read_u32(a,team+0x2F),0x82);if !ok{return {},0,false}
 fixture,valid:=loop_record(a,read_u32(a,team+0x37),0x50);if !valid{return {},0,false}
 competition:=read_u32(fixture,0x14);if competition==0{return value,0,true}
 value=n.sb_add(value,value,pc);stored:=n.sb_f64(n.action_direction_double_bits(value))
 if competition!=read_u32(own,0x57){return value,0,true}
 if read_u32(a,0xFF700)!=0x314D4F44||read_u32(a,0xFF704)!=read_u32(a,team+0x37){return {},0x006DF8A0,false}
 league_token:=read_u32(a,0xFF708);if league_token==0{return value,0,true}
 league,league_ok:=loop_record(a,league_token,0x40);if !league_ok{return {},0,false}
 stats_token:=read_u32(league,8);if stats_token==0{return value,0,true}
 if stats_token!=read_u32(a,0xFF70C){return {},0x006DF8A0,false}
 stats,stats_ok:=loop_record(a,stats_token,0x56A);if !stats_ok{return {},0,false}
 count:=int(read_u32(a,0xFF710))
 if count>128||read_u32(stats,0x14)!=u32(count)||stats[0x18]!=255||read_u32(stats,0x566)!=0{return {},0x006DF8A0,false}
 row:[]u8
 // The original bsearch compares raw club IDs at +0, not club pointers.
 for i in 0..<count{
  candidate,found:=loop_record(a,read_u32(a,0xFF718+i*4),0x76);if !found{return {},0,false}
  if read_u32(candidate,0)==read_u32(own,0){row=candidate;break}
 }
 form:=n.sb_int(0)
 if len(row)!=0{
  form_integer:i32
  losses:=i32(read_u32(row,0x55));wins:=i32(read_u32(row,0x41))
  loss_recent:=false
  if losses>1{loss_recent=date.difference({i16(read_u16(row,0x61)),read_u16(row,0x63)},{i16(read_u16(row,0x65)),read_u16(row,0x67)})<30}
  if loss_recent{
   form_integer= -losses;alternative:=i32(read_u32(row,0x2D))* -2
   if alternative<=form_integer{form_integer=alternative}
  }else if wins>1&&date.difference({i16(read_u16(row,0x4D)),read_u16(row,0x4F)},{i16(read_u16(row,0x51)),read_u16(row,0x53)})<10{
   form_integer=wins;alternative:=i32(read_u32(row,0x19))*2
   if alternative>=form_integer{form_integer=alternative}
  }
  bits,fit:=n.action_risk_store(n.sb_int(form_integer));if !fit{return {},0,false}
  form,fit=n.action_direction_load(bits);if !fit{return {},0,false};magnitude:=form;magnitude.negative=false
  bits,fit=n.action_risk_store(n.sb_mul(magnitude,form,pc));if !fit{return {},0,false};form,fit=n.action_direction_load(bits);if !fit{return {},0,false}
  side:=int(a[team+0x18]);if a[0x1AD+side]==0&&form.negative{form=n.sb_int(0)}
  c:=s.loop_rating_context
  if row[0x72]<5&&i32(i8(c[1]))>i32(i8(c[0]))-3{return {},0x006DF9C8,false}
 }
 scale:=n.sb_add(n.sb_mul(form,n.sb_f64(0x3F8B4E81B4E81B4F),pc),n.sb_int(1),pc)
 if n.sb_compare(scale,n.sb_f64(0x3FD0000000000000))<0{scale=n.sb_f64(0x3FD0000000000000)}
 if n.sb_compare(scale,n.sb_int(5))>0{scale=n.sb_int(5)}
 return n.sb_mul(scale,stored,pc),0,true
}
