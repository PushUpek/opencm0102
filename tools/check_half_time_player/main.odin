package main

import "core:fmt"
import "core:os"
import m "../../src/sim/match"
import n "../../src/sim/numeric"

main :: proc() {
	if len(os.args) != 4 || (os.args[3] != "0" && os.args[3] != "1") {
		fmt.eprintln("usage: check-half-time-player <corpus.bin> <original.bin> <0|1>")
		os.exit(2)
	}
	full_time := os.args[3] == "1"
	corpus, corpus_err := os.read_entire_file(os.args[1], context.allocator)
	expected, expected_err := os.read_entire_file(os.args[2], context.allocator)

	modes := [3]n.Precision{.Bits_24, .Bits_53, .Bits_64}
	recovery := [4]u16{0, 1001, 2247, 800}
	minutes := [4]u8{0, 51, 255, 65}
	cases := len(modes) * len(recovery) * 40
	assert(corpus_err == nil && expected_err == nil && len(corpus) >= 48 + m.ARENA_LEN && len(expected) == cases * 8)

	s := new(m.Match_State)
	a := s.fixture.arena[:]
	mismatches := 0
	for mode, mode_index in modes {
		for amount, sample in recovery {
			copy(a, corpus[48:])
			s.model.precision = mode
			for player in 0..<40 {
				p := m.PLAYERS + player * m.STRIDE
				row := m.read_u32(a, 0xFF040 + player * 4)
				if row != 0 && sample != 0 {
					m.put_u16(a, int(row - m.FIXTURE_BASE) + 12, amount)
					if sample == 3 {a[p + 0x1F] = 255}
				}
				if full_time && sample != 0 {
					a[p + 0x20] = minutes[sample]
					a[p + 0x21] = sample == 2 ? 58 : 255
					m.put_u32(a, p + 0x4D, sample == 3 ? 0x44FA0000 : 0x45AF0000)
				}
				condition, reserve, ok := m.loop_period_player(s, p, player, full_time)
				at := ((mode_index * len(recovery) + sample) * 40 + player) * 8
				want_condition, want_reserve := m.read_u32(expected, at), m.read_u32(expected, at + 4)
				if !ok || condition != want_condition || reserve != want_reserve {
					fmt.eprintf("mode=%v sample=%d player=%d condition=%08x/%08x reserve=%08x/%08x valid=%v\n",
						mode, sample, player, condition, want_condition, reserve, want_reserve, ok)
					mismatches += 1
				}
			}
		}
	}
	fmt.printf("cases=%d mismatches=%d\n", cases, mismatches)
	if mismatches != 0 {os.exit(3)}
}
