package match
import r "../random"

//006D0B60: mild notices and opt-in136 severe injuries. Reuse the actual
//coach assignment and refresh; cached-captain replacement stays explicit.
loop_injury_notice :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x006D0B60{return {ok=true,subject=p,boundary=0x006D0B60}}
 for side in 0..<2 {
  changed:=false
  for slot in 0..<20 {
   q:=PLAYERS+(side*20+slot)*STRIDE
   if (i8(a[q+0x19])<0&&i8(a[q+0x19])!= -3)||a[q+0x1D]==0{continue}
   changed=true
   if a[q+0x1C]!=0{
    if read_u32(a,0xFF324)<136{return {ok=true,subject=p,boundary=0x006D0BBB}}
    active:=i8(a[q+0x19])>=0;code:=active?u32(0x1F56):u32(0x1F57)
    message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1})
    if !message.ok||message.boundary!=0{return message}
    if active{
     //006CDD50 flagFF skips captain replacement. FlagFE also returns
     //when the removed player is neither cached goalkeeper/captain.
     if a[0x9032+side*0xD0+0x17]==0&&(read_u32(a,0xF59E)==FIXTURE_BASE+u32(q)||read_u32(a,0xF5A2)==FIXTURE_BASE+u32(q)){return {ok=true,subject=p,boundary=0x006CDE77}}
     if !loop_coach_grid_remove(a,q){return {ok=true,subject=p,boundary=0x006CDD50}}
     a[q+0x1A]=a[q+0x19];a[q+0x19]=254
    }
    minute:=i32(i16(read_u16(a,0x8ED0)))/11
    period:=read_u16(a,0x8ED4)
    if minute<0||minute>127||(period!=495&&period!=990&&period!=1155&&period!=1320){return {ok=true,subject=p,boundary=0x006D0C78}}
    cap:i32=period==495?45:period==990?90:period==1155?105:120
    a[q+0x22]=u8(min(minute,cap))
    if read_u32(a,q+0x55)!=0{return {ok=true,subject=p,boundary=0x006D0D34}}
    a[q+0x1D]=0
    continue
   }
   draw,valid:=r.bounded(&s.model.random,table,4,s.model.precision);if !valid{return {subject=p}}
   if draw==0||read_u32(a,q+0x55)!=0 {
    // 00714D30 returns the stored player side byte.
    message:=loop_commentary_apply(s,table,p,{0x1F58,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1})
    if !message.ok||message.boundary!=0{return message}
   }
   if read_u32(a,q+0x55)!=0{return {ok=true,subject=p,boundary=0x006D0D34}}
   a[q+0x1D]=0
  }
  if changed {
   team:=0x9032+side*0xD0;coach_token:=read_u32(a,team+0x1B)
   human:=false
   if coach_token!=0 {
    coach,valid:=loop_record(a,coach_token,0x60);if !valid{return {subject=p}}
    id,limit:=read_u32(coach,0),read_u32(a,0xFF174)
    if transmute(i32)id>=transmute(i32)(limit-16)&&transmute(i32)id<transmute(i32)limit&&coach[0x5F]!=0 {
     flag,known:=loop_restart_notify_flag(s,id);if !known{return {ok=true,subject=p,boundary=0x006D0DCF}}
     human=flag==0
    }
   }
   if !human{
    if read_u32(a,0xFF324)<136{return {ok=true,subject=p,boundary=0x006D0E2D}}
    if a[team+0x17]==0{return {ok=true,subject=p,boundary=0x006D0E58}}
    selected:=loop_coach_prepare(s,table,side);if !selected.ok||selected.boundary!=0{return selected}
    put_u16(a,0x8ECC+side*2,read_u16(a,0x8ED0))
    refreshed:=loop_team_refresh(s,table,side);if !refreshed.ok||refreshed.boundary!=0{return refreshed}
    continue
   }
   if a[team+0x19]!=0{return {ok=true,subject=p,boundary=0x006D0DE6}}
  }
 }
 a[0x8EB5]=0
 return {ok=true,subject=p}
}
