package match
import g "../geometry"
import r "../random"

// Resume the existing complete post-direction module from raw caller values.
loop_dribble_contest :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];selected:=s.loop_dribble_selected;target:=selected[0]
 q:=int(target-FIXTURE_BASE);if q<PLAYERS||q+STRIDE>len(a){return {subject=p}}
 players:[2][446]u8;copy(players[0][:],a[p:p+STRIDE]);copy(players[1][:],a[q:q+STRIDE])
 staff,staff_ok:=loop_record(a,read_u32(a,p+0x69),0x5E);if !staff_ok{return {subject=p}}
 ctx:=g.Action_Post_Direction_Context{stop_before_direction=true,mode=a[0x8EBB],target_increment=u8(selected[5]),roster_base=FIXTURE_BASE+PLAYERS}
 for &player,j in ctx.roster{copy(player[:],a[PLAYERS+j*STRIDE:PLAYERS+(j+1)*STRIDE])}
 for side in 0..<2{roles,ok:=loop_record(a,read_u32(a,0x8EBC+side*4),22);if !ok{return {subject=p}};for j in 0..<11{ctx.tactics[side][j]=read_u16(roles,j*2)}}
 config:=g.Action_Post_Route_Input{players=players,tokens={FIXTURE_BASE+u32(p),target},winner_score=i16(selected[1]),command=i8(selected[2]),bp=s.loop_dribble_values[3],flag1c=u8(selected[3]),argument=0,counters={a[0x8D46],a[0x8D47]},match_side=a[0x8EAB],phase=i8(a[0x8EA9]),commentary_context=read_u32(a,0x8F7A),staff5d=i8(staff[0x5D]),random=s.model.random,precision=s.model.precision}
 s.loop_dribble_direction_args={target,FIXTURE_BASE+u32(p),u32(u8(config.command)),0xFFFFFFFF,u32(config.flag1c)}
 mode:=read_u32(a,0xFF324)
 if mode>=110||mode>=57&&config.command==33{
  full,valid:=loop_dribble_direction_input(s,p);if !valid{return {subject=p}}
  ctx.full=full;ctx.direction=full.prefix;ctx.stop_before_direction=false
 }
 result,ok:=g.action_post_direction(config,ctx,table);if !ok{return {subject=p}};route:=result.route
 copy(a[p:p+STRIDE],route.players[0][:]);copy(a[q:q+STRIDE],route.players[1][:]);s.model.random=route.random
 a[0x8D46]=route.counters[0];a[0x8D47]=route.counters[1];a[0x8EAB]=route.match_side
 if result.direction_called{copy(a[0x475A:0x476A],result.complete.prefix.phase[:]);put_u16(a,0xF5BA,u16(result.complete.prefix.balance))}
 if route.returned{put_u16(a,p+0x198,16);return loop_dispatch_finish(s,p)}
 if route.boundary==0x0070EF71&&mode>=110{return loop_dribble_apply(s,table,p,q,config.command,result)}
 if route.boundary==0x0070EE2E{s.loop_dribble_direction_args={target,FIXTURE_BASE+u32(p),u32(u8(config.command)),0xFFFFFFFF,u32(config.flag1c)};if read_u32(a,0xFF324)>=56&&config.command==33{return loop_dribble_direction_return(s,table,p)};return {ok=true,subject=p,boundary=route.boundary}}
 if route.boundary==0x0070FBCC{
  s.loop_action_message={route.args[0],FIXTURE_BASE,u32(u8(route.args[2])),u32(u8(route.args[3])),u32(u8(route.args[4])),u32(u8(route.args[5])),route.args[6],1}
  if read_u32(a,0xFF324)<58{return {ok=true,subject=p,boundary=route.boundary}}
  message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
  if !set_carrier(a,q){return {subject=p}}
  value:=i16(u16(selected[1])-u16(config.bp)-200)
  put_u16(a,q+0x19C,u16(clamp(value,i16(-200),i16(200))))
  if read_u32(a,0xFF324)<59{return {ok=true,subject=p,boundary=0x0070FC0A}}
  return loop_contest_ball(s,table,p,q,u8(config.command))
 }
 if route.boundary!=0x0071024E{return {ok=true,subject=p,boundary=route.boundary}}
 s.loop_action_message={route.args[0],FIXTURE_BASE,u32(u8(route.args[2])),u32(u8(route.args[3])),u32(u8(route.args[4])),u32(u8(route.args[5])),route.args[6],1}
 message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
 a[0x8EA9]=0;put_u16(a,p+0x198,16)
 return loop_dispatch_finish(s,p)
}

// 0070EF71: apply the actual direction outputs before choosing foul commentary.
loop_dribble_apply :: proc(s:^Match_State,table:[]i32,p,q:int,command:i8,direction:g.Action_Post_Direction_Result)->Loop_Off_Ball {
 a:=s.fixture.arena[:];args:=direction.outgoing_args
 input:=g.Action_Direction_Apply_Input{tokens={FIXTURE_BASE+u32(q),FIXTURE_BASE+u32(p)},
  flag=direction.complete.value,score=i8(args[4]),kind=u8(args[3]),special=u8(args[5]),extra=u8(args[7]),
  match_present=read_u32(a,0xF5B2)!=0,match_mode=a[0x8EB3],clock=i16(read_u16(a,0x8ED0)),
  counters={a[0xF5C9],a[0xF5FF]},random=s.model.random,precision=s.model.precision}
 copy(input.players[0][:],a[q:q+STRIDE]);copy(input.players[1][:],a[p:p+STRIDE])
 applied,ok:=g.action_direction_apply(input,table);if !ok{return {subject=p}}
 copy(a[q:q+STRIDE],applied.players[0][:]);copy(a[p:p+STRIDE],applied.players[1][:])
 a[0xF5C9]=applied.counters[0];a[0xF5FF]=applied.counters[1];s.model.random=applied.random
 code:=u32(0x1FE9)
 switch command {
 case 1: code=0x1FF1
 case 12: code=0x1FF4
 case 19,33: code=0x1FEE
 case 21: code=0x1FF0
 case 34: code=0x1FF2
 case 41: code=0x1FEF
 case 42,43,44: code=0x1FEB+u32(command-42)
 case 45: code=0x1FEA
 case 46: code=0x1FF3
 }
 side:=a[p+0x27]
 s.loop_action_message={code,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),u32(a[p+0x2E]),u32(side),0,1}
 message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
 secondary:=u32(0)
 switch applied.flag {
 case 2: secondary=0x1FF9
 case 3: secondary=0x1FF7
 case 4: secondary=0x1FF8
 case 5: secondary=0x1FF6
 case:
  draw,valid:=r.bounded(&s.model.random,table,7,s.model.precision);if !valid{return {subject=p}}
  if i32(input.score)>draw+2{secondary=0x210A}
 }
 if applied.flag==7{a[0x8EB2]=7
 }else if !g.position_box_target(u8(side==0),i8(a[p+0x102]),i8(a[p+0x103])){a[0x8EB2]=6
 }else{return {ok=true,subject=p,boundary=0x0070F2C4}}
 a[0x8EA7]=a[p+0x102];a[0x8EA8]=a[p+0x103];a[0x8EAE]=side;put_u32(a,0xF582,0)
 if secondary!=0 {
  if (command==44||command==47)&&input.extra!=0{return {ok=true,subject=p,boundary=0x0070F273}}
  draw,valid:=r.bounded(&s.model.random,table,4,s.model.precision);if !valid{return {subject=p}}
  if draw==0 {
   first,first_ok:=r.bounded(&s.model.random,table,i32(input.score),s.model.precision)
   second,second_ok:=r.bounded(&s.model.random,table,20,s.model.precision)
   if !first_ok||!second_ok{return {subject=p}}
   if first>second {
    meta,meta_ok:=loop_record(a,read_u32(a,0x4792),0x24);if !meta_ok{return {subject=p}}
    club,club_ok:=loop_record(a,read_u32(meta,0x1C+int(side)*4),0x57);if !club_ok{return {subject=p}}
    if token:=read_u32(club,0x53);token!=0 {
     nation,nation_ok:=loop_record(a,token,0x78)
     if !nation_ok||read_u32(a,0xFF260)!=0x31444C57{return {ok=true,subject=p,boundary=0x0070F3DF}}
     if nation[0x77]==8 {
      message=loop_commentary_apply(s,table,p,{0x20F5,FIXTURE_BASE,0,0,255,255,0,1})
      if !message.ok||message.boundary!=0{return message}
     }
    }
   }
   message=loop_commentary_apply(s,table,p,{0x2109,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1})
   if !message.ok||message.boundary!=0{return message}
  }
  s.loop_action_message={secondary,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),255,255,0,1}
  message=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
  if applied.flag>=3&&applied.flag<=6{return {ok=true,subject=p,boundary=0x006CDA20}}
 }
 taker:=-1
 if applied.flag==7 {
  if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x0070F492{return {ok=true,subject=p,boundary=0x0070F492}}
  best,boundary,ok:=loop_kind7_select_taker(s,side)
  if !ok||boundary!=0{return {ok=ok,subject=p,boundary=boundary}}
  if best!=0{taker=best}
 }else{
  best,selection:=loop_free_kick_taker(s,p,true);if !selection.ok||selection.boundary!=0{return selection}
  taker=best
 }
 taker_code:=applied.flag==7&&taker>=0?u32(0x21E2):u32(0x1F79)
 taker_actor:=applied.flag==7&&taker>=0?u32(a[taker+0x2E]):u32(255)
 s.loop_action_message={taker_code,FIXTURE_BASE,taker_actor,u32(side),255,255,0,1}
 message=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 goal_area:=x>=2&&x<=6&&(side==0&&y>=10&&y<=11||side==1&&y>=0&&y<=1)
 if taker>=0&&input.extra==0&&((side==1&&y<4)||(side==0&&y>7))&&!(applied.flag==7&&goal_area){
  code:=applied.flag==7?u32(0x21E1):(x<2||x>6?u32(0x21DF):u32(0x21E0))
  s.loop_action_message={code,FIXTURE_BASE,u32(a[taker+0x2E]),u32(side),255,255,0,1}
  message=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
 }
 if !g.action_post_special(command){
  foul:=loop_dribble_foul_tail(s,table,p,q,input.extra,applied.flag,applied.float_bits)
  if !foul.ok||foul.boundary!=0{return foul}
 }
 put_u16(a,q+0x35,read_u16(a,q+0x35)-25)
 put_u16(a,p+0x198,16)
 return loop_dispatch_finish(s,p)
}
