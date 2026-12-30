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

// Database lookups delegated to O(1)-indexed src/legacy/db/lookups.odin
Player_Full_Attrs :: db.Player_Full_Attrs
Club_Detail_Info  :: db.Club_Detail_Info
Nation_List_Entry :: db.Nation_List_Entry

lookup_player_full_attrs :: proc(database: ^db.Database, staff_id: i32, ca: i16) -> Player_Full_Attrs {
	return db.lookup_player_full_attrs(database, staff_id, ca)
}

lookup_club_detail :: proc(database: ^db.Database, club_id: i32) -> Club_Detail_Info {
	return db.lookup_club_detail(database, club_id)
}

load_all_nations :: proc(database: ^db.Database) -> [dynamic]Nation_List_Entry {
	return db.load_all_nations(database)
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
