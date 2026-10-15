package tactics

// Original candidate order at 0x009CC368 is also the final tie-break order.
POSITION_CANDIDATES :: [31]u16{
	1,0x82,0x102,0x202,0x402,0x802,0x84,0x104,0x204,0x404,0x804,
	0x88,0x108,0x208,0x408,0x808,0x90,0x110,0x210,0x410,0x810,
	0xa0,0x120,0x220,0x420,0x820,0xc0,0x140,0x240,0x440,0x840,
}
Position_Ranking :: struct { masks: [31]u16, count,score: int }
Classification_Trace :: struct {
	rankings: [2]Position_Ranking,
	anchor_state: int,
	preserved_first,changed_first,averaged_second: bool,
	second_rule: enum {Exact,Same_Side,First,Average},
}

rank_grid :: proc(grid: [12]Point,state: int) -> (ranking: Position_Ranking) {
	ranking.score=0x7fffffff
	for mask in POSITION_CANDIDATES {
		score:=0
		for x in 0..<3 {for y in 0..<4 {
			reference,_:=reference_point(mask,state,x,y)
			actual:=grid[x*4+y]
			score+=abs(int(actual.x)*9/27-int(reference.x)*9/27)+abs(int(actual.y)*12/36-int(reference.y)*12/36)
		}}
		if mask&2!=0 {score*=2}
		if score<ranking.score {ranking.count=0;ranking.score=score}
		if score==ranking.score {ranking.masks[ranking.count]=mask;ranking.count+=1}
	}
	return
}

// 0x005B3560: update a point and reclassify both complete grids for this slot.
// Runtime field T+0x187F is cleared by the original; Partial_Tactic omits it.
set_grid_point :: proc(t: ^Partial_Tactic,slot,state,cell_x,cell_y: int,point: Point) -> (trace: Classification_Trace,ok: bool) {
	if slot<0 || slot>=11 || state<0 || state>1 || cell_x<0 || cell_x>2 || cell_y<0 || cell_y>3 || point.x<0 || point.x>26 || point.y<0 || point.y>35 {return {},false}
	t.grid[slot][state][cell_x*4+cell_y]=point
	for s in 0..<2 {trace.rankings[s]=rank_grid(t.grid[slot][s],s)}
	anchor,index:=0,0
	if trace.rankings[1].score<trace.rankings[0].score {anchor=1}
	// Matching the current first mask overrides score across states; later state wins.
	for s in 0..<2 {for i in 0..<trace.rankings[s].count {
		if trace.rankings[s].masks[i]==t.first[slot] {anchor=s;index=i;trace.preserved_first=true;break}
	}}
	trace.anchor_state=anchor
	first:=trace.rankings[anchor].masks[index]
	if first!=t.first[slot] {
		trace.changed_first=true
		t.first[slot]=first;t.markers[slot]=1
		for other in 0..<11 {if other!=slot && t.first[other]==first {t.markers[other]=0}}
	}
	other:=trace.rankings[1-anchor]
	for i in 0..<other.count {if other.masks[i]==first {
		t.second[slot]=first;trace.second_rule=.Exact;return trace,true
	}}
	_,first_side,_:=split_position(first)
	for i in 0..<other.count {
		_,side,_:=split_position(other.masks[i])
		if side==first_side {t.second[slot]=other.masks[i];trace.second_rule=.Same_Side;return trace,true}
	}
	if other.count!=2 {t.second[slot]=other.masks[0];trace.second_rule=.First;return trace,true}
	roles: [2]int
	for i in 0..<2 {
		role,_,_:=split_position(other.masks[i])
		for (u16(1)<<uint(roles[i]))!=role {roles[i]+=1}
	}
	// Original averaging scans raw side bits, unlike split_position's GK default.
	// If the first candidate is GK (no side bits), it retains the anchor tie index.
	// The second side's initial value is the first candidate's role index.
	sides:=[2]int{index,roles[0]}
	for i in 0..<2 {for side_index in 0..<5 {
		if other.masks[i]&(u16(0x80)<<uint(side_index))!=0 {sides[i]=side_index}
	}}
	t.second[slot]=(u16(1)<<uint((roles[0]+roles[1])/2))|(u16(0x80)<<uint((sides[0]+sides[1])/2))
	trace.averaged_second=true;trace.second_rule=.Average
	return trace,true
}

// 0x005B5A60. Preserve the original duplicate 0x400 result for masks 0x802/0x804.
formation_bit :: proc(mask: u16) -> u32 {
	bits := [31]u32{1,2,4,8,0x10,0x400,0x40,0x80,0x100,0x200,0x400,0x800,0x1000,0x2000,0x4000,0x8000,0x10000,0x20000,0x40000,0x80000,0x100000,0x200000,0x400000,0x800000,0x1000000,0x2000000,0x4000000,0x8000000,0x10000000,0x20000000,0x40000000}
	for candidate,i in POSITION_CANDIDATES {if candidate==mask {return bits[i]}}
	return 0
}
formation_summary :: proc(first: [11]u16) -> u32 {
	bits: u32
	for mask in first {bits|=formation_bit(mask)}
	switch bits {
	case 0x101176c1,0x101b26c1:return 0x101f06c1
	case 0x38115381,0x3a242381:return 0x381b0381
	case 0x280e07c1,0x091a07c1,0x2884ab81,0x280aab81,0x288c07c1,0x281507c1:return 0x280e8b81
	case 0x288a8b81:return 0x281b2381
	}
	return bits
}
