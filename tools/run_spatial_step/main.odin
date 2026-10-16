package main
import "core:encoding/json"
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
Input :: struct {subject_side,subject_x,subject_y:i8,sides:[2][20]g.Distance_Candidate}
Case :: struct {id:u32,precision:u32,input:Input,rng_before:[3]u32}
Query :: struct {site:u32,kind:string,value:u32}
Rng_Call :: struct {site:u32,bound,result:i32}
Change :: struct {area:string,offset:u32,before,after:u64}
Random :: struct {before:[3]u32,calls:[0]Rng_Call,after:[3]u32}
Record :: struct {id:u32,precision:u32,input:Input,events:[2]Query,rng:Random,changes:[0]Change,output:g.Spatial_Preparation}
Trace :: struct {schema_version:u32,target_sha256:string,entry,exit_before:string,records:[dynamic]Record}
main :: proc() {
 // The Python trace front end validates all required fields before this runner.
 if len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 cases:[]Case;if json.unmarshal(raw,&cases)!=nil || len(cases)==0 {os.exit(2)}
 trace:=Trace{schema_version=1,target_sha256="0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86",entry="0x00711046",exit_before="0x00711096"}
 for c in cases {
  if c.precision!=24 && c.precision!=53 && c.precision!=64 {os.exit(2)}
  result,ok:=g.prepare_opponent_spatial_queries(c.input.subject_side,c.input.subject_x,c.input.subject_y,c.input.sides)
  if !ok {fmt.eprintln("rejected input",c.id);os.exit(3)}
  append(&trace.records,Record{id=c.id,precision=c.precision,input=c.input,
    events={Query{0x711069,"minimum",result.distance_bits},Query{0x711091,"weighted-nearby",u32(result.weight)}},
    rng=Random{before=c.rng_before,after=c.rng_before},output=result})
 }
 data,err:=json.marshal(trace);if err!=nil || os.write_entire_file(os.args[2],data)!=nil {os.exit(4)}
 fmt.printf("step_records=%d\n",len(cases))
}
