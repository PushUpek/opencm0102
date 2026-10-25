package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"
import r "../../src/sim/random"

main :: proc() {
	if len(os.args) != 3 {os.exit(1)}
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
	j := m.Ball_Jitter_RNG_Input{old_x = old_x, old_y = old_y, param3 = 0, param5 = 0}
	base := m.Ball_Place_RNG_Input{side = side, old_x = old_x, old_y = old_y, old_angle = old_angle, param3 = 0, angle_table = s.model.angles[:]}
	loop: m.Player_Loop_Input
	for i in 0..<40 {loop.slot[i] = i16(i);loop.flag_105[i] = s.fixture.arena[m.PLAYERS+i*m.STRIDE+0x105]}
	got := m.ball_full_rng(s.fixture.arena[:], player_at, false, j, base, loop, &state, table[:], s.init.precision)
	if !got.ok {fmt.eprintln("pipeline failed");os.exit(3)}
	fmt.printf("subject=%d side=%d old=(%d,%d)\n", subject, side, old_x, old_y)
	fmt.printf("jitter=(%d,%d) forced=%v loops=%d\n", got.jitter.x, got.jitter.y, got.jitter.forced, got.jitter.loops)
	fmt.printf("place=(%d,%d) state=%d angle=%d extra=%d\n", got.place.place.x, got.place.place.y, got.place.place.state, got.place.place.angle, got.place.extra_byte)
	fmt.printf("out handled=%v state=%d side=%d\n", got.out.result.handled, got.out.result.state, got.out.result.side)
	fmt.printf("loop moved0=%v applied=%d draws=%d\n", got.loop.moved[0], got.applied, got.loop.draws)
	fmt.printf("arena ball=(%d,%d) state=%d side=%d\n", i8(s.fixture.arena[0x8ea7]), i8(s.fixture.arena[0x8ea8]), s.fixture.arena[0x8eb2], s.fixture.arena[0x8eae])
	fmt.printf("boundary=0x0070C040 penalty_or_box_branch_not_ported\n")
}
