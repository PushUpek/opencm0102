package match
import g "../geometry"
import n "../numeric"
import r "../random"

// State 2 uses selector 54, state 4 uses 90, and states 6 and 7 use 55.
loop_dispatch_throwin_choice :: proc(s:^Match_State,table:[]i32,p:int,selector:u8=54,state6:bool=false)->Loop_Off_Ball {
 s.fixture.arena[0x8EB2]=0
 a:=s.fixture.arena[:];config:=s.loop_choice_context.model
 subject:=(p-PLAYERS)/STRIDE;if subject<0||subject>=40{return {subject=p}}
 for &player,j in config.players{
  q:=PLAYERS+j*STRIDE;copy(player.data[:],a[q:q+STRIDE])
  if pointer:=read_u32(a,q+0x6D);pointer!=0{aux,ok:=loop_record(a,pointer,70);if !ok{return {subject=p}};player.aux30=i8(aux[0x30]);player.aux3b=i8(aux[0x3B])}
 }
 for side in 0..<2 {
  roles,ok:=loop_record(a,read_u32(a,0x8EBC+side*4),22);if !ok{return {subject=p}}
  for &role,j in config.tactics[side]{role=read_u16(roles,j*2)}
  for &flags,j in config.flags[side]{at:=0xAA6D+side*0x18E3+(j-128)*8;flags=u64(read_u32(a,at))|u64(read_u32(a,at+4))<<32}
  config.match_tactics[side]=read_u32(a,0x9766+side*0x18E3)
  meta,meta_ok:=loop_record(a,read_u32(a,0x4792),80);if !meta_ok{return {subject=p}}
  config.external[side].mode=i32(meta[0x40+side]==0)
 }
 cells:=arena_cells(a);if !cells.ok{return {subject=p}};config.cells=cells.cells
 config.subject=u8(subject);config.match_side=a[0x8EAE];config.state=i8(a[0x8EA9]);config.line_af=a[0x8EAF];config.line_b0=a[0x8EB0];config.match_angle=i16(read_u16(a,0x8ED8));config.angles=s.model.angles
 source:=s.loop_choice_context.sources[subject];if !source.present{return {subject=p}}
 config.class_present=source.class_present;config.class_id=source.class_id;config.source_trait=source.source_trait;config.relations=source.relations
 config.random=s.model.random;config.precision=s.model.precision

 config.source_x=i8(a[0x8EA7]);config.source_y=i8(a[0x8EA8]);config.selector=i8(selector);config.initial_outputs={}
 result,ok:=g.choice_caller(config,table);if !ok{return {subject=p}}
 s.model.random=result.random;a[0x8EB2]=result.match_flag
 token:=result.best.candidate_token;pointer:=u32(0)
 if token!=0{if token>40{return {subject=p}};pointer=FIXTURE_BASE+PLAYERS+(token-1)*STRIDE}
 s.loop_restart_choice_score=result.best.score
 s.loop_restart_choice={pointer,u32(result.best.outputs[0]),u32(result.best.outputs[1]),u32(result.best.outputs[2]),u32(result.best.outputs[3])}
 if selector==52 {
  tx,ty:=u32(result.best.outputs[2]),u32(result.best.outputs[3])
  if pointer==0 {
   offset,valid:=r.bounded(&s.model.random,table,3,s.model.precision);if !valid{return {subject=p}}
   tx=u32(5-offset);ty=a[p+0x27]==0?11:0
  }
  put_u16(a,p+0x198,52)
  busy:=cleanup_entry_busy(a,p);if !busy.ok{return {subject=p}}
  s.loop_action_args={u32(a[p+0x102]),u32(a[p+0x103]),52,u32(result.best.outputs[1]),pointer,tx,ty}
  caller:=s.loop_accept_caller;s.loop_accept_caller=0x00710B7C;defer {s.loop_accept_caller=caller}
  return loop_accept_prepare(s,table,p)
 }
 if selector==90 {
  tx,ty:=u32(result.best.outputs[2]),u32(result.best.outputs[3])
  if pointer==0||result.best.score<2000 {
   x,valid:=r.bounded(&s.model.random,table,7,s.model.precision);if !valid{return {subject=p}}
   y,valid_y:=r.bounded(&s.model.random,table,3,s.model.precision);if !valid_y{return {subject=p}}
   pointer=0;tx=u32(7-x);ty=u32(a[p+0x27]==0?6+y:5-y)
  }
  put_u16(a,p+0x198,90)
  a[p+0x2B]+=1
  s.loop_action_args={u32(a[p+0x102]),u32(a[p+0x103]),90,u32(result.best.outputs[1]),pointer,tx,ty}
  caller:=s.loop_accept_caller;s.loop_accept_caller=0x00710D0C;defer {s.loop_accept_caller=caller}
  return loop_accept_prepare(s,table,p)
 }
 if selector==55{
  mode:=read_u32(a,0xFF324)
  if state6&&mode==95{return {ok=true,subject=p,boundary=0x00710F26}}
  if mode<51{return {ok=true,subject=p,boundary=0x00710DAF}}
  tx,ty:=u32(result.best.outputs[2]),u32(result.best.outputs[3])
  if pointer==0||result.best.score<2000{pointer=0;tx=4;ty=u32(u8(a[p+0x27]==0?i8(a[0x8EAF])-2:i8(a[0x8EB0])+2))}
  put_u16(a,p+0x198,55)
  s.loop_action_args={u32(a[p+0x102]),u32(a[p+0x103]),55,u32(result.best.outputs[1]),pointer,tx,ty}
  if state6&&mode==96{return {ok=true,subject=p,boundary=0x00710F81}}
  if mode<52{return {ok=true,subject=p,boundary=0x00710E0A}}
  busy:=cleanup_entry_busy(a,p);if !busy.ok{return {subject=p}}
  caller:=s.loop_accept_caller;s.loop_accept_caller=state6?0x00710F81:0x00710E0A;defer {s.loop_accept_caller=caller}
  return loop_accept_prepare(s,table,p)
 }
 if s.loop_checkpoint==0x00710BD1||read_u32(a,0xFF320)<4{return {ok=true,subject=p,boundary=0x00710BD1}}
 if pointer==0{return {ok=true,subject=p,boundary=0x00710BD7}}
 put_u16(a,p+0x198,54)
 busy:=cleanup_entry_busy(a,p);if !busy.ok{return {subject=p}}
 s.loop_action_args={u32(a[p+0x102]),u32(a[p+0x103]),54,s.loop_restart_choice[2],pointer,s.loop_restart_choice[3],s.loop_restart_choice[4]}
 caller:=s.loop_accept_caller;s.loop_accept_caller=0x00710C4F;defer {s.loop_accept_caller=caller}
 return loop_accept_prepare(s,table,p)
}

// 00710E14..00710EE2: close free-kick shot gate before selector 55.
loop_dispatch_free_kick :: proc(s:^Match_State,table:[]i32,p:int,distance:f32)->Loop_Off_Ball {
 a:=s.fixture.arena[:];a[0x8EB2]=0
 ability,valid:=n.sb_f32(read_u32(a,p+0xA1));if !valid{return {subject=p}}
 bound:=n.sb_ftol(n.sb_add(ability,n.sb_int(20),s.model.precision))
 draw,ok:=r.bounded(&s.model.random,table,bound,s.model.precision);if !ok{return {subject=p}}
 strength:=(draw+i32(i8(a[p+0x109])))/3
 if f64(strength)>f64(distance){
  if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x00710E8E{return {ok=true,subject=p,boundary=0x00710E8E}}
  return loop_dispatch_free_shot(s,table,p)
 }
 return loop_dispatch_throwin_choice(s,table,p,55,true)
}

// 00710E8E..00710EDD: the established shot helper, action53, then
// the ordinary mode1 shot commit. The rare mode6 route remains explicit.
loop_dispatch_free_shot :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];side:=a[p+0x27];end:=side==0?i8(11):i8(0)
 a[0x8EB1]=6
 keeper,valid:=loop_keeper_input(a);if !valid{return {subject=p}}
 scored,ok:=g.shot_score({selection={players=keeper.players,tactics=keeper.tactics,cached=keeper.cached,subject=u8((p-PLAYERS)/STRIDE),action=53,match_state=i8(a[0x8EA9]),random=s.model.random,precision=s.model.precision},weather=i8(a[0x4756]),pitch=i8(a[1])},table)
 if !ok{return {subject=p}}
 loop_keeper_store(a,&scored.selection.keeper);s.model.random=scored.selection.random
 s.loop_dispatch_frame[0x88]=53;put_u16(s.loop_dispatch_frame[:],0x64,scored.selection.message)
 draw,known:=r.bounded(&s.model.random,table,100,s.model.precision);if !known{return {subject=p}}
 if draw==0{return {ok=true,subject=p,boundary=0x00710EC4}}
 // 00710ED3: the nonzero 00710EB1 roll passes 1 as argument 4 of 00702050.
 return loop_dispatch_shot_commit(s,table,p,end,53,i32(scored.score),1)
}
