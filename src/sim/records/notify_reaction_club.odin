package records
import rng "../random"

Notify_Reaction_Club_Input :: struct {
 reaction:Notify_Reaction_Input,
 manager_present,source_rel_present,manager_rel_present:bool,
 // Stable identity tokens: 0=null, 1=source, 2=manager, others distinct.
 source_rel,manager_rel:[6]u32,
}
Notify_Reaction_Club_Result :: struct {
 reaction:Notify_Reaction_Result,
 source_rel:[6]u32,
 helper_trace:u32,
}
// Club present; distinct source/manager and distinct relation blocks.
// Membership reads manager relations; mutation targets source relations.
notify_reaction_with_club :: proc(input:Notify_Reaction_Club_Input,state:^rng.State,table:[]i32)->(out:Notify_Reaction_Club_Result,ok:bool){
 out.source_rel=input.source_rel
 out.reaction,ok=notify_reaction_no_club(input.reaction,state,table)
 if !ok || !input.manager_present {return out,ok}
 effect:=i32(i8(out.reaction.message[45]))
 if effect==0 {return out,true}
 positive:=effect==1
 offset:=0;if positive {offset=3}
 out.helper_trace=1;if !positive {out.helper_trace=4}
 found:=false
 if input.manager_rel_present {for j in 0..<3 {if input.manager_rel[offset+j]==1 {found=true}}}
 if found {
  code:u32=2;if !positive {code=5}
  out.helper_trace=(out.helper_trace<<4)|code
  if input.source_rel_present {for j in 0..<3 {if out.source_rel[offset+j]==2 {out.source_rel[offset+j]=0;break}}}
 }
 site:u32=0x631347;bound:=i32(i8(input.reaction.source59))
 if !positive {site=0x6313e4;bound=i32(i8(input.reaction.source5d))}
 draw,draw_ok:=rng.bounded_traced(state,table,bound,.Bits_53,&out.reaction.trace,site)
 if !draw_ok {return out,false}
 insert:=draw>5;if !positive {insert=draw==0}
 if !insert {return out,true}
 code:u32=3;if !positive {code=6}
 out.helper_trace=(out.helper_trace<<4)|code
 if !input.source_rel_present {return out,true}
 destination:=0;opposite:=3;nested_site:u32=0x547ab2
 if !positive {destination=3;opposite=0;nested_site=0x547b9a}
 for j in 0..<3 {if out.source_rel[destination+j]==2 {return out,true}}
 for j in 0..<3 {if out.source_rel[opposite+j]==2 {out.source_rel[opposite+j]=0;return out,true}}
 for j in 0..<3 {if out.source_rel[destination+j]==0 {out.source_rel[destination+j]=2;return out,true}}
 choice,choice_ok:=rng.bounded_traced(state,table,3,.Bits_53,&out.reaction.trace,nested_site)
 if !choice_ok {return out,false}
 if choice>=0 && choice<3 {out.source_rel[destination+int(choice)]=2}
 return out,true
}
