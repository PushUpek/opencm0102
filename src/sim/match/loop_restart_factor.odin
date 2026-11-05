package match
import n "../numeric"

// 006DF5C4..006DF7E4: ordered x87 arithmetic and real active-roster counts.
loop_restart_factor_prefix :: proc(s:^Match_State,team:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;side:=a[team+0x18]
 if side>1{return {}}
 own,other:=i32(i16(s.loop_rating_totals[0])),i32(i16(s.loop_rating_totals[1]))
 one:=n.sb_int(1)
 denominator:=n.sb_mul(n.sb_sub(n.sb_f64(0x3FF8000000000000),n.sb_mul(n.sb_int(own),n.sb_f64(0x3F1A36E2EB1C432D),pc),pc),n.sb_int(6000),pc)
 base,ok:=n.sb_div(n.sb_int(own-other),denominator,pc);if !ok{return {ok=true,boundary=0x006DF5C4}}
 base=n.sb_add(base,one,pc)
 sum:=i32(i16(read_u16(a,0x1FC)))+i32(i16(read_u16(a,0x206)))+i32(i16(read_u16(a,0x210)))
 first,last:i8
 if sum!=0{first=i8(i32(i16(read_u16(a,0x1FC)))*100/sum);last=i8(i32(i16(read_u16(a,0x210)))*100/sum)}
 ratio:=base
 divisor,numerator:=first,last;if side==1{divisor,numerator=last,first}
 if divisor!=0 {
  ratio,ok=n.sb_div(n.sb_int(i32(numerator)),n.sb_int(i32(divisor)),pc);if !ok{return {}}
  if n.sb_compare(ratio,one)>0{ratio=n.sb_sub(n.sb_add(ratio,ratio,pc),one,pc)}else{ratio=n.sb_sub(n.sb_mul(ratio,n.sb_f64(0x3FF4A3D70A3D70A4),pc),n.sb_f64(0x3FD28F5C28F5C28F),pc)}
 }
 if n.sb_compare(ratio,n.sb_f64(0x3FA999999999999A))<0{ratio=n.sb_f64(0x3FA999999999999A)}
 if n.sb_compare(ratio,n.sb_int(6))>0{ratio=n.sb_int(6)}
 weight:=i8(i32(i16(read_u16(a,0x8ED0)))*4/99);if weight>20{weight=20}
 mixed:=n.sb_add(n.sb_mul(n.sb_int(25-i32(weight)),base,pc),n.sb_mul(n.sb_int(i32(weight)),ratio,pc),pc)
 value:=n.sb_mul(mixed,n.sb_f64(0x3FA47AE147AE147B),pc)
 value=n.sb_mul(value,n.sb_sub(one,n.sb_mul(n.sb_int(i32(i8(a[0x1AD+int(side)]))),n.sb_f64(0x3FB1EB851EB851EC),pc),pc),pc)
 if n.sb_compare(value,n.sb_int(0))<=0{value=n.sb_f64(0x3F847AE147AE147B)}
 s.loop_restart_factor=n.action_direction_double_bits(value)
 c:=s.loop_rating_context[:]
 if c[4]!=0{
  if side==1&&c[0]!=0{c[0]+=2}else if side==0{if c[1]==0{c[0]+=1}else{c[1]+=2}}
 }
 s.loop_restart_count_delta=0
 if a[0x8EA5]!=0 {
  counts:[2]u8
  for which in 0..<2{for slot in 0..<20{if i8(a[PLAYERS+(which*20+slot)*STRIDE+0x19])>=0{counts[which]+=1}};a[4+which]=counts[which]}
  delta:=i8(counts[side]-counts[int(side==0)]);s.loop_restart_count_delta=delta
  c[0]+=u8(delta)*254
 }
 if s.loop_checkpoint==0x006DF7E4&&(!s.loop_checkpoint_restart_team1||team!=0x9032){return {ok=true,boundary=0x006DF7E4}}
 return loop_restart_tactical_simple(s,team)
}
