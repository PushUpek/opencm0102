package main

import "core:strings"
import rl "vendor:raylib"
import db "../legacy/db"
import vfs "../platform/vfs"
import season "../sim/season"

// Native CM 01/02 media, original asset loader & 1:1 CrossOver-verified UI chrome (src/app/ only).
// Zero GUI/audio imports in src/sim/ or src/legacy/.

Club_Kit_Colors :: struct {
	fg: rl.Color,
	bg: rl.Color,
}

UI_Style :: enum {
	Classic,
	Classic_HD,
	Modern,
}

ui_style_name :: proc(s: UI_Style) -> string {
	switch s {
	case .Classic:    return "Classic"
	case .Classic_HD: return "Classic HD"
	case .Modern:     return "Modern"
	}
	return "Classic"
}

ui_style_config_str :: proc(s: UI_Style) -> string {
	switch s {
	case .Classic:    return "classic"
	case .Classic_HD: return "classic_hd"
	case .Modern:     return "modern"
	}
	return "classic"
}

parse_ui_style :: proc(s: string) -> (UI_Style, bool) {
	switch s {
	case "classic":    return .Classic, true
	case "classic_hd": return .Classic_HD, true
	case "modern":     return .Modern, true
	}
	return .Classic, false
}

Modern_Palette :: struct {
	canvas:         rl.Color,
	sidebar:        rl.Color,
	surface:        rl.Color,
	surface_2:      rl.Color,
	hover:          rl.Color,
	border:         rl.Color,
	border_strong:  rl.Color,
	text_primary:   rl.Color,
	text_secondary: rl.Color,
	text_muted:     rl.Color,
	accent:         rl.Color,
	accent_hover:   rl.Color,
	accent_soft:    rl.Color,
	accent_text:    rl.Color,
	emerald:        rl.Color,
	sky:            rl.Color,
	crimson:        rl.Color,
}

MODERN_CARBON_GOLD :: Modern_Palette{
	canvas         = {10, 10, 12, 255},
	sidebar        = {17, 17, 20, 255},
	surface        = {22, 22, 26, 248},
	surface_2      = {30, 30, 36, 252},
	hover          = {38, 38, 46, 255},
	border         = {255, 255, 255, 24},
	border_strong  = {255, 255, 255, 48},
	text_primary   = {244, 244, 245, 255},
	text_secondary = {161, 161, 170, 255},
	text_muted     = {113, 113, 122, 255},
	accent         = {245, 158, 11, 255},
	accent_hover   = {217, 119, 6, 255},
	accent_soft    = {245, 158, 11, 40},
	accent_text    = {17, 12, 2, 255},
	emerald        = {52, 211, 153, 255},
	sky            = {56, 189, 248, 255},
	crimson        = {239, 68, 68, 255},
}

CLASSIC_HD_SKIN_THEME :: Skin_Theme{
	name        = "Classic HD Remastered",
	bg_tint     = {7, 11, 20, 255},
	overlay_a   = 168,
	panel_bg    = {9, 14, 26, 204},
	row_even    = {15, 23, 42, 162},
	row_odd     = {9, 14, 26, 178},
	row_hover   = {29, 78, 216, 132},
	line_col    = {148, 178, 235, 62},
	text_yellow = {255, 230, 0, 255},
	text_cyan   = {34, 230, 255, 255},
	text_white  = {248, 250, 252, 255},
	text_muted  = {148, 163, 184, 255},
	cm_blue_btn = {14, 42, 118, 245},
	cm_blue_hi  = {29, 78, 216, 255},
	cm_purple   = {40, 24, 108, 242},
	cm_purple_h = {60, 38, 152, 250},
	cm_grey     = {56, 68, 88, 245},
	cm_grey_hi  = {78, 94, 120, 252},
	cm_pts_bg   = {120, 20, 100, 242},
	cm_green    = {18, 146, 70, 248},
	cm_crimson  = {185, 28, 28, 186},
}

MODERN_SKIN_THEME :: Skin_Theme{
	name        = "Modern Carbon Gold",
	bg_tint     = {10, 10, 12, 255},
	overlay_a   = 226,
	panel_bg    = {22, 22, 26, 242},
	row_even    = {22, 22, 26, 232},
	row_odd     = {18, 18, 22, 236},
	row_hover   = {38, 38, 46, 248},
	line_col    = {255, 255, 255, 26},
	text_yellow = {245, 158, 11, 255},
	text_cyan   = {56, 189, 248, 255},
	text_white  = {244, 244, 245, 255},
	text_muted  = {161, 161, 170, 255},
	cm_blue_btn = {30, 30, 36, 252},
	cm_blue_hi  = {42, 42, 52, 255},
	cm_purple   = {22, 22, 26, 248},
	cm_purple_h = {38, 38, 46, 255},
	cm_grey     = {30, 30, 36, 252},
	cm_grey_hi  = {44, 44, 54, 255},
	cm_pts_bg   = {64, 44, 12, 235},
	cm_green    = {245, 158, 11, 255},
	cm_crimson  = {168, 32, 32, 110},
}

Skin_Theme :: struct {
	name:        string,
	bg_tint:     rl.Color,
	overlay_a:   u8,
	panel_bg:    rl.Color,
	row_even:    rl.Color,
	row_odd:     rl.Color,
	row_hover:   rl.Color,
	line_col:    rl.Color,
	text_yellow: rl.Color,
	text_cyan:   rl.Color,
	text_white:  rl.Color,
	text_muted:  rl.Color,
	// Authentic CM 01/02 palette verified from original 3.9.68 in CrossOver
	cm_blue_btn: rl.Color,
	cm_blue_hi:  rl.Color,
	cm_purple:   rl.Color,
	cm_purple_h: rl.Color,
	cm_grey:     rl.Color,
	cm_grey_hi:  rl.Color,
	cm_pts_bg:   rl.Color,
	cm_green:    rl.Color,
	cm_crimson:  rl.Color,
}

Bg_Kind :: enum {
	Setup_Pitch,
	Default_Pic,
	Default2,
	Board,
	Team,
	Training,
	Transfer,
	Trophy,
	Referee,
}

Media_State :: struct {
	audio_ready:   bool,
	sfx_enabled:   bool,
	snd_kickoff:   rl.Sound,
	snd_goal:      rl.Sound,
	snd_whistle:   rl.Sound,
	snd_card:      rl.Sound,
	snd_foul:      rl.Sound,
	snd_crowd:     rl.Sound,
	has_kickoff:   bool,
	has_goal:      bool,
	has_whistle:   bool,
	has_card:      bool,
	has_foul:      bool,
	has_crowd:     bool,

	font_narrow:      rl.Font,
	font_narrow_bold: rl.Font,
	font_bold:        rl.Font,
	has_font_n:       bool,
	has_font_nb:      bool,
	has_font_b:       bool,

	// Original CM 01/02 bitmap .fnt fonts (game/Data/*.fnt)
	cm_fnt_title_28:  CM_Bitmap_Font,
	cm_fnt_title_24:  CM_Bitmap_Font,
	cm_fnt_arial_18:  CM_Bitmap_Font,
	cm_fnt_arial_16:  CM_Bitmap_Font,
	cm_fnt_arial_14:  CM_Bitmap_Font,
	cm_fnt_narrow_11: CM_Bitmap_Font,
	cm_fnt_narrow_10: CM_Bitmap_Font,
	use_futuristic_fonts: bool,

	tex_game_mbr:     rl.Texture2D,
	tex_match_mbr:    rl.Texture2D,
	tex_si_logo:      rl.Texture2D,
	has_game_mbr:     bool,
	has_match_mbr:    bool,
	has_si_logo:      bool,

	bg_textures:      [Bg_Kind]rl.Texture2D,
	bg_loaded:        [Bg_Kind]bool,
	bg_override:      int,
	theme_idx:        int,
	ui_style:         UI_Style,

	club_colors:      map[i32]Club_Kit_Colors,
}

SKIN_THEMES := [3]Skin_Theme{
	{
		// Exact Championship Manager 01/02 (v3.9.68) palette sampled from CrossOver
		name        = "CM 01/02 Original",
		bg_tint     = {8, 10, 14, 255},
		overlay_a   = 112,
		panel_bg    = {12, 16, 22, 168},
		row_even    = {12, 16, 24, 140},
		row_odd     = {8, 10, 16, 158},
		row_hover   = {20, 44, 118, 195},
		line_col    = {96, 118, 156, 180},
		text_yellow = {255, 242, 0, 255},
		text_cyan   = {0, 238, 255, 255},
		text_white  = {245, 245, 248, 255},
		text_muted  = {186, 194, 206, 255},
		cm_blue_btn = {0, 0, 134, 245},
		cm_blue_hi  = {24, 56, 184, 255},
		cm_purple   = {38, 16, 118, 242},
		cm_purple_h = {58, 30, 156, 248},
		cm_grey     = {132, 132, 132, 245},
		cm_grey_hi  = {154, 154, 154, 250},
		cm_pts_bg   = {86, 10, 74, 232},
		cm_green    = {0, 128, 0, 245},
		cm_crimson  = {148, 8, 8, 230},
	},
	{
		name        = "CM Pitch Green",
		bg_tint     = {6, 20, 12, 255},
		overlay_a   = 136,
		panel_bg    = {8, 24, 14, 175},
		row_even    = {10, 32, 18, 142},
		row_odd     = {6, 20, 12, 160},
		row_hover   = {24, 84, 48, 200},
		line_col    = {92, 162, 118, 185},
		text_yellow = {255, 242, 0, 255},
		text_cyan   = {120, 244, 184, 255},
		text_white  = {244, 248, 244, 255},
		text_muted  = {176, 206, 186, 255},
		cm_blue_btn = {12, 74, 38, 245},
		cm_blue_hi  = {28, 116, 62, 255},
		cm_purple   = {18, 66, 40, 242},
		cm_purple_h = {32, 98, 60, 248},
		cm_grey     = {124, 134, 126, 245},
		cm_grey_hi  = {148, 158, 150, 250},
		cm_pts_bg   = {16, 86, 46, 232},
		cm_green    = {0, 132, 48, 245},
		cm_crimson  = {148, 14, 14, 230},
	},
	{
		name        = "CM Midnight",
		bg_tint     = {6, 8, 14, 255},
		overlay_a   = 155,
		panel_bg    = {12, 14, 22, 182},
		row_even    = {16, 20, 30, 152},
		row_odd     = {10, 12, 20, 168},
		row_hover   = {44, 62, 96, 205},
		line_col    = {110, 126, 154, 185},
		text_yellow = {255, 236, 48, 255},
		text_cyan   = {120, 206, 255, 255},
		text_white  = {244, 246, 250, 255},
		text_muted  = {172, 184, 202, 255},
		cm_blue_btn = {24, 34, 64, 245},
		cm_blue_hi  = {44, 62, 112, 255},
		cm_purple   = {34, 32, 74, 242},
		cm_purple_h = {54, 50, 108, 248},
		cm_grey     = {120, 124, 134, 245},
		cm_grey_hi  = {144, 148, 158, 250},
		cm_pts_bg   = {72, 20, 68, 232},
		cm_green    = {18, 122, 54, 245},
		cm_crimson  = {148, 12, 18, 230},
	},
}

is_modern_ui :: proc(ms: ^Media_State) -> bool {
	return ms.ui_style == .Modern
}

is_classic_hd_ui :: proc(ms: ^Media_State) -> bool {
	return ms.ui_style == .Classic_HD
}

current_theme :: proc(ms: ^Media_State) -> Skin_Theme {
	switch ms.ui_style {
	case .Modern:     return MODERN_SKIN_THEME
	case .Classic_HD: return CLASSIC_HD_SKIN_THEME
	case .Classic:
	}
	return SKIN_THEMES[ms.theme_idx % len(SKIN_THEMES)]
}

@(private)
rgn_u32le :: proc "contextless" (b: []u8) -> u32 {
	return u32(b[0]) | u32(b[1])<<8 | u32(b[2])<<16 | u32(b[3])<<24
}

@(private)
rgn_i32le :: proc "contextless" (b: []u8) -> i32 {
	return i32(rgn_u32le(b))
}

load_rgn_texture :: proc(path: string, black_colorkey := false) -> (tex: rl.Texture2D, ok: bool) {
	raw, read_ok := vfs.read_entire_file(path, context.allocator)
	if !read_ok {return {}, false}
	defer delete(raw)
	if len(raw) < 48 {return {}, false}
	w := int(rgn_u32le(raw[0:4]))
	h := int(rgn_u32le(raw[4:8]))
	n := int(rgn_u32le(raw[8:12]))
	if w <= 0 || h <= 0 || w > 2048 || h > 2048 || n != w*h*2 || len(raw) < 48 + n {
		return {}, false
	}

	rgba := make([]u8, w*h*4)
	defer delete(rgba)
	pix := raw[48 : 48+n]
	for i in 0..<w*h {
		lo := u16(pix[i*2])
		hi := u16(pix[i*2+1])
		px := lo | (hi << 8)
		r5 := u8((px >> 11) & 0x1F)
		g6 := u8((px >> 5) & 0x3F)
		b5 := u8(px & 0x1F)
		r8 := (r5 << 3) | (r5 >> 2)
		g8 := (g6 << 2) | (g6 >> 4)
		b8 := (b5 << 3) | (b5 >> 2)
		a8: u8 = 255
		if black_colorkey && r8 < 10 && g8 < 10 && b8 < 10 {a8 = 0}
		rgba[i*4+0] = r8
		rgba[i*4+1] = g8
		rgba[i*4+2] = b8
		rgba[i*4+3] = a8
	}

	img := rl.Image{
		data    = raw_data(rgba),
		width   = i32(w),
		height  = i32(h),
		mipmaps = 1,
		format  = .UNCOMPRESSED_R8G8B8A8,
	}
	tex = rl.LoadTextureFromImage(img)
	if tex.id != 0 {rl.SetTextureFilter(tex, .BILINEAR)}
	return tex, tex.id != 0
}

load_club_kit_colors :: proc(data_dir: string, database: ^db.Database) -> map[i32]Club_Kit_Colors {
	m := make(map[i32]Club_Kit_Colors, 4096)
	palette := make(map[i32]rl.Color, 64, context.temp_allocator)

	col_path := strings.concatenate({data_dir, "/colour.dat"}, context.temp_allocator)
	if cb, ok := vfs.read_entire_file(col_path, context.temp_allocator); ok {
		for off := 0; off + 58 <= len(cb); off += 58 {
			cid := rgn_i32le(cb[off : off+4])
			palette[cid] = rl.Color{cb[off+55], cb[off+56], cb[off+57], 255}
		}
	}
	if len(palette) == 0 || len(database.clubs_raw) == 0 {return m}

	rec_sz :: db.CLUB_RECORD_SIZE
	for off := 0; off + rec_sz <= len(database.clubs_raw); off += rec_sz {
		rec := database.clubs_raw[off : off+rec_sz]
		club_id := rgn_i32le(rec[0:4])
		fg_id := rgn_i32le(rec[131:135])
		bg_id := rgn_i32le(rec[135:139])
		fg, fg_ok := palette[fg_id]
		bg, bg_ok := palette[bg_id]
		if !fg_ok {fg = rl.Color{255, 255, 255, 255}}
		if !bg_ok {bg = rl.Color{224, 0, 0, 255}}
		if fg.r == bg.r && fg.g == bg.g && fg.b == bg.b {
			fg = (int(bg.r) + int(bg.g) + int(bg.b) > 380) ? rl.Color{0, 32, 128, 255} : rl.Color{255, 255, 255, 255}
		}
		m[club_id] = Club_Kit_Colors{fg = fg, bg = bg}
	}
	return m
}

club_kit_colors :: proc(ms: ^Media_State, club_id: i32) -> Club_Kit_Colors {
	if c, ok := ms.club_colors[club_id]; ok {return c}
	return Club_Kit_Colors{fg = rl.Color{255, 255, 255, 255}, bg = rl.Color{224, 0, 0, 255}}
}

@(private)
try_load_wav :: proc(path: string) -> (snd: rl.Sound, ok: bool) {
	if !vfs.exists(path) {return {}, false}
	cs := strings.clone_to_cstring(path, context.temp_allocator)
	snd = rl.LoadSound(cs)
	return snd, snd.frameCount > 0
}

EMBEDDED_UI_REGULAR_TTF :: #load("assets/ui-regular.ttf")
EMBEDDED_UI_BOLD_TTF    :: #load("assets/ui-bold.ttf")

@(private)
ui_font_codepoints :: proc(allocator := context.temp_allocator) -> [dynamic]rune {
	cps := make([dynamic]rune, 0, 340, allocator)
	for r in rune(32)..=rune(126) {append(&cps, r)}
	for r in rune(0x00A0)..=rune(0x017F) {append(&cps, r)}
	append(&cps, rune(0x2013), rune(0x2014), rune(0x2022), rune(0x2190), rune(0x2192))
	return cps
}

@(private)
try_load_ttf_memory :: proc(data: []u8, base_size: i32) -> (font: rl.Font, ok: bool) {
	if len(data) == 0 {return rl.GetFontDefault(), false}
	cps := ui_font_codepoints(context.temp_allocator)
	f := rl.LoadFontFromMemory(".ttf", raw_data(data), i32(len(data)), base_size, raw_data(cps), i32(len(cps)))
	if f.texture.id != 0 && f.glyphCount > 0 {
		rl.SetTextureFilter(f.texture, .BILINEAR)
		return f, true
	}
	return rl.GetFontDefault(), false
}

@(private)
try_load_ttf :: proc(candidates: []string, base_size: i32, embedded_fallback: []u8) -> (font: rl.Font, ok: bool) {
	cps := ui_font_codepoints(context.temp_allocator)

	for path in candidates {
		if !vfs.exists(path) {continue}
		cs := strings.clone_to_cstring(path, context.temp_allocator)
		f := rl.LoadFontEx(cs, base_size, raw_data(cps), i32(len(cps)))
		if f.texture.id != 0 && f.glyphCount > 0 {
			rl.SetTextureFilter(f.texture, .BILINEAR)
			return f, true
		}
	}
	return try_load_ttf_memory(embedded_fallback, base_size)
}

init_media_fallback :: proc() -> (ms: Media_State) {
	ms.sfx_enabled = true
	ms.bg_override = -1
	ms.use_futuristic_fonts = false

	ms.font_narrow, ms.has_font_n = try_load_ttf([]string{
		"/System/Library/Fonts/Supplemental/Arial.ttf",
		"/System/Library/Fonts/Supplemental/Tahoma.ttf",
		"/System/Library/Fonts/Supplemental/Arial Narrow.ttf",
	}, 36, EMBEDDED_UI_REGULAR_TTF)
	ms.font_narrow_bold, ms.has_font_nb = try_load_ttf([]string{
		"/System/Library/Fonts/Supplemental/Arial Bold.ttf",
		"/System/Library/Fonts/Supplemental/Tahoma Bold.ttf",
		"/System/Library/Fonts/Supplemental/Arial Narrow Bold.ttf",
	}, 40, EMBEDDED_UI_BOLD_TTF)
	ms.font_bold, ms.has_font_b = try_load_ttf([]string{
		"/System/Library/Fonts/Supplemental/Verdana Bold.ttf",
		"/System/Library/Fonts/Supplemental/Arial Bold.ttf",
	}, 48, EMBEDDED_UI_BOLD_TTF)
	return ms
}

init_media :: proc(game_root: string, data_dir: string, database: ^db.Database) -> (ms: Media_State) {
	ms = init_media_fallback()
	ms.use_futuristic_fonts = true

	// Load original CM 01/02 bitmap .fnt fonts (4-bit antialiased alpha)
	p_t28, _ := find_child_path(data_dir, "trade_cond_28_bold.fnt", context.temp_allocator)
	p_t24, _ := find_child_path(data_dir, "trade_cond_24_bold.fnt", context.temp_allocator)
	p_a18, _ := find_child_path(data_dir, "arial_18.fnt", context.temp_allocator)
	p_a16, _ := find_child_path(data_dir, "arial_16.fnt", context.temp_allocator)
	p_a14, _ := find_child_path(data_dir, "arial_14.fnt", context.temp_allocator)
	p_n11, _ := find_child_path(data_dir, "arial_narrow_11.fnt", context.temp_allocator)
	p_n10, _ := find_child_path(data_dir, "arial_narrow_10.fnt", context.temp_allocator)
	ms.cm_fnt_title_28,  _ = load_cm_fnt(p_t28)
	ms.cm_fnt_title_24,  _ = load_cm_fnt(p_t24)
	ms.cm_fnt_arial_18,  _ = load_cm_fnt(p_a18)
	ms.cm_fnt_arial_16,  _ = load_cm_fnt(p_a16)
	ms.cm_fnt_arial_14,  _ = load_cm_fnt(p_a14)
	ms.cm_fnt_narrow_11, _ = load_cm_fnt(p_n11)
	ms.cm_fnt_narrow_10, _ = load_cm_fnt(p_n10)

	p_gmbr, _ := find_child_path(data_dir, "game.mbr", context.temp_allocator)
	p_mmbr, _ := find_child_path(data_dir, "match.mbr", context.temp_allocator)
	p_logo, _ := find_child_path(data_dir, "logo.rgn", context.temp_allocator)
	ms.tex_game_mbr,  ms.has_game_mbr  = load_rgn_texture(p_gmbr)
	ms.tex_match_mbr, ms.has_match_mbr = load_rgn_texture(p_mmbr)
	ms.tex_si_logo,   ms.has_si_logo   = load_rgn_texture(p_logo, true)
	ms.club_colors = load_club_kit_colors(data_dir, database)

	if !rl.IsAudioDeviceReady() {rl.InitAudioDevice()}
	ms.audio_ready = rl.IsAudioDeviceReady()
	if ms.audio_ready {
		ms.snd_kickoff, ms.has_kickoff = try_load_wav(game_asset_path(game_root, "Sounds", "Kickoff.wav"))
		ms.snd_goal,    ms.has_goal    = try_load_wav(game_asset_path(game_root, "Sounds", "Goalmono.wav"))
		if !ms.has_goal {ms.snd_goal, ms.has_goal = try_load_wav(game_asset_path(game_root, "Sounds", "goal10.wav"))}
		ms.snd_whistle, ms.has_whistle = try_load_wav(game_asset_path(game_root, "Sounds", "Whist3.wav"))
		ms.snd_card,    ms.has_card    = try_load_wav(game_asset_path(game_root, "Sounds", "card.wav"))
		ms.snd_foul,    ms.has_foul    = try_load_wav(game_asset_path(game_root, "Sounds", "badfoul.wav"))
		ms.snd_crowd,   ms.has_crowd   = try_load_wav(game_asset_path(game_root, "Sounds", "chant50.wav"))
	}

	p_def, _ := find_child_path(data_dir, "default_pic.rgn", context.temp_allocator)
	rgn_paths := [Bg_Kind]string{
		.Setup_Pitch = game_asset_path(game_root, "Pictures", "Boro3.RGN"),
		.Default_Pic = p_def,
		.Default2    = game_asset_path(game_root, "Pictures", "Emp_397043.RGN"),
		.Board       = game_asset_path(game_root, "Pictures", "board1.rgn"),
		.Team        = game_asset_path(game_root, "Pictures", "team.RGN"),
		.Training    = game_asset_path(game_root, "Pictures", "training.rgn"),
		.Transfer    = game_asset_path(game_root, "Pictures", "transfer.rgn"),
		.Trophy      = game_asset_path(game_root, "Pictures", "trophy.rgn"),
		.Referee     = game_asset_path(game_root, "Pictures", "referee.rgn"),
	}
	for kind in Bg_Kind {
		if tex, ok := load_rgn_texture(rgn_paths[kind]); ok {
			ms.bg_textures[kind] = tex
			ms.bg_loaded[kind] = true
		}
	}
	return ms
}

destroy_media :: proc(ms: ^Media_State) {
	if ms.has_font_n  {rl.UnloadFont(ms.font_narrow)}
	if ms.has_font_nb {rl.UnloadFont(ms.font_narrow_bold)}
	if ms.has_font_b  {rl.UnloadFont(ms.font_bold)}
	unload_cm_fnt(&ms.cm_fnt_title_28)
	unload_cm_fnt(&ms.cm_fnt_title_24)
	unload_cm_fnt(&ms.cm_fnt_arial_18)
	unload_cm_fnt(&ms.cm_fnt_arial_16)
	unload_cm_fnt(&ms.cm_fnt_arial_14)
	unload_cm_fnt(&ms.cm_fnt_narrow_11)
	unload_cm_fnt(&ms.cm_fnt_narrow_10)
	if ms.has_game_mbr  {rl.UnloadTexture(ms.tex_game_mbr)}
	if ms.has_match_mbr {rl.UnloadTexture(ms.tex_match_mbr)}
	if ms.has_si_logo   {rl.UnloadTexture(ms.tex_si_logo)}
	for kind in Bg_Kind {
		if ms.bg_loaded[kind] {rl.UnloadTexture(ms.bg_textures[kind])}
	}
	delete(ms.club_colors)
	if ms.audio_ready {
		if ms.has_kickoff {rl.UnloadSound(ms.snd_kickoff)}
		if ms.has_goal    {rl.UnloadSound(ms.snd_goal)}
		if ms.has_whistle {rl.UnloadSound(ms.snd_whistle)}
		if ms.has_card    {rl.UnloadSound(ms.snd_card)}
		if ms.has_foul    {rl.UnloadSound(ms.snd_foul)}
		if ms.has_crowd   {rl.UnloadSound(ms.snd_crowd)}
		rl.CloseAudioDevice()
	}
	ms^ = {}
}

cycle_skin :: proc(ms: ^Media_State) {
	ms.theme_idx = (ms.theme_idx + 1) % len(SKIN_THEMES)
}

cycle_bg_override :: proc(ms: ^Media_State) {
	ms.bg_override += 1
	if ms.bg_override > int(Bg_Kind.Referee) + 1 {ms.bg_override = -1}
}

ui_web_dpr :: proc() -> f32 {
	when IS_WASM {
		return clamp(rl.GetWindowScaleDPI().x, f32(1.0), f32(3.0))
	} else {
		return 1.0
	}
}

ui_screen_size :: proc() -> (f32, f32) {
	dpr := ui_web_dpr()
	return f32(rl.GetScreenWidth()) / dpr, f32(rl.GetScreenHeight()) / dpr
}

draw_cm_background :: proc(ms: ^Media_State, preferred: Bg_Kind, x_start: f32 = 0, dim_alpha_override: int = -1) {
	th := current_theme(ms)
	rl.ClearBackground(th.bg_tint)
	chosen := preferred
	show_tex := true
	if ms.bg_override >= 0 {
		if ms.bg_override > int(Bg_Kind.Referee) {show_tex = false}
		else {chosen = Bg_Kind(ms.bg_override)}
	}
	if show_tex && !ms.bg_loaded[chosen] {chosen = .Default_Pic}
	if show_tex && ms.bg_loaded[chosen] {
		tex := ms.bg_textures[chosen]
		full_w, full_h := ui_screen_size()
		sw := full_w - x_start
		sh := full_h
		scale := max(sw / f32(tex.width), sh / f32(tex.height))
		dw := f32(tex.width) * scale
		dh := f32(tex.height) * scale
		dx := x_start + (sw - dw) * 0.5
		dy := (sh - dh) * 0.5
		src := rl.Rectangle{0, 0, f32(tex.width), f32(tex.height)}
		dst := rl.Rectangle{dx, dy, dw, dh}
		rl.DrawTexturePro(tex, src, dst, {0, 0}, 0, rl.WHITE)
		alpha: u8
		if is_modern_ui(ms) {
			alpha = 228 // Subtle ~11% stadium tint behind Carbon Gold canvas
		} else if is_classic_hd_ui(ms) {
			alpha = dim_alpha_override >= 0 ? u8(min(210, dim_alpha_override + 112)) : th.overlay_a
		} else {
			alpha = dim_alpha_override >= 0 ? u8(dim_alpha_override) : th.overlay_a
		}
		rl.DrawRectangle(i32(x_start), 0, i32(sw) + 2, i32(full_h) + 2, rl.Color{th.bg_tint.r, th.bg_tint.g, th.bg_tint.b, alpha})
	}
}

draw_cm_left_bar :: proc(ms: ^Media_State, bar_w, screen_h: f32, is_match := false) {
	if is_modern_ui(ms) {
		p := MODERN_CARBON_GOLD
		rl.DrawRectangle(0, 0, i32(bar_w), i32(screen_h), p.sidebar)
		rl.DrawLine(i32(bar_w) - 1, 0, i32(bar_w) - 1, i32(screen_h), p.border)
		return
	}
	if is_classic_hd_ui(ms) {
		top_c := is_match ? rl.Color{16, 48, 128, 255} : rl.Color{11, 36, 102, 255}
		bot_c := rl.Color{4, 9, 23, 255}
		rl.DrawRectangleGradientV(0, 0, i32(bar_w), i32(screen_h), top_c, bot_c)
		rl.DrawLine(i32(bar_w) - 1, 0, i32(bar_w) - 1, i32(screen_h), rl.Color{148, 178, 235, 86})
		return
	}
	tex := is_match && ms.has_match_mbr ? ms.tex_match_mbr : ms.tex_game_mbr
	has := is_match ? (ms.has_match_mbr || ms.has_game_mbr) : ms.has_game_mbr
	if has {
		src := rl.Rectangle{0, 0, f32(tex.width), f32(tex.height)}
		dst := rl.Rectangle{0, 0, bar_w, screen_h}
		rl.DrawTexturePro(tex, src, dst, {0, 0}, 0, rl.WHITE)
	} else {
		rl.DrawRectangleGradientV(0, 0, i32(bar_w), i32(screen_h), rl.Color{0, 0, 132, 255}, rl.Color{0, 0, 0, 255})
	}
	rl.DrawLine(i32(bar_w) - 1, 0, i32(bar_w) - 1, i32(screen_h), rl.Color{0, 0, 0, 255})
}

// --- Typography helpers (UTF-8 safe for all Latin-1 CM 01/02 club/player/league strings) ---

Font_Style :: enum {
	Narrow,
	Narrow_Bold,
	Bold,
}

@(private)
pick_font :: proc(ms: ^Media_State, fs: Font_Style) -> rl.Font {
	switch fs {
	case .Narrow:      return ms.font_narrow
	case .Narrow_Bold: return ms.font_narrow_bold
	case .Bold:        return ms.font_bold
	}
	return ms.font_narrow
}

@(private)
ensure_utf8 :: proc(s: string) -> string {
	n := len(s)
	valid_utf8 := true
	has_high := false
	for i := 0; i < n; {
		b := s[i]
		if b < 0x80 {
			i += 1
		} else {
			has_high = true
			if (b & 0xE0) == 0xC0 && i + 1 < n && (s[i+1] & 0xC0) == 0x80 {
				i += 2
			} else if (b & 0xF0) == 0xE0 && i + 2 < n && (s[i+1] & 0xC0) == 0x80 && (s[i+2] & 0xC0) == 0x80 {
				i += 3
			} else if (b & 0xF8) == 0xF0 && i + 3 < n && (s[i+1] & 0xC0) == 0x80 && (s[i+2] & 0xC0) == 0x80 && (s[i+3] & 0xC0) == 0x80 {
				i += 4
			} else {
				valid_utf8 = false
				break
			}
		}
	}
	if !has_high || valid_utf8 {return s}

	b: strings.Builder
	strings.builder_init_len_cap(&b, 0, n + 16, context.temp_allocator)
	for i := 0; i < n; {
		ch := s[i]
		if ch < 0x80 {
			strings.write_byte(&b, ch)
			i += 1
		} else if (ch & 0xE0) == 0xC0 && i + 1 < n && (s[i+1] & 0xC0) == 0x80 {
			strings.write_byte(&b, ch)
			strings.write_byte(&b, s[i+1])
			i += 2
		} else if (ch & 0xF0) == 0xE0 && i + 2 < n && (s[i+1] & 0xC0) == 0x80 && (s[i+2] & 0xC0) == 0x80 {
			strings.write_byte(&b, ch)
			strings.write_byte(&b, s[i+1])
			strings.write_byte(&b, s[i+2])
			i += 3
		} else {
			strings.write_byte(&b, 0xC0 | (ch >> 6))
			strings.write_byte(&b, 0x80 | (ch & 0x3F))
			i += 1
		}
	}
	return strings.to_string(b)
}

@(private)
pick_cm_fnt :: proc(ms: ^Media_State, size: f32, fs: Font_Style) -> ^CM_Bitmap_Font {
	if ms.ui_style != .Classic || !ms.use_futuristic_fonts {return nil}
	if fs == .Bold {
		if size >= 26 && ms.cm_fnt_title_28.loaded {return &ms.cm_fnt_title_28}
		if size >= 19 && ms.cm_fnt_title_24.loaded {return &ms.cm_fnt_title_24}
		if ms.cm_fnt_arial_18.loaded {return &ms.cm_fnt_arial_18}
	} else if fs == .Narrow_Bold {
		if size >= 18 && ms.cm_fnt_arial_18.loaded {return &ms.cm_fnt_arial_18}
		if size >= 15 && ms.cm_fnt_arial_16.loaded {return &ms.cm_fnt_arial_16}
		if ms.cm_fnt_arial_14.loaded {return &ms.cm_fnt_arial_14}
	} else {
		if size >= 14 && ms.cm_fnt_arial_14.loaded {return &ms.cm_fnt_arial_14}
		if size >= 12 && ms.cm_fnt_narrow_11.loaded {return &ms.cm_fnt_narrow_11}
		if ms.cm_fnt_narrow_10.loaded {return &ms.cm_fnt_narrow_10}
	}
	return nil
}

@(private)
has_non_latin1 :: proc(s: string) -> bool {
	for r in s {
		if r > 0x00FF {return true}
	}
	return false
}

ui_text :: proc(ms: ^Media_State, text: string, x, y, size: f32, col: rl.Color, fs: Font_Style = .Narrow, shadow := false) {
	if len(text) == 0 {return}
	if !has_non_latin1(text) {
		if fnt := pick_cm_fnt(ms, size, fs); fnt != nil {
			// Original CM 01/02 bitmap font height includes leading; scale slightly so cap-height matches UI boxes
			cm_fnt_draw(fnt, text, x, y, size * 1.24, col, shadow)
			return
		}
	}
	cs := strings.clone_to_cstring(ensure_utf8(text), context.temp_allocator)
	f := pick_font(ms, fs)
	spacing: f32 = 0.4
	px := f32(int(x + 0.5))
	py := f32(int(y + 0.5))
	if shadow {
		rl.DrawTextEx(f, cs, {px + 1.0, py + 1.0}, size, spacing, rl.Color{0, 0, 0, 225})
	}
	rl.DrawTextEx(f, cs, {px, py}, size, spacing, col)
}

ui_measure :: proc(ms: ^Media_State, text: string, size: f32, fs: Font_Style = .Narrow) -> f32 {
	if len(text) == 0 {return 0}
	if !has_non_latin1(text) {
		if fnt := pick_cm_fnt(ms, size, fs); fnt != nil {
			return cm_fnt_measure(fnt, text, size * 1.24)
		}
	}
	cs := strings.clone_to_cstring(ensure_utf8(text), context.temp_allocator)
	return rl.MeasureTextEx(pick_font(ms, fs), cs, size, 0.4).x
}

ui_text_right :: proc(ms: ^Media_State, text: string, right_x, y, size: f32, col: rl.Color, fs: Font_Style = .Narrow, shadow := false) {
	w := ui_measure(ms, text, size, fs)
	ui_text(ms, text, right_x - w, y, size, col, fs, shadow)
}

ui_text_center :: proc(ms: ^Media_State, text: string, cx, y, size: f32, col: rl.Color, fs: Font_Style = .Narrow, shadow := false) {
	w := ui_measure(ms, text, size, fs)
	ui_text(ms, text, cx - w * 0.5, y, size, col, fs, shadow)
}

// =========================================================================
// 1:1 CHAMPIONSHIP MANAGER 01/02 AUTHENTIC WIDGETS (CrossOver-verified!)
// =========================================================================

draw_bevel_rect :: proc(rect: rl.Rectangle, bg, light, dark: rl.Color) {
	rl.DrawRectangleRec(rect, bg)
	x1, y1 := i32(rect.x), i32(rect.y)
	x2, y2 := i32(rect.x + rect.width) - 1, i32(rect.y + rect.height) - 1
	rl.DrawLine(x1, y1, x2, y1, light)
	rl.DrawLine(x1, y1, x1, y2, light)
	rl.DrawLine(x1, y2, x2, y2, dark)
	rl.DrawLine(x2, y1, x2, y2, dark)
}

draw_modern_rect :: proc(rect: rl.Rectangle, bg, border: rl.Color, roundness: f32 = 0.22) {
	rl.DrawRectangleRounded(rect, roundness, 8, bg)
	if border.a > 0 {
		rl.DrawRectangleRoundedLinesEx(rect, roundness, 8, 1.0, border)
	}
}

// 1. Authentic CM 01/02 left game.mbr rectangular beveled blue button (supports 1 or 2 lines!)
draw_cm_sidebar_box :: proc(ms: ^Media_State, rect: rl.Rectangle, line1: string, line2 := "", text_col := rl.Color{245, 245, 248, 255}, active := false, enabled := true) -> bool {
	if is_modern_ui(ms) {
		p := MODERN_CARBON_GOLD
		hover := enabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
		bg := active ? p.surface_2 : (hover ? p.hover : p.surface)
		bd := active ? p.accent : (hover ? p.border_strong : p.border)
		draw_modern_rect(rect, bg, bd, 0.22)
		if active {
			rl.DrawRectangleRounded({rect.x + 1, rect.y + 4, 3, rect.height - 8}, 0.8, 4, p.accent)
		}
		tc := !enabled ? p.text_muted : (active ? p.accent : (hover ? p.text_primary : text_col))
		cx := rect.x + rect.width * 0.5
		if len(line2) == 0 {
			ui_text_center(ms, line1, cx, rect.y + (rect.height - 14) * 0.5, 14, tc, .Narrow_Bold, false)
		} else {
			ui_text_center(ms, line1, cx, rect.y + rect.height * 0.5 - 14, 13, tc, .Narrow_Bold, false)
			ui_text_center(ms, line2, cx, rect.y + rect.height * 0.5 + 1, 13, tc, .Narrow_Bold, false)
		}
		return hover && rl.IsMouseButtonPressed(.LEFT)
	}
	if is_classic_hd_ui(ms) {
		th := CLASSIC_HD_SKIN_THEME
		hover := enabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
		bg := hover ? th.cm_blue_hi : th.cm_blue_btn
		bd := (active || hover) ? th.text_yellow : rl.Color{96, 165, 250, 95}
		draw_modern_rect(rect, bg, bd, 0.20)
		rl.DrawRectangle(i32(rect.x + 4), i32(rect.y + 1), i32(max(f32(0), rect.width - 8)), 1, rl.Color{255, 255, 255, 48})
		if active {
			rl.DrawRectangleRoundedLinesEx(rect, 0.20, 8, 1.5, th.text_yellow)
		}
		tc := !enabled ? rl.Color{72, 96, 152, 220} : (hover ? th.text_yellow : text_col)
		cx := rect.x + rect.width * 0.5
		if len(line2) == 0 {
			ui_text_center(ms, line1, cx, rect.y + (rect.height - 14) * 0.5, 14, tc, .Narrow_Bold, enabled)
		} else {
			ui_text_center(ms, line1, cx, rect.y + rect.height * 0.5 - 15, 13, tc, .Narrow_Bold, enabled)
			ui_text_center(ms, line2, cx, rect.y + rect.height * 0.5 + 1, 13, tc, .Narrow_Bold, enabled)
		}
		return hover && rl.IsMouseButtonPressed(.LEFT)
	}
	th := current_theme(ms)
	hover := enabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
	bg := hover ? th.cm_blue_hi : th.cm_blue_btn
	light := active ? th.text_yellow : rl.Color{32, 68, 212, 230}
	dark  := rl.Color{0, 0, 28, 245}
	draw_bevel_rect(rect, bg, light, dark)
	if active {
		rl.DrawRectangleLinesEx(rect, 1, th.text_yellow)
	}
	tc := !enabled ? rl.Color{8, 12, 72, 235} : (hover ? th.text_yellow : text_col)
	cx := rect.x + rect.width * 0.5
	if len(line2) == 0 {
		ui_text_center(ms, line1, cx, rect.y + (rect.height - 14) * 0.5, 14, tc, .Narrow_Bold, enabled)
	} else {
		ui_text_center(ms, line1, cx, rect.y + rect.height * 0.5 - 15, 13, tc, .Narrow_Bold, enabled)
		ui_text_center(ms, line2, cx, rect.y + rect.height * 0.5 + 1, 13, tc, .Narrow_Bold, enabled)
	}
	return hover && rl.IsMouseButtonPressed(.LEFT)
}

// 2. Authentic CM 01/02 floating top banner (10px margin, centered bold title with drop shadow!)
draw_cm_floating_banner :: proc(ms: ^Media_State, rect: rl.Rectangle, bg, fg: rl.Color, title: string, right_tag := "") {
	if is_modern_ui(ms) {
		p := MODERN_CARBON_GOLD
		draw_modern_rect(rect, p.surface, p.border, 0.22)
		// Refined 4px club-colored left accent stripe instead of loud full-width solid red/blue fill
		accent_col := bg
		if int(accent_col.r) > 220 && int(accent_col.g) > 220 && int(accent_col.b) > 220 {
			// Light league banner (white bg, blue fg) -> use fg as accent!
			accent_col = fg
		}
		rl.DrawRectangleRounded({rect.x + 8, rect.y + 8, 4, rect.height - 16}, 0.8, 4, accent_col)
		title_sz: f32 = rect.height <= 48 ? 20 : 24
		ui_text(ms, title, rect.x + 22, rect.y + (rect.height - title_sz) * 0.5, title_sz, p.text_primary, .Bold, false)
		if len(right_tag) > 0 {
			ui_text_right(ms, right_tag, rect.x + rect.width - 14, rect.y + (rect.height - 13) * 0.5, 13, p.text_secondary, .Narrow_Bold, false)
		}
		return
	}
	if is_classic_hd_ui(ms) {
		draw_modern_rect(rect, bg, rl.Color{255, 255, 255, 76}, 0.20)
		rl.DrawRectangleRounded({rect.x + 1, rect.y + 1, rect.width - 2, rect.height * 0.45}, 0.22, 8, rl.Color{255, 255, 255, 24})
		rl.DrawLine(i32(rect.x + 8), i32(rect.y + 1), i32(rect.x + rect.width - 8), i32(rect.y + 1), rl.Color{255, 255, 255, 92})
		ui_text_center(ms, title, rect.x + rect.width * 0.5, rect.y + (rect.height - 28) * 0.5, 28, fg, .Bold, true)
		if len(right_tag) > 0 {
			ui_text_right(ms, right_tag, rect.x + rect.width - 14, rect.y + rect.height - 20, 13, fg, .Narrow_Bold, true)
		}
		return
	}
	light := rl.Color{u8(min(255, int(bg.r) + 60)), u8(min(255, int(bg.g) + 60)), u8(min(255, int(bg.b) + 60)), 255}
	dark  := rl.Color{u8(max(0, int(bg.r) - 70)), u8(max(0, int(bg.g) - 70)), u8(max(0, int(bg.b) - 70)), 255}
	draw_bevel_rect(rect, bg, light, dark)
	rl.DrawRectangleLinesEx(rect, 1, rl.Color{0, 0, 0, 120})
	// Classic CM 01/02 drop shadow on both light & blue-on-white league banners
	ui_text_center(ms, title, rect.x + rect.width * 0.5, rect.y + (rect.height - 30) * 0.5, 30, fg, .Bold, true)
	if len(right_tag) > 0 {
		ui_text_right(ms, right_tag, rect.x + rect.width - 12, rect.y + rect.height - 19, 13, fg, .Narrow_Bold, true)
	}
}

// 3. Authentic CM 01/02 translucent dark-grey sub-header bar with centered yellow title (e.g. "Setup Game", "Select League(s)")
draw_cm_sub_banner :: proc(ms: ^Media_State, rect: rl.Rectangle, title: string) {
	if is_modern_ui(ms) {
		p := MODERN_CARBON_GOLD
		draw_modern_rect(rect, p.surface_2, p.border, 0.22)
		ui_text_center(ms, title, rect.x + rect.width * 0.5, rect.y + (rect.height - 19) * 0.5, 19, p.accent, .Bold, false)
		return
	}
	if is_classic_hd_ui(ms) {
		th := CLASSIC_HD_SKIN_THEME
		draw_modern_rect(rect, rl.Color{15, 23, 42, 212}, th.line_col, 0.20)
		ui_text_center(ms, title, rect.x + rect.width * 0.5, rect.y + (rect.height - 22) * 0.5, 22, th.text_yellow, .Bold, true)
		return
	}
	th := current_theme(ms)
	rl.DrawRectangleRec(rect, rl.Color{46, 52, 58, 138})
	ui_text_center(ms, title, rect.x + rect.width * 0.5, rect.y + (rect.height - 24) * 0.5, 24, th.text_yellow, .Bold, true)
}

// 4. Authentic CM 01/02 purple-blue sub-navigation tab button (yellow outline + yellow text when active!)
draw_cm_purple_tab :: proc(ms: ^Media_State, rect: rl.Rectangle, label: string, active := false, enabled := true) -> bool {
	if is_modern_ui(ms) {
		p := MODERN_CARBON_GOLD
		hover := enabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
		bg := active ? p.surface_2 : (hover ? p.hover : p.surface)
		bd := active ? p.border_strong : p.border
		draw_modern_rect(rect, bg, bd, 0.25)
		if active {
			rl.DrawRectangleRounded({rect.x + 8, rect.y + rect.height - 3, rect.width - 16, 2.5}, 0.8, 4, p.accent)
		}
		tc := !enabled ? p.text_muted : (active ? p.accent : (hover ? p.text_primary : p.text_secondary))
		ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 13) * 0.5, 13, tc, .Narrow_Bold, false)
		return hover && rl.IsMouseButtonPressed(.LEFT)
	}
	if is_classic_hd_ui(ms) {
		th := CLASSIC_HD_SKIN_THEME
		hover := enabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
		bg := (active || hover) ? th.cm_purple_h : th.cm_purple
		bd := active ? th.text_yellow : rl.Color{139, 120, 232, 95}
		draw_modern_rect(rect, bg, bd, 0.24)
		rl.DrawRectangle(i32(rect.x + 5), i32(rect.y + 1), i32(max(f32(0), rect.width - 10)), 1, rl.Color{255, 255, 255, 42})
		if active {
			rl.DrawRectangleRoundedLinesEx(rect, 0.24, 8, 1.5, th.text_yellow)
		}
		tc := !enabled ? rl.Color{132, 126, 160, 210} : ((active || hover) ? th.text_yellow : th.text_white)
		ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 14) * 0.5, 14, tc, .Narrow_Bold, enabled)
		return hover && rl.IsMouseButtonPressed(.LEFT)
	}
	th := current_theme(ms)
	hover := enabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
	bg := hover ? th.cm_purple_h : th.cm_purple
	light := rl.Color{92, 68, 184, 230}
	dark  := rl.Color{14, 4, 48, 245}
	draw_bevel_rect(rect, bg, light, dark)
	if active {
		rl.DrawRectangleLinesEx(rect, 1.5, th.text_yellow)
	}
	tc := !enabled ? rl.Color{132, 126, 160, 220} : ((active || hover) ? th.text_yellow : th.text_white)
	ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 14) * 0.5, 14, tc, .Narrow_Bold, enabled)
	return hover && rl.IsMouseButtonPressed(.LEFT)
}

// 5. Authentic CM 01/02 translucent glass menu button with bright royal-blue border (Setup Game main menu!)
draw_cm_glass_btn :: proc(ms: ^Media_State, rect: rl.Rectangle, label: string) -> bool {
	if is_modern_ui(ms) {
		p := MODERN_CARBON_GOLD
		hover := rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
		draw_modern_rect(rect, hover ? p.hover : p.surface_2, hover ? p.accent : p.border_strong, 0.22)
		ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 16) * 0.5, 16, hover ? p.accent : p.text_primary, .Narrow_Bold, false)
		return hover && rl.IsMouseButtonPressed(.LEFT)
	}
	if is_classic_hd_ui(ms) {
		th := CLASSIC_HD_SKIN_THEME
		hover := rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
		bg := hover ? rl.Color{29, 78, 216, 175} : rl.Color{10, 18, 36, 188}
		bd := hover ? th.text_yellow : rl.Color{59, 130, 246, 195}
		draw_modern_rect(rect, bg, bd, 0.20)
		ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 18) * 0.5, 18, hover ? th.text_yellow : th.text_white, .Narrow_Bold, true)
		return hover && rl.IsMouseButtonPressed(.LEFT)
	}
	th := current_theme(ms)
	hover := rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
	bg := hover ? rl.Color{12, 32, 118, 185} : rl.Color{10, 14, 22, 142}
	rl.DrawRectangleRec(rect, bg)
	rl.DrawRectangleLinesEx(rect, 1.5, hover ? th.text_yellow : rl.Color{0, 0, 212, 235})
	ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 18) * 0.5, 18, hover ? th.text_yellow : th.text_white, .Narrow_Bold, true)
	return hover && rl.IsMouseButtonPressed(.LEFT)
}

// 6. Authentic CM 01/02 classic beveled grey button (bottom Back / Next / Cancel / Ok & column headers!)
draw_cm_grey_btn :: proc(ms: ^Media_State, rect: rl.Rectangle, label: string, enabled := true, font_sz: f32 = 16) -> bool {
	if is_modern_ui(ms) {
		p := MODERN_CARBON_GOLD
		hover := enabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
		bg := !enabled ? p.surface : (hover ? p.hover : p.surface_2)
		bd := !enabled ? p.border : (hover ? p.accent : p.border_strong)
		draw_modern_rect(rect, bg, bd, 0.25)
		tc := !enabled ? p.text_muted : (hover ? p.accent : p.text_primary)
		sz := min(font_sz, f32(14))
		ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - sz) * 0.5, sz, tc, .Narrow_Bold, false)
		return hover && rl.IsMouseButtonPressed(.LEFT)
	}
	if is_classic_hd_ui(ms) {
		th := CLASSIC_HD_SKIN_THEME
		hover := enabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
		bg := !enabled ? rl.Color{32, 40, 56, 200} : (hover ? th.cm_grey_hi : th.cm_grey)
		bd := hover ? th.text_yellow : rl.Color{203, 213, 225, 76}
		draw_modern_rect(rect, bg, bd, 0.24)
		tc := !enabled ? rl.Color{116, 128, 148, 220} : (hover ? th.text_yellow : th.text_white)
		ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - font_sz) * 0.5, font_sz, tc, .Narrow_Bold, true)
		return hover && rl.IsMouseButtonPressed(.LEFT)
	}
	th := current_theme(ms)
	hover := enabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
	bg := hover ? th.cm_grey_hi : th.cm_grey
	draw_bevel_rect(rect, bg, rl.Color{232, 232, 232, 250}, rl.Color{32, 32, 32, 250})
	tc := !enabled ? rl.Color{176, 176, 176, 230} : (hover ? th.text_yellow : th.text_white)
	ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - font_sz) * 0.5, font_sz, tc, .Narrow_Bold, true)
	return hover && rl.IsMouseButtonPressed(.LEFT)
}

// 1b. Authentic CM 01/02 left game.mbr yellow vector arrow button (replaces ASCII "<-" / "->")
draw_cm_arrow_box :: proc(ms: ^Media_State, rect: rl.Rectangle, right := false, enabled := true) -> bool {
	if is_modern_ui(ms) {
		p := MODERN_CARBON_GOLD
		hover := enabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
		draw_modern_rect(rect, hover ? p.hover : p.surface_2, hover ? p.border_strong : p.border, 0.25)
		col := !enabled ? p.text_muted : (hover ? p.accent : p.text_primary)
		cx := rect.x + rect.width * 0.5
		cy := rect.y + rect.height * 0.5
		if right {
			rl.DrawLineEx({cx - 5, cy}, {cx + 4, cy}, 1.8, col)
			rl.DrawLineEx({cx + 1, cy - 4}, {cx + 5, cy}, 1.8, col)
			rl.DrawLineEx({cx + 1, cy + 4}, {cx + 5, cy}, 1.8, col)
		} else {
			rl.DrawLineEx({cx - 4, cy}, {cx + 5, cy}, 1.8, col)
			rl.DrawLineEx({cx - 1, cy - 4}, {cx - 5, cy}, 1.8, col)
			rl.DrawLineEx({cx - 1, cy + 4}, {cx - 5, cy}, 1.8, col)
		}
		return hover && rl.IsMouseButtonPressed(.LEFT)
	}
	if is_classic_hd_ui(ms) {
		th := CLASSIC_HD_SKIN_THEME
		hover := enabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
		draw_modern_rect(rect, hover ? th.cm_blue_hi : th.cm_blue_btn, hover ? th.text_yellow : rl.Color{96, 165, 250, 95}, 0.22)
		col := !enabled ? rl.Color{96, 108, 132, 180} : th.text_yellow
		cx := rect.x + rect.width * 0.5
		cy := rect.y + rect.height * 0.5
		if right {
			rl.DrawTriangle({cx - 4, cy - 6}, {cx - 4, cy + 6}, {cx + 6, cy}, col)
		} else {
			rl.DrawTriangle({cx - 6, cy}, {cx + 4, cy + 6}, {cx + 4, cy - 6}, col)
		}
		return hover && rl.IsMouseButtonPressed(.LEFT)
	}
	th := current_theme(ms)
	hover := enabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
	bg := hover ? th.cm_blue_hi : th.cm_blue_btn
	draw_bevel_rect(rect, bg, rl.Color{32, 68, 212, 230}, rl.Color{0, 0, 28, 245})
	col := !enabled ? rl.Color{96, 96, 32, 180} : th.text_yellow
	cx := rect.x + rect.width * 0.5
	cy := rect.y + rect.height * 0.5
	// Draw classic chunky yellow shaft + arrowhead triangle
	if right {
		rl.DrawRectangle(i32(cx - 8), i32(cy - 3), 9, 6, col)
		rl.DrawTriangle({cx + 1, cy - 7}, {cx + 1, cy + 7}, {cx + 9, cy}, col)
	} else {
		rl.DrawRectangle(i32(cx - 1), i32(cy - 3), 9, 6, col)
		rl.DrawTriangle({cx - 9, cy}, {cx - 1, cy + 7}, {cx - 1, cy - 7}, col)
	}
	return hover && rl.IsMouseButtonPressed(.LEFT)
}

// 6b. Authentic CM 01/02 grey beveled dropdown button with crisp black ▼ triangle (View ▼, Sort By ▼, Filter ▼)
draw_cm_dropdown_btn :: proc(ms: ^Media_State, rect: rl.Rectangle, label: string) -> bool {
	if is_modern_ui(ms) {
		p := MODERN_CARBON_GOLD
		hover := rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
		draw_modern_rect(rect, hover ? p.hover : p.surface_2, hover ? p.accent : p.border_strong, 0.28)
		ui_text_center(ms, label, rect.x + (rect.width - 14) * 0.5, rect.y + (rect.height - 13) * 0.5, 13, hover ? p.accent : p.text_primary, .Narrow_Bold, false)
		tx := rect.x + rect.width - 11
		ty := rect.y + rect.height * 0.5 - 2
		rl.DrawTriangle({tx - 3.5, ty}, {tx, ty + 4.5}, {tx + 3.5, ty}, hover ? p.accent : p.text_secondary)
		return hover && rl.IsMouseButtonPressed(.LEFT)
	}
	if is_classic_hd_ui(ms) {
		th := CLASSIC_HD_SKIN_THEME
		hover := rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
		draw_modern_rect(rect, hover ? th.cm_grey_hi : th.cm_grey, hover ? th.text_yellow : rl.Color{203, 213, 225, 82}, 0.24)
		ui_text_center(ms, label, rect.x + (rect.width - 14) * 0.5, rect.y + (rect.height - 13) * 0.5, 13, hover ? th.text_yellow : th.text_white, .Narrow_Bold, true)
		tx := rect.x + rect.width - 11
		ty := rect.y + rect.height * 0.5 - 2
		rl.DrawTriangle({tx - 3.5, ty}, {tx, ty + 4.5}, {tx + 3.5, ty}, hover ? th.text_yellow : rl.Color{203, 213, 225, 255})
		return hover && rl.IsMouseButtonPressed(.LEFT)
	}
	th := current_theme(ms)
	hover := rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
	bg := hover ? th.cm_grey_hi : th.cm_grey
	draw_bevel_rect(rect, bg, rl.Color{232, 232, 232, 250}, rl.Color{32, 32, 32, 250})
	ui_text_center(ms, label, rect.x + (rect.width - 14) * 0.5, rect.y + (rect.height - 13) * 0.5, 13, hover ? th.text_yellow : th.text_white, .Narrow_Bold, true)
	// Small black downward triangle on right
	tx := rect.x + rect.width - 11
	ty := rect.y + rect.height * 0.5 - 2
	rl.DrawTriangle({tx - 4, ty}, {tx, ty + 5}, {tx + 4, ty}, rl.BLACK)
	return hover && rl.IsMouseButtonPressed(.LEFT)
}

// 6c. Authentic CM 01/02 vertical grey beveled scrollbar with crisp black ▲ / ▼ triangles and proportional thumb
draw_cm_scrollbar :: proc(ms: ^Media_State, x, y, h: f32, scroll: ^int, total, visible: int, disabled := false) {
	if is_modern_ui(ms) {
		p := MODERN_CARBON_GOLD
		w: f32 = 10
		sx := x + 6
		rl.DrawRectangleRounded({sx, y + 2, w, max(f32(20), h - 4)}, 0.8, 6, rl.Color{255, 255, 255, 14})
		max_s := max(1, total - visible)
		track_h := max(f32(20), h - 8)
		thumb_h := total <= visible ? track_h : max(f32(24), track_h * f32(visible) / f32(max(1, total)))
		thumb_y := total <= visible ? (y + 4) : (y + 4) + (track_h - thumb_h) * f32(clamp(scroll^, 0, max_s)) / f32(max_s)
		thumb_r := rl.Rectangle{sx + 1, thumb_y, w - 2, thumb_h}
		hov := !disabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), {x, y, 20, h})
		rl.DrawRectangleRounded(thumb_r, 0.8, 6, hov ? p.accent : rl.Color{113, 113, 122, 190})
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			my := rl.GetMousePosition().y
			if my < thumb_y {scroll^ = max(0, scroll^ - 4)}
			else if my > thumb_y + thumb_h {scroll^ = min(max(0, total - visible), scroll^ + 4)}
		}
		return
	}
	if is_classic_hd_ui(ms) {
		th := CLASSIC_HD_SKIN_THEME
		w: f32 = 12
		sx := x + 4
		rl.DrawRectangleRounded({sx, y + 2, w, max(f32(20), h - 4)}, 0.8, 6, rl.Color{15, 23, 42, 180})
		max_s := max(1, total - visible)
		track_h := max(f32(20), h - 8)
		thumb_h := total <= visible ? track_h : max(f32(24), track_h * f32(visible) / f32(max(1, total)))
		thumb_y := total <= visible ? (y + 4) : (y + 4) + (track_h - thumb_h) * f32(clamp(scroll^, 0, max_s)) / f32(max_s)
		hov := !disabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), {x, y, 20, h})
		rl.DrawRectangleRounded({sx + 1, thumb_y, w - 2, thumb_h}, 0.8, 6, hov ? th.text_yellow : rl.Color{96, 136, 212, 215})
		if hov && rl.IsMouseButtonPressed(.LEFT) {
			my := rl.GetMousePosition().y
			if my < thumb_y {scroll^ = max(0, scroll^ - 4)}
			else if my > thumb_y + thumb_h {scroll^ = min(max(0, total - visible), scroll^ + 4)}
		}
		return
	}
	w: f32 = 20
	up_r := rl.Rectangle{x, y, w, 20}
	dn_r := rl.Rectangle{x, y + h - 20, w, 20}
	track_y := y + 21
	track_h := max(f32(20), h - 42)
	// Track background
	rl.DrawRectangle(i32(x), i32(track_y), i32(w), i32(track_h), rl.Color{16, 20, 26, 215})
	// Proportional grey beveled thumb
	max_s := max(1, total - visible)
	thumb_h := total <= visible ? track_h : max(f32(24), track_h * f32(visible) / f32(max(1, total)))
	thumb_y := total <= visible ? track_y : track_y + (track_h - thumb_h) * f32(clamp(scroll^, 0, max_s)) / f32(max_s)
	draw_bevel_rect({x, thumb_y, w, thumb_h}, rl.Color{138, 138, 138, 245}, rl.Color{230, 230, 230, 255}, rl.Color{32, 32, 32, 255})

	// Up button with black ▲
	up_hov := !disabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), up_r)
	draw_bevel_rect(up_r, up_hov ? rl.Color{160, 160, 160, 250} : rl.Color{132, 132, 132, 248}, rl.Color{232, 232, 232, 255}, rl.Color{32, 32, 32, 255})
	rl.DrawTriangle({x + 10, y + 6}, {x + 5, y + 13}, {x + 15, y + 13}, rl.BLACK)
	if up_hov && rl.IsMouseButtonPressed(.LEFT) {scroll^ = max(0, scroll^ - 4)}

	// Down button with black ▼
	dn_hov := !disabled && rl.CheckCollisionPointRec(rl.GetMousePosition(), dn_r)
	draw_bevel_rect(dn_r, dn_hov ? rl.Color{160, 160, 160, 250} : rl.Color{132, 132, 132, 248}, rl.Color{232, 232, 232, 255}, rl.Color{32, 32, 32, 255})
	rl.DrawTriangle({x + 5, y + h - 13}, {x + 10, y + h - 6}, {x + 15, y + h - 13}, rl.BLACK)
	if dn_hov && rl.IsMouseButtonPressed(.LEFT) {scroll^ = min(max(0, total - visible), scroll^ + 4)}
}

// 7. Authentic CM 01/02 grey beveled table header cell (Pld, Won, Drn, Lst, For, Ag, Pts)
draw_cm_col_hdr :: proc(ms: ^Media_State, rect: rl.Rectangle, label: string) {
	if is_modern_ui(ms) {
		p := MODERN_CARBON_GOLD
		rl.DrawRectangleRec(rect, p.sidebar)
		rl.DrawLine(i32(rect.x), i32(rect.y + rect.height - 1), i32(rect.x + rect.width), i32(rect.y + rect.height - 1), p.border_strong)
		ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 12) * 0.5, 12, p.text_muted, .Narrow_Bold, false)
		return
	}
	if is_classic_hd_ui(ms) {
		th := CLASSIC_HD_SKIN_THEME
		rl.DrawRectangleGradientV(i32(rect.x), i32(rect.y), i32(rect.width), i32(rect.height), rl.Color{59, 71, 92, 245}, rl.Color{39, 49, 66, 248})
		rl.DrawLine(i32(rect.x), i32(rect.y + rect.height - 1), i32(rect.x + rect.width), i32(rect.y + rect.height - 1), rl.Color{148, 178, 235, 96})
		ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 13) * 0.5, 13, th.text_white, .Narrow_Bold, true)
		return
	}
	th := current_theme(ms)
	draw_bevel_rect(rect, th.cm_grey, rl.Color{225, 225, 225, 245}, rl.Color{36, 36, 36, 245})
	ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 13) * 0.5, 13, th.text_white, .Narrow_Bold, true)
}

// 8. Authentic CM 01/02 royal-blue badge (1st, 2nd, 3rd... or jersey numbers 1..16 or date pills!)
draw_cm_blue_badge :: proc(ms: ^Media_State, rect: rl.Rectangle, label: string, text_col := rl.Color{245, 245, 248, 255}) {
	if is_modern_ui(ms) {
		p := MODERN_CARBON_GOLD
		draw_modern_rect(rect, p.surface_2, p.border_strong, 0.30)
		ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 12) * 0.5, 12, text_col, .Narrow_Bold, false)
		return
	}
	if is_classic_hd_ui(ms) {
		draw_modern_rect(rect, rl.Color{20, 56, 168, 244}, rl.Color{96, 165, 250, 128}, 0.28)
		ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 12) * 0.5, 12, text_col, .Narrow_Bold, true)
		return
	}
	draw_bevel_rect(rect, rl.Color{0, 0, 176, 238}, rl.Color{64, 96, 235, 235}, rl.Color{0, 0, 48, 245})
	ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 13) * 0.5, 13, text_col, .Narrow_Bold, true)
}

// 9. Authentic CM 01/02 purple-magenta points badge (#560A4A)
draw_cm_pts_badge :: proc(ms: ^Media_State, rect: rl.Rectangle, label: string) {
	if is_modern_ui(ms) {
		p := MODERN_CARBON_GOLD
		draw_modern_rect(rect, p.accent_soft, rl.Color{245, 158, 11, 110}, 0.30)
		ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 12) * 0.5, 12, p.accent, .Narrow_Bold, false)
		return
	}
	if is_classic_hd_ui(ms) {
		th := CLASSIC_HD_SKIN_THEME
		draw_modern_rect(rect, th.cm_pts_bg, rl.Color{217, 70, 239, 118}, 0.28)
		ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 13) * 0.5, 13, th.text_white, .Narrow_Bold, true)
		return
	}
	th := current_theme(ms)
	draw_bevel_rect(rect, th.cm_pts_bg, rl.Color{146, 54, 132, 235}, rl.Color{32, 0, 26, 245})
	ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 13) * 0.5, 13, th.text_white, .Narrow_Bold, true)
}

// 10. Authentic CM 01/02 compact green / blue action button (for inline Renew / Buy / Mentality / Auto Pick)
draw_cm_small_btn :: proc(ms: ^Media_State, rect: rl.Rectangle, label: string, active := false, accent := false) -> bool {
	if is_modern_ui(ms) {
		p := MODERN_CARBON_GOLD
		hover := rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
		if accent {
			bg := hover ? p.accent_hover : p.accent
			draw_modern_rect(rect, bg, rl.Color{0, 0, 0, 0}, 0.28)
			ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 13) * 0.5, 13, p.accent_text, .Narrow_Bold, false)
		} else {
			bg := active ? p.accent_soft : (hover ? p.hover : p.surface_2)
			bd := active ? p.accent : (hover ? p.border_strong : p.border)
			tc := (active || hover) ? p.accent : p.text_primary
			draw_modern_rect(rect, bg, bd, 0.28)
			ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 13) * 0.5, 13, tc, .Narrow_Bold, false)
		}
		return hover && rl.IsMouseButtonPressed(.LEFT)
	}
	if is_classic_hd_ui(ms) {
		th := CLASSIC_HD_SKIN_THEME
		hover := rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
		bg := th.cm_purple
		if accent {
			bg = hover ? rl.Color{24, 172, 84, 250} : th.cm_green
		} else if active {
			bg = th.cm_blue_hi
		} else if hover {
			bg = th.cm_purple_h
		}
		bd := (active || hover) ? th.text_yellow : rl.Color{148, 178, 235, 92}
		draw_modern_rect(rect, bg, bd, 0.26)
		col := (active || hover) ? th.text_yellow : th.text_white
		ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 13) * 0.5, 13, col, .Narrow_Bold, true)
		return hover && rl.IsMouseButtonPressed(.LEFT)
	}
	th := current_theme(ms)
	hover := rl.CheckCollisionPointRec(rl.GetMousePosition(), rect)
	bg := th.cm_purple
	if accent {
		bg = hover ? rl.Color{18, 160, 42, 245} : th.cm_green
	} else if active {
		bg = th.cm_blue_hi
	} else if hover {
		bg = th.cm_purple_h
	}
	draw_bevel_rect(rect, bg, rl.Color{150, 170, 220, 225}, rl.Color{8, 8, 24, 245})
	if active {rl.DrawRectangleLinesEx(rect, 1, th.text_yellow)}
	col := (active || hover) ? th.text_yellow : th.text_white
	ui_text_center(ms, label, rect.x + rect.width * 0.5, rect.y + (rect.height - 13) * 0.5, 13, col, .Narrow_Bold, true)
	return hover && rl.IsMouseButtonPressed(.LEFT)
}

play_match_event_sfx :: proc(ms: ^Media_State, kind: season.Match_Event_Kind) {
	if !ms.audio_ready || !ms.sfx_enabled {return}
	switch kind {
	case .Kick_Off:
		if ms.has_kickoff {rl.PlaySound(ms.snd_kickoff)}
	case .Goal:
		if ms.has_goal {rl.PlaySound(ms.snd_goal)}
	case .Half_Time, .Full_Time:
		if ms.has_whistle {rl.PlaySound(ms.snd_whistle)}
	case .Yellow_Card, .Red_Card:
		if ms.has_card {rl.PlaySound(ms.snd_card)}
	case .Foul:
		if ms.has_foul {rl.PlaySound(ms.snd_foul)}
	case .Corner:
		if ms.has_crowd {rl.PlaySound(ms.snd_crowd)}
	case .Shot_Saved, .Shot_Wide, .Injury, .Substitution, .Free_Kick, .Throw_In, .Offside, .Commentary:
	}
}
