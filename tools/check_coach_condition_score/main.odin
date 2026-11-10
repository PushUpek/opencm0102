package main
import "core:fmt"
import "core:os"
import r "../../src/sim/records"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(2)};raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
 if len(raw)<12||u32le(raw)!=0x31435343||u32le(raw[8:])!=80{os.exit(2)};count:=int(u32le(raw[4:]));if len(raw)!=12+count*80{os.exit(2)}
 pcs:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64}
 for k in 0..<count{
  row:=raw[12+k*80:];if u32le(row)>2{os.exit(2)}
  input:=r.Coach_Condition_Score_Input{policy=u32le(row[4:]),score=transmute(i32)u32le(row[8:]),position=transmute(i32)u32le(row[12:]),live_present=u32le(row[16:])!=0,slot=i8(u32le(row[20:])),energy_bits=u32le(row[24:]),reserve_bits=u32le(row[28:]),period=i16(u32le(row[32:])),initial_condition=i16(u32le(row[36:])),recovery_delta=i16(u32le(row[40:])),staff_id=i32(u32le(row[44:])),staff_limit=i32(u32le(row[48:])),options=u64(u32le(row[52:]))|u64(u32le(row[56:]))<<32,team_options=u32le(row[60:]),precision=pcs[u32le(row)]}
  got,ok:=r.coach_condition_score(input)
  if !ok||got.score!=transmute(i32)u32le(row[64:])||got.condition!=transmute(i32)u32le(row[68:])||got.terminal!=(u32le(row[72:])!=0)||got.value!=transmute(i32)u32le(row[76:]){fmt.eprintf("coach condition score mismatch case=%d pc=%d got=%v expected=%d,%d,%d,%d valid=%v\n",k,u32le(row),got,transmute(i32)u32le(row[64:]),transmute(i32)u32le(row[68:]),u32le(row[72:]),transmute(i32)u32le(row[76:]),ok);os.exit(3)}
 }
 fmt.printf("cases=%d coach_condition_score=true mismatches=0\n",count)
}
