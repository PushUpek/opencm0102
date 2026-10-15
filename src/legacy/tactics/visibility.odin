package tactics

// 0x005B3460. The FIRST other matching mask is decisive, not a global max marker.
overview_visibility :: proc(t: ^Partial_Tactic,slot: int) -> (visible,overlap,ok: bool) {
	if slot<0 || slot>=11 {return false,false,false}
	for other in 0..<11 {
		if other==slot || t.first[other]!=t.first[slot] {continue}
		if transmute(i8)t.markers[other]<transmute(i8)t.markers[slot] {return true,true,true}
		return false,false,true
	}
	return true,false,true
}

// 0x005B4EE0, restricted to actual 3x4 cells (original bounds allow a larger range).
grid_visibility :: proc(t: ^Partial_Tactic,slot,state,cell_x,cell_y: int) -> (visible,overlap,ok: bool) {
	if slot<0 || slot>=11 || state<0 || state>1 || cell_x<0 || cell_x>=3 || cell_y<0 || cell_y>=4 {return false,false,false}
	point:=t.grid[slot][state][cell_x*4+cell_y]
	for other in 0..<11 {
		if other==slot || t.grid[other][state][cell_x*4+cell_y]!=point {continue}
		if other>slot {return true,true,true}
		return false,false,true
	}
	return true,false,true
}
