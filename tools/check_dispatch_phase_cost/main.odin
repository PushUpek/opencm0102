package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(b)!=12+1536*24||u32le(b)!=0x31504344||u32le(b[4:])!=1536||u32le(b[8:])!=24{os.exit(2)};defer delete(b)
 supported,rejected:=0,0
 for k in 0..<1536 {
  row:=b[12+k*24:];phase:=i32(u32le(row));pc:=n.Precision(u32le(row[4:]));flag:=u32le(row[8:])
  modes:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64};cw:=[3]u32{0x7F,0x27F,0x37F}
  expected:=modes[(k/2)%3]
  if phase!=i32(k/6)-128||pc!=expected||flag!=u32(k%2)||u32le(row[16:])!=cw[(k/2)%3]||u32le(row[20:])!=0{fmt.eprintln("phase metadata",k);os.exit(3)}
  value,ok:=n.dispatch_phase_cost(i8(phase),pc)
  available:=pc!=.Bits_64||(phase>= -1&&phase<=4)
  if ok!=available||(ok&&value!=i32(u32le(row[12:]))){fmt.eprintln("phase cost",k,phase,pc,value,i32(u32le(row[12:])));os.exit(3)}
  if ok{supported+=1}else{rejected+=1}
 }
 fmt.printf("phase-cost rows=1536 supported=%d explicit_rejections=%d mismatches=0\n",supported,rejected)
}
