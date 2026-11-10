package match
import rec "../records"

// 006FAFAF..006FB0C6, after both role queries admitted a wide end-line player.
// The club query is the existing complete port with actual captured calendar
// and club inputs. Its result is computed here rather than supplied by a trace.
loop_accept_end_rank :: proc(s:^Match_State,p:int)->(i32,Loop_Off_Ball) {
 a:=s.fixture.arena[:];side:=a[p+0x27]
 if side>1{return 0,{subject=p}}
 role:=role_query(a,0,p)
 flags,known:=tactic_bits(a,0x91E2+int(side)*0x18E3,i8(a[p+0x19]))
 if !known{return 0,{subject=p}}
 special:=role&0x38!=0&&flags&(u64(4)<<32)!=0
 club:=read_u32(a,p+0xF9);eligible:=false
 if club!=0 {
  meta,valid:=loop_record(a,read_u32(a,0x4792),0x24)
  if !valid||!s.loop_choice_known||club!=read_u32(meta,0x1C+int(side)*4){return 0,{ok=true,subject=p,boundary=0x00600A50}}
  eligible,valid=rec.decision_eligible({graph=s.loop_choice_context.model.external[side],
   calendar_blocks=s.loop_choice_context.calendar_blocks,calendar_unknown=s.loop_choice_context.calendar_unknown,fixture_byte=1})
  if !valid{return 0,{ok=true,subject=p,boundary=0x00600A50}}
 }
 bonus:=i32(45)
 if special{bonus=eligible?75:62}else if eligible{bonus=62}
 value:=i32(u16(read_u16(a,p+0x12A)-u16(s.loop_accept_values[5])))+bonus
 return value,{ok=true,subject=p}
}
