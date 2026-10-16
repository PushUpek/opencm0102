package main
import "core:os"
import "core:fmt"
import "core:encoding/json"
import m "../../src/legacy/match"
import p "../../src/sim/penalty"
import rng "../../src/sim/random"
Row_Entry :: struct {index:int,value:m.Source_Row}
ID_Entry :: struct {index:int,value:i32}
Source_Check :: struct {index,precision:int,expected_source,expected_adjustment:i8}
Case :: struct {
 index:int,
 x:m.Refresh_Pipeline_Input,
 working:m.Working_Attribute_Input,
 skills:[70]i8,
 player_0d:i16,player_12:u8,manager_0e:i8,
 context71:p.Working_71_Input,d5:p.Working_D5_Input,f5:p.Working_F5_Context,
 post:p.Working_After_F5_Input,
 staff57,staff5d:i8,other0d:i16,
 has_relations:bool,relations:p.Working_Relations,relation_context:p.Working_Relation_Context,
 balance:p.Working_Final_Balance_Input,penalty:p.Position_Penalty_Context,field4d:f32,
}
Bundle :: struct {
 limits:m.Source_Limits,clubs:[2]m.Source_Club,managers:[2]m.Working_Manager,
 human_states:[]m.Human_Control_State,positions:m.Position_Context,
 rows:[]Row_Entry,staff_ids:[]ID_Entry,players:[2][20]m.Source_Player,identities:[2][20]u32,
 random:rng.State,table:[]i32,record40,record41:u8,cases:[]Case,source_checks:[]Source_Check,
}
Result :: struct {
 player_index:int,precision:int,update_state:bool,
 value_bits:[34]u32,initial,final:p.Derived_Attributes,
 penalty:i16,team_counter:u8,auxiliary:p.Auxiliary_Bytes,
 rolls:p.Auxiliary_Rolls,random:rng.State,
}
main :: proc() {
 snapshot_mode:=len(os.args)==4 && os.args[3]=="--captured-snapshot"
 if len(os.args)!=3 && !snapshot_mode {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 b:Bundle
 parse_error:=json.unmarshal(data,&b);if parse_error!=nil {fmt.eprintln(parse_error);os.exit(2)}
 if ((!snapshot_mode && len(b.cases)!=22) || (snapshot_mode && (len(b.cases)<1 || len(b.cases)>22))) || len(b.table)!=51000 {os.exit(2)}
 if (!snapshot_mode && len(b.source_checks)!=93) || (snapshot_mode && len(b.source_checks)!=0) {os.exit(2)}
 for check in b.source_checks {
  if check.index<0 || check.index>=40 {os.exit(2)}
  source:=b.players[check.index/20][check.index%20].source
  actual,valid:=p.refresh_source(source,p.Precision(check.precision))
  if !valid || actual!=check.expected_source || source.link_adjustment!=check.expected_adjustment {
   fmt.eprintf("Source adapter mismatch player=%d precision=%d\n",check.index,check.precision);os.exit(3)
  }
 }
 rows:=make([]m.Source_Row,int(b.limits.clubs)+32);defer delete(rows)
 for entry in b.rows {if entry.index<0 || entry.index>=len(rows) {os.exit(2)};rows[entry.index]=entry.value}
 count:=0;for entry in b.staff_ids {count=max(count,entry.index+1)}
 ids:=make([]i32,count);defer delete(ids)
 for entry in b.staff_ids {if entry.index<0 {os.exit(2)};ids[entry.index]=entry.value}
 results:=[dynamic]Result{};defer delete(results)
 for &c in b.cases {for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for update in ([2]bool{false,true}) {
  x:=c.x;w:=c.working;positions:=b.positions;state:=b.random
  x.club=b.clubs[x.side];x.limits=b.limits;x.rows=rows;x.staff_ids=ids;x.players=b.players
  w.clubs=b.clubs;w.managers=b.managers;w.human_states=b.human_states
  relation:=c.relation_context;if c.has_relations {relation.relations=&c.relations}
  penalty:=c.penalty;penalty.update_state=update
  s:=c.skills
  caller,ok:=m.refresh_caller(&x,&w,&positions,s[0x23],s[0x24],s[0x26],s[0x27],s[0x2a],s[0x2b],s[0x31],s[0x32],s[0x33],s[0x35],s[0x37],s[0x38],s[0x39],s[0x3a],s[0x3e],s[0x41],c.player_0d,c.player_12,c.manager_0e,s[0x43],c.context71,s[0x1d],s[0x1c],s[0x1f],s[0x20],s[0x22],s[0x28],s[0x29],s[0x2e],s[0x36],c.d5,s[0x3f],s[0x40],s[0x42],c.f5,c.post,&state,b.table,c.staff57,c.staff5d,c.other0d,b.record40,relation,b.identities,b.record41,c.balance,penalty,c.field4d,precision)
  if !ok {fmt.eprintf("Full API rejected player=%d precision=%d update=%v\n",c.index,precision,update);os.exit(3)}
  with_aux:=caller.previous;integrated:=with_aux.previous;all:=integrated.previous
  complete:=all.previous.previous.previous
  value_bits:[34]u32;for value,i in complete.values {value_bits[i]=transmute(u32)value}
  append(&results,Result{c.index,int(precision),update,value_bits,all.initial,all.final,integrated.penalty,integrated.team_counter,with_aux.auxiliary,caller.rolls,state})
 }}}
 output,encode_error:=json.marshal(results[:]);if encode_error!=nil {fmt.eprintln(encode_error);os.exit(4)};defer delete(output)
 if os.write_entire_file(os.args[2],output)!=nil {os.exit(4)}
 fmt.printf("players=%d API_calls=%d rejected=0\n",len(b.cases),len(results))
}
