package records
import rng "../random"

Parent_Event_Combined_Input :: struct {
 prefix:Parent_Event_Prefix_Input,
 club:Parent_Event_Club_Input,
}
Parent_Event_Combined_Result :: struct {
 prefix:Parent_Event_Prefix_Result,
 club:Parent_Event_Club_Result,
}
// Original419840 entry through4199FB. Both stages consume the same state;
// early prefix guards suppress the whole club stage, not just its RNG.
// Dates/list/419AD0 continuation is still outside this checkpoint.
parent_event_combined :: proc(input:Parent_Event_Combined_Input,state:^rng.State,table:[]i32)->(out:Parent_Event_Combined_Result,ok:bool){
 out.club.relations=input.club.relations
 out.prefix,ok=parent_event_prefix(input.prefix,state,table)
 if !ok || !out.prefix.updated {return out,ok}
 out.club,ok=parent_event_club(input.club,state,table)
 return out,ok
}
