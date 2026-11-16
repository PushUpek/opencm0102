package match
import n "../numeric"

// 006C5ACB..006C5C62, style1. Formation strings already belong to the held
// arena; the two compared literals are immutable data atA1594C/A1593C.
loop_restart_attacking_style :: proc(s:^Match_State,table:[]i32,side:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];team:=0x9032+side*0xD0
 custom:=true
 if token:=read_u32(a,team+0x2B);token!=0{
  name,valid:=loop_record(a,token,32);if !valid{return {ok=true,boundary=0x006C5ACB}}
  end:=-1;for b,i in name{if b==0{end=i;break}}
  if end<0{return {ok=true,boundary=0x006C5ACB}}
  formation:=string(name[:end]);custom=formation!="3-4-3"&&formation!="3-5-2 Attacking"
 }
 option:=u32(0x20000)
 if custom{
  option=0x10000
  if manager:=read_u32(a,team+0x1F);manager!=0{
   coach,valid:=loop_record(a,manager,0x14);if !valid{return {}}
   rating,known:=n.sb_f32(read_u32(a,0x476A+side*4));if !known{return {}}
   if n.sb_compare(rating,n.sb_f64(0x4004000000000000))<0&&i8(coach[0xE])<=6{option=0x20000}
  }
 }
 tactics:=0x91E2+side*0x18E3
 put_u32(a,tactics+0x584,(read_u32(a,tactics+0x584)&~u32(0x3F800))|option|0x2800)
 clock:=i16(read_u16(a,0x8ED0));code:=u32(0)
 if clock<=1{code=0x2137}else if s.loop_restart_flags[side]{code=0x2139}
 if code!=0{
  message:=loop_commentary_apply(s,table,0,{code,FIXTURE_BASE,255,u32(side),255,255,0,1})
  if !message.ok||message.boundary!=0{return message}
  if clock>1{put_u16(a,0x1D2+side*2,read_u16(a,0x8ED0))}
 }
 return loop_restart_attacking_runs(s,side)
}

// 006D10A0: enable forward runs for active non-keepers above the energy gate.
loop_restart_attacking_runs :: proc(s:^Match_State,side:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;tactics:=0x91E2+side*0x18E3
 for index in 0..<20{
  p:=PLAYERS+(side*20+index)*STRIDE;slot:=int(i8(a[p+0x19]));if slot<0{continue}
  aux,known:=loop_record(a,read_u32(a,p+0x6D),70);if !known{return {subject=p}}
  energy,valid:=n.sb_f32(read_u32(a,p+0x4D));if !valid{return {subject=p}}
  sum:=i32(i8(aux[0x43]))*10+i32(i8(aux[0x33]))*10+i32(i8(aux[0x27]))*10
  rating:=n.sb_ftol(n.sb_add(n.sb_int(sum),energy,pc));role:=u16(0)
  if read_u32(a,p+0x19E)!=0{role=role_query(a,0,p)}
  if role&1!=0{continue}
  if role&2!=0{rating+=500
  }else if role&4!=0{rating-=role&(0x800|0x80)!=0?500:1000
  }else if role&8!=0{if role&(0x800|0x80)==0{rating-=300}
  }else if role&0x10!=0{rating+=1000
  }else if role&0x20!=0{rating+=2000}
  if i16(rating)>8500&&slot<=10{
   at:=tactics+0x188B+slot*8;put_u32(a,at,(read_u32(a,at)&~u32(0xC00000))|0x800000)
  }
 }
 return {ok=true}
}
