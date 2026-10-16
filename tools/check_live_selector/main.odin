package main
import "core:encoding/json"
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
Case :: struct {
 subject:g.Selection_Subject,
 candidates:[20]g.Selection_Candidate,
 target_x,target_y:i8,
 result:u8,
}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 cases:[]Case
 if json.unmarshal(raw,&cases)!=nil || len(cases)==0 {os.exit(2)}
 for c,i in cases {
  value,ok:=g.is_nearest_candidate(c.subject,c.candidates,c.target_x,c.target_y)
  if !ok || u8(value)!=c.result {fmt.eprintf("live selector mismatch case=%d ok=%v odin=%v original=%d\n",i,ok,value,c.result);os.exit(3)}
 }
 fmt.printf("live_calls=%d mismatches=0\n",len(cases))
}
