package match
import g "../geometry"
import n "../numeric"
import r "../random"
import rec "../records"

// 006F7B20: the nonzero first direction result applies the shared
// 006CFCD0 direction effect and emits the command-specific commentary
// before the state 7/6/5 move. 006CEB90 selects the taker for the
// continuation; the 006CF556 restart branch does not apply here.
loop_receive_apply :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];v:=s.loop_receive_selected;q:=int(v[0]-FIXTURE_BASE);values:=s.loop_receive_direction_values
 input:=g.Action_Direction_Apply_Input{
  tokens={v[0],FIXTURE_BASE+u32(p)},
  flag=u8(s.loop_receive_direction_result),kind=values[0],score=i8(values[1]),
  special=values[2],extra=0,
  match_present=read_u32(a,0xF5B2)!=0,match_mode=a[0x8EB3],
  clock=i16(read_u16(a,0x8ED0)),counters={a[0xF5C9],a[0xF5FF]},
  random=s.model.random,precision=s.model.precision,
 }
 copy(input.players[0][:],a[q:q+STRIDE]);copy(input.players[1][:],a[p:p+STRIDE])
 result,valid:=g.action_direction_apply(input,table);if !valid{return {subject=p}}
 copy(a[q:q+STRIDE],result.players[0][:]);copy(a[p:p+STRIDE],result.players[1][:])
 a[0xF5C9]=result.counters[0];a[0xF5FF]=result.counters[1];s.model.random=result.random
 code:=u32(0x1FE9)
 switch u8(v[2]) {
 case 1:code=0x1FF1
 case 12:code=0x1FF4
 case 19,33:code=0x1FEE
 case 21:code=0x1FF0
 case 34:code=0x1FF2
 case 41:code=0x1FEF
 case 42:code=0x1FEB
 case 43:code=0x1FEC
 case 44:code=0x1FED
 case 45:code=0x1FEA
 case 46,56:code=0x1FF3
 }
 s.loop_action_message={code,FIXTURE_BASE,u32(a[q+0x2E]),u32(a[q+0x27]),u32(a[p+0x2E]),u32(a[p+0x27]),0,1}
 message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
 secondary:=u32(0xFFFFFFFF)
 switch result.flag {
 case 2:secondary=0x1FF9
 case 3:secondary=0x1FF7
 case 4:secondary=0x1FF8
 case 5:secondary=0x1FF6
 case:
  draw,ok:=r.bounded(&s.model.random,table,7,s.model.precision);if !ok{return {subject=p}}
  score_byte:=read_u32(a,0xFF324)>=157?i32(i8(values[1])):i32(i8(v[5]))
  if score_byte>draw+2{secondary=0x210A}
 }
 penalty:=false
 if result.flag==7 {a[0x8EB2]=7
 }else{
  if read_u32(a,0xFF324)<110{return {ok=true,subject=p,boundary=0x006F7B20}}
  if g.position_box_target(u8(a[p+0x27]==0),i8(a[p+0x102]),i8(a[p+0x103])){
   if read_u32(a,0xFF324)<157||s.loop_checkpoint==0x006F7EA1{return {ok=true,subject=p,boundary=0x006F7EA1}}
   penalty=true;step:=loop_penalty_area(s,table,p,q,secondary);if !step.ok||step.boundary!=0{return step}
  }else{a[0x8EB2]=6}
 }
 a[0x8EA7]=a[p+0x102];a[0x8EA8]=a[p+0x103];a[0x8EAE]=a[p+0x27];put_u32(a,0xF582,0)
 if penalty{notice:=loop_commentary_apply(s,table,p,{0x1F7A,FIXTURE_BASE,255,u32(a[p+0x27]),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}}
 if secondary!=0xFFFFFFFF{
  // 006F7E2A: the notice block is fully modelled; the capture-capability
  // clause was conservative and blocked support-111 windows.
  if (result.flag!=2&&(read_u32(a,0xFF324)<157||secondary!=0x210A))||s.loop_checkpoint==0x006F7E2A{return {ok=true,subject=p,boundary=0x006F7E2A}}
  if penalty&&(v[2]==44||v[2]==47)&&values[2]!=0{a[q+0x16]=1}
  notice:=loop_receive_secondary_notice(s,table,p,q,secondary)
  if !notice.ok||notice.boundary!=0{return notice}
 }
 if !penalty{
 best,boundary,ok:=loop_kind7_select_taker(s,a[p+0x27]);if !ok{return {subject=p}}
 if boundary!=0{return {ok=true,subject=p,boundary=boundary}}
 code2:=u32(0x1F79);actor,side2:=u32(255),u32(a[p+0x27])
 if best!=0&&result.flag==7{code2=0x21E2;actor=u32(a[best+0x2E])}
 s.loop_action_message={code2,FIXTURE_BASE,actor,side2,255,255,0,1}
 queued:=loop_commentary_apply(s,table,p,s.loop_action_message);if !queued.ok||queued.boundary!=0{return queued}
 // 006F810D: the follow-up uses the receiver's location.
 x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 side:=a[p+0x27]
 advanced:=side==0&&y>7||side==1&&y<4
 goal_area:=x>=2&&x<=6&&(side==0&&y>=10&&y<=11||side==1&&y>=0&&y<=1)
 if best!=0 && i8(values[2])==0 && advanced && !(result.flag==7&&goal_area) {
  follow_code:=result.flag==7?u32(0x21E1):(x<2||x>6?u32(0x21DF):u32(0x21E0))
  s.loop_action_message={follow_code,FIXTURE_BASE,u32(a[best+0x2E]),side2,255,255,0,1}
  follow:=loop_commentary_apply(s,table,p,s.loop_action_message);if !follow.ok||follow.boundary!=0{return follow}
 }
 }
 // 006F8229 classifies the defender's command before the energy write.
 if !g.action_post_special(i8(v[2])){
  if s.loop_checkpoint==0x006F8236{return {ok=true,subject=p,boundary=0x006F8236}}
  // 006F809F overwrites local54 with the restart kind before the tail.
  tail:=loop_dribble_foul_tail(s,table,p,q,values[2],penalty?result.flag:a[0x8EB2],result.float_bits,penalty)
  if !tail.ok||tail.boundary!=0{return tail}
 }
 put_u16(a,q+0x35,read_u16(a,q+0x35)-25)
 return {ok=true,subject=p}
}

// 006CEB90 case 6/7 close-range selection. The set-piece taker group is
// read from the captured manager table; 00897990 itself is not executed.
loop_kind7_select_taker :: proc(s:^Match_State,side:u8)->(best:int,boundary:u32,ok:bool) {
 a:=s.fixture.arena[:];x,y:=i8(a[0x8EA7]),i8(a[0x8EA8]);kind:=a[0x8EB2]
 if side>1||x<0||x>8||(kind!=7&&kind!=6)||((side==0&&y<=1)||(side==1&&y>=10)){return 0,0,true}
 if (x<2||x>6)&&read_u32(a,0xFF324)<135{return 0,0x006CF4D7,true}
 distance,valid:=g.pitch_distance(x,y,4,side==0?i8(11):i8(0));if !valid{return 0,0,false}
 d,ok2:=n.sb_f32(transmute(u32)distance);if !ok2{return 0,0,false}
 //006CF1FA..006CF20C: wide positions bypass the close central ranking.
 close:=(read_u32(a,0xFF324)<137||(x>=2&&x<=6))&&n.sb_compare(d,n.sb_f64(0x4010666666666666))<0
 taker:[2]i32={-1,-1}
 if close {
  meta,meta_ok:=loop_record(a,read_u32(a,0x4792),0x42);if !meta_ok{return 0,0,false}
  query:=s.loop_choice_context.model.external[side]
  query.mode=i32(meta[0x40+side]==0);query.selector=0
  row,found:=rec.external_lookup(query);if !found{return 0,0,false}
  if row.index>=0 {
   takers:=s.loop_choice_context.free_kick_takers
   if int(row.index)>=len(takers){return 0,0x00897990,true}
   base:=side==0&&x<4||side==1&&x>4
   taker={takers[row.index][base?0:2],takers[row.index][base?1:3]}
  }
 }
 best=-1;score:=i16(-1);keeper:=read_u32(a,0xF59E+int(side)*4);pc:=s.model.precision
 for slot in 0..<20{
  z:=PLAYERS+(int(side)*20+slot)*STRIDE
  if i8(a[z+0x19])<0||FIXTURE_BASE+u32(z)==keeper{continue}
  if i8(a[z+0x19])>10||read_u32(a,z+0x6D)==0{a[z+0x19]=255;continue}
  value:i16
  if close {
   staff,staff_ok:=loop_record(a,read_u32(a,z+0x69),0x19);if !staff_ok{return 0,0,false}
   id:=read_u32(staff,0)
   if id!=0&&i32(id)==taker[0]{value=10000
   }else if id!=0&&i32(id)==taker[1]{value=9000
   }else{
    aux,aux_ok:=loop_record(a,read_u32(a,z+0x6D),0x2A);if !aux_ok{return 0,0,false}
    value=i16(i8(aux[0x29]))*5+i16(i8(a[z+0x109]))*2
    if value>0 {
     age:=i8(staff[0x18])
     if age<24 {factor:=age<20?n.sb_f64(0x3feb333333333333):n.sb_f64(0x3fee666666666666);value=i16(n.sb_ftol(n.sb_mul(n.sb_int(i32(value)),factor,pc)))}
     factor:=n.sb_add(n.sb_mul(n.sb_int(i32(i16(read_u16(aux,0xB)))),n.sb_f64(0x3efa36e2eb1c432d),pc),n.sb_f64(0x3fe8000000000000),pc)
     value=i16(n.sb_ftol(n.sb_mul(factor,n.sb_int(i32(value)),pc)))
    }
   }
  }else if (x<2||x>6)&&n.sb_compare(d,n.sb_f64(0x4018666666666666))<0{
   //006CF53E: wide free kick within6.1 cells uses twice crossing,
   //less half the marking/distance attribute, before signed16 selection.
   crossing,known:=n.sb_f32(read_u32(a,z+0xA1));marking,valid:=n.sb_f32(read_u32(a,z+0xAD));if !known||!valid{return 0,0,false}
   value=i16(n.sb_ftol(n.sb_sub(n.sb_add(crossing,crossing,pc),n.sb_mul(marking,n.sb_f64(0x3FE0000000000000),pc),pc)))
  }else{
   distance2,valid2:=g.pitch_distance(i8(a[z+0x102]),i8(a[z+0x103]),x,y);if !valid2{return 0,0,false}
   raw,raw_ok:=n.sb_f32(transmute(u32)distance2);ability,ability_ok:=n.sb_f32(read_u32(a,z+0xA1));if !raw_ok||!ability_ok{return 0,0,false}
   value=i16(n.sb_ftol(n.sb_sub(ability,n.sb_mul(raw,raw,pc),pc)))
  }
  if best<0||value>score{best=z;score=value}
 }
 if best<0{return 0,0x006CF66F,true}
 return best,0,true
}
