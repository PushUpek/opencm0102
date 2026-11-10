package match

// 006C4820 own-end layout, before literal006CEB90(side,7,0).
loop_restart7_prepare :: proc(s:^Match_State,table:[]i32)->Loop_Off_Ball {
 a:=s.fixture.arena[:];side:=a[0x8EAE];if side>1{return {}};s.loop_restart7_side=side
 a[0xF5C6+int(side)*0x36]+=1
 carrier:=read_u32(a,0xF582);a[0x8EAE]=255
 if carrier!=0{return {ok=true,boundary=0x006F0970}}
 y:=i8(a[0x8EA8]);if !((side==0&&y<3)||(side==1&&y>8)){
  if read_u32(a,0xFF324)>=92&&a[0x8EB2]==6&&((side==1&&y<5)||(read_u32(a,0xFF324)>=110&&side==0&&y>6)){return loop_restart6_layout(s,table,side)}
  mode:=read_u32(a,0xFF324)
  if (side==0&&((mode>=63&&a[0x8EA7]==2&&y==3)||(mode>=110&&a[0x8EA7]<=8&&y<=6)))||(mode>=110&&a[0x8EB2]==6&&side==1&&y>=5&&y<=8){
   return loop_restart7_mid(s,table,side)
  }
  if mode>=110&&a[0x8EB2]==7 {
   a[0x8EA7]=u8(clamp(i8(a[0x8EA7]),0,8))
   a[0x8EA8]=u8(clamp(y,0,11))
   return loop_restart7_mid(s,table,side)
  }
  return {ok=true,boundary=0x006C486B}
 }
 for which in 0..<2{for slot in 0..<20{
  p:=PLAYERS+(which*20+slot)*STRIDE;role:=i8(a[p+0x19]);if role<0{continue}
  if role>10||a[p+0x27]>1{return {}}
  grid,ok:=loop_record(a,read_u32(a,0xF56E+int(a[p+0x27]==1)*4),2376);if !ok{return {}}
  target:=grid[int(role)*216+162];tx,ty:=i8(target&15),i8(target>>4)
  own:=which==int(side)
  if !own&&tx==i8(a[0x8EA7])&&ty==i8(a[0x8EA8]){
   if (side==0&&ty>=11)||(side==1&&ty>0){ty-=1}else{ty+=1}
  }
  moved:=grid_move(a,p,tx,ty);if !moved.ok||moved.fatal{return {}}
  if !update_y_max(a,0){return {}}
  offset,offset_ok:=goal_side_offset(a,p);if !offset_ok{return {}}
  if own&&(FIXTURE_BASE+u32(p)==read_u32(a,0xF582)||offset>=0){boundary,_,_,step_ok:=step_vertical(a,p,true);if !step_ok{return {}};if boundary!=0{return {ok=true,boundary=boundary}}}
  a[p+0x2B]=0
 }}
 s.loop_restart_selection_args={u32(side),u32(a[0x8EB2]),0}
 if read_u32(a,0xFF324)<48{return {ok=true,boundary=0x006C49DF}}
 return loop_restart7_taker(s,table)
}
