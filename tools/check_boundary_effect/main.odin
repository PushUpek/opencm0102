package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

Draw :: struct {
	reaction_calls:    int,
	reaction_bound:    int,
	reaction_value:    int,
	selection_calls:   int,
	selection_bound:   int,
	selection_value:   int,
}

draw: Draw

roll_reaction :: proc "contextless" (bound: int) -> int {
	draw.reaction_calls += 1
	draw.reaction_bound = bound
	return draw.reaction_value
}

roll_selection :: proc "contextless" (bound: int) -> int {
	draw.selection_calls += 1
	draw.selection_bound = bound
	return draw.selection_value
}

fx: struct {
	ctx:    []u8,
	match:  []u8,
	player: []u8,
	action: []u8,
	table:  []f32,
}

fail :: proc(what: string) {
	fmt.eprintf("boundary-effect: %s\n", what)
	os.exit(3)
}

expect :: proc(cond: bool, what: string) {
	if !cond {fail(what)}
}

zero :: proc(b: []u8) {
	for i in 0 ..< len(b) {b[i] = 0}
}

reset :: proc() {
	zero(fx.ctx)
	zero(fx.match)
	zero(fx.player)
	zero(fx.action)
	draw = {}
}

u16_at :: proc(b: []u8, at: int) -> u16 {
	return u16(b[at]) | u16(b[at+1]) << 8
}

u32_at :: proc(b: []u8, at: int) -> u32 {
	return u32(u16_at(b, at)) | u32(u16_at(b, at+2)) << 16
}

main :: proc() {
	raw, err := os.read_entire_file("tests/fixtures/distance-table-v1.bin", context.allocator)
	if err != nil || len(raw) != 108*4 {os.exit(2)}
	fx.table = make([]f32, 108)
	for i in 0 ..< 108 {
		at := i*4
		bits := u32(raw[at]) | u32(raw[at+1])<<8 | u32(raw[at+2])<<16 | u32(raw[at+3])<<24
		fx.table[i] = transmute(f32)bits
	}
	fx.ctx = make([]u8, 0x104)
	fx.match = make([]u8, 0xF610)
	fx.player = make([]u8, 0x104)
	fx.action = make([]u8, 0x108)
	cases := 0

	// 1. Boundary fails: only the context busy byte is touched.
	reset()
	r := m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action, {}, fx.table[:], roll_reaction, roll_selection)
	expect(r.ok, "case1 ok")
	expect(fx.ctx[0x2B] == 1, "case1 busy")
	expect(!r.state7 && !r.commentary8 && !r.selection, "case1 no branch")
	expect(fx.match[0x8EB2] == 0 && fx.match[0xF57A] == 0, "case1 no writes")
	cases += 1

	// 2. param_1 == '6' skips the player block and without commit does nothing else.
	reset()
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action, {boundary_ok = true, param1_is_6 = true}, fx.table[:], roll_reaction, roll_selection)
	expect(r.ok && !r.selection && draw.selection_calls == 0, "case2 no selection")
	cases += 1

	// 3. Selection: product 100 > roll 99.
	reset()
	fx.action[0x105] = 10
	fx.action[0x107] = 10
	draw.selection_value = 99
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action,
		{boundary_ok = true, param1_is_6 = true, commit = true, action_valid = true, action_id = 0xAABBCCDD},
		fx.table[:], roll_reaction, roll_selection)
	expect(r.ok && r.selection, "case3 selection")
	expect(u32_at(fx.match, 0xF57A) == 0xAABBCCDD, "case3 action id")
	expect(fx.match[0x8EAB] == 0, "case3 side")
	expect(fx.match[0x8D46] == 1, "case3 counter")
	expect(draw.selection_calls == 1 && draw.selection_bound == 0x50, "case3 draw")
	expect(draw.reaction_calls == 0, "case3 no reaction draw")
	cases += 1

	// 4. product == roll does not select.
	reset()
	fx.action[0x105] = 10
	fx.action[0x107] = 10
	draw.selection_value = 100
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action,
		{boundary_ok = true, param1_is_6 = true, commit = true, action_valid = true}, fx.table[:], roll_reaction, roll_selection)
	expect(r.ok && !r.selection, "case4 strict compare")
	cases += 1

	// 5. Busy action blocks selection but not the earlier writes.
	reset()
	fx.action[0x2B] = 1
	fx.action[0x105] = 10
	fx.action[0x107] = 10
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action,
		{boundary_ok = true, param1_is_6 = true, commit = true, action_valid = true}, fx.table[:], roll_reaction, roll_selection)
	expect(r.ok && !r.selection && draw.selection_calls == 0, "case5 busy action")
	expect(fx.match[0x8D46] == 1, "case5 counter still runs")
	cases += 1

	// 6. State 7: distance 6.0, bound 72, roll 1.
	reset()
	fx.ctx[0x27] = 0
	fx.player[0x27] = 0
	fx.player[0x102] = 4
	fx.player[0x103] = 5
	fx.player[0x13] = 50
	fx.match[0xF5CA] = 2
	fx.match[0xF582] = 0xFF
	fx.match[0xF583] = 0xFF
	fx.match[0xF584] = 0xFF
	fx.match[0xF585] = 0xFF
	draw.reaction_value = 1
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action,
		{boundary_ok = true, player_found = true, commit = true, action_valid = true}, fx.table[:], roll_reaction, roll_selection)
	expect(r.ok && r.state7 && r.commentary_1f78, "case6 state7")
	expect(r.distance == 6.0 && r.roll_bound == 72, "case6 distance/bound")
	expect(r.reaction_roll == 1 && draw.reaction_calls == 1 && draw.reaction_bound == 72, "case6 reaction draw")
	expect(fx.match[0x8EB2] == 7 && fx.match[0x8EAE] == 1, "case6 state/side byte")
	expect(fx.match[0x8EA7] == 4 && fx.match[0x8EA8] == 5, "case6 ball cell")
	expect(u32_at(fx.match, 0xF582) == 0, "case6 possession reset")
	expect(fx.match[0xF5CA] == 3 && fx.player[0x13] == 51, "case6 counters")
	expect(fx.ctx[0x01] == 0xFF, "case6 context decrement")
	expect(draw.selection_calls == 0, "case6 returns before selection")
	cases += 1

	// 7. Roll 0: commentary 8 writes the slot, then falls through to selection.
	reset()
	fx.ctx[0x27] = 0
	fx.player[0x27] = 0
	fx.player[0x102] = 4
	fx.player[0x103] = 5
	fx.player[0x2E] = 7
	fx.action[0x105] = 10
	fx.action[0x107] = 10
	draw.reaction_value = 0
	draw.selection_value = 1
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action,
		{boundary_ok = true, player_found = true, commit = true, action_valid = true, player_id = 0x1234},
		fx.table[:], roll_reaction, roll_selection)
	expect(r.ok && !r.state7 && r.commentary8, "case7 commentary8")
	expect(u16_at(fx.match, 0x475F) == 0xFFFF, "case7 code")
	expect(u32_at(fx.match, 0x4761) == 0x1234, "case7 player id")
	expect(u32_at(fx.match, 0x4765) == 0, "case7 arg3")
	expect(fx.match[0x4769] == 0, "case7 arg4")
	expect(fx.match[0x475A] == 8, "case7 arg5")
	expect(fx.match[0x475B] == 4 && fx.match[0x475C] == 5, "case7 x/y")
	expect(fx.match[0x475D] == 0xFF && fx.match[0x475E] == 0xFF, "case7 arg8/9")
	expect(fx.match[0x8EB2] == 0, "case7 state stays 0")
	expect(r.selection && draw.selection_calls == 1, "case7 fallthrough selection")
	cases += 1

	// 8. Occupied commentary slot is not overwritten.
	reset()
	fx.player[0x27] = 0
	fx.player[0x102] = 4
	fx.player[0x103] = 5
	fx.match[0x4761] = 0x99
	draw.reaction_value = 0
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action,
		{boundary_ok = true, player_found = true}, fx.table[:], roll_reaction, roll_selection)
	expect(r.ok && !r.commentary8, "case8 slot busy")
	expect(fx.match[0x4761] == 0x99 && fx.match[0x475A] == 0, "case8 untouched")
	cases += 1

	// 9. Zero distance: bound 0 performs no draw.
	reset()
	fx.player[0x27] = 0
	fx.player[0x102] = 4
	fx.player[0x103] = 11
	draw.reaction_value = 1
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action,
		{boundary_ok = true, player_found = true}, fx.table[:], roll_reaction, roll_selection)
	expect(r.ok && r.distance == 0 && r.roll_bound == 0, "case9 zero distance")
	expect(draw.reaction_calls == 0 && r.reaction_roll == 0, "case9 no draw")
	expect(r.commentary8, "case9 commentary8")
	cases += 1

	// 10. side 0xFF skips only the per-side counter, not the last-side byte.
	reset()
	fx.ctx[0x27] = 0xFF
	draw.reaction_value = 0
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action,
		{boundary_ok = true, player_found = true, commit = true}, fx.table[:], roll_reaction, roll_selection)
	expect(r.ok && !r.state7, "case10 ok")
	expect(fx.match[0x8EAB] == 0xFF, "case10 last side")
	expect(fx.match[0x8D46] == 0 && fx.match[0x8D47] == 0, "case10 no counter")
	cases += 1

	// 11. side 1: increment 0x8D47, then decay the opposite slot 0x8D46 (5 -> -5).
	reset()
	fx.ctx[0x27] = 1
	fx.match[0x8D46] = 5
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action,
		{boundary_ok = true, param1_is_6 = true, commit = true}, fx.table[:], roll_reaction, roll_selection)
	expect(r.ok, "case11 ok")
	expect(fx.match[0x8D47] == 1, "case11 increment")
	expect(fx.match[0x8D46] == 0xFB, "case11 decay opposite slot")
	cases += 1

	// 12. Player side 1 uses lane 0: table[45] is 5.0, bound 50.
	reset()
	fx.player[0x27] = 1
	fx.player[0x102] = 4
	fx.player[0x103] = 5
	draw.reaction_value = 1
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action,
		{boundary_ok = true, player_found = true}, fx.table[:], roll_reaction, roll_selection)
	expect(r.ok && r.distance == fx.table[45], "case12 distance")
	expect(r.roll_bound == 50, "case12 bound")
	cases += 1

	// 13. Negative product never selects.
	reset()
	fx.action[0x105] = 0x80
	fx.action[0x107] = 1
	draw.selection_value = 0
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action,
		{boundary_ok = true, param1_is_6 = true, commit = true, action_valid = true}, fx.table[:], roll_reaction, roll_selection)
	expect(r.ok && !r.selection && r.selection_product == -128, "case13 negative product")
	cases += 1

	// 14. commit == 0: no action id, no counter, no selection.
	reset()
	fx.action[0x105] = 10
	fx.action[0x107] = 10
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action,
		{boundary_ok = true, param1_is_6 = true, action_valid = true}, fx.table[:], roll_reaction, roll_selection)
	expect(r.ok && !r.selection && draw.selection_calls == 0, "case14 commit")
	expect(u32_at(fx.match, 0xF57A) == 0 && fx.match[0x8D46] == 0, "case14 no writes")
	cases += 1

	// 15. Non-zero match state blocks the selection block even with commit.
	reset()
	fx.match[0x8EB2] = 5
	fx.action[0x105] = 10
	fx.action[0x107] = 10
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action,
		{boundary_ok = true, param1_is_6 = true, commit = true, action_valid = true}, fx.table[:], roll_reaction, roll_selection)
	expect(r.ok && !r.selection && draw.selection_calls == 0, "case15 state gate")
	cases += 1

	// 16. side 1 state 7 writes the counter at 0xF5CA + 0x36.
	reset()
	fx.ctx[0x27] = 1
	fx.player[0x27] = 1
	fx.player[0x102] = 4
	fx.player[0x103] = 5
	draw.reaction_value = 1
	r = m.boundary_effect(fx.ctx, fx.match, fx.player, fx.action,
		{boundary_ok = true, player_found = true}, fx.table[:], roll_reaction, roll_selection)
	expect(r.ok && r.state7, "case16 state7 side 1")
	expect(fx.match[0xF600] == 1, "case16 counter offset")
	expect(fx.match[0x8EAE] == 0, "case16 away side")
	cases += 1

	fmt.printf("cases=%d mismatches=0\n", cases)
}
