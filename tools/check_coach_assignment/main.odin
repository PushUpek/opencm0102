package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(2)};raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
 if len(raw)<12||u32le(raw)!=0x31415343||u32le(raw[8:])!=1768{os.exit(2)};count:=int(u32le(raw[4:]));if len(raw)!=12+count*1768{os.exit(2)}
 for k in 0..<count{
  row:=raw[12+k*1768:];input:=g.Coach_Assignment_Input{count=int(u32le(row)),positions=int(u32le(row[4:]))}
  for j in 0..<20{input.valid[j]=u32le(row[8+j*4:])!=0;for c in 0..<20{input.ratings[j][c]=transmute(i32)u32le(row[88+(j*20+c)*4:])}}
  result,ok:=g.coach_assignment(input);if !ok||result.returned!=1{fmt.eprintf("coach assignment invalid case=%d\n",k);os.exit(3)}
  for j in 0..<input.positions{wanted:=int(u32le(row[1688+j*4:]))-1;if result.selected[j]!=wanted{fmt.eprintf("coach assignment mismatch case=%d position=%d got=%d expected=%d\n",k,j,result.selected[j],wanted);os.exit(3)}}
 }
 fmt.printf("cases=%d coach_assignment=true mismatches=0\n",count)
}
