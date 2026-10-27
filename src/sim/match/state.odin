package match

import "core:crypto/sha2"
import "core:fmt"
import "core:os"

import g "../geometry"
import n "../numeric"
import r "../random"
import rec "../records"

// CMM1 container: magic, version, lengths, row PC, cached, subject, header,
// 768-byte decision frame, 1 MiB fixture arena.
MAGIC :: "CMM1"
VERSION :: 1
HEADER_LEN :: 96
FRAME_LEN :: 768
ARENA_LEN :: 1_048_576
CONTAINER_LEN :: 32 + HEADER_LEN + FRAME_LEN + ARENA_LEN
PLAYERS :: 0x4796
STRIDE :: 446
FIXTURE_BASE :: 0x2000_0000

Fixture :: struct {
	header: [HEADER_LEN]u8,
	frame:  [FRAME_LEN]u8,
	arena:  [ARENA_LEN]u8,
	cached: i32,
	subject: u8,
	row_pc: u32,
}

Match_Init_Report :: struct {
	ok: bool,
	error: string,
	players, tactics, cells, clubs, competitions, entries: int,
	subject: int,
	precision: n.Precision,
	random: r.State,
	captured_clock, captured_period: i16,
	score_home, score_away: i32,
	possession: u32,
	missing: [8]string,
	missing_count: int,
}

Match_State :: struct {
	fixture: Fixture,
	model: g.Choice_Caller_Input,
	init: Match_Init_Report,

	clock: i16, // slice clock; starts at 0, independent of the captured case
	captured_clock, captured_period: i16,
	period: i16,
	score_home, score_away: i32,
	possession: u32,
	fixture_sha256: [64]u8,

	// The real 006B98C0 prefix is independent of the legacy decision-case slice.
	loop_started: bool,
	loop_failed: bool,
	loop_boundary: u32,
	loop_reason: string,
	registry_known: bool,
	registry_identities: [40]Registry_Identity,
	angles_known: bool,
	loop_severity: g.Action_Severity_Result,
	loop_first_risk: g.Action_First_Risk_Result,
	loop_move: [2]i8,
	loop_checkpoint: u32,
	loop_checkpoint_caller: u32, // optional caller-qualified checkpoint
	loop_selected_depth: int,
	loop_dispatch_frame: [768]u8,
	loop_pressure: g.Decision_Result,
	loop_dispatch_cached: int,
	loop_choice_known: bool,
	loop_choice_context: Loop_Choice_Context,
	loop_choice_result: g.Decision_Choice_Result,
	loop_neighbor_trace: g.Neighbor_Move_Result,
	loop_dispatch_rank: i32,
	loop_dispatch_selected_score: i32,
	loop_action_args: [7]u32,
	loop_accept_values: [8]u32,
	loop_selector_values: [24]u32,
	loop_severity_args: [5]u32,
	loop_action_comparison: i32,
	loop_arrival_values: [8]u32,
	loop_arrival_args: [3]u32,
	loop_receive_event: bool,
	loop_receive_event_values: [2]u8,
	loop_receive_selector_values: [8]u32,
	loop_receive_selected: [6]u32,
	loop_receive_direction_values: [3]u8,
	loop_receive_direction_result: u8,
	loop_checkpoint_strong,loop_strong_seen: bool,
	loop_dispatch_value: u8,
	loop_return_source: u32,
	loop_action_accepted: bool,
	loop_intercept_args: [5]u32,
	loop_intercept_values: [4]u32,
	loop_arrival_previous: u32,
	loop_action_flags: u8,
	loop_action_message: [8]u32,
	loop_action_previous_state: i32,

	// Backing storage for the slices in model.external.
	clubs: [98]rec.External_Club,
	competitions: [2]rec.External_Competition,
	availability: [17][2]u8,
	entries: [96][2]i32,
	mapping: [96]u32,
}

read_u16 :: proc(b: []u8, at: int) -> u16 {return u16(b[at]) | u16(b[at+1])<<8}
read_u32 :: proc(b: []u8, at: int) -> u32 {return u32(read_u16(b, at)) | u32(read_u16(b, at+2))<<16}
read_i32 :: proc(b: []u8, at: int) -> i32 {return i32(read_u32(b, at))}

sha256_hex :: proc(data: []u8) -> [64]u8 {
	ctx: sha2.Context_256
	sha2.init_256(&ctx)
	sha2.update(&ctx, data)
	digest: [32]u8
	sha2.final(&ctx, digest[:])
	hex := "0123456789abcdef"
	out: [64]u8
	for b, i in digest {
		out[i*2] = hex[b>>4]
		out[i*2+1] = hex[b&0x0f]
	}
	return out
}

match_digest :: proc(s: ^Match_State) -> u64 {
	h: u64 = 14695981039346656037
	mix := proc(h: ^u64, b: u8) {
		h^ = h^ ~ u64(b)
		h^ = h^ * 1099511628211
	}
	for b in s.fixture.arena {mix(&h, b)}
	for b in s.fixture.frame[:0x100] {mix(&h, b)}
	for i in 0..<8 {mix(&h, u8(s.clock>>uint(i*8)))}
	for i in 0..<8 {mix(&h, u8(s.period>>uint(i*8)))}
	for i in 0..<4 {mix(&h, u8(s.score_home>>uint(i*8)))}
	for i in 0..<4 {mix(&h, u8(s.score_away>>uint(i*8)))}
	for i in 0..<4 {mix(&h, u8(s.possession>>uint(i*8)))}
	mix(&h, u8(s.model.random.crt));mix(&h, u8(s.model.random.crt>>8));mix(&h, u8(s.model.random.crt>>16));mix(&h, u8(s.model.random.crt>>24))
	mix(&h, u8(s.model.random.index));mix(&h, u8(s.model.random.index>>8))
	mix(&h, u8(s.model.random.bias));mix(&h, u8(s.model.random.bias>>8));mix(&h, u8(s.model.random.bias>>16));mix(&h, u8(s.model.random.bias>>24))
	return h
}

// Load the CMM1 fixture and build the validated full-caller model. The state
// clock starts at 0; the captured decision clock is kept separately and never
// silently treated as the slice clock.
match_load :: proc(path: string, table: []i32) -> (state: ^Match_State, ok: bool) {
	state = new(Match_State)
	if state == nil {return nil, false}
	raw, err := os.read_entire_file(path, context.allocator)
	if err != nil {
		state.init.error = fmt.aprintf("read fixture: %v", err)
		return state, false
	}
	defer delete(raw)
	if len(raw) != CONTAINER_LEN {
		state.init.error = fmt.aprintf("fixture length %d != %d", len(raw), CONTAINER_LEN)
		return state, false
	}
	if string(raw[0:4]) != MAGIC || read_u32(raw, 4) != VERSION {
		state.init.error = "fixture magic/version mismatch"
		return state, false
	}
	if read_u32(raw, 8) != HEADER_LEN || read_u32(raw, 12) != FRAME_LEN || read_u32(raw, 16) != ARENA_LEN {
		state.init.error = "fixture section lengths mismatch"
		return state, false
	}
	state.fixture.row_pc = read_u32(raw, 20)
	state.fixture.cached = read_i32(raw, 24)
	state.fixture.subject = raw[28]
	copy(state.fixture.header[:], raw[32:32+HEADER_LEN])
	copy(state.fixture.frame[:], raw[32+HEADER_LEN:32+HEADER_LEN+FRAME_LEN])
	copy(state.fixture.arena[:], raw[32+HEADER_LEN+FRAME_LEN:])
	state.fixture_sha256 = sha256_hex(raw)

	if !build_model(state) {
		return state, false
	}
	state.captured_clock = i16(read_u16(state.fixture.arena[:], 0x8ed0))
	state.captured_period = i16(read_u16(state.fixture.arena[:], 0x8ed4))
	state.clock = 0
	state.period = 1
	state.score_home = i32(i8(state.fixture.arena[0xf5bd]))
	state.score_away = i32(i8(state.fixture.arena[0xf5f3]))
	state.possession = read_u32(state.fixture.arena[:], 0xf582)
	missing := state.init.missing
	missing_count := state.init.missing_count
	state.init = Match_Init_Report{
		ok = true,
		missing = missing,
		missing_count = missing_count,
		players = 40,
		tactics = 22,
		cells = 216,
		clubs = 2,
		competitions = 0,
		entries = 96,
		subject = int(state.model.subject),
		precision = state.model.precision,
		random = state.model.random,
		captured_clock = state.captured_clock,
		captured_period = state.captured_period,
		score_home = state.score_home,
		score_away = state.score_away,
		possession = state.possession,
	}
	if !r.valid(state.model.random, table, state.model.precision) {
		state.init.ok = false
		state.init.error = "PRNG state rejected by table domain"
		return state, false
	}
	return state, true
}
