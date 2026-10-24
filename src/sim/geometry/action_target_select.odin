package geometry
Action_Target_Select_Context :: struct {
 cell:Action_Target_Cell_Context,
 counts:[108][2]i8,members:[108][2][11]i8,caches:[2]u32,
}
Action_Target_Select_Result :: struct {initialization:Action_Target_Initialize_Result,selection:Action_Target_Cell_Result}
// Present-source, normal kind16 selector including initialization and signed
// count resolution from the complete raw cell grid. Other contexts/diagnostics
// remain outside the contract. Negative count means an empty cell.
action_target_select :: proc(i:Action_Target_Select_Context,table:[]i32)->(out:Action_Target_Select_Result,ok:bool){
 c:=i.cell
 out.selection.players=c.players;out.selection.random=c.random
 if c.source_index>=40||c.roster_base==0||u64(c.roster_base)+40*446>0xffffffff{return out,false}
 source:=c.players[c.source_index]
 out.initialization,ok=action_target_initialize({x=c.x,y=c.y,phase=c.phase,source_present=true,source_token=c.roster_base+u32(c.source_index)*446,source_side=source[0x27],caches=i.caches,precision=c.precision});if !ok||out.initialization.early_return{return out,ok}
 if c.x<0||c.x>8||c.y<0||c.y>11{return out,false}
 cell_index:=int(c.x)*12+int(c.y);side:=int(out.initialization.side);count:=int(i.counts[cell_index][side]);if count>11{return out,false};if count<0{count=0}
 indices:=i.members[cell_index][side]
 c.candidate_indices=indices[:count]
 out.selection,ok=action_target_select_cell(c,table);return out,ok
}
