package match
import g "../geometry"
import n "../numeric"
import r "../random"

// No opponent: 006F0E7A -> 006F1EA2 -> 006F283A, reached command-15 recovery.
loop_carrier_outcome :: proc(s:^Match_State,table:[]i32,p:int) -> Loop_Off_Ball {

 a:=s.fixture.arena[:];pc:=s.model.precision
 action:=read_u16(a,p+0x198)
 if action!=15&&action!=16&&action!=17&&action!=18&&role_query(a,0,p)!=1{
  draw,ok:=r.bounded(&s.model.random,table,20,pc);if !ok{return {subject=p}}
  if draw==0{
   message:=loop_carrier_position_message(s,table,p)
   if !message.ok||message.boundary!=0{return message}
  }
 }
 if a[p+0x1D]!=0{return {ok=true,subject=p,boundary=0x006F39AF}}
 score:=i16(s.loop_carrier_values[1])
 if score<1&&!(read_u32(a,0xFF324)>=156&&s.loop_carrier_args[5]==4) {
  field,valid:=n.sb_f32(read_u32(a,p+0xE5));if !valid{return {subject=p}}
  bound:=n.sb_ftol(n.sb_add(n.sb_mul(field,n.sb_int(5),pc),n.sb_int(75),pc))
  draw,ok:=r.bounded(&s.model.random,table,bound,pc);if !ok{return {subject=p}}
  if draw==0{return {ok=true,subject=p,boundary=0x006F39AF}}
 }
 shared:=loop_carrier_advantage(s,table,p,score)
 if !shared.ok||shared.boundary!=0{return shared}
 side:=a[p+0x27]
 put_u16(a,p+0x35,read_u16(a,p+0x35)+9)
 put_u32(a,0x4782,read_u32(a,0x4782)+36);put_u32(a,0x4786,read_u32(a,0x4786)+36);a[0x8EA9]=0
 if s.loop_carrier_scoped&&s.loop_carrier_values[2]==17{return loop_carrier17_message(s,table,p)}
 if read_u32(a,0xFF324)>=110&&s.loop_carrier_values[2]==18{return loop_carrier17_message(s,table,p)}
 s.loop_action_message={0x1F48,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1}
 if s.loop_checkpoint==0x006F39A5{return {ok=true,subject=p,boundary=0x006F39A5}}
 message:=loop_commentary_apply(s,table,p,s.loop_action_message)
 if !message.ok||message.boundary!=0{return message}
 return {ok=true,subject=p,boundary=0x006F3A67}
}

// 006F0ED5 computes the same positional message as the acceptance caller.
loop_carrier_position_message :: proc(s:^Match_State,table:[]i32,p:int) -> Loop_Off_Ball {

 a:=s.fixture.arena[:];side:=a[p+0x27];if side>1{return {subject=p}}
 if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x006F0ED5{return {ok=true,subject=p,boundary=0x006F0ED5}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 distance,known:=g.pitch_distance(x,y,4,side==0?i8(11):i8(0));if !known{return {subject=p}}
 value,valid:=n.sb_f32(transmute(u32)distance);if !valid{return {subject=p}}
 pc:=s.model.precision
 phase:=i32(i8(n.sb_ftol(n.sb_add(n.sb_mul(value,n.sb_int(9),pc),n.sb_f64(0x4004000000000000),pc))))/5*5
 code,ok:=loop_position_message_code(s,table,side,x,y);if !ok{return {subject=p}}
 if code==0{return {ok=true,subject=p}}
 s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,u32(max(1,phase)),1}
 return loop_commentary_apply(s,table,p,s.loop_action_message)
}

// 006F283A..006F2A65 runs for both an absent and an outscored opponent.
loop_carrier_advantage :: proc(s:^Match_State,table:[]i32,p:int,score:i16) -> Loop_Off_Ball {

 a:=s.fixture.arena[:];pc:=s.model.precision
 side:=a[p+0x27];if side>1{return {subject=p}}
 x,y:=i8(a[p+0x102]),i8(a[p+0x103])
 if !g.position_box_target(u8(side==0),x,y){
  draw,ok:=r.bounded(&s.model.random,table,i32(i16(read_u16(a,p+0x31))),pc);if !ok{return {subject=p}}
  if draw< -10{
   if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x006F2893{return {ok=true,subject=p,boundary=0x006F2893}}
   staff,known:=loop_record(a,read_u32(a,p+0x69),0x5E);if !known{return {subject=p}}
   reserve,valid:=n.carrier_advantage_reserve(read_u32(a,p+0x1A2),i8(staff[0x5D]),pc);if !valid{return {subject=p}}
   put_u32(a,p+0x1A2,reserve)
   message:=loop_commentary_apply(s,table,p,{0x211D,FIXTURE_BASE,255,u32(side==0),255,255,0,1})
   if !message.ok||message.boundary!=0{return message}
  }
 }
 a[0x8EAB]=side;a[0x8D46+int(side)]+=1
 if i8(a[0x8D46+int(side==0)])>0{a[0x8D46+int(side==0)]-=10}
 a[0x8D46+int(side)]+=5
 first,first_ok:=n.sb_f32(read_u32(a,p+0xE5));second,second_ok:=n.sb_f32(read_u32(a,p+0x95));if !first_ok||!second_ok{return {subject=p}}
 opponent:=max(i32(250),i32(i16(s.loop_carrier_selected[1]))+50)
 value:=n.sb_add(n.sb_int(i32(score)-i32(i16(opponent))),n.sb_mul(first,second,pc),pc)
 // x87 compares zero against the value and caps a positive delta at zero.
 if n.sb_compare(value,n.sb_int(0))>0{value=n.sb_int(0)}
 delta:=i16(read_u16(a,p+0x19C)+u16(n.sb_ftol(value)));put_u16(a,p+0x19C,u16(clamp(delta,-200,200)))
 cell,valid:=grid_cell(a,0,x,y);if !valid{return {subject=p}}
 if a[cell+0x58+int(side==0)]==0{delta=i16(read_u16(a,p+0x19C)+50);put_u16(a,p+0x19C,u16(clamp(delta,-200,200)))}
 return {ok=true,subject=p}
}

// NULL opponent, command17/18, zero extra context/mode. Classify the commentary
// from actual next-cell geometry; nonzero companion context stays a boundary.
loop_carrier17_message :: proc(s:^Match_State,table:[]i32,p:int) -> Loop_Off_Ball {

 a:=s.fixture.arena[:];side:=a[p+0x27];x,y:=i8(a[p+0x102]),i8(a[p+0x103]);tx,ty:=s.loop_move[0],s.loop_move[1]
 command18:=s.loop_carrier_values[2]==18
 live:=read_u32(a,0xFF324)>=110
 if s.loop_carrier_selected[0]!=0||((command18||read_u32(a,0xFF324)<156)&&(s.loop_carrier_args[4]!=0||s.loop_carrier_args[5]!=0)){return {ok=true,subject=p,boundary=command18?u32(0x006F2EAC):u32(0x006F320E)}}
 outside:=tx<2||tx>6
 target_box:=g.position_box_target(u8(side==0),tx,ty)
 source_box:=g.position_box_target(u8(side==0),x,y)
 if !command18&&read_u32(a,0xFF324)>=156 {
  arg4:=s.loop_carrier_args[4]!=0
  if source_box||g.position_half(side,y){arg4=false}
  if s.loop_carrier_args[5]==4 {
   early_code:=read_u16(a,p+0x198)==15?u32(0x20D2):u32(0x2009)
   s.loop_action_message={early_code,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1}
   message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
   return {ok=true,subject=p,boundary=0x006F3A67}
  }
  if arg4 {
   dist,dist_ok:=loop_selected_minimum(a,int(side==0),x,y);if !dist_ok{return {subject=p}}
   val,val_ok:=n.sb_f32(transmute(u32)dist);if !val_ok{return {subject=p}}
   if n.sb_compare(val,n.sb_f64(0x3FF8000000000000))>0 {
    early_code:=read_u32(a,0x9766+int(side==0)*0x18E3)&0x400!=0?u32(0x20DE):u32(0x1F45)
    s.loop_action_message={early_code,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1}
    message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
    return {ok=true,subject=p,boundary=0x006F3A67}
   }
  }
 }
 code,caller:=u32(0),u32(0)
 other_player,other_side:=u32(255),u32(255)
 if target_box&&!source_box {code=0x1F50;caller=0x006F35B6
 }else if outside&&((side==0&&ty==11&&y<ty)||(side==1&&ty==0&&y>0)){code=0x2156;caller=0x006F361C
 }else if (side==0&&ty==6&&y<ty)||(side==1&&ty==5&&y>ty){code=0x1F51;caller=0x006F3668
 }else if ((side==1&&y>=6)||(side==0&&y<6))&&((side==0&&ty<y)||(side==1&&ty>y)){code=0x1F54;caller=0x006F36BD
 }else if ((side==1&&y<3)||(side==0&&y>8))&&(x<2||x>6)&&!outside{code=0x1F4E;caller=0x006F371F
 }else if outside&&((side==0&&tx<x&&tx<2)||(side==1&&tx>x&&tx>6)){code=0x1F52;caller=0x006F3780
 }else if outside&&((side==0&&tx>x&&tx>6)||(side==1&&tx<x&&tx<2)){code=0x1F53;caller=0x006F37E1
 }else{
  if token:=read_u32(a,p+0x1AE);token!=0{
   other,ok:=loop_record(a,token,STRIDE);if !ok{return {subject=p}}
   if i8(other[0x102])==x&&i8(other[0x103])==y{
    if !command18&&(!live||s.loop_checkpoint==0x006F3815){return {ok=true,subject=p,boundary=0x006F3815}}
    draw,valid:=r.bounded(&s.model.random,table,3,s.model.precision);if !valid{return {subject=p}}
    if i32(i8(other[0x10A]))>draw&&i8(other[0x2B])<2{
     code=0x2172;caller=command18?u32(0x006F315C):u32(0x006F3862)
     other_player=u32(other[0x2E]);other_side=u32(side==0)
    }
   }
  }
  if code==0{
   prior:=read_u16(a,p+0x198)
   if prior==17||prior==18{code=0x1F4C;caller=0x006F3951
   }else if source_box{code=0x20D1;caller=0x006F3927
   }else if g.position_end(u8(side==0),y){code=0x20D3;caller=0x006F38EA
   }else{code=0x20D2;caller=0x006F329C}
  }
 }
 s.loop_action_message={code,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),other_player,other_side,0,1}
 if read_u32(a,0xFF324)<12||s.loop_checkpoint==caller{return {ok=true,subject=p,boundary=caller}}
 //006F390A..006F392C: the box movement message has the same actor/side
 // ABI and shared continuation as20D2/20D3.123 preserves earlier probes.
 live_transition:=live&&(code==0x1F50||code==0x1F51||code==0x1F52||code==0x1F53||code==0x2156||code==0x20D3||code==0x1F4C||code==0x2172||(read_u32(a,0xFF324)>=111&&code==0x1F54)||(read_u32(a,0xFF324)>=123&&code==0x20D1))
 if code!=0x20D2&&!(command18&&(code==0x1F4C||code==0x2172))&&!live_transition{return {ok=true,subject=p,boundary=caller}}
 message:=loop_commentary_apply(s,table,p,s.loop_action_message);if !message.ok||message.boundary!=0{return message}
 return {ok=true,subject=p,boundary=0x006F3A67}
}
