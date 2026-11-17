package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil{os.exit(2)};defer delete(b)
 if len(b)<12||u32le(b)!=0x31504b47||u32le(b[8:])!=44{os.exit(2)}
 count:=int(u32le(b[4:]));if len(b)!=12+count*44{os.exit(2)}
 for j in 0..<count{
  row:=b[12+j*44:][:44];pc:n.Precision
  switch u32le(row[16:]){case 24:pc=.Bits_24;case 53:pc=.Bits_53;case 64:pc=.Bits_64;case:os.exit(2)}
  first,second,extra:=i32(u32le(row[4:])),i32(u32le(row[8:])),i32(u32le(row[12:]))
  threshold,ok:=n.goal_line_keeper_threshold((second-first)*(extra+1),u32le(row),pc)
  outcome,bound,known:=g.goal_line_keeper_outcome(i16(u32le(row[24:])),u32le(row[28:])!=0)
  calls:=u32(bound!=0)
  if calls!=0{outcome,_,known=g.goal_line_keeper_outcome(i16(u32le(row[24:])),u32le(row[28:])!=0,i32(u32le(row[32:])))}
  if !ok||!known||threshold!=i16(u32le(row[20:]))||u32(outcome)!=u32le(row[36:])||calls!=u32le(row[40:]){
   fmt.eprintf("goal line keeper case=%d threshold=%d wanted=%d outcome=%d wanted=%d calls=%d wanted=%d\n",j,threshold,i16(u32le(row[20:])),outcome,u32le(row[36:]),calls,u32le(row[40:]));os.exit(3)
  }
 }
 fmt.printf("cases=%d goal_line_keeper=true mismatches=0\n",count)
}
