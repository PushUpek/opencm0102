package main
import "core:fmt"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
import rec "../../src/sim/records"

Full_Fixture :: struct {model:g.Choice_Caller_Input,clubs:[98]rec.External_Club,competitions:[2]rec.External_Competition,availability:[17][2]u8,mapping:[96]u32,entries:[96][2]i32}
full_record :: proc(pointer:u32,k:int)->u32 {
 if pointer==0 {return 0}
 if pointer<0x20014000 || (pointer-0x20014000)%110!=0 || (pointer-0x20014000)/110>=40 {fail(k,"full record identity")}
 return (pointer-0x20014000)/110+1
}
// Fixture adapter supplies raw arena data and explicit synthetic module inputs.
// The production caller has no acquisition-event or already-computed score input.
full_fixture :: proc(world:^Full_Fixture,input,header:[]u8,k:int,p:n.Precision) {
 world.model.match_side=input[0x8eae];world.model.state=i8(input[0x8ea9]);world.model.source_x=i8(u32le(header[8:]));world.model.source_y=i8(u32le(header[12:]));world.model.selector=i8(u32le(header[16:]));world.model.random=state(header[28:]);world.model.precision=p
 outputs:=u32le(header[20:]);world.model.initial_outputs={u8(outputs),u8(outputs>>8),u8(outputs>>16),u8(outputs>>24)}
 subject:=arena_offset(input,u32le(input[0xf582:]),446,k);if subject<0x4796 || (subject-0x4796)%446!=0 || (subject-0x4796)/446>=40 {fail(k,"full subject")};world.model.subject=u8((subject-0x4796)/446)
 world.model.line_af=input[0x8eaf];world.model.line_b0=input[0x8eb0];world.model.match_angle=i16(u16(input[0x8ed8])|u16(input[0x8ed9])<<8)
 for &v,i in world.model.angles {v=i16(((i+203)*17)%360)}
 world.model.class_ids={101,102,103,104,105,106,201,202,203}
 for &player,i in world.model.players {at:=0x4796+i*446;copy(player.data[:],input[at:at+446]);player.record=full_record(u32le(input[at+0x69:]),k)}
 aux:=arena_offset(input,u32le(input[subject+0x6d:]),0x3c,k);world.model.players[world.model.subject].aux30=i8(input[aux+0x30]);world.model.players[world.model.subject].aux3b=i8(input[aux+0x3b])
 source_record:=arena_offset(input,u32le(input[subject+0x69:]),110,k);world.model.source_trait=i8(input[source_record+0x5b])
 class_pointer:=u32le(input[source_record+0x1a:]);if class_pointer!=0 {world.model.class_present=true;at:=arena_offset(input,class_pointer,4,k);world.model.class_id=i32(u32le(input[at:]))}
 relation_pointer:=u32le(input[source_record+0x65:]);if relation_pointer!=0 {
  at:=arena_offset(input,relation_pointer,0x34,k);world.model.relations.present=true
  for j in 0..<3 {world.model.relations.positive[j]=full_record(u32le(input[at+0x1c+j*4:]),k);world.model.relations.negative[j]=full_record(u32le(input[at+0x28+j*4:]),k)}
 }
 for side in 0..<2 {
  tactics:=arena_offset(input,u32le(input[0x8ebc+side*4:]),22,k)
  for j in 0..<11 {world.model.tactics[side][j]=u16(input[tactics+j*2])|u16(input[tactics+j*2+1])<<8}
  for j in 0..<256 {world.model.flags[side][j]=u64le(input[0xaa6d+side*0x18e3+(j-128)*8:])}
  world.model.match_tactics[side]=u32le(input[0x9766+side*0x18e3:])
  roster:=arena_offset(input,u32le(input[0x9032+side*208+0x23:]),20*446,k)
  for j in 0..<20 {world.model.roster_records[side][j]=full_record(u32le(input[roster+j*446+0x69:]),k);world.model.roster_slots[side][j]=i8(input[roster+j*446+0x19])}
  for j in 0..<108 {
   base:=0x215e+j*90;world.model.cells[side][j].count=i8(input[base+0x58+side])
   for t in 0..<max(0,min(11,int(world.model.cells[side][j].count))) {
    pointer:=u32le(input[base+side*44+t*4:]);at:=arena_offset(input,pointer,446,k)
    if at<0x4796 || (at-0x4796)%446!=0 || (at-0x4796)/446>=40 {fail(k,"full cell identity")};world.model.cells[side][j].ids[t]=u8((at-0x4796)/446)
   }
  }
 }
 meta:=arena_offset(input,u32le(input[0x4792:]),0x42,k);context_pointer:=u32le(input[meta+0x14:]);if context_pointer!=0 {at:=arena_offset(input,context_pointer,0x6b,k);world.model.has_context=true;world.model.context_word=i16(u16(input[at+0x69])|u16(input[at+0x6a])<<8)}
 generated:=k/3>=164 && k/3<196
 for &club,i in world.clubs {
  club.competition= -1;if !generated && i>=2 {continue}
  at:=0x16000+i*581;if i>=2 {at=0x20000+(i-2)*581}
  club.id=i32(u32le(input[at:]));parent:=u32le(input[at+0x53:]);if parent!=0 {club.parent_id=i32(u32le(input[arena_offset(input,parent,4,k):]))}
  cp:=u32le(input[at+0xcf:]);if cp!=0 {if !generated || cp<0x20018100 || cp>0x20018130 || (cp-0x20018100)%0x30!=0 {fail(k,"full competition identity")};club.competition=i32((cp-0x20018100)/0x30)}
 }
 for &v,i in world.mapping {v=u32(i)+2}
 if generated {
  for &c,i in world.competitions {at:=0x18100+i*0x30;c.year=i32(u32le(input[at:]));owner:=u32le(input[at+0x24:]);c.has_owner=owner!=0;if owner!=0 {owner_at:=arena_offset(input,owner,0x57,k);score:=u32le(input[owner_at+0x53:]);c.owner_score=i32(u32le(input[arena_offset(input,score,0x8c,k)+0x88:]))}}
  calendar:=u32le(input[0x18000:]);if u32le(input[0x18004:])!=17 {fail(k,"full availability count")};at:=arena_offset(input,calendar,17*0xa6ef,k)
  for &v,i in world.availability {v={input[at+i*0xa6ef+0x9a05],input[at+i*0xa6ef+0x9a06]}}
 }
 entries:=arena_offset(input,u32le(input[0x10801:]),96*145,k)
 for &v,i in world.entries {v={i32(u32le(input[entries+i*145+0x56:])),i32(u32le(input[entries+i*145+0x5a:]))}}
 for side in 0..<2 {
  cp:=u32le(input[meta+0x1c+side*4:]);if cp<0x20016000 || (cp-0x20016000)%581!=0 || (cp-0x20016000)/581>=2 {fail(k,"full external club")}
  world.model.external[side]={clubs=world.clubs[:2],competitions=world.competitions[:0],availability=world.availability[:0],generated=world.mapping[:0],entries=world.entries[:],record_count=40,base_count=64,generated_count=8,year=2026,subject=(cp-0x20016000)/581,mode=i32(input[meta+0x40+side]==0)}
  if generated {world.model.external[side].clubs=world.clubs[:];world.model.external[side].competitions=world.competitions[:];world.model.external[side].availability=world.availability[:];world.model.external[side].generated=world.mapping[:]}
 }
}
check_full_caller :: proc(input,header,draws,proposals,checkpoints:[]u8,k:int,p:n.Precision,table:[]i32) {
 world:Full_Fixture;full_fixture(&world,input,header,k,p)
 model,ok:=g.choice_caller(world.model,table)
 if !ok {fail(k,"independent full caller domain")}
 if model.draw_count!=len(draws)/44 {fmt.eprintf("full draw counts expected=%d actual=%d\n",model.draw_count,len(draws)/44);fail(k,"independent full RNG count")}
 for j in 0..<model.draw_count {
  expected:=model.draws[j];actual:=draws[j*44:];d:=expected.record
  if expected.candidate!=u32le(actual[8:]) || d.site!=u32le(actual) || d.depth!=u32le(actual[4:]) || d.bound!=i32(u32le(actual[12:])) || d.result!=i32(u32le(actual[16:])) || d.before!=state(actual[20:]) || d.after!=state(actual[32:]) {fmt.eprintf("full first RNG difference event=%d expected=%v actual-site=%08x\n",j,expected,u32le(actual));fail(k,"independent full RNG")}
 }
 seen:[40]bool
 for j in 0..<len(checkpoints)/440 {seen[u32le(checkpoints[j*440:])]=true}
 if model.entered!=seen {fail(k,"independent full candidate eligibility")}
 if model.proposal_count!=len(proposals)/16 {fmt.eprintf("full proposal counts expected=%d actual=%d\n",model.proposal_count,len(proposals)/16);fail(k,"independent full proposal count")}
 for j in 0..<model.proposal_count {
  expected:=model.proposals[j];actual:=proposals[j*16:];outputs:=u32(expected.outputs[0])|u32(expected.outputs[1])<<8|u32(expected.outputs[2])<<16|u32(expected.outputs[3])<<24
  if u32(expected.candidate)!=u32le(actual) || outputs!=u32le(actual[4:]) || expected.old_score!=i32(u32le(actual[8:])) || expected.score!=i32(u32le(actual[12:])) {fmt.eprintf("full proposal difference index=%d expected=%v actual-score=%d\n",j,expected,i32(u32le(actual[12:])));fail(k,"independent full proposal")}
 }
 outputs:=u32(model.best.outputs[0])|u32(model.best.outputs[1])<<8|u32(model.best.outputs[2])<<16|u32(model.best.outputs[3])<<24
 if model.best.candidate_token!=u32le(header[52:]) || outputs!=u32le(header[56:]) || model.best.score!=i32(u32le(header[60:])) || model.random!=state(header[40:]) || u32(model.match_flag)!=u32le(header[68:]) {fail(k,"independent full outputs/RNG/write")}
}
