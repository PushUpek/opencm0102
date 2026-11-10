package main
import "core:fmt"
import "core:os"
import r "../../src/sim/records"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(2)};raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
 if len(raw)<12||u32le(raw)!=0x31465343||u32le(raw[8:])!=48{os.exit(2)};count:=int(u32le(raw[4:]));if len(raw)!=12+count*48{os.exit(2)}
 pcs:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64}
 for k in 0..<count{
  row:=raw[12+k*48:];if u32le(row)>2{os.exit(2)}
  input:=r.Coach_Final_Score_Input{score=transmute(i32)u32le(row[4:]),position=transmute(i32)u32le(row[8:]),policy=u32le(row[12:]),staff_id=i32(u32le(row[16:])),staff_limit=i32(u32le(row[20:])),club_present=u32le(row[24:])!=0,nation_present=u32le(row[28:])!=0,same_club=u32le(row[32:])!=0,nation11c=u8(u32le(row[36:])),precision=pcs[u32le(row)]}
  got,ok:=r.coach_final_score(input)
  if !ok||got.position!=transmute(i32)u32le(row[40:])||got.value!=transmute(i32)u32le(row[44:]){fmt.eprintf("coach final score mismatch case=%d pc=%d got=%v expected_position=%d expected_value=%d valid=%v\n",k,u32le(row),got,transmute(i32)u32le(row[40:]),transmute(i32)u32le(row[44:]),ok);os.exit(3)}
 }
 fmt.printf("cases=%d coach_final_score=true mismatches=0\n",count)
}
