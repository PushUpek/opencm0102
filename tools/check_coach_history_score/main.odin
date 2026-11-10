package main
import "core:fmt"
import "core:os"
import r "../../src/sim/records"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u64le :: proc(b:[]u8)->u64{return u64(u32le(b))|u64(u32le(b[4:]))<<32}
main :: proc(){
 if len(os.args)!=2{os.exit(2)};raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
 if len(raw)<12||u32le(raw)!=0x31485343||u32le(raw[8:])!=160{os.exit(2)};count:=int(u32le(raw[4:]));if len(raw)!=12+count*160{os.exit(2)}
 pcs:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64}
 for k in 0..<count{
  row:=raw[12+k*160:];if u32le(row)>2{os.exit(2)}
  input:=r.Coach_History_Score_Input{policy=u32le(row[4:]),staff_id=i32(u32le(row[8:])),staff_limit=i32(u32le(row[12:])),player_id=i32(u32le(row[16:])),history_limit=i32(u32le(row[20:])),total=transmute(i32)u32le(row[24:]),contributors=i8(u32le(row[28:])),relation=i16(u32le(row[32:])),age=i8(u32le(row[36:])),target_club_present=u32le(row[40:])!=0,same_club=u32le(row[44:])!=0,same_country=u32le(row[48:])!=0,trait45=i8(u32le(row[52:])),aggregate_sum=u64le(row[56:]),aggregate_count=u64le(row[64:]),first_present=u32le(row[72:])&1!=0,sixth_present=u32le(row[72:])&2!=0,precision=pcs[u32le(row)]}
  copy(input.first[:],row[76:108]);copy(input.sixth[:],row[108:140]);got,ok:=r.coach_history_score(input)
  wanted_total:=transmute(i32)u32le(row[140:]);wanted_average:=transmute(i32)u32le(row[144:])
  if !ok||got.total!=wanted_total||got.average!=wanted_average{fmt.eprintf("coach history score mismatch case=%d pc=%d got=%v expected_total=%d expected_average=%d valid=%v\n",k,u32le(row),got,wanted_total,wanted_average,ok);os.exit(3)}
 }
 fmt.printf("cases=%d coach_history_score=true mismatches=0\n",count)
}
