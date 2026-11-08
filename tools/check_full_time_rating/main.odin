package main

// Compares the port of 006D26B0 against the isolated-native oracle corpus.
import "core:fmt"
import "core:os"
import m "../../src/sim/match"
import r "../../src/sim/random"

put_u16 :: proc(b: []u8, at: int, v: u16) {b[at] = u8(v);b[at+1] = u8(v>>8)}
put_u32 :: proc(b: []u8, at: int, v: u32) {put_u16(b, at, u16(v));put_u16(b, at+2, u16(v>>16))}

main :: proc() {
	if len(os.args) != 2 {fmt.eprintln("usage: check_full_time_rating corpus.bin");os.exit(2)}
	data, err := os.read_entire_file(os.args[1], context.allocator)
	if err != nil {fmt.eprintln("read corpus:", err);os.exit(2)}
	if len(data) < 12 {fmt.eprintln("short corpus");os.exit(2)}
	count := u32(data[8]) | u32(data[9])<<8 | u32(data[10])<<16 | u32(data[11])<<24
	if len(data) != 12+int(count)*32 {fmt.eprintln("corpus length mismatch");os.exit(2)}
	arena := make([]u8, 0x20000)
	defer delete(arena)
	mismatches := 0
	for i in 0..<int(count) {
		rec := data[12+i*32:]
		null_flag := rec[0] != 0
		bit, bitv := int(rec[1]), rec[2]
		sv, p69 := int(rec[4]), rec[5]
		score_idx := int(rec[3])
		score_table := [6]f32{0,6,7,7.5,8,10}
		side, p16, pflag := rec[6], rec[7], rec[8]
		for &b in arena {b = 0}
		score_off, team_off, person_off, player_off := 0x2000, 0x1000, 0x7000, 0x6000
		put_u32(arena, team_off+0x61, u32(score_off))
		put_u32(arena, team_off+0x19E, 0x9000)
		put_u32(arena, player_off+0x14, u32(person_off))
		flags_off := 0x1F000
		if !null_flag {arena[flags_off+bit] = bitv}
		score_vals := [3]i16{0, 1000, 5000}
		put_u16(arena, score_off+9, u16(score_vals[sv%3]))
		put_u16(arena, score_off+0xB, u16(score_vals[(sv+1)%3]))
		put_u16(arena, score_off+0xD, u16(score_vals[(sv+2)%3]))
		put_u16(arena, person_off+0x69, p69==0?0:p69==1?0x10:0x14)
		arena[player_off+0x10] = p16==0?0:1
		arena[player_off+0x27] = side
		arena[player_off+0x3A] = 10
		put_u32(arena, player_off, 0xFFFFFFFF)
		state: r.State
		input := m.Full_Time_Publication_Input{flags = null_flag ? 0 : u32(0x1F000), team = u32(team_off), fixture = 0x3000, staff = 0x4000, player = u32(player_off), person = u32(person_off), match = 0x9000, score = score_table[score_idx%6], flag = pflag}
		out := m.full_time_publication(arena, input, m.Full_Time_Publication_Globals{}, &state)
		want := [3]i16{i16(u16(rec[12]) | u16(rec[13])<<8), i16(u16(rec[14]) | u16(rec[15])<<8), i16(u16(rec[16]) | u16(rec[17])<<8)}
		if out != want {
			mismatches += 1
			if mismatches <= 3 {fmt.eprintf("case %d got %v want %v\n", i, out, want)}
		}
	}
	fmt.printf("cases=%d mismatches=%d\n", count, mismatches)
	if mismatches != 0 {os.exit(1)}
}
