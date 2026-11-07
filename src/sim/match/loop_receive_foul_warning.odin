package match
import r "../random"

// 00716C90: reached protest after a special reception, with command 6.
// Card branches stop before their player writes; warning 9 has no player writes.
loop_receive_foul_warning :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision
 message:=loop_commentary_apply(s,table,p,{0x20DD,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 first,ok:=r.bounded(&s.model.random,table,i32(a[p+0x14]),pc);if !ok{return {subject=p}}
 severity:=i8(first)
 referee:=read_u32(a,0xF5B6);official:[]u8
 if referee!=0 {
  known:bool;official,known=loop_record(a,referee,0x29);if !known{return {subject=p}}
  attribute:=i8(official[0x25])
  if attribute>18{severity+=2}else if attribute>12{severity+=1}else if attribute<=2{severity-=2}else if attribute<=6{severity-=1}
 }
 severity+=4
 warning:=false
 if a[p+0x24]!=0 {
  if referee==0{return {ok=true,subject=p,boundary=0x006EABFE}}
  trial,valid:=r.bounded(&s.model.random,table,i32(i8(official[0x24])),pc);if !valid{return {subject=p}}
  warning=trial!=0
 }
 if !warning {
  red,valid:=r.bounded(&s.model.random,table,15,pc);if !valid{return {subject=p}}
  if i32(severity)>red+7{return {ok=true,subject=p,boundary=0x006EAC3C}}
  yellow,valid_yellow:=r.bounded(&s.model.random,table,3*i32(i8(a[p+0x24]))+5,pc);if !valid_yellow{return {subject=p}}
  if i32(severity)>yellow+2{return {ok=true,subject=p,boundary=0x006EACEF}}
  warning=i8(a[p+0x19])>=0
 }
 if !warning{return {ok=true,subject=p}}
 more,valid:=r.bounded(&s.model.random,table,8,pc);if !valid{return {subject=p}}
 if more!=0 {
  nation_roll,nation_ok:=r.bounded(&s.model.random,table,3,pc);if !nation_ok{return {subject=p}}
  if nation_roll!=0 {
   meta,meta_ok:=loop_record(a,read_u32(a,0x4792),0x24);if !meta_ok{return {subject=p}}
   club,club_ok:=loop_record(a,read_u32(meta,0x1C+int(a[p+0x27]==0)*4),0x57);if !club_ok{return {subject=p}}
   if token:=read_u32(club,0x53);token!=0 {
    nation,known:=loop_record(a,token,0x78);if !known{return {subject=p}}
    if nation[0x77]==8 {
     message=loop_commentary_apply(s,table,p,{0x20F5,FIXTURE_BASE,0,0,255,255,0,1})
     if !message.ok||message.boundary!=0{return message}
    }
   }
  }
  message=loop_commentary_apply(s,table,p,{0x2109,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
  if !message.ok||message.boundary!=0{return message}
 }
 return loop_commentary_apply(s,table,p,{0x210A,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
}
