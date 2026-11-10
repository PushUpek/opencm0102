package main
import "core:fmt"
import "core:os"
import r "../../src/sim/records"

lazy_resolved,lazy_required,lazy_strict_guards:int
lazy_fail :: proc(k:int,what:string){fmt.eprintln("calendar lazy mismatch",k,what);os.exit(3)}
check_calendar_lazy :: proc(k:int,input:r.Decision_Eligibility_Input,clear,blocked:[]u8){
 for j in 0..<922{if (j<130||j>=266)&&clear[j]!=blocked[j]{lazy_fail(k,"paired inputs")}}
 known:=input
 for side in 0..<2{if input.side_flags[side]!=u32le(blocked[914+side*4:]){lazy_fail(k,"paired flags")}}
 unknown:=input;unknown.calendar_blocks=nil;unknown.calendar_unknown=true
 calendar_required:bool
 _,_=r.decision_eligible(unknown,&calendar_required)
 value,valid:=r.decision_fixture_gate(unknown)
 if valid&&(value!=(u32le(clear[926:])!=0)||value!=(u32le(blocked[926:])!=0)){lazy_fail(k,"native alternatives")}
 if calendar_required&&input.fixture_type!=1&&input.fixture_type!=9{
  same:=(input.side_flags[input.side]&0x4000!=0)==(input.side_state[input.side]==3||input.side_state[input.side]==4)
  if valid!=same{lazy_fail(k,"dependency boundary")}
  if valid{lazy_resolved+=1}else{lazy_required+=1}
  known.calendar_blocks=nil
  _,strict:=r.decision_fixture_gate(known)
  if strict{lazy_fail(k,"known empty table")};lazy_strict_guards+=1
  broken:=unknown;broken.graph.availability=nil
  _,strict=r.decision_fixture_gate(broken)
  if strict{lazy_fail(k,"unverified index")};lazy_strict_guards+=1
  clubs:[4]r.External_Club;copy(clubs[:],unknown.graph.clubs)
  clubs[unknown.graph.subject].id=unknown.graph.base_count-unknown.graph.generated_count
  broken=unknown;broken.graph.clubs=clubs[:]
  _,strict=r.decision_fixture_gate(broken)
  if strict{lazy_fail(k,"parent traversal")};lazy_strict_guards+=1
 }
}
