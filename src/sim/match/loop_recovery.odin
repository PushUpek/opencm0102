package match

import g "../geometry"
import rec "../records"

// Recovery graph pointers are supplied only by the raw held-entry capture.
// Sparse row pointers retain the registry id of each captured match player.
@(private)
loop_record :: proc(a: []u8, pointer: u32, size: int) -> ([]u8,bool) {
 if pointer < FIXTURE_BASE || u64(pointer-FIXTURE_BASE)+u64(size) > u64(len(a)) {return nil,false}
 return a[int(pointer-FIXTURE_BASE):int(pointer-FIXTURE_BASE)+size],true
}

loop_first_risk :: proc(s: ^Match_State, table: []i32, p: int) -> (bool,bool) {
 a := s.fixture.arena[:]
 if read_u32(a,0xFF010) != 0x31564352 {return false,true}
 if p < PLAYERS || (p-PLAYERS)%STRIDE != 0 || (p-PLAYERS)/STRIDE >= 40 {return true,false}
 manager, manager_ok := loop_record(a,read_u32(a,0xFF014),12)
 count, count_ok := loop_record(a,read_u32(a,0xFF018),4)
 current, current_ok := loop_record(a,read_u32(a,0xFF01C),8)
 scratch, scratch_ok := loop_record(a,read_u32(a,0xFF020),8)
 classes, classes_ok := loop_record(a,read_u32(a,0xFF024),3328)
 initialized, initialized_ok := loop_record(a,read_u32(a,0xFF030),1)
 statics, statics_ok := loop_record(a,read_u32(a,0xFF034),32)
 staff, staff_ok := loop_record(a,read_u32(a,p+0x69),110)
 aux, aux_ok := loop_record(a,read_u32(a,p+0x6D),70)
 if !manager_ok || !count_ok || !current_ok || !scratch_ok || !classes_ok || !initialized_ok || !statics_ok || !staff_ok || !aux_ok {return true,false}
 if initialized[0]&1 == 0 || statics[8]&7 != 7 {return false,true}
 recovery := rec.Recovery_Refresh_Input{record_present=true,id=read_i32(staff,0),record_count=read_i32(count,0),index_limit=read_i32(manager,8),club24=read_u32(staff,0x24)!=0,club39=read_u32(staff,0x39)!=0,precision=s.model.precision}
 copy(recovery.current[:],current);copy(recovery.date_scratch[:],scratch)
 info_pointer := read_u32(staff,0x61)
 if info_pointer != 0 {
  info, info_ok := loop_record(a,info_pointer,64);if !info_ok {return true,false}
  recovery.info_present=true;recovery.info34=i8(info[0x34])
 }
 row: []u8
 if recovery.id < 0 {return true,false}
 if recovery.id < recovery.record_count {
  row_ok: bool
  row,row_ok=loop_record(a,read_u32(a,0xFF040+(p-PLAYERS)/STRIDE*4),31)
  if !row_ok {return true,false};copy(recovery.row[:],row)
 }
 injury_count := int(read_u32(a,0xFF02C))
 injury_bytes, injuries_ok := loop_record(a,read_u32(a,0xFF028),injury_count*48)
 if !injuries_ok {return true,false}
 injury_rows := make([][48]u8,injury_count)
 defer delete(injury_rows)
 for &row,j in injury_rows {copy(row[:],injury_bytes[j*48:(j+1)*48])}
 input := g.Action_First_Risk_Input{random=s.model.random,precision=s.model.precision,field4d=read_u32(a,p+0x4D),info2d=i8(aux[0x2D]),recovery=recovery,injury_rows=injury_rows,injury_classes=classes}
 risk, ok := g.action_first_risk_resume(input,s.loop_severity,table)
 if !ok {return false,true} // established refresh domain ends before unavailable effects
 if len(row)!=0 {copy(row,risk.recovery.row[:])}
 copy(scratch,risk.recovery.date_scratch[:])
 s.loop_first_risk=risk;s.model.random=risk.random
 return true,true
}

// The reached direction caller passes second=null and flag=1 to 006CFE10.
loop_single_action :: proc(s:^Match_State,table:[]i32,p:int)->(u32,bool){
 a:=s.fixture.arena[:]
 field:=read_u32(a,p+0x4D)
 if field&0x7f800000==0x7f800000 {return 0,false}
 if field>>31!=0 || field<0x457a0000 {
  if s.loop_checkpoint==0x006D0980{return 0x006D0980,true}
  if !loop_apply_single_event(s,table,p,-1,0){return 0,false}
  return 0x006F0B11,true
 }
 selection,ok:=g.action_single_selection(s.loop_first_risk.factor_bits[0],s.loop_first_risk.injury_kind[0],s.loop_first_risk.severity[0],s.model.random,table,s.model.precision)
 if !ok {return 0,false}
 s.model.random=selection.random
 if selection.selected {
  if s.loop_event_registry==nil||s.loop_checkpoint==0x006D0980{return 0x006D0980,true}
  if !loop_apply_single_event(s,table,p,selection.code,selection.severity){return 0,false}
 }
 return 0x006F0B11,true
}

// The flagged single-player call passes no second player to 006D0980.
loop_apply_single_event :: proc(s:^Match_State,table:[]i32,p:int,code,severity:i8)->bool {
 a:=s.fixture.arena[:]
 input:=g.Action_Event_Input{source_token=FIXTURE_BASE+u32(p),
  counter=i16(read_u16(a,0xF639)),match_flag=a[0x8EB5],code=u32(u8(code)),severity=u32(u8(severity)),
  precision=s.model.precision,random=s.model.random}
 record_id:i32
 field:=read_u32(a,p+0x4D)
 low_return:=code<0&&severity==0&&(field>>31!=0||field<0x457A0000)
 if !low_return {
  staff,staff_ok:=loop_record(a,read_u32(a,p+0x69),4)
  aux,aux_ok:=loop_record(a,read_u32(a,p+0x6D),0x2E)
  if !staff_ok||!aux_ok{return false}
  input.info2d=i8(aux[0x2D]);record_id=read_i32(staff,0)
 }
 copy(input.player[:],a[p:p+STRIDE])
 event,ok:=g.action_event_registered(input,table,s.loop_event_registry,record_id)
 if !ok{return false}
 copy(a[p:p+STRIDE],event.player[:])
 put_u16(a,0xF639,u16(event.counter));a[0x8EB5]=event.match_flag
 s.model.random=event.random
 return true
}
