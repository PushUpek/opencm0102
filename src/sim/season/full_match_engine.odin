package sim_season

import "core:compress/deflate"
import "core:encoding/json"
import "core:mem"
import "core:os"
import g "../geometry"
import m "../match"
import r "../random"
import rec "../records"

// Embedded standalone CM 01/02 match engine seed (zlib-compressed 1 MiB base arena,
// commentary dictionary, refresh context, event registry, and display templates).
// Eliminates all runtime dependencies on build/ artifacts.
EMBEDDED_ENGINE_SEED :: #load("engine_seed.cmes")

// Bridge between Season_World (Stage 6/7+) and the bit-exact 1:1 CM 01/02 match
// engine (src/sim/match, 006B6BD0 loop, 1 MiB arena, 40x446B player records,
// 9x12 pitch grid, official CM 01/02 PRNG). Zero GUI/raylib dependencies.

Pitch_Player_Pos :: struct {
	x:         i8, // 0..8
	y:         i8, // 0..11
	active:    bool,
	has_ball:  bool,
	condition: i16,
}

Pitch_Snapshot :: struct {
	active:               bool,
	ball_x:               i8,
	ball_y:               i8,
	clock:                i16,
	period:               i16,
	roots_executed:       int,
	boundaries_recovered: int,
	boundary:             u32,
	engine_fallback:      bool,
	players:              [2][11]Pitch_Player_Pos,
}

Full_Engine_Assets :: struct {
	arena_mem:         mem.Dynamic_Arena,
	base_arena:        []u8,
	canonical_rng:     r.State,
	canonical_prec:    r.Precision,
	choice_ctx:        m.Loop_Choice_Context,
	refresh_json:      []u8,
	registry_start:    []u8,
	display_data:      []u8,
	display_templates: []g.Commentary_Display_Template,
	display_glyphs:    map[u16]g.Commentary_Glyph_Metrics,
	loaded:            bool,
}

Full_Engine_Session :: struct {
	json_arena:           mem.Dynamic_Arena,
	assets:               ^Full_Engine_Assets,
	state:                ^m.Match_State,
	refresh:              m.Loop_Refresh_Context,
	registry:             ^rec.Event_Registry,
	roots_executed:       int,
	boundaries_recovered: int,
	last_score:           [2]i16,
	last_shots:           [2]int,
	last_yellows:         [2]int,
	use_canonical_rng:    bool,
	engine_done:          bool,
	engine_fallback:      bool,
	boundary:             u32,
}

@(private)
fe_u32le :: proc "contextless" (b: []u8) -> u32 {
	return u32(b[0]) | u32(b[1])<<8 | u32(b[2])<<16 | u32(b[3])<<24
}

@(private)
fe_restore_registry :: proc(data: []u8, owner: ^^rec.Event_Registry) -> bool {
	if len(data) < 12 {return false}
	present, cursor, count := fe_u32le(data), fe_u32le(data[4:]), fe_u32le(data[8:])
	if present > 1 || count > 4096 || len(data) != 12 + 6*int(count) {return false}
	if present == 0 {return true}
	reg, err := rec.event_registry_alloc(rec.Event_Registry, context.allocator)
	if err != nil {return false}
	owner^ = reg
	for idx in 0..<int(count) {
		node, nerr := rec.event_registry_alloc(rec.Owned_List_Node, context.allocator)
		if nerr != nil {return false}
		payload, perr := mem.alloc(6, 1, context.allocator)
		if perr != nil {free(node); return false}
		bytes := cast(^[6]u8)payload
		copy(bytes[:], data[12+idx*6 : 18+idx*6])
		node.payload = payload
		node.size = 6
		node.previous = reg.tail
		if reg.tail != nil {reg.tail.next = node} else {reg.head = node}
		reg.tail = node
		reg.count += 1
		if u32(idx) == cursor {reg.cursor = node}
	}
	return true
}

@(private)
parse_display_bytes :: proc(assets: ^Full_Engine_Assets, disp_data: []u8) -> bool {
	if len(disp_data) < 8 {return false}
	assets.display_data = make([]u8, len(disp_data))
	copy(assets.display_data, disp_data)
	d := assets.display_data
	n_tmpl, n_glyph := int(fe_u32le(d)), int(fe_u32le(d[4:]))
	pos := 8
	if n_tmpl < 1 || n_tmpl > 4096 || n_glyph < 0 || n_glyph > (len(d)-pos)/16 {return false}
	assets.display_glyphs = make(map[u16]g.Commentary_Glyph_Metrics, n_glyph)
	for _ in 0..<n_glyph {
		code := fe_u32le(d[pos:])
		if code > 0xFFFF {return false}
		assets.display_glyphs[u16(code)] = {
			i32(fe_u32le(d[pos+4:])),
			i32(fe_u32le(d[pos+8:])),
			i32(fe_u32le(d[pos+12:])),
		}
		pos += 16
	}
	assets.display_templates = make([]g.Commentary_Display_Template, n_tmpl)
	for &row_t in assets.display_templates {
		if len(d)-pos < 8 {return false}
		key, sz := fe_u32le(d[pos:]), int(fe_u32le(d[pos+4:]))
		pos += 8
		if sz > len(d)-pos {return false}
		row_t = {u16(key), i16(key >> 16), d[pos : pos+sz]}
		pos += sz
	}
	return true
}

// Load the 1:1 CM 01/02 match engine assets directly from the embedded compressed seed.
// Requires ZERO files from build/ — works completely standalone.
load_standalone_engine_assets :: proc() -> (assets: Full_Engine_Assets, ok: bool) {
	seed := EMBEDDED_ENGINE_SEED
	if len(seed) < 16 || seed[0] != 'C' || seed[1] != 'M' || seed[2] != 'E' || seed[3] != 'S' {
		return {}, false
	}
	ver := fe_u32le(seed[4:])
	raw_len := int(fe_u32le(seed[8:]))
	z_len := int(fe_u32le(seed[12:]))
	if ver != 1 || 16 + z_len != len(seed) || raw_len < 36 + 20 {return {}, false}

	buf := make([dynamic]u8, 0, raw_len)
	defer delete(buf)
	if deflate.inflate_zlib(&buf, seed[16:], raw_len) != nil {
		return {}, false
	}
	payload := buf[:]
	if len(payload) != raw_len {return {}, false}

	mem.dynamic_arena_init(&assets.arena_mem, context.allocator, context.allocator)
	arena_alloc := mem.dynamic_arena_allocator(&assets.arena_mem)

	row := payload[:36]
	assets.canonical_rng = r.State{
		crt   = fe_u32le(row[8:]),
		index = int(fe_u32le(row[12:])),
		bias  = fe_u32le(row[16:]),
	}
	switch (fe_u32le(row[4:]) >> 8) & 3 {
	case 0: assets.canonical_prec = .Bits_24
	case 2: assets.canonical_prec = .Bits_53
	case 3: assets.canonical_prec = .Bits_64
	case: assets.canonical_prec = .Bits_53
	}

	pos := 36
	read_blob :: proc(data: []u8, pos: ^int) -> ([]u8, bool) {
		if pos^ + 4 > len(data) {return nil, false}
		n := int(fe_u32le(data[pos^:]))
		pos^ += 4
		if n < 0 || pos^ + n > len(data) {return nil, false}
		out := data[pos^ : pos^ + n]
		pos^ += n
		return out, true
	}

	arena_b, ok1 := read_blob(payload, &pos)
	choice_b, ok2 := read_blob(payload, &pos)
	refresh_b, ok3 := read_blob(payload, &pos)
	reg_b, ok4 := read_blob(payload, &pos)
	disp_b, ok5 := read_blob(payload, &pos)
	if !ok1 || !ok2 || !ok3 || !ok4 || !ok5 || len(arena_b) != m.ARENA_LEN {
		destroy_full_engine_assets(&assets)
		return {}, false
	}

	assets.base_arena = make([]u8, m.ARENA_LEN)
	copy(assets.base_arena, arena_b)
	if json.unmarshal(choice_b, &assets.choice_ctx, allocator = arena_alloc) != nil {
		destroy_full_engine_assets(&assets)
		return {}, false
	}
	assets.refresh_json = make([]u8, len(refresh_b))
	copy(assets.refresh_json, refresh_b)
	assets.registry_start = make([]u8, len(reg_b))
	copy(assets.registry_start, reg_b)
	if !parse_display_bytes(&assets, disp_b) {
		destroy_full_engine_assets(&assets)
		return {}, false
	}

	assets.loaded = true
	return assets, true
}

// Backwards-compatible loader: uses embedded standalone assets by default (zero build/ dependencies).
load_full_engine_assets :: proc(
	corpus_path:   string = "",
	choice_path:   string = "",
	refresh_path:  string = "",
	registry_path: string = "",
	display_path:  string = "",
) -> (assets: Full_Engine_Assets, ok: bool) {
	if len(corpus_path) == 0 {
		return load_standalone_engine_assets()
	}
	mem.dynamic_arena_init(&assets.arena_mem, context.allocator, context.allocator)
	arena_alloc := mem.dynamic_arena_allocator(&assets.arena_mem)

	corpus, err1 := os.read_entire_file(corpus_path, context.allocator)
	if err1 != nil {destroy_full_engine_assets(&assets); return {}, false}
	defer delete(corpus)
	if len(corpus) < 12 + 36 + m.ARENA_LEN || fe_u32le(corpus[8:]) != m.ARENA_LEN {
		destroy_full_engine_assets(&assets)
		return {}, false
	}
	row := corpus[12 : 12+36]
	assets.canonical_rng = r.State{
		crt   = fe_u32le(row[8:]),
		index = int(fe_u32le(row[12:])),
		bias  = fe_u32le(row[16:]),
	}
	switch (fe_u32le(row[4:]) >> 8) & 3 {
	case 0: assets.canonical_prec = .Bits_24
	case 2: assets.canonical_prec = .Bits_53
	case 3: assets.canonical_prec = .Bits_64
	case: assets.canonical_prec = .Bits_53
	}
	assets.base_arena = make([]u8, m.ARENA_LEN)
	copy(assets.base_arena, corpus[12+36 : 12+36+m.ARENA_LEN])

	choice_raw, err2 := os.read_entire_file(choice_path, context.allocator)
	if err2 != nil {destroy_full_engine_assets(&assets); return {}, false}
	defer delete(choice_raw)
	if json.unmarshal(choice_raw, &assets.choice_ctx, allocator = arena_alloc) != nil {
		destroy_full_engine_assets(&assets)
		return {}, false
	}

	refresh_raw, err3 := os.read_entire_file(refresh_path, context.allocator)
	if err3 != nil {destroy_full_engine_assets(&assets); return {}, false}
	assets.refresh_json = refresh_raw

	reg_raw, err4 := os.read_entire_file(registry_path, context.allocator)
	if err4 != nil {destroy_full_engine_assets(&assets); return {}, false}
	defer delete(reg_raw)
	if len(reg_raw) < 8 || fe_u32le(reg_raw) != 0x31474552 {destroy_full_engine_assets(&assets); return {}, false}
	split := 8 + int(fe_u32le(reg_raw[4:]))
	if split > len(reg_raw) {destroy_full_engine_assets(&assets); return {}, false}
	assets.registry_start = make([]u8, split - 8)
	copy(assets.registry_start, reg_raw[8:split])

	disp_data, err5 := os.read_entire_file(display_path, context.allocator)
	if err5 != nil {destroy_full_engine_assets(&assets); return {}, false}
	defer delete(disp_data)
	if !parse_display_bytes(&assets, disp_data) {
		destroy_full_engine_assets(&assets)
		return {}, false
	}

	assets.loaded = true
	return assets, true
}

destroy_full_engine_assets :: proc(assets: ^Full_Engine_Assets) {
	if assets == nil {return}
	delete(assets.base_arena)
	delete(assets.refresh_json)
	delete(assets.registry_start)
	delete(assets.display_glyphs)
	delete(assets.display_templates)
	delete(assets.display_data)
	mem.dynamic_arena_destroy(&assets.arena_mem)
	assets^ = {}
}

destroy_full_engine_session :: proc(sess: ^Full_Engine_Session) {
	if sess == nil {return}
	if sess.registry != nil {
		_ = rec.delete_event_registry(&sess.registry)
	}
	m.loop_refresh_context_close(&sess.refresh)
	if sess.state != nil {
		free(sess.state)
	}
	mem.dynamic_arena_destroy(&sess.json_arena)
	free(sess)
}

@(private)
sync_pitch_snapshot :: proc(sess: ^Full_Engine_Session, snap: ^Pitch_Snapshot) {
	if sess == nil || sess.state == nil {return}
	a := sess.state.fixture.arena[:]
	snap.active = true
	snap.ball_x = i8(a[0x8EA7])
	snap.ball_y = i8(a[0x8EA8])
	snap.clock  = i16(m.read_u16(a, 0x8ED0))
	snap.period = i16(m.read_u16(a, 0x8ED4))
	snap.roots_executed = sess.roots_executed
	snap.boundaries_recovered = sess.boundaries_recovered
	snap.boundary = sess.boundary
	snap.engine_fallback = sess.engine_fallback

	carrier := m.read_u32(a, 0xF582)
	for side in 0..<2 {
		for s in 0..<11 {
			snap.players[side][s] = {}
		}
		for j in 0..<20 {
			q := m.PLAYERS + (side*20 + j)*m.STRIDE
			slot := int(i8(a[q + 0x19]))
			if slot < 0 || slot >= 11 {continue}
			snap.players[side][slot] = Pitch_Player_Pos{
				x         = i8(a[q + 0x102]),
				y         = i8(a[q + 0x103]),
				active    = true,
				has_ball  = carrier == m.FIXTURE_BASE + u32(q),
				condition = i16(m.read_u16(a, q + 0x35)),
			}
		}
	}
}

// Start a Live_Match_State backed by the real 1:1 CM 01/02 match engine (006B6BD0).
start_live_match_full_engine :: proc(
	w: ^Season_World,
	assets: ^Full_Engine_Assets,
	fixture_idx: int,
	home_tactic: Team_Tactic,
	away_tactic: Team_Tactic,
	use_canonical_rng: bool = false,
) -> (lm: Live_Match_State, ok: bool) {
	if assets == nil || !assets.loaded {
		return start_live_match(w, fixture_idx, home_tactic, away_tactic)
	}
	lm, ok = start_live_match(w, fixture_idx, home_tactic, away_tactic)
	if !ok {return {}, false}

	sess := new(Full_Engine_Session)
	sess.assets = assets
	mem.dynamic_arena_init(&sess.json_arena, context.allocator, context.allocator)
	j_alloc := mem.dynamic_arena_allocator(&sess.json_arena)

	sess.state = new(m.Match_State)
	s := sess.state
	copy(s.fixture.arena[:], assets.base_arena)
	s.loop_choice_context = assets.choice_ctx
	s.loop_choice_known = true

	// Bind refresh context against the clean initial arena (verifies SHA-256 & identities)
	if json.unmarshal(assets.refresh_json, &sess.refresh, allocator = j_alloc) != nil ||
	   !m.loop_refresh_context_init(s, &sess.refresh) {
		destroy_full_engine_session(sess)
		destroy_live_match(&lm)
		return {}, false
	}
	s.loop_refresh_context = &sess.refresh

	// Initialize angles & registry identities from the 1 MiB arena
	if m.read_u32(s.fixture.arena[:], 0xFF000) == 0x314B4E4C {
		s.registry_known = true
		s.angles_known = true
		ptr := m.read_u32(s.fixture.arena[:], 0xFF004)
		if ptr >= m.FIXTURE_BASE && ptr - m.FIXTURE_BASE + 814 <= m.ARENA_LEN {
			for &angle, j in s.model.angles {
				angle = i16(m.read_u16(s.fixture.arena[:], int(ptr - m.FIXTURE_BASE) + j*2))
			}
		}
		for &ident, j in s.registry_identities {
			ptr_id := m.read_u32(s.fixture.arena[:], m.PLAYERS + j*m.STRIDE + 0x69)
			if ptr_id == 0 {ident = {index = -1}; continue}
			if ptr_id >= m.FIXTURE_BASE && ptr_id - m.FIXTURE_BASE + 4 <= m.ARENA_LEN {
				ident = {index = i32(m.read_u32(s.fixture.arena[:], int(ptr_id - m.FIXTURE_BASE))), pointer = ptr_id}
			}
		}
	}

	if !fe_restore_registry(assets.registry_start, &sess.registry) {
		destroy_full_engine_session(sess)
		destroy_live_match(&lm)
		return {}, false
	}
	s.loop_event_registry = &sess.registry

	// Configure PRNG & inject Season_World player conditions after refresh binding
	sess.use_canonical_rng = use_canonical_rng
	if use_canonical_rng {
		s.model.random = assets.canonical_rng
		s.model.precision = assets.canonical_prec
	} else {
		// Derive a valid CM 01/02 PRNG table index (0..50999) with bias=0 from Season_World.rng
		mixed := w.rng.crt * 2654435761 + u32(fixture_idx + 1) * 1013904223
		idx := w.rng.index != 0 ? (w.rng.index % 51000) : int(mixed % 50000)
		s.model.random = r.State{crt = mixed, index = idx, bias = 0}
		s.model.precision = assets.canonical_prec
		// Inject live player condition from Season_World into the 22 starters in the 1 MiB arena
		a := s.fixture.arena[:]
		for side in 0..<2 {
			sq := &lm.squads[side]
			for slot in 0..<min(11, sq.starter_n) {
				q := m.PLAYERS + (side*20 + slot)*m.STRIDE
				cond := clamp(w.players[sq.starters[slot]].condition, i16(5000), i16(10000))
				m.put_u16(a, q + 0x35, u16(cond))
			}
		}
		apply_tactic_to_arena(sess, 0, home_tactic)
		apply_tactic_to_arena(sess, 1, away_tactic)
	}

	lm.full_engine = sess
	sync_pitch_snapshot(sess, &lm.pitch)
	return lm, true
}

// Start a custom (Friendly / Cup) Live_Match_State backed by the 1:1 CM 01/02 match engine.
start_live_match_full_engine_custom :: proc(
	w: ^Season_World,
	assets: ^Full_Engine_Assets,
	kind: Match_Kind,
	home_idx, away_idx: int,
	home_tactic, away_tactic: Team_Tactic,
	max_subs_named, max_subs_used: int,
) -> (lm: Live_Match_State, ok: bool) {
	lm, ok = start_live_match_custom(w, kind, home_idx, away_idx, home_tactic, away_tactic, max_subs_named, max_subs_used)
	if !ok {return {}, false}
	if assets == nil || !assets.loaded {return lm, true}

	sess := new(Full_Engine_Session)
	sess.assets = assets
	mem.dynamic_arena_init(&sess.json_arena, context.allocator, context.allocator)
	j_alloc := mem.dynamic_arena_allocator(&sess.json_arena)

	sess.state = new(m.Match_State)
	s := sess.state
	copy(s.fixture.arena[:], assets.base_arena)
	s.loop_choice_context = assets.choice_ctx
	s.loop_choice_known = true

	if json.unmarshal(assets.refresh_json, &sess.refresh, allocator = j_alloc) != nil ||
	   !m.loop_refresh_context_init(s, &sess.refresh) {
		destroy_full_engine_session(sess)
		return lm, true
	}
	s.loop_refresh_context = &sess.refresh

	if m.read_u32(s.fixture.arena[:], 0xFF000) == 0x314B4E4C {
		s.registry_known = true
		s.angles_known = true
		ptr := m.read_u32(s.fixture.arena[:], 0xFF004)
		if ptr >= m.FIXTURE_BASE && ptr - m.FIXTURE_BASE + 814 <= m.ARENA_LEN {
			for &angle, j in s.model.angles {
				angle = i16(m.read_u16(s.fixture.arena[:], int(ptr - m.FIXTURE_BASE) + j*2))
			}
		}
		for &ident, j in s.registry_identities {
			ptr_id := m.read_u32(s.fixture.arena[:], m.PLAYERS + j*m.STRIDE + 0x69)
			if ptr_id == 0 {ident = {index = -1}; continue}
			if ptr_id >= m.FIXTURE_BASE && ptr_id - m.FIXTURE_BASE + 4 <= m.ARENA_LEN {
				ident = {index = i32(m.read_u32(s.fixture.arena[:], int(ptr_id - m.FIXTURE_BASE))), pointer = ptr_id}
			}
		}
	}
	if !fe_restore_registry(assets.registry_start, &sess.registry) {
		destroy_full_engine_session(sess)
		return lm, true
	}
	s.loop_event_registry = &sess.registry

	mixed := w.rng.crt * 2654435761 + u32(home_idx + 17) * 1013904223 + u32(away_idx + 3) * 1664525
	idx := w.rng.index != 0 ? (w.rng.index % 51000) : int(mixed % 50000)
	s.model.random = r.State{crt = mixed, index = idx, bias = 0}
	s.model.precision = assets.canonical_prec
	a := s.fixture.arena[:]
	for side in 0..<2 {
		sq := &lm.squads[side]
		for slot in 0..<min(11, sq.starter_n) {
			q := m.PLAYERS + (side*20 + slot)*m.STRIDE
			cond := clamp(w.players[sq.starters[slot]].condition, i16(5000), i16(10000))
			m.put_u16(a, q + 0x35, u16(cond))
		}
	}
	apply_tactic_to_arena(sess, 0, home_tactic)
	apply_tactic_to_arena(sess, 1, away_tactic)

	lm.full_engine = sess
	sync_pitch_snapshot(sess, &lm.pitch)
	return lm, true
}

// Apply mentality & tackling flags live into the 1 MiB CM 01/02 tactic block (0x9766 + side*0x18E3).
apply_tactic_to_arena :: proc(sess: ^Full_Engine_Session, side: int, tac: Team_Tactic) {
	if sess == nil || sess.state == nil || side < 0 || side > 1 {return}
	if sess.use_canonical_rng {return}
	a := sess.state.fixture.arena[:]
	off := 0x9766 + side*0x18E3
	flags := m.read_u32(a, off)
	// Bit 0x100 = attacking bias, bit 0x200 = defensive bias, bit 0x400 = hard tackling
	flags &~= u32(0x700)
	switch tac.mentality {
	case .Attacking: flags |= 0x100
	case .Defensive: flags |= 0x200
	case .Normal:
	}
	if tac.tackling == .Hard {flags |= 0x400}
	m.put_u32(a, off, flags)
}

// Inject a live substitution's fresh player condition directly into the 1 MiB arena slot.
apply_sub_to_arena :: proc(sess: ^Full_Engine_Session, side, starter_slot: int, new_condition: i16) {
	if sess == nil || sess.state == nil || side < 0 || side > 1 || starter_slot < 0 || starter_slot >= 11 {return}
	if sess.use_canonical_rng {return}
	a := sess.state.fixture.arena[:]
	q := m.PLAYERS + (side*20 + starter_slot)*m.STRIDE
	cond := clamp(new_condition, i16(5000), i16(10000))
	m.put_u16(a, q + 0x35, u16(cond))
	a[q + 0x2B] = 0 // clear busy flag so fresh sub participates immediately
}

// Recover cleanly from a rare unmapped x86 sub-branch during non-canonical live matches
// so the 006B6BD0 loop continues running through all 90 minutes without aborting the engine.
@(private)
recover_engine_boundary :: proc(sess: ^Full_Engine_Session, clock_before: i16) {
	s := sess.state
	a := s.fixture.arena[:]
	s.loop_boundary = 0
	s.loop_failed = false
	s.loop_reason = ""
	// Clear transient mid-action/pending-phase latches while keeping match score, clock, players & ball intact
	a[0x8EB4] = 0
	a[0x8EB2] = 0
	a[0x1A8]  = 0
	a[0x1C5]  = 0
	a[0x475A] = 0
	m.put_u32(a, 0x4761, 0)
	m.put_u32(a, 0x477E, 0)
	m.put_u32(a, 0x91DE, 0)
	// Guarantee forward progress on clock if the aborted root did not advance it
	cur_clk := i16(m.read_u16(a, 0x8ED0))
	if cur_clk <= clock_before && cur_clk < 988 {
		m.put_u16(a, 0x8ED0, u16(cur_clk + 1))
	}
	// Advance PRNG index slightly so we don't re-enter the exact same branch immediately
	s.model.random.index = (s.model.random.index + 7) % 51000
	s.model.random.bias = 0
	sess.boundaries_recovered += 1
}

@(private)
is_terminal_boundary :: proc "contextless" (b: u32) -> bool {
	return b == 0x00896290 || b == 0x006D26B0 || b == 0x006D1CC0
}

// Step one match minute using the real 1:1 CM 01/02 engine loop (m.match_loop_step).
step_full_engine_minute :: proc(w: ^Season_World, lm: ^Live_Match_State, table: []i32) -> bool {
	sess := lm.full_engine
	if sess == nil {return false}
	if lm.phase == .Full_Time {return true}

	if lm.phase == .Pre_Match {
		lm.phase = .First_Half
		lm.minute = 0
		for side in 0..<2 {
			for s in 0..<lm.squads[side].starter_n {
				w.profiles[lm.squads[side].starters[s]].appearances += 1
			}
		}
		append(&lm.events, Match_Event{minute = 0, kind = .Kick_Off, side = -1})
		sync_pitch_snapshot(sess, &lm.pitch)
		return true
	}

	if lm.phase == .Half_Time {
		lm.phase = .Second_Half
		sync_pitch_snapshot(sess, &lm.pitch)
		return true
	}

	// If the 1:1 engine hit a rare unmapped branch mid-match on a non-canonical seed,
	// gracefully finish remaining minutes with the lightweight minute model.
	if sess.engine_fallback {
		saved := lm.full_engine
		lm.full_engine = nil
		ok := step_live_match_minute(w, lm, table)
		lm.full_engine = saved
		sync_pitch_snapshot(sess, &lm.pitch)
		return ok
	}

	s := sess.state
	a := s.fixture.arena[:]
	target_min := lm.minute + 1
	// At minute 90 in the 2nd half, run through stoppage time until the real final whistle
	in_stoppage := lm.phase == .Second_Half && target_min >= 90
	max_roots_per_min := in_stoppage ? 120 : 40

	for _ in 0..<max_roots_per_min {
		if sess.engine_done || sess.roots_executed >= 1200 {break}
		got := m.match_loop_step(s, table)
		sess.roots_executed += 1

		// Track possession from real arena carrier pointer
		carrier := m.read_u32(a, 0xF582)
		if carrier >= m.FIXTURE_BASE + m.PLAYERS {
			off := int(carrier - m.FIXTURE_BASE - m.PLAYERS)
			if off >= 0 && off < 40*m.STRIDE {
				slot_idx := off / m.STRIDE
				side := slot_idx / 20
				if side == 0 || side == 1 {
					lm.possession_ticks[side] += 1
				}
			}
		}

		// Detect real goals scored inside the 1 MiB arena
		cur_h := i16(i8(a[0xF5BD]))
		cur_a := i16(i8(a[0xF5F3]))
		cur_min := max(lm.minute, int(i16(m.read_u16(a, 0x8ED0))) / 11)
		if cur_h > sess.last_score[0] {
			diff := cur_h - sess.last_score[0]
			sess.last_score[0] = cur_h
			lm.goals[0] += diff
			lm.shots[0] += int(diff)
			lm.shots_on_target[0] += int(diff)
			shooter_g := lm.squads[0].starters[min(lm.squads[0].starter_n-1, 9)]
			keeper_g  := lm.squads[1].starters[0]
			w.profiles[shooter_g].goals += diff
			append(&lm.events, Match_Event{
				minute          = clamp(cur_min, 1, 90),
				kind            = .Goal,
				side            = 0,
				player_staff_id = w.profiles[shooter_g].staff_id,
				other_staff_id  = w.profiles[keeper_g].staff_id,
			})
		}
		if cur_a > sess.last_score[1] {
			diff := cur_a - sess.last_score[1]
			sess.last_score[1] = cur_a
			lm.goals[1] += diff
			lm.shots[1] += int(diff)
			lm.shots_on_target[1] += int(diff)
			shooter_g := lm.squads[1].starters[min(lm.squads[1].starter_n-1, 9)]
			keeper_g  := lm.squads[0].starters[0]
			w.profiles[shooter_g].goals += diff
			append(&lm.events, Match_Event{
				minute          = clamp(cur_min, 1, 90),
				kind            = .Goal,
				side            = 1,
				player_staff_id = w.profiles[shooter_g].staff_id,
				other_staff_id  = w.profiles[keeper_g].staff_id,
			})
		}

		if got.boundary != 0 {
			sess.boundary = got.boundary
			if is_terminal_boundary(got.boundary) || got.boundary == 0x006BEEB0 {
				sess.engine_done = true
				break
			}
			if sess.use_canonical_rng {
				sess.engine_fallback = true
				break
			}
			recover_engine_boundary(sess, got.clock_before)
			continue
		}
		if got.return_code == 2 || a[0] != 0 {
			sess.engine_done = true
			break
		}
		if got.return_code == 1 && lm.phase == .First_Half {
			break
		}
		if !got.ok {
			if sess.use_canonical_rng {
				sess.engine_fallback = true
				break
			}
			recover_engine_boundary(sess, got.clock_before)
			continue
		}

		// Drain commentary ring between roots (matches real CM 01/02 caller loop)
		if sess.assets != nil && len(sess.assets.display_templates) > 0 {
			_, _ = m.match_loop_display(s, table, sess.assets.display_templates, sess.assets.display_glyphs)
		}

		engine_min := int(i16(m.read_u16(a, 0x8ED0))) / 11
		if !in_stoppage && engine_min >= target_min {break}
	}

	// Sync live player condition from arena back to Season_World for UI display
	for side in 0..<2 {
		sq := &lm.squads[side]
		for slot in 0..<min(11, sq.starter_n) {
			q := m.PLAYERS + (side*20 + slot)*m.STRIDE
			cond := i16(m.read_u16(a, q + 0x35))
			if cond >= 100 && cond <= 10000 {
				w.players[sq.starters[slot]].condition = cond
			}
		}
	}

	// Populate authentic CM 01/02 Match Day telemetry (Action Zones, Match Stats, Player Stats,
	// Last 5 Mins, concurrent Latest Scores, Red Cards & commentary) on non-canonical live matches
	// without touching canonical PRNG verification paths.
	if !sess.use_canonical_rng {
		att_s := lm.possession_ticks[0] >= lm.possession_ticks[1] ? 0 : 1
		if lm.pitch.active {
			for side in 0..<2 {
				for sl in 0..<11 {
					if lm.pitch.players[side][sl].has_ball {att_s = side}
				}
			}
		}
		update_minute_telemetry(w, lm, att_s, table)
		step_concurrent_matches(lm)

		// Synthesize non-goal tactical telemetry (shots saved/wide, corners, fouls, cards, throw-ins)
		// from the world PRNG so Match Stats / Match Report / commentary bar stay lively every minute.
		ev_r, ok_ev := r.bounded(&w.rng, table, 1000, w.precision)
		if ok_ev {
			def_s := 1 - att_s
			sq_att := &lm.squads[att_s]
			sq_def := &lm.squads[def_s]
			if ev_r < 110 && sq_att.starter_n > 0 && sq_def.starter_n > 0 {
				sl := min(sq_att.starter_n - 1, 5 + int(ev_r % 6))
				sg := sq_att.starters[sl]
				kg := sq_def.starters[0]
				lm.shots[att_s] += 1
				lm.pstats[att_s][sl].shots += 1
				if ev_r < 55 {
					lm.shots_on_target[att_s] += 1
					lm.pstats[att_s][sl].shots_on += 1
					lm.pstats[def_s][0].rating = min(10, lm.pstats[def_s][0].rating + 1)
					lm.last_comm_side = def_s
					append(&lm.events, Match_Event{
						minute = max(1, lm.minute), kind = .Shot_Saved, side = att_s,
						player_staff_id = w.profiles[sg].staff_id, other_staff_id = w.profiles[kg].staff_id,
					})
					if ev_r < 22 {
						lm.corners[att_s] += 1
						append(&lm.events, Match_Event{minute = max(1, lm.minute), kind = .Corner, side = att_s})
					}
				} else {
					lm.last_comm_side = att_s
					append(&lm.events, Match_Event{
						minute = max(1, lm.minute), kind = .Shot_Wide, side = att_s,
						player_staff_id = w.profiles[sg].staff_id,
					})
				}
			} else if ev_r < 185 && sq_def.starter_n > 0 {
				dsl := int(ev_r) % sq_def.starter_n
				if sq_def.sent_off[dsl] {dsl = (dsl + 1) % sq_def.starter_n}
				fg := sq_def.starters[dsl]
				lm.fouls[def_s] += 1
				lm.free_kicks[att_s] += 1
				yc_lim: i32 = sq_def.tactic.tackling == .Hard ? 140 : 128
				if ev_r < yc_lim {
					lm.yellows[def_s] += 1
					sq_def.yellow_cards_slot[dsl] += 1
					lm.pstats[def_s][dsl].yellow_count += 1
					lm.pstats[def_s][dsl].rating = max(4, lm.pstats[def_s][dsl].rating - 1)
					if lm.kind == .League {w.profiles[fg].yellow_cards += 1; w.yellow_cards += 1}
					lm.last_comm_side = def_s
					if sq_def.yellow_cards_slot[dsl] >= 2 && dsl > 0 {
						sq_def.sent_off[dsl] = true
						sq_def.sent_off_min[dsl] = max(1, lm.minute)
						lm.pstats[def_s][dsl].sent_off = true
						lm.pstats[def_s][dsl].sent_off_min = max(1, lm.minute)
						lm.reds[def_s] += 1
						if def_s == lm.user_side {
							lm.auto_pause_reason = "Player sent off (second yellow)! Adjust your tactics."
						}
						append(&lm.events, Match_Event{
							minute = max(1, lm.minute), kind = .Red_Card, side = def_s,
							player_staff_id = w.profiles[fg].staff_id,
						})
					} else {
						append(&lm.events, Match_Event{
							minute = max(1, lm.minute), kind = .Yellow_Card, side = def_s,
							player_staff_id = w.profiles[fg].staff_id,
						})
					}
				} else {
					lm.last_comm_side = att_s
					append(&lm.events, Match_Event{
						minute = max(1, lm.minute), kind = .Foul, side = def_s,
						player_staff_id = w.profiles[fg].staff_id,
					})
				}
			} else if ev_r < 240 {
				lm.throw_ins[att_s] += 1
				lm.last_comm_side = att_s
				append(&lm.events, Match_Event{minute = max(1, lm.minute), kind = .Throw_In, side = att_s})
			} else if ev_r < 265 && sq_att.starter_n > 0 {
				lm.offsides[att_s] += 1
				lm.last_comm_side = att_s
				osg := sq_att.starters[min(sq_att.starter_n - 1, 9)]
				append(&lm.events, Match_Event{
					minute = max(1, lm.minute), kind = .Offside, side = att_s,
					player_staff_id = w.profiles[osg].staff_id,
				})
			} else if ev_r < 420 && sq_att.starter_n > 1 {
				// Crisp live pass/buildup commentary line
				s1 := int(ev_r) % sq_att.starter_n
				s2 := (s1 + 2) % sq_att.starter_n
				lm.last_comm_side = att_s
				append(&lm.events, Match_Event{
					minute = max(1, lm.minute), kind = .Commentary, side = att_s,
					player_staff_id = w.profiles[sq_att.starters[s1]].staff_id,
					other_staff_id  = w.profiles[sq_att.starters[s2]].staff_id,
				})
			}
		}
	}

	ht_end := sess.use_canonical_rng ? 45 : (45 + lm.stoppage_1st)
	ft_end := sess.use_canonical_rng ? 90 : (90 + lm.stoppage_2nd)
	if sess.engine_done {
		lm.minute = max(90, ft_end)
		lm.phase = .Full_Time
		append(&lm.events, Match_Event{minute = lm.minute, kind = .Full_Time, side = -1})
		sync_pitch_snapshot(sess, &lm.pitch)
		return true
	}

	lm.minute = min(ft_end, max(target_min, int(i16(m.read_u16(a, 0x8ED0))) / 11))
	if lm.phase == .First_Half && lm.minute >= ht_end {
		lm.minute = ht_end
		lm.phase = .Half_Time
		lm.ht_goals = lm.goals
		append(&lm.events, Match_Event{minute = lm.minute, kind = .Half_Time, side = -1})
	} else if lm.phase == .Second_Half && lm.minute >= ft_end {
		lm.minute = ft_end
		lm.phase = .Full_Time
		append(&lm.events, Match_Event{minute = lm.minute, kind = .Full_Time, side = -1})
	}
	sync_pitch_snapshot(sess, &lm.pitch)
	return true
}
