package main
import "core:fmt"
import "core:os"
import r "../../src/sim/records"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(2)};raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
 if len(raw)<12||u32le(raw)!=0x31545343||u32le(raw[8:])!=104{os.exit(2)};count:=int(u32le(raw[4:]));if len(raw)!=12+count*104{os.exit(2)}
 pcs:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64}
 for k in 0..<count{
  row:=raw[12+k*104:];if u32le(row)>2{os.exit(2)}
  input:=r.Coach_Tactical_Score_Input{policy=u32le(row[4:]),options=u64(u32le(row[8:]))|u64(u32le(row[12:]))<<32,slot_options=u8(u32le(row[16:])),team_options=u32le(row[20:]),score=transmute(i32)u32le(row[24:]),precision=pcs[u32le(row)]}
  copy(input.attributes[:],row[28:98]);got,ok:=r.coach_tactical_score(input);wanted:=transmute(i32)u32le(row[100:])
  if !ok||got!=wanted{fmt.eprintf("coach tactical score mismatch case=%d pc=%d got=%d expected=%d valid=%v\n",k,u32le(row),got,wanted,ok);os.exit(3)}
 }
 fmt.printf("cases=%d coach_tactical_score=true mismatches=0\n",count)
}
