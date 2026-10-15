package tactics

// 0x005B73A0: first matching role and side win. GK defaults to centre.
split_position :: proc(mask: u16) -> (role,side: u16,ok: bool) {
	for bit: u16=1; bit<=0x40; bit*=2 {if mask&bit!=0 {role=bit;break}}
	if role==0 {return 0,0,false}
	for bit: u16=0x80; bit<=0x800; bit*=2 {
		if mask&bit!=0 || (bit==0x200 && mask&1!=0) {return role,bit,true}
	}
	return 0,0,false
}

// 0x005B7E60. State numbers are preserved; UI/WIB/WOB labels remain unverified.
reference_point :: proc(mask: u16,state,cell_x,cell_y: int) -> (point: Point,ok: bool) {
	if state<0 || state>1 || cell_x<0 || cell_x>2 || cell_y<0 || cell_y>3 {return {},false}
	role,side,valid:=split_position(mask)
	if !valid {return {},false}
	rows: [7][2][4]i16 = {
		{{0,1,2,3},{0,2,4,6}}, {{1,3,5,9},{2,4,13,15}},
		{{2,7,9,13},{4,9,17,17}}, {{4,9,13,18},{7,11,20,22}},
		{{6,11,16,22},{9,14,23,26}}, {{9,13,19,26},{12,19,27,30}},
		{{13,15,23,31},{15,24,31,34}},
	}
	ri:=0
	for (u16(1)<<uint(ri))!=role {ri+=1}
	y:=rows[ri][state][cell_y]
	extreme:=side==0x80 || side==0x800
	if state==1 && extreme {
		if role==2 || role==4 {y+=1;if cell_y==3 {y+=3}}
		else if role>=8 {y+=1}
	}
	si:=0
	for (u16(0x80)<<uint(si))!=side {si+=1}
	columns: [5]i16
	if role==1 {columns={13,13,13,13,13}}
	else if state==0 {
		columns={7,11,13,15,19}
		if role!=0x40 && cell_y==0 {columns={9,11,13,15,17}}
	} else if role==0x40 {
		if cell_y<2 {columns={2,8,13,18,24}}
		else if cell_y==2 {columns={3,10,13,16,23}}
		else {columns={6,11,13,15,20}}
	} else {
		columns={3,10,13,16,23}
		if (role==2 || role==4) && cell_y==0 {columns={6,11,13,15,20}}
	}
	x:=columns[si]
	narrow:=(role==1 && cell_y>=1) || ((role==2 || role==4) && cell_y==0) || (role==0x40 && !extreme && cell_y==3 && state==1)
	if narrow || role!=1 {
		delta: i16=5
		if narrow {delta=1}
		if cell_x==0 {x=clamp(x-delta,2,17)}
		if cell_x==2 {x=clamp(x+delta,9,24)}
	}
	return {clamp(x,0,26),clamp(y,0,35)},true
}
