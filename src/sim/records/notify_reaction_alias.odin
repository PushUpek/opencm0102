package records
import rng "../random"

Notify_Reaction_Alias_Input :: struct {
 club:Notify_Reaction_Club_Input,
 shared_rel,same_person:bool,
}
Notify_Reaction_Alias_Result :: struct {
 club:Notify_Reaction_Club_Result,
 manager_rel:[6]u32,
}
// Alias variants of the club reaction. Identity1 is source; manager is1 or2.
notify_reaction_aliased :: proc(input:Notify_Reaction_Alias_Input,state:^rng.State,table:[]i32)->(out:Notify_Reaction_Alias_Result,ok:bool){
 c:=input.club
 if input.same_person && (!c.manager_present || c.manager_rel_present!=c.source_rel_present) {return out,false}
 shared:=input.shared_rel || input.same_person
 if shared && c.manager_rel_present!=c.source_rel_present {return out,false}
 out.club.source_rel=c.source_rel;out.manager_rel=c.manager_rel
 if shared {out.manager_rel=c.source_rel}
 out.club.reaction,ok=notify_reaction_no_club(c.reaction,state,table)
 if !ok || !c.manager_present {return out,ok}
 effect:=i32(i8(out.club.reaction.message[45]));if effect==0 {return out,true}
 positive:=effect==1;offset:=0;if positive {offset=3}
 target:u32=2;if input.same_person {target=1}
 out.club.helper_trace=1;if !positive {out.club.helper_trace=4}
 found:=false
 if c.manager_rel_present {for j in 0..<3 {if out.manager_rel[offset+j]==1 {found=true}}}
 if found {
  code:u32=2;if !positive {code=5}
  out.club.helper_trace=(out.club.helper_trace<<4)|code
  if c.source_rel_present {for j in 0..<3 {if out.club.source_rel[offset+j]==target {out.club.source_rel[offset+j]=0;break}}}
 }
 site:u32=0x631347;bound:=i32(i8(c.reaction.source59))
 if !positive {site=0x6313e4;bound=i32(i8(c.reaction.source5d))}
 draw,draw_ok:=rng.bounded_traced(state,table,bound,.Bits_53,&out.club.reaction.trace,site)
 if !draw_ok {return out,false}
 insert:=draw>5;if !positive {insert=draw==0}
 if insert {
  code:u32=3;if !positive {code=6};out.club.helper_trace=(out.club.helper_trace<<4)|code
  // 00547AF0 uniquely rejects source==manager before reading the extra record.
  if c.source_rel_present && (positive || !input.same_person) {
   destination:=0;opposite:=3;nested_site:u32=0x547ab2
   if !positive {destination=3;opposite=0;nested_site=0x547b9a}
   done:=false
   for j in 0..<3 {if out.club.source_rel[destination+j]==target {done=true}}
   if !done {for j in 0..<3 {if out.club.source_rel[opposite+j]==target {out.club.source_rel[opposite+j]=0;done=true;break}}}
   if !done {for j in 0..<3 {if out.club.source_rel[destination+j]==0 {out.club.source_rel[destination+j]=target;done=true;break}}}
   if !done {
    choice,choice_ok:=rng.bounded_traced(state,table,3,.Bits_53,&out.club.reaction.trace,nested_site)
    if !choice_ok {return out,false}
    if choice>=0 && choice<3 {out.club.source_rel[destination+int(choice)]=target}
   }
  }
 }
 if shared {out.manager_rel=out.club.source_rel}
 return out,true
}
