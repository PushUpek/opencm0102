package legacy_match
Refresh_Graph :: struct {clubs:[]Resolver_Club,humans:[]Resolver_Human,states:[]Resolver_Session,roots:[2]u32}
refresh_source_slot :: proc(x:^Refresh_Pipeline_Input,alternate:bool)->(slot:i8,ok:bool) {
 if x.graph==nil {return select_source_slot(x.club,alternate,false,x.limits,x.rows,x.staff_ids)}
 if x.side>1 {return 0,false}
 g:=x.graph^
 return select_source_slot_graph(g.clubs,g.humans,g.states,g.roots[int(x.side)],alternate,false,x.limits,x.rows,x.staff_ids)
}
refresh_human_optional :: proc(club:Source_Club,limits:Source_Limits,states:[]Human_Control_State,graph:^Refresh_Graph,side:int)->(human,ok:bool) {
 if graph==nil {return refresh_human_control(club,limits,states)}
 if side<0 || side>1 {return false,false}
 return resolve_club_control(graph.clubs,graph.humans,graph.states,graph.roots[side],limits,false,1)
}
