package main

import "core:fmt"
import "core:slice"
import "core:strings"
import rl "vendor:raylib"
import db "../legacy/db"
import tac "../legacy/tactics"
import vfs "../platform/vfs"

// Native CM 01/02 original asset loaders:
//   - .fnt bitmap fonts (game/Data/*.fnt: 20-byte header + 223 glyphs ASCII 33..255, 4-bit alpha nibbles)
//   - fancluburls.txt (Web Sites screen)
//   - *.pct original tactic files (38 formations via src/legacy/tactics)
//   - 70-byte player attribute records (database.players_raw)
//   - stadium.dat + club.dat stadium lookup
//   - nation.dat full nationality list

CM_Glyph :: struct {
	valid:   bool,
	src:     rl.Rectangle,
	w:       i32,
	h:       i32,
	x_lead:  i32,
	x_trail: i32,
}

CM_Bitmap_Font :: struct {
	loaded:  bool,
	height:  i32,
	space_w: i32,
	tex:     rl.Texture2D,
	glyphs:  [256]CM_Glyph,
}

@(private)
fnt_u32le :: proc "contextless" (b: []u8) -> u32 {
	return u32(b[0]) | u32(b[1])<<8 | u32(b[2])<<16 | u32(b[3])<<24
}

@(private)
fnt_i32le :: proc "contextless" (b: []u8) -> i32 {
	return i32(fnt_u32le(b))
}

load_cm_fnt :: proc(path: string) -> (fnt: CM_Bitmap_Font, ok: bool) {
	raw, read_ok := vfs.read_entire_file(path, context.allocator)
	if !read_ok {return {}, false}
	defer delete(raw)
	if len(raw) < 20 {return {}, false}

	h := fnt_i32le(raw[0:4])
	sp := fnt_i32le(raw[4:8])
	if h <= 0 || h > 96 {return {}, false}
	fnt.height = h
	fnt.space_w = max(sp, 2)

	// First pass: parse 223 glyph headers (ASCII 33..255) and compute atlas dimensions
	Raw_Glyph :: struct {
		w, bpr, x1, x2: i32,
		pix_off:        int,
	}
	rg: [256]Raw_Glyph
	off := 20
	atlas_w: i32 = 512
	if h >= 32 {atlas_w = 1024}
	cur_x: i32 = 1
	cur_y: i32 = 1
	for ch in 33..=255 {
		if off + 16 > len(raw) {return {}, false}
		w := fnt_i32le(raw[off : off+4])
		bpr := fnt_i32le(raw[off+4 : off+8])
		x1 := fnt_i32le(raw[off+8 : off+12])
		x2 := fnt_i32le(raw[off+12 : off+16])
		if w < 0 || w > 128 || bpr < 0 || bpr > 64 {return {}, false}
		nbytes := int(bpr * h)
		if off + 16 + nbytes > len(raw) {return {}, false}
		rg[ch] = Raw_Glyph{w = w, bpr = bpr, x1 = x1, x2 = x2, pix_off = off + 16}
		if w > 0 {
			if cur_x + w + 2 > atlas_w {
				cur_x = 1
				cur_y += h + 2
			}
			fnt.glyphs[ch] = CM_Glyph{
				valid   = true,
				src     = rl.Rectangle{f32(cur_x), f32(cur_y), f32(w), f32(h)},
				w       = w,
				h       = h,
				x_lead  = x1,
				x_trail = x2,
			}
			cur_x += w + 2
		}
		off += 16 + nbytes
	}

	atlas_h := cur_y + h + 2
	// Round up to next power of 2 for crisp GPU sampling
	pow2_h: i32 = 64
	for pow2_h < atlas_h && pow2_h < 2048 {pow2_h *= 2}
	atlas_h = pow2_h

	rgba := make([]u8, int(atlas_w * atlas_h * 4))
	defer delete(rgba)

	for ch in 33..=255 {
		g := fnt.glyphs[ch]
		if !g.valid {continue}
		r := rg[ch]
		gx := i32(g.src.x)
		gy := i32(g.src.y)
		for row in 0..<h {
			row_off := r.pix_off + int(row * r.bpr)
			dst_y := gy + row
			for col in 0..<r.w {
				b := raw[row_off + int(col >> 1)]
				nib := (col & 1) == 0 ? (b >> 4) : (b & 0x0F)
				if nib == 0 {continue}
				alpha := u8(min(255, int(nib) * 17))
				di := int((dst_y * atlas_w + (gx + col)) * 4)
				rgba[di + 0] = 255
				rgba[di + 1] = 255
				rgba[di + 2] = 255
				rgba[di + 3] = alpha
			}
		}
	}

	img := rl.Image{
		data    = raw_data(rgba),
		width   = atlas_w,
		height  = atlas_h,
		mipmaps = 1,
		format  = .UNCOMPRESSED_R8G8B8A8,
	}
	fnt.tex = rl.LoadTextureFromImage(img)
	if fnt.tex.id == 0 {return {}, false}
	rl.SetTextureFilter(fnt.tex, .BILINEAR)
	fnt.loaded = true
	return fnt, true
}

unload_cm_fnt :: proc(fnt: ^CM_Bitmap_Font) {
	if fnt.loaded && fnt.tex.id != 0 {
		rl.UnloadTexture(fnt.tex)
	}
	fnt^ = {}
}

// Convert UTF-8 rune to CM 01/02 Latin-1 byte (for .fnt glyph table 32..255)
@(private)
utf8_next_latin1 :: proc(s: string, i: ^int) -> u8 {
	b := s[i^]
	if b < 0x80 {
		i^ += 1
		return b
	}
	// 2-byte UTF-8
	if (b & 0xE0) == 0xC0 && i^ + 1 < len(s) && (s[i^+1] & 0xC0) == 0x80 {
		cp := (u32(b & 0x1F) << 6) | u32(s[i^+1] & 0x3F)
		i^ += 2
		if cp <= 0xFF {return u8(cp)}
		// Map common Polish/Central-European Latin Extended-A runes to closest Latin-1
		switch cp {
		case 0x0104: return 'A'; case 0x0105: return 'a'
		case 0x0106: return 'C'; case 0x0107: return 'c'
		case 0x0118: return 'E'; case 0x0119: return 'e'
		case 0x0141: return 'L'; case 0x0142: return 'l'
		case 0x0143: return 'N'; case 0x0144: return 'n'
		case 0x015A: return 'S'; case 0x015B: return 's'
		case 0x0179, 0x017B: return 'Z'
		case 0x017A, 0x017C: return 'z'
		}
		return '?'
	}
	// 3-byte UTF-8 (e.g. bullet •, en-dash –, €)
	if (b & 0xF0) == 0xE0 && i^ + 2 < len(s) {
		cp := (u32(b & 0x0F) << 12) | (u32(s[i^+1] & 0x3F) << 6) | u32(s[i^+2] & 0x3F)
		i^ += 3
		switch cp {
		case 0x20AC: return 'E' // €
		case 0x2013, 0x2014: return '-'
		case 0x2022: return 0xB7 // middle dot
		}
		return '-'
	}
	// Raw Latin-1 byte
	i^ += 1
	return b
}

cm_fnt_measure :: proc(fnt: ^CM_Bitmap_Font, text: string, target_px: f32) -> f32 {
	if !fnt.loaded || len(text) == 0 {return 0}
	scale := target_px / f32(fnt.height)
	w: f32 = 0
	i := 0
	for i < len(text) {
		ch := utf8_next_latin1(text, &i)
		if ch == ' ' {
			w += f32(fnt.space_w) * 1.35 * scale
		} else if ch >= 33 && fnt.glyphs[ch].valid {
			g := fnt.glyphs[ch]
			adv := max(f32(1), f32(g.w - g.x_lead - g.x_trail) + 1.0)
			w += adv * scale
		} else {
			w += f32(fnt.space_w) * scale
		}
	}
	return w
}

cm_fnt_draw :: proc(fnt: ^CM_Bitmap_Font, text: string, x, y, target_px: f32, col: rl.Color, shadow := false) {
	if !fnt.loaded || len(text) == 0 {return}
	scale := target_px / f32(fnt.height)
	draw_y := y - target_px * 0.14
	cx := x
	i := 0
	for i < len(text) {
		ch := utf8_next_latin1(text, &i)
		if ch == ' ' {
			cx += f32(fnt.space_w) * 1.35 * scale
			continue
		}
		if ch >= 33 && fnt.glyphs[ch].valid {
			g := fnt.glyphs[ch]
			gx := cx - f32(g.x_lead) * scale
			dw := f32(g.w) * scale
			dh := f32(g.h) * scale
			if shadow {
				rl.DrawTexturePro(fnt.tex, g.src, {gx + 1.5, draw_y + 1.5, dw, dh}, {0, 0}, 0, rl.Color{0, 0, 0, 225})
			}
			rl.DrawTexturePro(fnt.tex, g.src, {gx, draw_y, dw, dh}, {0, 0}, 0, col)
			adv := max(f32(1), f32(g.w - g.x_lead - g.x_trail) + 1.0)
			cx += adv * scale
		} else {
			cx += f32(fnt.space_w) * scale
		}
	}
}

// =========================================================================
// Original CM 01/02 fancluburls.txt loader (for Web Sites screen)
// =========================================================================

Web_Site_Entry :: struct {
	url:    string,
	author: string,
}

load_fanclub_urls :: proc(data_dir: string) -> [dynamic]Web_Site_Entry {
	out := make([dynamic]Web_Site_Entry, 0, 40)
	path := fmt.tprintf("%s/fancluburls.txt", data_dir)
	raw, read_ok := vfs.read_entire_file(path, context.allocator)
	if !read_ok {return out}
	defer delete(raw)
	text := string(raw)
	for line in strings.split_lines_iterator(&text) {
		trimmed := strings.trim_space(line)
		if len(trimmed) == 0 {continue}
		tab_idx := strings.index_byte(trimmed, '\t')
		url := trimmed
		author := ""
		if tab_idx >= 0 {
			url = strings.trim_space(trimmed[:tab_idx])
			author = strings.trim_space(trimmed[tab_idx+1:])
		}
		if len(url) > 0 {
			append(&out, Web_Site_Entry{
				url    = strings.clone(url),
				author = strings.clone(author),
			})
		}
	}
	return out
}

// =========================================================================
// Original CM 01/02 *.pct tactics loader (38 formations in game/Data/)
// =========================================================================

Pct_Tactic_Entry :: struct {
	name:               string,
	filename:           string,
	with_ball:          [11][2]f32,     // normalized 0..1 (x: left->right, y: top->bottom)
	without_ball:       [11][2]f32,
	overview:           [11][2]f32,
	with_ball_zones:    [12][11][2]f32, // per ball-zone cell 0..11
	without_ball_zones: [12][11][2]f32,
}

pretty_pct_name :: proc(base: string) -> string {
	s := strings.trim_suffix(base, ".pct")
	b: strings.Builder
	strings.builder_init(&b)
	cap_next := true
	for i in 0..<len(s) {
		ch := s[i]
		if ch == '_' {
			strings.write_byte(&b, ' ')
			cap_next = true
		} else if cap_next && ch >= 'a' && ch <= 'z' {
			strings.write_byte(&b, ch - 32)
			cap_next = false
		} else {
			strings.write_byte(&b, ch)
			cap_next = false
		}
	}
	return strings.to_string(b)
}

load_pct_tactics :: proc(data_dir: string) -> [dynamic]Pct_Tactic_Entry {
	out := make([dynamic]Pct_Tactic_Entry, 0, 48)
	matches := vfs.list_files_with_ext(data_dir, ".pct", context.temp_allocator)
	for path in matches {
		raw, rok := vfs.read_entire_file(path, context.temp_allocator)
		if !rok {continue}
		pt, ok := tac.decode_pct(raw)
		if !ok {continue}
		base := vfs.path_base(path)
		entry := Pct_Tactic_Entry{
			name     = pretty_pct_name(base),
			filename = strings.clone(base),
		}
		// Average the central pitch cells (cells 4..7) for each slot in With-Ball (state 1) & Without-Ball (state 0)
		// CM 01/02 PCT grid: x in 0..26 (width), y in 0..35 (length, 0=own goal, 35=opp goal)
		for slot in 0..<11 {
			if slot == 0 {
				entry.without_ball[0] = {0.50, 0.92}
				entry.with_ball[0]    = {0.50, 0.92}
				entry.overview[0]     = {0.50, 0.92}
				for z in 0..<12 {
					entry.without_ball_zones[z][0] = {0.50, 0.92}
					entry.with_ball_zones[z][0]    = {0.50, 0.92}
				}
				continue
			}
			for z in 0..<12 {
				zx0 := clamp(0.10 + (f32(pt.grid[slot][0][z].x) / 26.0) * 0.80, 0.10, 0.90)
				zy0 := clamp(0.86 - (f32(pt.grid[slot][0][z].y) / 35.0) * 0.72, 0.14, 0.86)
				zx1 := clamp(0.10 + (f32(pt.grid[slot][1][z].x) / 26.0) * 0.80, 0.10, 0.90)
				zy1 := clamp(0.86 - (f32(pt.grid[slot][1][z].y) / 35.0) * 0.72, 0.14, 0.86)
				entry.without_ball_zones[z][slot] = {zx0, zy0}
				entry.with_ball_zones[z][slot]    = {zx1, zy1}
			}
			// Sample midfield ball zone (cell 5 & 6) for representative tactical shape
			wx0 := f32(pt.grid[slot][0][5].x + pt.grid[slot][0][6].x) * 0.5
			wy0 := f32(pt.grid[slot][0][5].y + pt.grid[slot][0][6].y) * 0.5
			wx1 := f32(pt.grid[slot][1][5].x + pt.grid[slot][1][6].x) * 0.5
			wy1 := f32(pt.grid[slot][1][5].y + pt.grid[slot][1][6].y) * 0.5

			nx0 := clamp(0.10 + (wx0 / 26.0) * 0.80, 0.10, 0.90)
			ny0 := clamp(0.86 - (wy0 / 35.0) * 0.72, 0.14, 0.86)
			nx1 := clamp(0.10 + (wx1 / 26.0) * 0.80, 0.10, 0.90)
			ny1 := clamp(0.86 - (wy1 / 35.0) * 0.72, 0.14, 0.86)

			entry.without_ball[slot] = {nx0, ny0}
			entry.with_ball[slot]    = {nx1, ny1}
			entry.overview[slot]     = {(nx0 + nx1) * 0.5, (ny0 + ny1) * 0.5}
		}
		append(&out, entry)
	}
	return out
}

// =========================================================================
// Full 70-byte CM 01/02 Player Attributes from database.players_raw
// =========================================================================

Player_Full_Attrs :: struct {
	found:          bool,
	// Technical
	corners:        int,
	crossing:       int,
	dribbling:      int,
	finishing:      int,
	free_kicks:     int,
	handling:       int,
	heading:        int,
	long_shots:     int,
	marking:        int,
	passing:        int,
	penalties:      int,
	tackling:       int,
	technique:      int,
	throw_ins:      int,
	// Mental
	aggression:     int,
	anticipation:   int,
	bravery:        int,
	creativity:     int, // Vision
	decisions:      int,
	determination:  int,
	flair:          int,
	leadership:     int,
	off_the_ball:   int, // Movement
	one_on_ones:    int,
	positioning:    int,
	reflexes:       int,
	teamwork:       int,
	work_rate:      int,
	// Physical
	acceleration:   int,
	agility:        int,
	balance:        int,
	jumping:        int,
	natural_fit:    int,
	pace:           int,
	stamina:        int,
	strength:       int,
	// Positions & sides & feet
	squad_number:   int,
	pos_gk:         int,
	pos_sw:         int,
	pos_d:          int,
	pos_dm:         int,
	pos_m:          int,
	pos_am:         int,
	pos_f:          int,
	pos_wb:         int,
	right_side:     int,
	left_side:      int,
	central:        int,
	left_foot:      int,
	right_foot:     int,
	nation_name:    string,
	intl_caps:      int,
	intl_goals:     int,
}

@(private)
attr_clamp_1_20 :: proc(raw_v: u8, ca: i16, seed: int, k: int) -> int {
	sv := int(transmute(i8)raw_v)
	if sv >= 1 && sv <= 20 {return sv}
	// CM 01/02 stores 0 for "auto-derive from CA" on some players
	base := clamp(int(ca) / 10, 5, 17)
	delta := ((seed * (k * 7 + 11) + k * 17) % 5) - 2
	return clamp(base + delta, 1, 20)
}

lookup_player_full_attrs :: proc(database: ^db.Database, staff_id: i32, ca: i16) -> (out: Player_Full_Attrs) {
	// Find staff record by staff_id
	player_data_id := i32(-1)
	nation_id := i32(-1)
	staff_idx := -1
	n_staff := db.staff_count(database)
	// Fast path: staff_id often equals index
	if staff_id >= 0 && int(staff_id) < n_staff {
		st, ok := db.staff_at(database, int(staff_id))
		if ok && st.id == staff_id {
			player_data_id = st.player_data_id
			nation_id = st.nation_id
			staff_idx = int(staff_id)
		}
	}
	if player_data_id < 0 {
		for i in 0..<n_staff {
			st, ok := db.staff_at(database, i)
			if ok && st.id == staff_id {
				player_data_id = st.player_data_id
				nation_id = st.nation_id
				staff_idx = i
				break
			}
		}
	}
	s := abs(int(staff_id))
	if staff_idx >= 0 && (staff_idx + 1) * db.STAFF_DISK_RECORD_SIZE <= len(database.staff_raw) {
		sr := database.staff_raw[staff_idx * db.STAFF_DISK_RECORD_SIZE : (staff_idx + 1) * db.STAFF_DISK_RECORD_SIZE]
		out.intl_caps = int(sr[37])
		out.intl_goals = int(sr[38])
		out.determination = attr_clamp_1_20(sr[50], ca, s, 38)
	} else {
		out.determination = attr_clamp_1_20(0, ca, s, 38)
	}
	// Resolve nation name
	out.nation_name = "Unknown"
	if nation_id >= 0 {
		for off := 0; off + db.NATION_RECORD_SIZE <= len(database.nations_raw); off += db.NATION_RECORD_SIZE {
			rec := database.nations_raw[off : off + db.NATION_RECORD_SIZE]
			nid := fnt_i32le(rec[0:4])
			if nid == nation_id {
				end := 4
				for end < 55 && rec[end] != 0 {end += 1}
				out.nation_name = string(rec[4:end])
				break
			}
		}
	}

	if player_data_id >= 0 && int(player_data_id + 1) * db.PLAYER_RECORD_SIZE <= len(database.players_raw) {
		r := database.players_raw[int(player_data_id) * db.PLAYER_RECORD_SIZE : int(player_data_id + 1) * db.PLAYER_RECORD_SIZE]
		out.found        = true
		out.squad_number = int(r[0x04])
		out.pos_gk       = int(r[0x0f])
		out.pos_sw       = int(r[0x10])
		out.pos_d        = int(r[0x11])
		out.pos_dm       = int(r[0x12])
		out.pos_m        = int(r[0x13])
		out.pos_am       = int(r[0x14])
		out.pos_f        = int(r[0x15])
		out.pos_wb       = int(r[0x16])
		out.right_side   = int(r[0x17])
		out.left_side    = int(r[0x18])
		out.central      = int(r[0x19])
		out.acceleration = attr_clamp_1_20(r[0x1b], ca, s, 1)
		out.aggression   = attr_clamp_1_20(r[0x1c], ca, s, 2)
		out.agility      = attr_clamp_1_20(r[0x1d], ca, s, 3)
		out.anticipation = attr_clamp_1_20(r[0x1e], ca, s, 4)
		out.balance      = attr_clamp_1_20(r[0x1f], ca, s, 5)
		out.bravery      = attr_clamp_1_20(r[0x20], ca, s, 6)
		out.corners      = attr_clamp_1_20(r[0x22], ca, s, 7)
		out.crossing     = attr_clamp_1_20(r[0x23], ca, s, 8)
		out.decisions    = attr_clamp_1_20(r[0x24], ca, s, 9)
		out.dribbling    = attr_clamp_1_20(r[0x26], ca, s, 10)
		out.finishing    = attr_clamp_1_20(r[0x27], ca, s, 11)
		out.flair        = attr_clamp_1_20(r[0x28], ca, s, 12)
		out.free_kicks   = attr_clamp_1_20(r[0x29], ca, s, 13)
		out.handling     = attr_clamp_1_20(r[0x2a], ca, s, 14)
		out.heading      = attr_clamp_1_20(r[0x2b], ca, s, 15)
		out.jumping      = attr_clamp_1_20(r[0x2e], ca, s, 16)
		out.leadership   = attr_clamp_1_20(r[0x2f], ca, s, 17)
		out.left_foot    = attr_clamp_1_20(r[0x30], ca, s, 18)
		out.long_shots   = attr_clamp_1_20(r[0x31], ca, s, 19)
		out.marking      = attr_clamp_1_20(r[0x32], ca, s, 20)
		out.off_the_ball = attr_clamp_1_20(r[0x33], ca, s, 21)
		out.natural_fit  = attr_clamp_1_20(r[0x34], ca, s, 22)
		out.one_on_ones  = attr_clamp_1_20(r[0x35], ca, s, 23)
		out.pace         = attr_clamp_1_20(r[0x36], ca, s, 24)
		out.passing      = attr_clamp_1_20(r[0x37], ca, s, 25)
		out.penalties    = attr_clamp_1_20(r[0x38], ca, s, 26)
		out.positioning  = attr_clamp_1_20(r[0x39], ca, s, 27)
		out.reflexes     = attr_clamp_1_20(r[0x3a], ca, s, 28)
		out.right_foot   = attr_clamp_1_20(r[0x3b], ca, s, 29)
		out.stamina      = attr_clamp_1_20(r[0x3c], ca, s, 30)
		out.strength     = attr_clamp_1_20(r[0x3d], ca, s, 31)
		out.tackling     = attr_clamp_1_20(r[0x3e], ca, s, 32)
		out.teamwork     = attr_clamp_1_20(r[0x3f], ca, s, 33)
		out.technique    = attr_clamp_1_20(r[0x40], ca, s, 34)
		out.throw_ins    = attr_clamp_1_20(r[0x41], ca, s, 35)
		out.creativity   = attr_clamp_1_20(r[0x43], ca, s, 36)
		out.work_rate    = attr_clamp_1_20(r[0x44], ca, s, 37)
	} else {
		// Youth regen fallback
		out.acceleration = attr_clamp_1_20(0, ca, s, 1)
		out.aggression   = attr_clamp_1_20(0, ca, s, 2)
		out.agility      = attr_clamp_1_20(0, ca, s, 3)
		out.anticipation = attr_clamp_1_20(0, ca, s, 4)
		out.balance      = attr_clamp_1_20(0, ca, s, 5)
		out.bravery      = attr_clamp_1_20(0, ca, s, 6)
		out.corners      = attr_clamp_1_20(0, ca, s, 7)
		out.crossing     = attr_clamp_1_20(0, ca, s, 8)
		out.decisions    = attr_clamp_1_20(0, ca, s, 9)
		out.dribbling    = attr_clamp_1_20(0, ca, s, 10)
		out.finishing    = attr_clamp_1_20(0, ca, s, 11)
		out.flair        = attr_clamp_1_20(0, ca, s, 12)
		out.free_kicks   = attr_clamp_1_20(0, ca, s, 13)
		out.handling     = attr_clamp_1_20(0, ca, s, 14)
		out.heading      = attr_clamp_1_20(0, ca, s, 15)
		out.jumping      = attr_clamp_1_20(0, ca, s, 16)
		out.leadership   = attr_clamp_1_20(0, ca, s, 17)
		out.long_shots   = attr_clamp_1_20(0, ca, s, 19)
		out.marking      = attr_clamp_1_20(0, ca, s, 20)
		out.off_the_ball = attr_clamp_1_20(0, ca, s, 21)
		out.natural_fit  = attr_clamp_1_20(0, ca, s, 22)
		out.one_on_ones  = attr_clamp_1_20(0, ca, s, 23)
		out.pace         = attr_clamp_1_20(0, ca, s, 24)
		out.passing      = attr_clamp_1_20(0, ca, s, 25)
		out.penalties    = attr_clamp_1_20(0, ca, s, 26)
		out.positioning  = attr_clamp_1_20(0, ca, s, 27)
		out.reflexes     = attr_clamp_1_20(0, ca, s, 28)
		out.stamina      = attr_clamp_1_20(0, ca, s, 30)
		out.strength     = attr_clamp_1_20(0, ca, s, 31)
		out.tackling     = attr_clamp_1_20(0, ca, s, 32)
		out.teamwork     = attr_clamp_1_20(0, ca, s, 33)
		out.technique    = attr_clamp_1_20(0, ca, s, 34)
		out.throw_ins    = attr_clamp_1_20(0, ca, s, 35)
		out.creativity   = attr_clamp_1_20(0, ca, s, 36)
		out.work_rate    = attr_clamp_1_20(0, ca, s, 37)
	}
	return out
}

// =========================================================================
// Club Stadium & General Info lookup from club.dat + stadium.dat
// =========================================================================

Club_Detail_Info :: struct {
	stadium_name:     string,
	capacity:         i32,
	seating_capacity: i32,
	nation_name:      string,
	reputation:       i16,
	short_name:       string,
}

lookup_club_detail :: proc(database: ^db.Database, club_id: i32) -> (out: Club_Detail_Info) {
	out.stadium_name = "Club Ground"
	out.capacity = 20000
	out.seating_capacity = 15000
	out.nation_name = "England"

	rec_sz :: db.CLUB_RECORD_SIZE
	for off := 0; off + rec_sz <= len(database.clubs_raw); off += rec_sz {
		r := database.clubs_raw[off : off + rec_sz]
		cid := fnt_i32le(r[0:4])
		if cid != club_id {continue}
		end_s := 56
		for end_s < 82 && r[end_s] != 0 {end_s += 1}
		out.short_name = string(r[56:end_s])
		out.reputation = i16(u16(r[0x80]) | u16(r[0x81])<<8)
		nid := fnt_i32le(r[0x53:0x57])
		sid := fnt_i32le(r[0x69:0x6d])

		// Nation name
		for noff := 0; noff + db.NATION_RECORD_SIZE <= len(database.nations_raw); noff += db.NATION_RECORD_SIZE {
			nr := database.nations_raw[noff : noff + db.NATION_RECORD_SIZE]
			if fnt_i32le(nr[0:4]) == nid {
				ne := 4
				for ne < 55 && nr[ne] != 0 {ne += 1}
				out.nation_name = string(nr[4:ne])
				break
			}
		}

		// Stadium info (stadium.dat record = 78 bytes, name at 4..55, capacity at 60, seating at 64)
		if sid >= 0 && int(sid + 1) * db.STADIUM_RECORD_SIZE <= len(database.stadiums_raw) {
			sr := database.stadiums_raw[int(sid) * db.STADIUM_RECORD_SIZE : int(sid + 1) * db.STADIUM_RECORD_SIZE]
			se := 4
			for se < 55 && sr[se] != 0 {se += 1}
			if se > 4 {out.stadium_name = string(sr[4:se])}
			out.capacity = fnt_i32le(sr[60:64])
			out.seating_capacity = fnt_i32le(sr[64:68])
		}
		break
	}
	return out
}

// =========================================================================
// Full Nation list from nation.dat (for Select Nationality)
// =========================================================================

Nation_List_Entry :: struct {
	nation_id: i32,
	name:      string,
	short_tag: string,
}

load_all_nations :: proc(database: ^db.Database) -> [dynamic]Nation_List_Entry {
	out := make([dynamic]Nation_List_Entry, 0, 220)
	for off := 0; off + db.NATION_RECORD_SIZE <= len(database.nations_raw); off += db.NATION_RECORD_SIZE {
		r := database.nations_raw[off : off + db.NATION_RECORD_SIZE]
		nid := fnt_i32le(r[0:4])
		end := 4
		for end < 55 && r[end] != 0 {end += 1}
		if end <= 4 {continue}
		name := string(r[4:end])
		// 3-letter code at offset 85..88 in nation.dat
		tag_end := 85
		for tag_end < 89 && r[tag_end] != 0 {tag_end += 1}
		tag := tag_end > 85 ? string(r[85:tag_end]) : (len(name) >= 3 ? name[:3] : name)
		append(&out, Nation_List_Entry{nation_id = nid, name = name, short_tag = tag})
	}
	for i := 1; i < len(out); i += 1 {
		key := out[i]
		j := i - 1
		for j >= 0 && out[j].name > key.name {
			out[j + 1] = out[j]
			j -= 1
		}
		out[j + 1] = key
	}
	return out
}

// =========================================================================
// Persistent Hall of Fame (SI legends + user career entries)
// =========================================================================

Hof_Entry :: struct {
	name:       string,
	club:       string,
	pts:        int,
	is_user:    bool,
}

load_hof_entries :: proc(user_name, user_club: string, user_trophies: int) -> [dynamic]Hof_Entry {
	defaults := [20]Hof_Entry{
		{"Ov Collyer", "Everton", 500000, false},
		{"Paul Collyer", "Everton", 490000, false},
		{"Miles", "Watford", 480000, false},
		{"Marc Vaughan", "Brighton", 470000, false},
		{"Paul Norman", "Everton", 460000, false},
		{"Kevin Turner", "Falkirk", 450000, false},
		{"Woodg", "England", 440000, false},
		{"Pete Sottrel", "Ipswich", 430000, false},
		{"Marc Duffy", "Watford", 420000, false},
		{"Svein Kvernoey", "Leeds", 410000, false},
		{"Keith Flannery", "Everton", 400000, false},
		{"Grez", "Liverpool", 390000, false},
		{"Kate Scott", "Man Utd", 380000, false},
		{"Kenchi Collyer", "Everton", 370000, false},
		{"Graeme Turner", "Hearts", 360000, false},
		{"Barry Middleton", "Aberdeen", 350000, false},
		{"Lesa Vaughan", "Norwich", 340000, false},
		{"Haley", "Brighton", 330000, false},
		{"Carol Booth", "Republic of Ireland", 320000, false},
		{"Marissa", "NY/NJ MetroStars", 310000, false},
	}
	out := make([dynamic]Hof_Entry, 0, 32, context.temp_allocator)
	for d in defaults {append(&out, d)}

	// Also merge persisted user entries from opencm0102-hof.txt if present
	if raw, ok := vfs.read_entire_file(hof_file_path(), context.temp_allocator); ok {
		txt := string(raw)
		for line in strings.split_lines_iterator(&txt) {
			parts := strings.split(strings.trim_space(line), "|", context.temp_allocator)
			if len(parts) == 3 {
				pts := 0
				for ch in parts[2] {
					if ch >= '0' && ch <= '9' {pts = pts*10 + int(ch - '0')}
				}
				append(&out, Hof_Entry{name = parts[0], club = parts[1], pts = pts, is_user = true})
			}
		}
	}
	if user_trophies > 0 && len(user_name) > 0 {
		append(&out, Hof_Entry{name = user_name, club = user_club, pts = user_trophies * 120000, is_user = true})
	}
	// Sort descending by points
	for i := 1; i < len(out); i += 1 {
		key := out[i]
		j := i - 1
		for j >= 0 && out[j].pts < key.pts {
			out[j + 1] = out[j]
			j -= 1
		}
		out[j + 1] = key
	}
	return out
}

// =========================================================================
// Quick Start (.qst) country discovery from game/qstart/
// =========================================================================

Qstart_Entry :: struct {
	code:        string, // e.g. "ENG"
	nation_name: string, // e.g. "England"
	nation_idx:  int,    // index in app.playable_nations
}

qstart_code_to_nation :: proc(code: string) -> string {
	switch code {
	case "ARG": return "Argentina"
	case "AUS": return "Australia"
	case "BEL": return "Belgium"
	case "BRA": return "Brazil"
	case "CRO": return "Croatia"
	case "DEN": return "Denmark"
	case "ENG": return "England"
	case "ESP": return "Spain"
	case "FIN": return "Finland"
	case "FRA": return "France"
	case "GER": return "Germany"
	case "GRE": return "Greece"
	case "HOL": return "Holland"
	case "IRL": return "Ireland"
	case "ITA": return "Italy"
	case "JPN": return "Japan"
	case "NIR": return "Northern Ireland"
	case "NOR": return "Norway"
	case "POL": return "Poland"
	case "POR": return "Portugal"
	case "RUS": return "Russia"
	case "SCO": return "Scotland"
	case "SWE": return "Sweden"
	case "TUR": return "Turkey"
	case "USA": return "U.S.A."
	case "WAL": return "Wales"
	}
	return code
}

load_qstart_entries :: proc(game_root: string, playable_nations: []Playable_Nation_Entry) -> [dynamic]Qstart_Entry {
	out := make([dynamic]Qstart_Entry, 0, 28)
	when ODIN_ARCH == .wasm32 {
		_ = game_root
		_ = playable_nations
		return out
	} else {
		qs_dir := game_subpath(game_root, "qstart", context.temp_allocator)
		matches := vfs.list_files_with_ext(qs_dir, ".qst", context.temp_allocator)
		for m in matches {
			base := vfs.path_base(m)
			code := strings.trim_suffix(base, ".qst")
			nname := qstart_code_to_nation(code)
			nidx := -1
			for pn, ni in playable_nations {
				if strings.equal_fold(pn.name, nname) || strings.has_prefix(pn.name, nname) {
					nidx = ni
					nname = pn.name
					break
				}
			}
			if nidx >= 0 {
				append(&out, Qstart_Entry{
					code        = strings.clone(code),
					nation_name = nname,
					nation_idx  = nidx,
				})
			}
		}
		return out
	}
}
