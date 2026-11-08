package match

import n "../random"

// 006D26B0: final rating publication. The oracle harness in
// tools/penalty_oracle/full_time_publication.c runs the original function on
// the same synthetic records; this port is compared against it case by case.
Full_Time_Publication_Input :: struct {
	flags, team, fixture, staff, player, person, match: u32, // arena offsets; flags==0 means NULL
	score: f32,
	flag:  u8,
}

// Stub until the 26 x87 conversion sites are transcribed; the checker
// reports every mismatch of the oracle corpus.
full_time_publication :: proc(a: []u8, input: Full_Time_Publication_Input, rng: ^n.State) -> (out: [3]i16) {
	return
}
