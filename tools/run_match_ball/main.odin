package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"
import r "../../src/sim/random"

main :: proc() {
	if len(os.args) != 3 {
		fmt.eprintln("usage: run_match_ball <fixture> <random-table>")
		os.exit(1)
	}
	tb, te := os.read_entire_file(os.args[2], context.allocator)
	if te != nil || len(tb) != 51000*4 {os.exit(2)}
	defer delete(tb)
	table: [51000]i32
	for &v, i in table {at := i*4;v = i32(u32(tb[at]) | u32(tb[at+1])<<8 | u32(tb[at+2])<<16 | u32(tb[at+3])<<24)}
	s, ok := m.match_load(os.args[1], table[:])
	if !ok {os.exit(2)}
	defer free(s)
	subject := int(s.model.subject)
	if subject >= 40 {os.exit(2)}
	player_at := m.PLAYERS + subject*m.STRIDE
	side := i8(s.fixture.arena[player_at+0x27])
	old_x := i8(s.fixture.arena[0x8ea7])
	old_y := i8(s.fixture.arena[0x8ea8])
	old_angle := i16(u16(s.fixture.arena[0x8ed8]) | u16(s.fixture.arena[0x8ed9])<<8)
	state := s.init.random
	j := m.ball_jitter_rng(&state, table[:], s.init.precision, m.Ball_Jitter_RNG_Input{old_x = old_x, old_y = old_y, param3 = 0, param5 = 0})
	if !j.ok {os.exit(3)}
	place := m.ball_place_rng(&state, table[:], s.init.precision, m.Ball_Place_RNG_Input{x = j.x, y = j.y, side = side, old_x = old_x, old_y = old_y, old_angle = old_angle, param3 = 0, angle_table = s.model.angles[:]})
	if !place.ok {os.exit(3)}
	after := m.ball_place_deterministic({x = j.x, y = j.y, side = side, old_x = old_x, old_y = old_y, old_angle = old_angle, draw_state = i32(place.place.state), angle_table = s.model.angles[:]})
	out := m.ball_out_decision({x = after.x, y = after.y, state = i8(after.state), side = side, param_1 = side})
	fmt.printf("subject=%d side=%d old=(%d,%d) angle=%d\n", subject, side, old_x, old_y, old_angle)
	fmt.printf("jitter x=%d y=%d forced=%v loops=%d draws=%d\n", j.x, j.y, j.forced, j.loops, j.draws.count)
	fmt.printf("place x=%d y=%d state=%d angle=%d side=%d extra=%d\n", after.x, after.y, after.state, after.angle, after.side, place.extra_byte)
	fmt.printf("out handled=%v state=%d side=%d commentary=0x%X\n", out.handled, out.state, out.side, out.commentary)
	fmt.printf("boundary=0x0070C040 reason=penalty_or_box_branch_not_ported\n")
}
