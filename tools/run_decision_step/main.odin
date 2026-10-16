package main
import "core:encoding/json"
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
Case :: struct {id:u32,input:g.Decision_Input,before_list:[dynamic][446]u8}
Event :: struct {site:u32,kind:string,values:[dynamic]i64}
Change :: struct {area:string,index,offset,before,after:u32}
Record :: struct {id:u32,input:g.Decision_Input,before_list:[dynamic][446]u8,events:[dynamic]Event,changes:[dynamic]Change,output:g.Decision_Result,after_list:[dynamic][446]u8}
Trace :: struct {schema_version:u32,target_sha256,entry:string,exits_before:[2]string,records:[dynamic]Record}
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
add_event :: proc(events:^[dynamic]Event,site:u32,kind:string,values:[]i64) {event:=Event{site=site,kind=kind};append(&event.values,..values);append(events,event)}
main :: proc() {
 if len(os.args)!=4 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 cases:[]Case;if json.unmarshal(raw,&cases)!=nil || len(cases)==0 {os.exit(2)}
 table_bytes,e2:=os.read_entire_file(os.args[3],context.allocator);if e2!=nil || len(table_bytes)!=51000*4 {os.exit(2)};defer delete(table_bytes)
 table:[51000]i32;for &v,i in table {v=i32(u32le(table_bytes[i*4:]));if v<0 || v>65535 {os.exit(2)}}
 trace:=Trace{schema_version=3,target_sha256="0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86",entry="0x007110BB",exits_before={"0x007111F9","0x00711339"}}
 for c in cases {
  if len(c.before_list)!=int(c.input.pressure.existing_count) {os.exit(2)}
  result,ok:=g.decision_step(c.input,table[:]);if !ok {fmt.eprintln("rejected decision input",c.id);os.exit(3)}
  record:=Record{id=c.id,input=c.input,before_list=c.before_list,output=result}
  positions:=[5]int{0x4a,0x4b,0x6f,0x6d,0x6e};score:[5]i64;for p,i in positions {score[i]=i64(result.frame[p])};add_event(&record.events,0x7110e2,"score-context",score[:])
  if result.pressure_called {values:=[3]i64{i64(result.pressure_count),i64(result.pressure_sum),i64(result.list_count)};add_event(&record.events,0x711113,"pressure",values[:])}
  for k in 0..<int(result.draws.count) {draw:=result.draws.records[k];values:=[3]i64{i64(draw.depth),i64(draw.bound),i64(draw.result)};add_event(&record.events,draw.site,"rng-entry-order",values[:])}
  if result.exit_id==0 {site:u32=0x7111e9;if !result.pressure_called {site=0x7111f3} else if result.pressure_count==0 {site=0x711150};values:=[1]i64{i64(result.player_29)};add_event(&record.events,site,"store-player-word",values[:])}
  before:=g.p_u16(c.input.pressure.players[c.input.pressure.subject_index],0x29)
  if before!=result.player_29 {append(&record.changes,Change{"player-word",u32(c.input.pressure.subject_index),0x29,u32(before),u32(result.player_29)})}
  for value,k in result.frame {if value!=c.input.frame[k] {append(&record.changes,Change{"frame-byte",0,u32(k),u32(c.input.frame[k]),u32(value)})}}
  append(&record.after_list,..c.before_list[:]);for k in 0..<int(result.appended_count) {append(&record.after_list,result.payloads[k])}
  append(&trace.records,record)
 }
 encoded,err:=json.marshal(trace);if err!=nil || os.write_entire_file(os.args[2],encoded)!=nil {os.exit(4)}
 fmt.printf("decision_records=%d\n",len(cases))
}
