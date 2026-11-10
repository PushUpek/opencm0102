package main
import "core:fmt"
import "core:os"
import r "../../src/sim/records"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(2)};raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
 if len(raw)<12||u32le(raw)!=0x31415343||u32le(raw[8:])!=176{os.exit(2)};count:=int(u32le(raw[4:]));if len(raw)!=12+count*176{os.exit(2)}
 pcs:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64}
 for k in 0..<count{
  row:=raw[12+k*176:];if u32le(row)>2{os.exit(2)}
  input:=r.Coach_Ability_Score_Input{policy=u32le(row[4:]),live_present=u32le(row[36:])!=0,ordinal=i8(u32le(row[40:])),slot=i8(u32le(row[44:])),entered_minute=i8(u32le(row[48:])),performance=i16(u32le(row[52:])),clock=i16(u32le(row[56:])),period=i16(u32le(row[60:])),link_present=u32le(row[64:])!=0,linked_club_id=u32le(row[68:]),target_club_id=u32le(row[72:])}
  copy(input.attributes[:],row[88:158]);input.rating={seed=u32le(row[8:]),player_id=u32le(row[12:]),current=i16(u32le(row[16:])),potential=i16(u32le(row[20:])),relation11=i16(u32le(row[24:])),relation13=i16(u32le(row[28:])),age=i8(u32le(row[32:])),role=input.attributes[0xF],precision=pcs[u32le(row)]}
  got,ok:=r.coach_ability_score(input)
  if !ok||got.total!=transmute(i32)u32le(row[160:])||i32(got.contributors)!=transmute(i32)u32le(row[164:])||got.relation!=transmute(i32)u32le(row[168:])||i32(got.current)!=transmute(i32)u32le(row[172:]){fmt.eprintf("coach ability score mismatch case=%d pc=%d got=%v expected=%d,%d,%d,%d valid=%v\n",k,u32le(row),got,transmute(i32)u32le(row[160:]),transmute(i32)u32le(row[164:]),transmute(i32)u32le(row[168:]),transmute(i32)u32le(row[172:]),ok);os.exit(3)}
 }
 fmt.printf("cases=%d coach_ability_score=true mismatches=0\n",count)
}
