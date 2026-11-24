package main

import "core:fmt"
import "core:os"
import "core:strings"
import rl "vendor:raylib"
import date "../legacy/date"
import db "../legacy/db"
import save "../sim/save"
import season "../sim/season"

// Stage 7 Raylib presentation layer over the headless CM 01/02 simulation.
// Architecture rule (PLAN.md): src/app/ reads model state and dispatches user
// commands; frame rate / rendering never drives simulation RNG or outcomes.

View_Mode :: enum {
	Table,
	Squad,
	Fixtures,
}

App_State :: struct {
	database:      db.Database,
	random_table:  []i32,
	world:         season.Season_World,
	world_loaded:  bool, // true if world came from save.load_from_file
	view:          View_Mode,
	selected_team: int,
	status_msg:    string,
	save_path:     string,
	season_num:    int,
	name_map:      map[i32]string,
}

load_random_table :: proc(path: string) -> ([]i32, bool) {
	bytes, err := os.read_entire_file(path, context.allocator)
	if err != nil || len(bytes) < 4 {return nil, false}
	defer delete(bytes)
	table := make([]i32, len(bytes)/4)
	for i in 0..<len(table) {
		b := bytes[i*4 : i*4+4]
		table[i] = i32(u32(b[0]) | u32(b[1])<<8 | u32(b[2])<<16 | u32(b[3])<<24)
	}
	return table, true
}

build_name_map :: proc(database: ^db.Database, w: ^season.Season_World) -> map[i32]string {
	m := make(map[i32]string, len(w.profiles))
	needed := make(map[i32]bool, len(w.profiles), context.temp_allocator)
	for pr in w.profiles {needed[pr.staff_id] = true}
	for i in 0..<db.staff_count(database) {
		st, ok := db.staff_at(database, i)
		if !ok || !needed[st.id] {continue}
		fn, _ := db.first_name(database, st.first_name_id)
		sn, _ := db.second_name(database, st.second_name_id)
		m[st.id] = fmt.aprintf("%s %s", fn, sn)
	}
	return m
}

cstr :: proc(s: string) -> cstring {
	return strings.clone_to_cstring(s, context.temp_allocator)
}

draw_button :: proc(rect: rl.Rectangle, label: string, active := false) -> bool {
	mouse := rl.GetMousePosition()
	hover := rl.CheckCollisionPointRec(mouse, rect)
	bg := active ? rl.Color{46, 114, 72, 255} : (hover ? rl.Color{58, 72, 92, 255} : rl.Color{38, 48, 64, 255})
	rl.DrawRectangleRec(rect, bg)
	rl.DrawRectangleLinesEx(rect, 1, rl.Color{110, 130, 155, 255})
	rl.DrawText(cstr(label), i32(rect.x)+10, i32(rect.y)+8, 16, rl.RAYWHITE)
	return hover && rl.IsMouseButtonPressed(.LEFT)
}

main :: proc() {
	data_dir := len(os.args) >= 2 ? os.args[1] : "game/Data"
	table_path := len(os.args) >= 3 ? os.args[2] : "build/random-table.bin"

	app := App_State{
		view       = .Table,
		save_path  = "build/opencm0102-save.cmsv",
		status_msg = "Ready — Press SPACE (1 day), M (next matchday), S (save), L (load)",
		season_num = 1,
	}

	ok: bool
	app.database, ok = db.load(data_dir)
	if !ok {
		fmt.eprintfln("failed to load CM 01/02 database from %s", data_dir)
		os.exit(1)
	}
	defer db.destroy(&app.database)

	app.random_table, ok = load_random_table(table_path)
	if !ok {
		fmt.eprintfln("failed to load random table from %s", table_path)
		os.exit(1)
	}
	defer delete(app.random_table)

	start, _ := date.from_ymd(2001, 8, 18)
	app.world, ok = season.init_league_world(&app.database, 7, start, 20010818)
	if !ok {
		fmt.eprintfln("failed to initialize Premier Division world")
		os.exit(1)
	}
	defer {
		if app.world_loaded {
			save.destroy_loaded_world(&app.world)
		} else {
			season.destroy_world(&app.world)
		}
	}

	app.name_map = build_name_map(&app.database, &app.world)
	defer {
		for _, v in app.name_map {delete(v)}
		delete(app.name_map)
	}

	rl.SetConfigFlags({.WINDOW_RESIZABLE})
	rl.InitWindow(1180, 760, "OpenCM 01/02 — Stage 7 (Premier Division)")
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)

	for !rl.WindowShouldClose() {
		free_all(context.temp_allocator)

		// Keyboard shortcuts
		advance_one := rl.IsKeyPressed(.SPACE)
		advance_matchday := rl.IsKeyPressed(.M)
		sim_season := rl.IsKeyPressed(.F)
		do_save := rl.IsKeyPressed(.S)
		do_load := rl.IsKeyPressed(.L)

		rl.BeginDrawing()
		rl.ClearBackground(rl.Color{18, 24, 34, 255})

		// Top bar
		rl.DrawRectangle(0, 0, rl.GetScreenWidth(), 56, rl.Color{26, 35, 49, 255})
		y, m, dom, _ := date.to_ymd(app.world.today)
		header := fmt.tprintf("OpenCM 01/02 | %s | Season %d | %04d-%02d-%02d | Matches: %d/380",
			app.world.competition_name, app.season_num, y, m, dom, app.world.matches_played)
		rl.DrawText(cstr(header), 16, 18, 20, rl.Color{220, 232, 245, 255})

		// Action buttons
		if draw_button({16, 66, 120, 32}, "Table", app.view == .Table) {app.view = .Table}
		if draw_button({144, 66, 120, 32}, "Squad", app.view == .Squad) {app.view = .Squad}
		if draw_button({272, 66, 120, 32}, "Fixtures", app.view == .Fixtures) {app.view = .Fixtures}

		if draw_button({430, 66, 130, 32}, "Continue (+1d)") || advance_one {
			if app.world.matches_played < 380 {
				sum, s_ok := season.step_day(&app.world, app.random_table)
				if s_ok {
					app.status_msg = fmt.tprintf("Day advanced: %d matches, %d goals, %d expired injuries",
						sum.matches_played, sum.goals_scored, sum.injuries_expired)
				}
			} else {
				next_start, _ := date.from_ymd(u16(2001 + app.season_num), 8, 17)
				if season.start_next_season(&app.world, next_start) {
					app.season_num += 1
					app.status_msg = fmt.tprintf("Started Season %d", app.season_num)
				}
			}
		}
		if draw_button({568, 66, 150, 32}, "Next Matchday") || advance_matchday {
			for _ in 0..<30 {
				if app.world.matches_played >= 380 {break}
				sum, s_ok := season.step_day(&app.world, app.random_table)
				if !s_ok || sum.matches_played > 0 {break}
			}
			app.status_msg = fmt.tprintf("Simulated to %d/380 matches", app.world.matches_played)
		}
		if draw_button({726, 66, 140, 32}, "Sim Season") || sim_season {
			for _ in 0..<365 {
				if app.world.matches_played >= 380 {break}
				if _, s_ok := season.step_day(&app.world, app.random_table); !s_ok {break}
			}
			app.status_msg = fmt.tprintf("Season %d complete: %d goals (%.2f/match)",
				app.season_num, app.world.total_goals, f64(app.world.total_goals)/f64(max(1, app.world.matches_played)))
		}
		if draw_button({884, 66, 110, 32}, "Save (S)") || do_save {
			err := save.save_to_file(app.save_path, &app.world)
			app.status_msg = err == .None ? fmt.tprintf("Saved %s (CMSV v1)", app.save_path) : fmt.tprintf("Save error: %v", err)
		}
		if draw_button({1002, 66, 110, 32}, "Load (L)") || do_load {
			loaded, err := save.load_from_file(app.save_path)
			if err == .None {
				if app.world_loaded {
					save.destroy_loaded_world(&app.world)
				} else {
					season.destroy_world(&app.world)
				}
				app.world = loaded
				app.world_loaded = true
				app.status_msg = fmt.tprintf("Loaded %s (%d/380 matches)", app.save_path, app.world.matches_played)
			} else {
				app.status_msg = fmt.tprintf("Load error: %v", err)
			}
		}

		// Main view area
		switch app.view {
		case .Table:
			rows := season.standings(&app.world, context.temp_allocator)
			rl.DrawText("Pos  Club                        P    W    D    L   GF   GA   GD   Pts", 24, 116, 18, rl.Color{160, 185, 210, 255})
			rl.DrawLine(20, 140, 1140, 140, rl.Color{70, 90, 115, 255})
			for row, i in rows {
				ry := i32(148 + i*27)
				row_rect := rl.Rectangle{20, f32(ry - 2), 1120, 25}
				if i < 4 {
					rl.DrawRectangleRec(row_rect, rl.Color{28, 60, 44, 180})
				} else if i >= 17 {
					rl.DrawRectangleRec(row_rect, rl.Color{72, 30, 34, 180})
				} else if i%2 == 1 {
					rl.DrawRectangleRec(row_rect, rl.Color{24, 32, 44, 180})
				}
				if rl.CheckCollisionPointRec(rl.GetMousePosition(), row_rect) && rl.IsMouseButtonPressed(.LEFT) {
					app.selected_team = row.team_idx
					app.view = .Squad
				}
				line := fmt.tprintf("%2d.  %-25s  %2d   %2d   %2d   %2d   %2d   %2d  %+3d   %3d",
					row.position, row.name, row.played, row.won, row.drawn, row.lost,
					row.goals_for, row.goals_against, season.goal_difference(row), row.points)
				rl.DrawText(cstr(line), 24, ry, 17, rl.RAYWHITE)
			}

		case .Squad:
			t := app.world.teams[app.selected_team]
			title := fmt.tprintf("Squad: %s (%d players) — Click Table to switch club", t.name, t.player_count)
			rl.DrawText(cstr(title), 24, 114, 20, rl.Color{140, 210, 165, 255})
			rl.DrawText("Player                       Pos   CA  Cond%  Apps  Goals  YC  Status", 24, 144, 17, rl.Color{160, 185, 210, 255})
			rl.DrawLine(20, 166, 1140, 166, rl.Color{70, 90, 115, 255})
			shown := min(20, t.player_count)
			for i in 0..<shown {
				g := t.player_start + i
				ps := app.world.players[g]
				pr := app.world.profiles[g]
				pname := app.name_map[pr.staff_id]
				if len(pname) == 0 {pname = fmt.tprintf("Staff#%d", pr.staff_id)}
				pos := pr.gk >= 15 ? "GK" : (pr.defender >= 15 ? "DEF" : (pr.midfielder >= 15 ? "MID" : "FWD"))
				stat := ps.injury_idx >= 0 ? "INJURED" : "Fit"
				line := fmt.tprintf("%-27s  %-3s  %3d   %3d%%   %3d    %3d  %2d  %s",
					pname, pos, pr.current_ability, int(ps.condition)/100, pr.appearances, pr.goals, pr.yellow_cards, stat)
				col := ps.injury_idx >= 0 ? rl.Color{235, 110, 110, 255} : rl.RAYWHITE
				rl.DrawText(cstr(line), 24, i32(174 + i*25), 16, col)
			}

		case .Fixtures:
			rl.DrawText("Recent / Upcoming Premier Division Fixtures", 24, 116, 20, rl.Color{160, 185, 210, 255})
			start_idx := max(0, app.world.matches_played - 10)
			shown := min(20, len(app.world.fixtures) - start_idx)
			for i in 0..<shown {
				f := app.world.fixtures[start_idx + i]
				fy, fm, fd, _ := date.to_ymd(f.match_date)
				hn := app.world.teams[f.home_idx].name
				an := app.world.teams[f.away_idx].name
				score := f.played ? fmt.tprintf("%d - %d", f.home_goals, f.away_goals) : "  vs "
				line := fmt.tprintf("R%02d %04d-%02d-%02d  %-24s %s  %s", f.round, fy, fm, fd, hn, score, an)
				rl.DrawText(cstr(line), 24, i32(148 + i*26), 17, f.played ? rl.RAYWHITE : rl.Color{160, 175, 195, 255})
			}
		}

		// Status bar
		h := rl.GetScreenHeight()
		rl.DrawRectangle(0, h-32, rl.GetScreenWidth(), 32, rl.Color{26, 35, 49, 255})
		rl.DrawText(cstr(app.status_msg), 16, h-24, 15, rl.Color{190, 215, 235, 255})
		rl.EndDrawing()
	}
}
