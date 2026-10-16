package main
import "core:encoding/json"
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
Case :: struct {
 candidates:[20]g.Distance_Candidate,
 target_x,target_y:i8,
 include_busy:u8,
 result_bits:u32,
}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 cases:[]Case;if json.unmarshal(raw,&cases)!=nil || len(cases)==0 {os.exit(2)}
 for c,i in cases {
  result,ok:=g.minimum_candidate_distance(c.candidates,c.target_x,c.target_y,c.include_busy)
  if !ok || transmute(u32)result!=c.result_bits {fmt.eprintf("live minimum mismatch case=%d ok=%v bits=%x original=%x\n",i,ok,transmute(u32)result,c.result_bits);os.exit(3)}
 }
 fmt.printf("live_calls=%d mismatches=0\n",len(cases))
}
