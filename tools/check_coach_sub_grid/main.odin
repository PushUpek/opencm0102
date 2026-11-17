package main
import "core:os"
import "core:fmt"
import m "../../src/sim/match"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil{os.exit(2)};defer delete(b)
 if len(b)<12||u32le(b)!=0x31475343||u32le(b[8:])!=65536{os.exit(2)}
 count:=int(u32le(b[4:]));stride:=8+2*65536;if len(b)!=12+count*stride{os.exit(2)}
 a:=make([]u8,65536);defer delete(a)
 for j in 0..<count{
  row:=b[12+j*stride:][:stride];copy(a,row[8:8+65536]);p:=m.PLAYERS+int(u32le(row[4:]))*m.STRIDE
  ok:=false;if u32le(row)==1{ok=m.loop_coach_grid_add(a,p)}else{ok=m.loop_coach_grid_remove(a,p)}
  if !ok{fmt.eprintln("sub-grid rejected",j);os.exit(3)}
  for value,k in a{if value!=row[8+65536+k]{fmt.eprintf("sub-grid case=%d offset=%X got=%d native=%d\n",j,k,value,row[8+65536+k]);os.exit(3)}}
 }
 fmt.printf("cases=%d full_arena=true mismatches=0\n",count)
}
