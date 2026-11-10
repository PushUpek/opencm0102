package match
import r "../random"
import "core:fmt"

// 006C38C0 — cm_role_query (42 B) and 00715F50 — role-driven direction adjust
// (379 B).
//
// role_query reads the u16 role word from the per-side table pointed to by
// match+0x8EBC/+0x8EC0 for the player's slot (+0x19, valid 0..10).
//
// 00715F50 returns param_1, or a role/side-derived byte divided by three, after
// up to six bounded draws: 0x15 once, then club attributes +0x18/+0x19/+0x17
// against 0x29 for the three boost branches. The 0x80/0x200/0x100/0x400/0x800
// bits of the role word gate those branches exactly as in the disassembly.

ROLE_SLOT_LIMIT :: 11

role_query :: proc(arena: []u8, match_at: int, player_at: int) -> u16 {
	if player_at < 0 || player_at+0x28 >= len(arena) {return 0}
	slot := i8(arena[player_at+0x19])
	if slot < 0 || int(slot) >= ROLE_SLOT_LIMIT {return 0}
	side := i8(arena[player_at+0x27])
	table_pointer := read_u32(arena, match_at+0x8EBC+int(side)*4)
	if table_pointer < FIXTURE_BASE {return 0}
	table := int(table_pointer - FIXTURE_BASE)
	at := table+int(slot)*2
	if at < 0 || at+2 > len(arena) {return 0}
	return read_u16(arena, at)
}

@(private)
draw_bounded :: proc(rng: proc "contextless" (int) -> int, source: ^Match_Random_Source, bound: int) -> int {
	if source != nil {return match_roll(rng,source,bound)}
	if bound == 0 {return 0}
	return rng(bound)
}

// 00715F50: returns the direction byte and an ok flag (false only when a needed
// pointer is outside the arena; the original would dereference it).
role_adjust :: proc(arena: []u8, player_at: int, param: u8, rng: proc "contextless" (int) -> int, source: ^Match_Random_Source = nil, loc := #caller_location) -> (value: i32, ok: bool) {
	if r.Debug_Draws {fmt.eprintln("ROLEADJ",player_at,loc.line,loc.file_path)}
	if player_at < 0 || player_at+0x19E+4 > len(arena) {return 0, false}
	match_pointer := read_u32(arena, player_at+0x19E)
	match_at := 0
	if match_pointer >= FIXTURE_BASE {match_at = int(match_pointer-FIXTURE_BASE)}
	role := role_query(arena, match_at, player_at)
	if role&1 != 0 {return i32(param), true}
	clarity := i32(i8(arena[player_at+0x10A]))
	if i32(u8(draw_bounded(rng, source, 0x15))) <= clarity*2 {return i32(param), true}
	if match_pointer >= FIXTURE_BASE && match_at+0x8EC4 > len(arena) {return 0, false}
	role = role_query(arena, match_at, player_at)
	club_valid := read_u32(arena, player_at+0x6D) >= FIXTURE_BASE
	club := 0
	if club_valid {club = int(read_u32(arena, player_at+0x6D)-FIXTURE_BASE)}
	player_side := arena[player_at+0x27]
	final_param := param
	adjusted := param
	if role&0x80 == 0 {
		if !club_valid || club+0x1A >= len(arena) {return 0, false}
		a := draw_bounded(rng, source, int(i8(arena[club+0x18])))
		b := draw_bounded(rng, source, 0x29)
		if b < a {
			if player_side != 0 {adjusted = 7} else {adjusted = 1}
		}
	}
	combined: u8
	if role&0x200 == 0 && role&0x100 == 0 && role&0x400 == 0 {
		if !club_valid || club+0x1A >= len(arena) {return 0, false}
		a := draw_bounded(rng, source, int(i8(arena[club+0x19])))
		b := draw_bounded(rng, source, 0x29)
		if b < a {
			combined = u8(i32(adjusted)+4)
		} else {
			combined = u8(i32(adjusted)+i32(param))
		}
	} else {
		combined = u8(i32(adjusted)+i32(param))
	}
	if role&0x800 == 0 {
		if !club_valid || club+0x1A >= len(arena) {return 0, false}
		a := draw_bounded(rng, source, int(i8(arena[club+0x17])))
		b := draw_bounded(rng, source, 0x29)
		if b < a {
			if player_side != 0 {final_param = 1} else {final_param = 7} // 0xFA + 7 truncated to a byte
		}
	}
	total := u8(i32(combined)+i32(final_param))
	signed := i32(transmute(i8)total)
	return signed / 3, true
}

// 006C38F0: the same slot lookup as role_query but from the secondary table
// pointers at match+0x8EC4 / +0x8EC8. Returns 0 for slots outside 0..10.
role_query_secondary :: proc(arena: []u8, match_at: int, player_at: int) -> u16 {
	if player_at < 0 || player_at+0x28 >= len(arena) {return 0}
	slot := i8(arena[player_at+0x19])
	if slot < 0 || int(slot) >= ROLE_SLOT_LIMIT {return 0}
	side := i8(arena[player_at+0x27])
	table_pointer := read_u32(arena, match_at+0x8EC4+int(side)*4)
	if table_pointer < FIXTURE_BASE {return 0}
	table := int(table_pointer - FIXTURE_BASE)
	at := table+int(slot)*2
	if at < 0 || at+2 > len(arena) {return 0}
	return read_u16(arena, at)
}
