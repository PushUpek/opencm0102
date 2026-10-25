package match

// 006FA250 — effect after the action boundary (576 B, one caller).
//
// Ported: every branch and every field write, including the 006BB9A0
// commentary-slot write. Four things stay explicit boundaries supplied by the
// caller; nothing is invented here:
//   * 006FAD40 (21 308 B) — returns boundary_ok and may rewrite the commit
//     byte it receives through &param_3;
//   * 006CFD70 -> 006EA760 (1 017 B) — returns the player at the target cell
//     (or null) and consumes RNG; the caller passes player_found;
//   * 006D6F70 commentary queue — reported as commentary_1f78;
//   * 007103E0 selection — reported as selection; the caller executes it.
//
// Pointer fields are modelled as caller ids: match+0xF57A stores the action id
// and match+0x4761 the player id. No other write is simplified.
//
// Corrections against the earlier reduced helpers (boundary_reaction.odin,
// boundary_event.odin):
//   * the reaction bound is int(2 * distance * distance) — the original computes
//     cm_distance twice, FMULs the results and doubles the product before
//     __ftol; it is not int(distance);
//   * rng(0) returns 0 without advancing the cursor, so a zero bound performs
//     no draw (FUN_0090cfc0 first instruction);
//   * the commentary-8 path does not return: it falls through to the selection
//     block, which boundary_event.odin modelled as mutually exclusive.

BOUNDARY_CTX_NEXT :: 0x01
BOUNDARY_CTX_SIDE :: 0x27
BOUNDARY_CTX_BUSY :: 0x2B
BOUNDARY_CTX_FROM :: 0x102
BOUNDARY_CTX_TO :: 0x103

MATCH_SIDE :: 0x8EAE
MATCH_STATE :: 0x8EB2
MATCH_FROM :: 0x8EA7
MATCH_TO :: 0x8EA8
MATCH_COUNTER :: 0x8D46
MATCH_ACTION :: 0xF57A
MATCH_POSSESSION :: 0xF582
MATCH_REACTION :: 0xF5CA
MATCH_LAST_SIDE :: 0x8EAB

COMMENTARY_CHECK :: 0x4761
COMMENTARY_CODE :: 0x475F
COMMENTARY_PLAYER :: 0x4761
COMMENTARY_ARG3 :: 0x4765
COMMENTARY_ARG4 :: 0x4769
COMMENTARY_ARG5 :: 0x475A
COMMENTARY_ARG6 :: 0x475B
COMMENTARY_ARG7 :: 0x475C
COMMENTARY_ARG8 :: 0x475D
COMMENTARY_ARG9 :: 0x475E

// 006BB9A0 — writes the commentary slot only when match+0x4761 is null.
commentary_slot_write :: proc(
	match: []u8,
	code: u16,
	player_id: u32,
	arg3: u32,
	arg4, arg5: u8,
	x, y: u8,
	arg8, arg9: u8,
) -> bool {
	if len(match) < 0x476A {return false}
	if read_u32(match, COMMENTARY_CHECK) != 0 {return false}
	put_u16(match, COMMENTARY_CODE, code)
	put_u32(match, COMMENTARY_PLAYER, player_id)
	put_u32(match, COMMENTARY_ARG3, arg3)
	match[COMMENTARY_ARG4] = arg4
	match[COMMENTARY_ARG5] = arg5
	match[COMMENTARY_ARG6] = x
	match[COMMENTARY_ARG7] = y
	match[COMMENTARY_ARG8] = arg8
	match[COMMENTARY_ARG9] = arg9
	return true
}

Boundary_Effect_Input :: struct {
	boundary_ok: bool, // 006FAD40 return
	param1_is_6: bool, // param_1 == 0x36
	commit: bool, // param_3 after 006FAD40
	player_found: bool, // 006CFD70 returned non-null
	action_valid: bool, // param_2 != null
	action_id: u32, // modelled pointer for match+0xF57A
	player_id: u32, // modelled pointer for match+0x4761
}

Boundary_Effect_Result :: struct {
	ok: bool,
	state7: bool,
	commentary8: bool,
	commentary_1f78: bool,
	selection: bool,
	distance: f32,
	roll_bound: int,
	reaction_roll: int,
	selection_product: int,
	selection_roll: int,
	reaction_draw: bool,
	selection_draw: bool,
}

// Inputs: ctx (006B98C0's action context `this`), match (the object at
// this+0x19E), player (006CFD70 result), action (param_2). The two RNG
// procedures are injected; roll_reaction must add the draw to its state only
// when it is called, and this port never calls it for a zero bound.
boundary_effect :: proc(
	ctx, match, player, action: []u8,
	input: Boundary_Effect_Input,
	table: []f32,
	roll_reaction: proc "contextless" (int) -> int,
	roll_selection: proc "contextless" (int) -> int,
) -> Boundary_Effect_Result {
	res: Boundary_Effect_Result
	if len(ctx) <= BOUNDARY_CTX_TO || len(match) < 0xF610 {return res}
	ctx[BOUNDARY_CTX_BUSY] += 1
	res.ok = true
	if !input.boundary_ok {return res}

	side := ctx[BOUNDARY_CTX_SIDE]
	if !input.param1_is_6 && input.player_found {
		if len(player) < 0x104 {res.ok = false; return res}
		lane: i8
		if player[0x27] == 0 {lane = 11}
		player_x := i8(player[0x102])
		player_y := i8(player[0x103])
		dist, ok := table_distance(table, player_x, player_y, 4, lane)
		if !ok {res.ok = false; return res}
		res.distance = dist
		// x87: d*d is exact in the 64-bit mantissa, the double is exact, __ftol truncates.
		bound := int(f64(dist) * f64(dist) * 2.0) // trunc toward zero, as __ftol
		res.roll_bound = bound
		roll := 0
		if bound != 0 {
			roll = roll_reaction(bound)
			res.reaction_draw = true
		}
		res.reaction_roll = roll
		if roll != 0 {
			res.commentary_1f78 = true
			counter := MATCH_REACTION + int(side)*0x36
			if counter >= len(match) {res.ok = false; return res}
			match[counter] += 1
			player[0x13] += 1
			ctx[BOUNDARY_CTX_NEXT] -= 1
			match[MATCH_FROM] = player[0x102]
			match[MATCH_TO] = player[0x103]
			match[MATCH_STATE] = 7
			match[MATCH_SIDE] = side == 0 ? 1 : 0
			put_u32(match, MATCH_POSSESSION, 0)
			res.state7 = true
			return res
		}
		res.commentary8 = commentary_slot_write(
			match,
			0xFFFF,
			input.player_id,
			0,
			0,
			8,
			player[0x102],
			player[0x103],
			0xFF,
			0xFF,
		)
	}

	if match[MATCH_STATE] != 0 || !input.commit {return res}
	put_u32(match, MATCH_ACTION, input.action_id)
	match[MATCH_LAST_SIDE] = side
	if side != 0xFF {
		write_at := MATCH_COUNTER + int(side)
		read_at := MATCH_COUNTER + (side == 0 ? 1 : 0)
		if write_at >= len(match) || read_at >= len(match) {res.ok = false; return res}
		match[write_at] += 1
		value := i8(match[read_at])
		if value > 0 {match[read_at] = u8(value - 10)}
	}
	if !input.action_valid {return res}
	if len(action) < 0x108 {res.ok = false; return res}
	if action[0x2B] != 0 {return res}
	product := int(i8(action[0x105])) * int(i8(action[0x107]))
	roll := roll_selection(0x50)
	res.selection_product = product
	res.selection_roll = roll
	res.selection_draw = true
	if product > roll {res.selection = true}
	return res
}

put_u16 :: proc(b: []u8, at: int, v: u16) {
	b[at] = u8(v)
	b[at+1] = u8(v >> 8)
}

put_u32 :: proc(b: []u8, at: int, v: u32) {
	put_u16(b, at, u16(v))
	put_u16(b, at+2, u16(v >> 16))
}
