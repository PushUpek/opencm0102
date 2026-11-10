package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil{os.exit(2)};defer delete(b)
 if len(b)!=12+491520*20||u32le(b)!=0x31454452||u32le(b[4:])!=491520||u32le(b[8:])!=20{os.exit(2)}
 for k in 0..<491520{
  row:=b[12+k*20:];v:[5]u32;for &x,j in v{x=u32le(row[j*4:])}
  value,ok:=n.restart_delay_energy(v[3],i8(v[1]),i8(v[2]),n.Precision(v[0]))
  if !ok||value!=v[4]{fmt.eprintln("restart delay energy mismatch",k,v,value,ok);os.exit(3)}
 }
 fmt.println("cases=491520 restart_delay_energy=true mismatches=0")
}
