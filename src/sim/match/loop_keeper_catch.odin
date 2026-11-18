package match
import n "../numeric"
import r "../random"

//0070D430..0070D625. accepted is the native EAX boolean.
loop_keeper_catch :: proc(s:^Match_State,table:[]i32,p:int,gap:i16)->Loop_Off_Ball{
 a:=s.fixture.arena[:];pc:=s.model.precision
 failed:=false
 if gap<=1000{
  info,known:=loop_record(a,read_u32(a,p+0x6D),0x22);if !known{return {subject=p}}
  attribute,valid:=n.sb_f32(read_u32(a,p+0xA5));if !valid{return {subject=p}}
  bound:=n.sb_ftol(n.sb_add(n.sb_int(i32(i8(info[0x21]))),attribute,pc))
  first,ok:=r.bounded(&s.model.random,table,bound,pc);if !ok{return {subject=p}}
  second,good:=r.bounded(&s.model.random,table,20,pc);if !good{return {subject=p}}
  failed=first<second
 }
 if !failed{
  message:=loop_commentary_apply(s,table,p,{0x1FE2,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
  if !message.ok||message.boundary!=0{return message}
  return {ok=true,subject=p,accepted=true}
 }
 draw,ok:=r.bounded(&s.model.random,table,8,pc);if !ok{return {subject=p}}
 spilled:=i32(i8(a[p+0x106]))<=draw
 code:=spilled?u32(0x216F):u32(0x1FE3)
 message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 busy,good:=r.bounded(&s.model.random,table,spilled?3:2,pc);if !good{return {subject=p}};a[p+0x2B]+=u8(busy)
 ten,valid:=r.bounded(&s.model.random,table,10,pc);if !valid{return {subject=p}}
 keeper:=int(-1);flag5:=u8(1)
 if ten==0{
  rare,rare_ok:=r.bounded(&s.model.random,table,200,pc);if !rare_ok{return {subject=p}}
  flag5=0;if rare==0{keeper=p}
 }
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=pc}
 placed,known:=action_result(a,{x=a[p+0x102],y=a[p+0x103],spread=spilled?1:3,target=i8(a[p+0x27]),flag5=flag5,flag6=1,keeper=keeper},s.model.angles[:],nil,&source,203)
 if !known{return {subject=p}}
 if placed.boundary==ACTION_RESULT_FOLLOW{follow:=loop_follow_ball(s,table,p,placed.last_side);if !follow.ok||follow.boundary!=0{return follow}
 }else if placed.boundary!=0{return {ok=true,subject=p,boundary=placed.boundary}}
 if spilled{
  put_u16(a,p+0x35,read_u16(a,p+0x35)-250)
  staff,staff_ok:=loop_record(a,read_u32(a,p+0x69),0x5B);if !staff_ok{return {subject=p}}
  rare,rare_ok:=r.bounded(&s.model.random,table,30*i32(i8(staff[0x5A]))+20,pc);if !rare_ok{return {subject=p}}
  if rare==0{
   loss,loss_ok:=r.bounded(&s.model.random,table,3,pc);if !loss_ok{return {subject=p}}
   changed,changed_ok:=loop_attribute17(s,table,p,i8(-loss));if !changed_ok{return {subject=p}}
   if changed&&!loop_refresh_player(s,table,p,false){return {subject=p}}
  }
 }
 return {ok=true,subject=p}
}
