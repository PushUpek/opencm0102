package main

import "core:os"
import "core:strings"
import rl "vendor:raylib"
import season "../sim/season"

// Native CM 01/02 media loader for raylib (src/app/ only — zero GUI/audio in src/sim/):
//   - Decodes original game/Pictures/*.RGN backgrounds (48-byte header + 800x600 RGB565 pixels)
//   - Loads original game/Sounds/*.wav match effects (Kickoff, Goal, Whistle, Card, Foul, Crowd)
//   - Provides switchable UI skin themes (Classic Navy, Pitch Green, Midnight Dark)

Skin_Theme :: struct {
	name:      string,
	bg:        rl.Color,
	bar:       rl.Color,
	panel:     rl.Color,
	overlay_a: u8,
}

Media_State :: struct {
	audio_ready: bool,
	sfx_enabled: bool,
	snd_kickoff: rl.Sound,
	snd_goal:    rl.Sound,
	snd_whistle: rl.Sound,
	snd_card:    rl.Sound,
	snd_foul:    rl.Sound,
	snd_crowd:   rl.Sound,
	has_kickoff: bool,
	has_goal:    bool,
	has_whistle: bool,
	has_card:    bool,
	has_foul:    bool,
	has_crowd:   bool,

	bg_textures: [dynamic]rl.Texture2D,
	bg_names:    [dynamic]string,
	skin_idx:    int,
	theme_idx:   int,
}

SKIN_THEMES := [3]Skin_Theme{
	{name = "CM Classic Navy", bg = {18, 24, 34, 255}, bar = {26, 35, 49, 240}, panel = {20, 28, 40, 210}, overlay_a = 185},
	{name = "CM Pitch Green",  bg = {14, 28, 22, 255}, bar = {20, 42, 32, 240}, panel = {16, 34, 26, 210}, overlay_a = 180},
	{name = "Midnight Slate",  bg = {14, 16, 22, 255}, bar = {22, 24, 34, 240}, panel = {18, 20, 28, 220}, overlay_a = 200},
}

current_theme :: proc(ms: ^Media_State) -> Skin_Theme {
	return SKIN_THEMES[ms.theme_idx % len(SKIN_THEMES)]
}

@(private)
rgn_u32le :: proc "contextless" (b: []u8) -> u32 {
	return u32(b[0]) | u32(b[1])<<8 | u32(b[2])<<16 | u32(b[3])<<24
}

// Decode a CM 01/02 .RGN file (48-byte header: u32 width, u32 height, u32 byte_len, ... + RGB565 pixels).
load_rgn_texture :: proc(path: string) -> (tex: rl.Texture2D, ok: bool) {
	raw, err := os.read_entire_file(path, context.allocator)
	if err != nil {return {}, false}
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
		rgba[i*4+0] = (r5 << 3) | (r5 >> 2)
		rgba[i*4+1] = (g6 << 2) | (g6 >> 4)
		rgba[i*4+2] = (b5 << 3) | (b5 >> 2)
		rgba[i*4+3] = 255
	}

	img := rl.Image{
		data    = raw_data(rgba),
		width   = i32(w),
		height  = i32(h),
		mipmaps = 1,
		format  = .UNCOMPRESSED_R8G8B8A8,
	}
	tex = rl.LoadTextureFromImage(img)
	return tex, tex.id != 0
}

@(private)
try_load_wav :: proc(path: string) -> (snd: rl.Sound, ok: bool) {
	if !os.exists(path) {return {}, false}
	cs := strings.clone_to_cstring(path, context.temp_allocator)
	snd = rl.LoadSound(cs)
	return snd, snd.frameCount > 0
}

init_media :: proc() -> (ms: Media_State) {
	ms.sfx_enabled = true
	rl.InitAudioDevice()
	ms.audio_ready = rl.IsAudioDeviceReady()
	if ms.audio_ready {
		ms.snd_kickoff, ms.has_kickoff = try_load_wav("game/Sounds/Kickoff.wav")
		ms.snd_goal,    ms.has_goal    = try_load_wav("game/Sounds/Goalmono.wav")
		if !ms.has_goal {ms.snd_goal, ms.has_goal = try_load_wav("game/Sounds/goal10.wav")}
		ms.snd_whistle, ms.has_whistle = try_load_wav("game/Sounds/Whist3.wav")
		ms.snd_card,    ms.has_card    = try_load_wav("game/Sounds/card.wav")
		ms.snd_foul,    ms.has_foul    = try_load_wav("game/Sounds/badfoul.wav")
		ms.snd_crowd,   ms.has_crowd   = try_load_wav("game/Sounds/chant50.wav")
	}

	// Load classic CM 01/02 stadium backgrounds from game/Pictures/*.RGN
	candidates := [5][2]string{
		{"game/Pictures/default01.RGN", "Stadium 1"},
		{"game/Pictures/default02.RGN", "Stadium 2"},
		{"game/Pictures/board1.rgn",    "Boardroom"},
		{"game/Pictures/Boro1.RGN",     "Riverside"},
		{"game/Pictures/Emp_397043.RGN","Matchday"},
	}
	for c in candidates {
		if tex, ok := load_rgn_texture(c[0]); ok {
			append(&ms.bg_textures, tex)
			append(&ms.bg_names, c[1])
		}
	}
	return ms
}

destroy_media :: proc(ms: ^Media_State) {
	for tex in ms.bg_textures {rl.UnloadTexture(tex)}
	delete(ms.bg_textures)
	delete(ms.bg_names)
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
	total_bgs := len(ms.bg_textures) + 1 // +1 for solid theme with no .RGN photo
	ms.skin_idx = (ms.skin_idx + 1) % max(1, total_bgs)
	if ms.skin_idx == 0 {
		ms.theme_idx = (ms.theme_idx + 1) % len(SKIN_THEMES)
	}
}

draw_skin_background :: proc(ms: ^Media_State) {
	th := current_theme(ms)
	rl.ClearBackground(th.bg)
	if ms.skin_idx < len(ms.bg_textures) {
		tex := ms.bg_textures[ms.skin_idx]
		src := rl.Rectangle{0, 0, f32(tex.width), f32(tex.height)}
		dst := rl.Rectangle{0, 0, f32(rl.GetScreenWidth()), f32(rl.GetScreenHeight())}
		rl.DrawTexturePro(tex, src, dst, {0, 0}, 0, rl.WHITE)
		rl.DrawRectangle(0, 0, rl.GetScreenWidth(), rl.GetScreenHeight(), rl.Color{th.bg.r, th.bg.g, th.bg.b, th.overlay_a})
	}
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
	case .Yellow_Card:
		if ms.has_card {rl.PlaySound(ms.snd_card)}
	case .Foul:
		if ms.has_foul {rl.PlaySound(ms.snd_foul)}
	case .Corner:
		if ms.has_crowd {rl.PlaySound(ms.snd_crowd)}
	case .Shot_Saved, .Shot_Wide, .Injury, .Substitution:
	}
}
