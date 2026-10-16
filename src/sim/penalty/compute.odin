package penalty

// Original interval 0x006EECBE..0x006EF5D7. Attribute refresh before it and
// derived attribute writes after it are separate steps, not part of this API.
compute_unscaled :: proc(a: Position_Attributes, first_mask, second_mask: u16, tactical_flag, update_state: bool,
	team_counter: u8, precision: Precision) -> (value: i16, counter: u8, ok: bool) {
	p, valid := base(a,first_mask,second_mask,tactical_flag,precision)
	if !valid { return 0,team_counter,false }
	counter = team_counter
	if first_mask != second_mask {
		skill := 20
		if second_mask & 2 != 0 { skill = int(a[1]) }
		else if second_mask & 4 != 0 { skill = int(a[2]) }
		else if second_mask & 8 != 0 { skill = int(a[3]) }
		else if second_mask & 0x10 != 0 { skill = max(int(a[4]),int(a[5])-5) }
		else if second_mask & 0x20 != 0 {
			skill = int(a[5])
			if update_state && first_mask & 0x60 == 0 && second_mask & 0x700 != 0 {
				counter = u8((u16(counter)+1)&255)
			}
		} else if second_mask & 0x40 != 0 {
			skill = int(a[6])
			if update_state && first_mask & 0x40 == 0 && second_mask & 0x700 != 0 {
				counter = u8((u16(counter)+2)&255)
			}
		}
		p += i16((-3*(20-skill))/4)
	}
	// The second-mask side term is applied even when the two masks are equal.
	side_skill := 20
	if second_mask & 0x80 != 0 { side_skill = int(a[9]) }
	else if second_mask & 0x100 != 0 { side_skill = max(int(a[9])/2,int(a[10])) }
	else if second_mask & 0x200 != 0 { side_skill = int(a[10]) }
	else if second_mask & 0x400 != 0 { side_skill = max(int(a[8])/2,int(a[10])) }
	else if second_mask & 0x800 != 0 { side_skill = int(a[8]) }
	p += i16(side_skill/2-10)
	return p,counter,true
}

// Compatibility API for the original integer 1..20 scaling contract.
compute :: proc(a: Position_Attributes, first_mask, second_mask: u16, tactical_flag, update_state: bool,
 versatility, team_counter: u8, precision: Precision) -> (value: i16, counter: u8, ok: bool) {
 raw, next, valid := compute_unscaled(a,first_mask,second_mask,tactical_flag,update_state,team_counter,precision)
 if !valid {return 0,team_counter,false}
 value,valid=scale(raw,versatility,precision)
 if !valid {return 0,team_counter,false}
 return value,next,true
}
