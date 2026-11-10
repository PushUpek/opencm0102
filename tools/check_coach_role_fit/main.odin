package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(2)};raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
 if len(raw)<12||u32le(raw)!=0x31465243||u32le(raw[8:])!=96{os.exit(2)};count:=int(u32le(raw[4:]));if len(raw)!=12+count*96{os.exit(2)}
 for k in 0..<count{
  row:=raw[12+k*96:];input:=g.Coach_Role_Fit_Input{role=u16(u32le(row[4:])),other_role=u16(u32le(row[8:])),actual_role=u16(u32le(row[12:])),policy=u32le(row[16:])}
  copy(input.attributes[:],row[20:90]);got,ok:=g.coach_role_fit(input);wanted:=transmute(i32)u32le(row[92:])
  actual:=g.coach_actual_role(input.attributes);if actual!=u16(row[90])|u16(row[91])<<8{fmt.eprintf("coach actual role mismatch case=%d\n",k);os.exit(3)}
  if !ok||got!=wanted{fmt.eprintf("coach role fit mismatch case=%d pc=%d role=%x other=%x actual=%x policy=%x got=%d expected=%d\n",k,u32le(row),input.role,input.other_role,input.actual_role,input.policy,got,wanted);os.exit(3)}
 }
 fmt.printf("cases=%d coach_role_fit=true mismatches=0\n",count)
}
