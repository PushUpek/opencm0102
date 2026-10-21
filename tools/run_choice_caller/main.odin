package main
import "core:encoding/json"
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=4 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 input:g.Choice_Caller_Input;if err:=json.unmarshal(raw,&input);err!=nil {fmt.eprintln(err);os.exit(2)}
 bytes,e2:=os.read_entire_file(os.args[3],context.allocator);if e2!=nil || len(bytes)!=51000*4 {os.exit(2)};defer delete(bytes)
 table:[51000]i32;for &v,i in table {v=i32(u32le(bytes[i*4:]))}
 result,valid:=g.choice_caller(input,table[:]);if !valid {fmt.eprintln("full choice live input outside port domain");os.exit(3)}
 output,err:=json.marshal(result);if err!=nil || os.write_entire_file(os.args[2],output)!=nil {os.exit(4)}
 fmt.printf("choice caller proposals=%d draws=%d\n",result.proposal_count,result.draw_count)
}
