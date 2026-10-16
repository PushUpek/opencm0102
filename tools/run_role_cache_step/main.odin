package main
import "core:encoding/json"
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
Case :: struct {id:u32,precision:u32,input:g.Role_Input,rng_before:[3]u32}
Event :: struct {site:u32,kind:string,value:i64}
Rng_Call :: struct {site:u32,bound,result:i32}
Random :: struct {before:[3]u32,calls:[0]Rng_Call,after:[3]u32}
Change :: struct {area:string,offset:u32,before,after:i64}
Record :: struct {id:u32,precision:u32,input:g.Role_Input,events:[3]Event,rng:Random,changes:[dynamic]Change,output:g.Role_Result,after:g.Role_State}
Trace :: struct {schema_version:u32,target_sha256:string,entry,exit_before:string,records:[dynamic]Record}
main :: proc() {
 if len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 cases:[]Case;if json.unmarshal(raw,&cases)!=nil || len(cases)==0 {os.exit(2)}
 trace:=Trace{schema_version=2,target_sha256="0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86",entry="0x00711046",exit_before="0x007110BB"}
 for c in cases {
  if c.precision!=24 && c.precision!=53 && c.precision!=64 {os.exit(2)}
  result,after,ok:=g.role_cache_step(c.input);if !ok {fmt.eprintln("rejected input",c.id);os.exit(3)}
  record:=Record{id=c.id,precision=c.precision,input=c.input,output=result,after=after,
   events={Event{0x711069,"minimum",i64(result.distance_bits)},Event{0x711091,"weighted-nearby",i64(result.weight)},Event{0x7110b6,"role-cache",i64(result.selected)}},
   rng=Random{before=c.rng_before,after=c.rng_before}}
  for p,i in after.players {
   before:=c.input.state.players[i]
   if p.slot!=before.slot {append(&record.changes,Change{"match-byte",u32(0x4796+i*0x1be+0x19),i64(u8(before.slot)),i64(u8(p.slot))})}
   if p.alternate_slot!=before.alternate_slot {append(&record.changes,Change{"match-byte",u32(0x4796+i*0x1be+0x1a),i64(u8(before.alternate_slot)),i64(u8(p.alternate_slot))})}
  }
  for cached,side in after.cached {before:=c.input.state.cached[side];if cached!=before {append(&record.changes,Change{"roster-index",u32(0xf59e+side*4),i64(before),i64(cached)})}}
  append(&trace.records,record)
 }
 data,err:=json.marshal(trace);if err!=nil || os.write_entire_file(os.args[2],data)!=nil {os.exit(4)}
 fmt.printf("role_records=%d\n",len(cases))
}
