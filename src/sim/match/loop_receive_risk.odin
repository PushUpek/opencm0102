package match
import g "../geometry"
import rec "../records"

// Raw adapter shared by both participants of the receiver's risk call.
loop_receive_recovery :: proc(s:^Match_State,p:int)->(out:rec.Recovery_Refresh_Input,row:[]u8,info2d:i8,ok:bool) {
 a:=s.fixture.arena[:];if p<PLAYERS||(p-PLAYERS)%STRIDE!=0||(p-PLAYERS)/STRIDE>=40{return}
 manager,mok:=loop_record(a,read_u32(a,0xFF014),12);count,cok:=loop_record(a,read_u32(a,0xFF018),4)
 current,cur_ok:=loop_record(a,read_u32(a,0xFF01C),8);scratch,sok:=loop_record(a,read_u32(a,0xFF020),8)
 staff,staff_ok:=loop_record(a,read_u32(a,p+0x69),110);aux,aux_ok:=loop_record(a,read_u32(a,p+0x6D),70)
 initialized,iok:=loop_record(a,read_u32(a,0xFF030),1);statics,stat_ok:=loop_record(a,read_u32(a,0xFF034),32)
 if !mok||!cok||!cur_ok||!sok||!staff_ok||!aux_ok||!iok||!stat_ok||initialized[0]&1==0||statics[8]&7!=7{return}
 out={record_present=true,id=read_i32(staff,0),record_count=read_i32(count,0),index_limit=read_i32(manager,8),club24=read_u32(staff,0x24)!=0,club39=read_u32(staff,0x39)!=0,precision=s.model.precision}
 copy(out.current[:],current);copy(out.date_scratch[:],scratch)
 if pointer:=read_u32(staff,0x61);pointer!=0 {info,valid:=loop_record(a,pointer,64);if !valid{return};out.info_present=true;out.info34=i8(info[0x34])}
 if out.id<0{return}
 if out.id<out.record_count {valid:bool;row,valid=loop_record(a,read_u32(a,0xFF040+(p-PLAYERS)/STRIDE*4),31);if !valid{return};copy(out.row[:],row)}
 info2d=i8(aux[0x2D]);ok=true;return
}

// 006F72FE calls the actual two-player 006CFE10 with flag zero.
// Event registration uses the match's captured registry when available.
loop_receive_risk :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 result:=loop_pair_risk(s,table,p,s.loop_receive_selected,i16(s.loop_arrival_values[3]));if !result.ok||result.boundary!=0{return result}
 if loop_receive_checkpoint(s,0x006F7303){return {ok=true,subject=p,boundary=0x006F7303}}
 return loop_receive_contest(s,table,p)
}

// Shared raw two-player risk adapter; caller supplies its actual commands.
loop_pair_risk :: proc(s:^Match_State,table:[]i32,p:int,selected:[6]u32,source_command:i16)->Loop_Off_Ball {
 a:=s.fixture.arena[:];tokens:=[2]u32{FIXTURE_BASE+u32(p),selected[0]}
 first,row0,info0,ok:=loop_receive_recovery(s,p);if !ok{return {subject=p}}
 count:=int(read_u32(a,0xFF02C));raw,raw_ok:=loop_record(a,read_u32(a,0xFF028),count*48)
 classes,classes_ok:=loop_record(a,read_u32(a,0xFF024),3328);if !raw_ok||!classes_ok{return {subject=p}}
 injuries:=make([][48]u8,count);defer delete(injuries);for &row,j in injuries{copy(row[:],raw[j*48:(j+1)*48])}
 input:=g.Action_Pair_Risk_Input{first={random=s.model.random,precision=s.model.precision,field4d=read_u32(a,p+0x4D),info2d=info0,recovery=first,injury_rows=injuries,injury_classes=classes}}
 players:[2][446]u8;copy(players[0][:],a[p:p+STRIDE]);row1:[]u8
 record_ids:=[2]i32{first.id,0}
 positions:=[2]int{p,0}
 if tokens[1]!=0 {
  q:=int(tokens[1]-FIXTURE_BASE);record,record_ok:=loop_record(a,tokens[1],STRIDE);if !record_ok{return {subject=p}};copy(players[1][:],record)
  second,second_row,info1,valid:=loop_receive_recovery(s,q);if !valid{return {subject=p}};row1=second_row
  record_ids[1]=second.id;positions[1]=q
  input.link=.Distinct;if q==p{input.link=.Same_Player}else if read_u32(a,p+0x69)==read_u32(a,q+0x69){input.link=.Shared_Metadata}
  input.second_recovery=second;input.second_info2d=info1;input.second_field4d=read_u32(a,q+0x4D)
 }
 risk,valid:=g.action_pair_risk(input,table);if !valid{return {subject=p}}
 if len(row0)!=0{copy(row0,risk.first.recovery.row[:])};if len(row1)!=0{copy(row1,risk.second_recovery.row[:])}
 scratch,scratch_ok:=loop_record(a,read_u32(a,0xFF020),8);if !scratch_ok{return {subject=p}};copy(scratch,risk.second_recovery.date_scratch[:])
 s.model.random=risk.random
 field:=read_u32(a,p+0x4D)
 if field&0x7F800000==0x7F800000{return {subject=p}}
 if field>>31!=0||field<0x457A0000 {
  if s.loop_checkpoint==0x006D0980{return {ok=true,subject=p,boundary=0x006D0980}}
  if !loop_apply_single_event(s,table,p,-1,0){return {subject=p}}
  return {ok=true,subject=p}
 }
 commands:=[2]i16{source_command,i16(i8(selected[2]))};factors:=risk.factor_bits;severity:=risk.severity
 if s.loop_event_registry!=nil&&s.loop_checkpoint!=0x006D0980 {
  events,valid:=g.action_loop_events({players=players,tokens=tokens,record_ids=record_ids,
   info2d={info0,input.second_info2d},commands=commands,factors=factors,kind=risk.injury_kind,
   severity=severity,designated=read_u32(a,0xF582),match_mode=a[0x8EA9],
   counter=i16(read_u16(a,0xF639)),match_flag=a[0x8EB5],random=s.model.random,
   precision=s.model.precision},table,s.loop_event_registry)
  if !valid{return {subject=p}}
  for token,side in tokens {
   if token!=0{at:=positions[side];copy(a[at:at+STRIDE],events.players[side][:])}
  }
  put_u16(a,0xF639,u16(events.counter));a[0x8EB5]=events.match_flag;s.model.random=events.random
  return {ok=true,subject=p}
 }
 for side in 0..<2 {
  if tokens[side]==0{continue}
  corrected,corrected_ok:=g.action_loop_correction({players=players,tokens=tokens,designated=read_u32(a,0xF582),side=u8(side),commands=commands,factors=factors,severity=severity,precision=s.model.precision});if !corrected_ok{return {subject=p}}
  factors=corrected.factors;severity=corrected.severity
  event,event_ok:=g.action_loop_selection({side=u8(side),tokens=tokens,commands=commands,kind=risk.injury_kind,severity=severity,factor=factors[side],match_mode=a[0x8EA9],random=s.model.random,precision=s.model.precision},table);if !event_ok{return {subject=p}}
  s.model.random=event.random;if event.count!=0{return {ok=true,subject=p,boundary=0x006D0980}}
 }
 return {ok=true,subject=p}
}
