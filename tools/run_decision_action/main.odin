package main
import "core:encoding/json"
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 late:=len(os.args)==5 && os.args[4]=="late"
 distance:=len(os.args)==5 && (os.args[4]=="distance" || late)
 margin:=len(os.args)==5 && (os.args[4]=="margin" || distance)
 if len(os.args)!=4 && !margin {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if late {
  input:g.Decision_Late_Step_Input;if err:=json.unmarshal(raw,&input);err!=nil {fmt.eprintln(err);os.exit(2)}
  bytes,e2:=os.read_entire_file(os.args[3],context.allocator);if e2!=nil || len(bytes)!=51000*4 {os.exit(2)};defer delete(bytes);table:[51000]i32;for &v,j in table {v=i32(u32le(bytes[j*4:]))}
  result,valid:=g.decision_late_step(input,table[:]);if !valid {fmt.eprintln("late dispatcher input outside port domain");os.exit(3)}
  output,err:=json.marshal(result);if err!=nil || os.write_entire_file(os.args[2],output)!=nil {os.exit(4)}
  fmt.printf("dispatcher late RNG=%d exit=%x\n",result.late.draws.count,result.late.exit_address);return
 }
 if distance {
  input:g.Decision_Distance_Step_Input;if err:=json.unmarshal(raw,&input);err!=nil {fmt.eprintln(err);os.exit(2)}
  bytes,e2:=os.read_entire_file(os.args[3],context.allocator);if e2!=nil || len(bytes)!=51000*4 {os.exit(2)};defer delete(bytes);table:[51000]i32;for &v,j in table {v=i32(u32le(bytes[j*4:]))}
  result,valid:=g.decision_distance_step(input,table[:]);if !valid {fmt.eprintln("distance dispatcher input outside port domain");os.exit(3)}
  output,err:=json.marshal(result);if err!=nil || os.write_entire_file(os.args[2],output)!=nil {os.exit(4)}
  fmt.printf("dispatcher distance RNG=%d\n",result.distance.draws.count);return
 }
 if margin {
  input:g.Decision_Score_Margin_Step_Input;if err:=json.unmarshal(raw,&input);err!=nil {fmt.eprintln(err);os.exit(2)}
  bytes,e2:=os.read_entire_file(os.args[3],context.allocator);if e2!=nil || len(bytes)!=51000*4 {os.exit(2)};defer delete(bytes);table:[51000]i32;for &v,j in table {v=i32(u32le(bytes[j*4:]))}
  result,valid:=g.decision_score_margin_step(input,table[:]);if !valid {fmt.eprintln("margin dispatcher input outside port domain");os.exit(3)}
  output,err:=json.marshal(result);if err!=nil || os.write_entire_file(os.args[2],output)!=nil {os.exit(4)}
  fmt.printf("dispatcher margin RNG=%d\n",result.margin.draws.count);return
 }
 input:g.Decision_Action_Step_Input;if err:=json.unmarshal(raw,&input);err!=nil {fmt.eprintln(err);os.exit(2)}
 bytes,e2:=os.read_entire_file(os.args[3],context.allocator);if e2!=nil || len(bytes)!=51000*4 {os.exit(2)};defer delete(bytes);table:[51000]i32;for &v,j in table {v=i32(u32le(bytes[j*4:]))}
 result,valid:=g.decision_action_step(input,table[:]);if !valid {fmt.eprintln("full dispatcher input outside port domain");os.exit(3)}
 output,err:=json.marshal(result);if err!=nil || os.write_entire_file(os.args[2],output)!=nil {os.exit(4)}
 fmt.printf("dispatcher shot=%v choice=%v\n",result.action.shot_called,result.previous.step.followup.choice_called)
}
