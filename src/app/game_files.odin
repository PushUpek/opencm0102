package main

import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:slice"
import "core:strings"
import db "../legacy/db"

// Validation, path resolution, and native folder picker for original CM 01/02 game files.
// OpenCM0102 has NO dependency on cm0102.exe; it only requires the original Data/ database
// files (index.dat + all .dat files referenced by it) and optionally uses Pictures/, Sounds/,
// qstart/, fonts, tactics, and kit colors when present.

Check_Severity :: enum {
	Required,
	Optional,
}

Check_Status :: enum {
	Ok,
	Partial,
	Missing,
}

File_Check_Item :: struct {
	label:    string,
	detail:   string,
	severity: Check_Severity,
	status:   Check_Status,
}

Game_Files_Report :: struct {
	normalized_root:  string,
	data_dir:         string,
	valid:            bool,
	items:            [dynamic]File_Check_Item,
	missing_required: [dynamic]string,
	missing_optional: [dynamic]string,
	summary:          string,
}

destroy_game_files_report :: proc(rep: ^Game_Files_Report) {
	delete(rep.normalized_root)
	delete(rep.data_dir)
	delete(rep.summary)
	for it in rep.items {
		delete(it.label)
		delete(it.detail)
	}
	delete(rep.items)
	for s in rep.missing_required {delete(s)}
	delete(rep.missing_required)
	for s in rep.missing_optional {delete(s)}
	delete(rep.missing_optional)
	rep^ = {}
}

// Case-tolerant child path lookup (supports Data vs data, Pictures vs pictures, *.RGN vs *.rgn).
find_child_path :: proc(parent, name: string, allocator := context.temp_allocator) -> (path: string, found: bool) {
	p1, _ := filepath.join({parent, name}, allocator)
	if os.exists(p1) {return p1, true}
	low := strings.to_lower(name, context.temp_allocator)
	p2, _ := filepath.join({parent, low}, allocator)
	if os.exists(p2) {return p2, true}
	up := strings.to_upper(name, context.temp_allocator)
	p3, _ := filepath.join({parent, up}, allocator)
	if os.exists(p3) {return p3, true}
	return p1, false
}

// Resolve a subdirectory inside game_root (e.g. "Data", "Pictures", "Sounds", "qstart").
game_subpath :: proc(game_root, sub: string, allocator := context.temp_allocator) -> string {
	if len(game_root) == 0 {return strings.clone(sub, allocator)}
	p, _ := find_child_path(game_root, sub, allocator)
	return p
}

// Resolve a file inside a game_root subdirectory (e.g. ("Pictures", "Boro3.RGN")).
game_asset_path :: proc(game_root, sub, file: string, allocator := context.temp_allocator) -> string {
	dir := game_subpath(game_root, sub, context.temp_allocator)
	p, _ := find_child_path(dir, file, allocator)
	return p
}

// Normalize user-entered path: trim whitespace/quotes, expand ~/, strip trailing slash,
// and if the user pointed directly at the Data/ subfolder, step up to its parent directory.
normalize_game_root :: proc(raw_path: string, allocator := context.allocator) -> string {
	s := strings.trim_space(raw_path)
	s = strings.trim(s, "\"'")
	s = strings.trim_space(s)
	if len(s) == 0 {return strings.clone("", allocator)}

	// Expand leading ~ or ~/
	if s == "~" || strings.has_prefix(s, "~/") {
		if home, ok := os.lookup_env("HOME", context.temp_allocator); ok && len(home) > 0 {
			rest := len(s) > 1 ? s[2:] : ""
			if len(rest) > 0 {
				s, _ = filepath.join({home, rest}, context.temp_allocator)
			} else {
				s = home
			}
		}
	}

	// Trim trailing path separators (unless root "/")
	for len(s) > 1 && (s[len(s)-1] == '/' || s[len(s)-1] == '\\') {
		s = s[:len(s)-1]
	}

	// If user selected the Data/ directory directly (contains index.dat but no Data/index.dat),
	// normalize to its parent directory so Pictures/, Sounds/, qstart/ are found too.
	_, has_data_dir := find_child_path(s, "Data", context.temp_allocator)
	_, has_direct_idx := find_child_path(s, "index.dat", context.temp_allocator)
	if !has_data_dir && has_direct_idx {
		parent := filepath.dir(s)
		if len(parent) > 0 && parent != s {
			s = parent
		}
	}

	return strings.clone(s, allocator)
}

@(private)
gf_cstr_slice :: proc(b: []u8) -> string {
	end := 0
	for end < len(b) && b[end] != 0 {
		end += 1
	}
	return string(b[:end])
}

validate_game_root :: proc(raw_path: string, allocator := context.allocator) -> (rep: Game_Files_Report) {
	rep.normalized_root = normalize_game_root(raw_path, allocator)
	root := rep.normalized_root

	if len(root) == 0 {
		append(&rep.missing_required, strings.clone("No folder selected", allocator))
		rep.summary = strings.clone("Select the folder containing your original Championship Manager 01/02 files.", allocator)
		return rep
	}

	if !os.is_dir(root) {
		append(&rep.missing_required, fmt.aprintf("Folder does not exist: %s", root, allocator = allocator))
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Game Folder", allocator),
			detail   = strings.clone("Directory not found", allocator),
			severity = .Required,
			status   = .Missing,
		})
		rep.summary = strings.clone("Selected path does not exist or is not a folder.", allocator)
		return rep
	}

	// 1. Check Data/ directory
	data_dir, has_data := find_child_path(root, "Data", context.temp_allocator)
	if !has_data || !os.is_dir(data_dir) {
		append(&rep.missing_required, strings.clone("Data/ folder", allocator))
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Data/ directory", allocator),
			detail   = strings.clone("Missing required Data/ subfolder", allocator),
			severity = .Required,
			status   = .Missing,
		})
		rep.summary = strings.clone("Missing required Data/ folder in the selected directory.", allocator)
		return rep
	}
	rep.data_dir = strings.clone(data_dir, allocator)

	// 2. Check Data/index.dat and all .dat files referenced by it
	idx_path, has_idx := find_child_path(data_dir, "index.dat", context.temp_allocator)
	if !has_idx {
		append(&rep.missing_required, strings.clone("Data/index.dat", allocator))
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Database Index (Data/index.dat)", allocator),
			detail   = strings.clone("Missing required index.dat", allocator),
			severity = .Required,
			status   = .Missing,
		})
	} else {
		idx_bytes, idx_err := os.read_entire_file(idx_path, context.temp_allocator)
		if idx_err != nil || len(idx_bytes) != db.INDEX_TOTAL_SIZE {
			append(&rep.missing_required, strings.clone("Data/index.dat (invalid or corrupted)", allocator))
			append(&rep.items, File_Check_Item{
				label    = strings.clone("Database Index (Data/index.dat)", allocator),
				detail   = fmt.aprintf("Invalid size (%d B, expected %d B)", len(idx_bytes), db.INDEX_TOTAL_SIZE, allocator = allocator),
				severity = .Required,
				status   = .Missing,
			})
		} else {
			append(&rep.items, File_Check_Item{
				label    = strings.clone("Database Index (Data/index.dat)", allocator),
				detail   = strings.clone("Valid CM 01/02 index (22 tables)", allocator),
				severity = .Required,
				status   = .Ok,
			})

			// Collect unique .dat filenames referenced by index.dat
			seen := make(map[string]bool, 22, context.temp_allocator)
			unique_files := make([dynamic]string, 0, 22, context.temp_allocator)
			for i in 0..<db.INDEX_ENTRY_COUNT {
				r := idx_bytes[db.INDEX_HEADER_SIZE + i*db.INDEX_ENTRY_SIZE : db.INDEX_HEADER_SIZE + (i+1)*db.INDEX_ENTRY_SIZE]
				name := gf_cstr_slice(r[:51])
				if len(name) == 0 || seen[name] {continue}
				seen[name] = true
				append(&unique_files, name)
			}
			slice.sort(unique_files[:])

			found_dat := 0
			for fname in unique_files {
				fp, ok := find_child_path(data_dir, fname, context.temp_allocator)
				if ok && !os.is_dir(fp) {
					found_dat += 1
				} else {
					append(&rep.missing_required, fmt.aprintf("Data/%s", fname, allocator = allocator))
				}
			}

			if found_dat == len(unique_files) {
				append(&rep.items, File_Check_Item{
					label    = strings.clone("Database Tables (Data/*.dat)", allocator),
					detail   = fmt.aprintf("All %d required database files found", found_dat, allocator = allocator),
					severity = .Required,
					status   = .Ok,
				})
			} else {
				append(&rep.items, File_Check_Item{
					label    = strings.clone("Database Tables (Data/*.dat)", allocator),
					detail   = fmt.aprintf("%d/%d found (%d missing)", found_dat, len(unique_files), len(unique_files) - found_dat, allocator = allocator),
					severity = .Required,
					status   = .Missing,
				})
			}
		}
	}

	// 3. Optional / Recommended: Club kit colors (Data/colour.dat)
	if _, ok := find_child_path(data_dir, "colour.dat", context.temp_allocator); ok {
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Club Kit Colors (Data/colour.dat)", allocator),
			detail   = strings.clone("Found", allocator),
			severity = .Optional,
			status   = .Ok,
		})
	} else {
		append(&rep.missing_optional, strings.clone("Data/colour.dat (club kit colors)", allocator))
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Club Kit Colors (Data/colour.dat)", allocator),
			detail   = strings.clone("Optional — default colors will be used", allocator),
			severity = .Optional,
			status   = .Missing,
		})
	}

	// 4. Optional / Recommended: Original UI chrome & bitmap fonts
	ui_files := [?]string{"game.mbr", "match.mbr", "logo.rgn", "trade_cond_28_bold.fnt", "arial_14.fnt"}
	ui_found := 0
	for uf in ui_files {
		if _, ok := find_child_path(data_dir, uf, context.temp_allocator); ok {
			ui_found += 1
		}
	}
	if ui_found == len(ui_files) {
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Original Fonts & UI Chrome (Data/*.fnt, *.mbr)", allocator),
			detail   = strings.clone("All core UI assets found", allocator),
			severity = .Optional,
			status   = .Ok,
		})
	} else {
		append(&rep.missing_optional, strings.clone("Data/*.fnt / game.mbr / match.mbr / logo.rgn (original UI chrome)", allocator))
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Original Fonts & UI Chrome (Data/*.fnt, *.mbr)", allocator),
			detail   = fmt.aprintf("%d/%d found — fallback fonts/chrome will be used", ui_found, len(ui_files), allocator = allocator),
			severity = .Optional,
			status   = ui_found > 0 ? .Partial : .Missing,
		})
	}

	// 5. Optional / Recommended: Original tactics (Data/*.pct) & player_setup.cfg
	pct_pattern, _ := filepath.join({data_dir, "*.pct"}, context.temp_allocator)
	pct_matches, _ := filepath.glob(pct_pattern, context.temp_allocator)
	_, has_psetup := find_child_path(data_dir, "player_setup.cfg", context.temp_allocator)
	if len(pct_matches) > 0 && has_psetup {
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Tactics & Season Setup (Data/*.pct, player_setup.cfg)", allocator),
			detail   = fmt.aprintf("%d formations + starting injuries/loans", len(pct_matches), allocator = allocator),
			severity = .Optional,
			status   = .Ok,
		})
	} else {
		if len(pct_matches) == 0 {append(&rep.missing_optional, strings.clone("Data/*.pct (original tactics)", allocator))}
		if !has_psetup {append(&rep.missing_optional, strings.clone("Data/player_setup.cfg (starting injuries & loans)", allocator))}
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Tactics & Season Setup (Data/*.pct, player_setup.cfg)", allocator),
			detail   = fmt.aprintf("%d .pct files, player_setup.cfg: %s", len(pct_matches), has_psetup ? "OK" : "missing", allocator = allocator),
			severity = .Optional,
			status   = (len(pct_matches) > 0 || has_psetup) ? .Partial : .Missing,
		})
	}

	// 6. Optional / Recommended: Pictures/ backgrounds
	pic_dir, has_pic_dir := find_child_path(root, "Pictures", context.temp_allocator)
	pic_names := [?]string{"Boro3.RGN", "Emp_397043.RGN", "board1.rgn", "team.RGN", "training.rgn", "transfer.rgn", "trophy.rgn", "referee.rgn"}
	pic_found := 0
	if has_pic_dir && os.is_dir(pic_dir) {
		for pn in pic_names {
			if _, ok := find_child_path(pic_dir, pn, context.temp_allocator); ok {
				pic_found += 1
			}
		}
	}
	if pic_found == len(pic_names) {
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Background Pictures (Pictures/*.RGN)", allocator),
			detail   = fmt.aprintf("%d/%d backgrounds found", pic_found, len(pic_names), allocator = allocator),
			severity = .Optional,
			status   = .Ok,
		})
	} else {
		append(&rep.missing_optional, strings.clone("Pictures/*.RGN (original screen backgrounds)", allocator))
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Background Pictures (Pictures/*.RGN)", allocator),
			detail   = fmt.aprintf("%d/%d found — solid theme background used where missing", pic_found, len(pic_names), allocator = allocator),
			severity = .Optional,
			status   = pic_found > 0 ? .Partial : .Missing,
		})
	}

	// 7. Optional / Recommended: Sounds/ match audio
	snd_dir, has_snd_dir := find_child_path(root, "Sounds", context.temp_allocator)
	snd_names := [?]string{"Kickoff.wav", "Goalmono.wav", "Whist3.wav", "card.wav", "badfoul.wav", "chant50.wav"}
	snd_found := 0
	if has_snd_dir && os.is_dir(snd_dir) {
		for sn in snd_names {
			if _, ok := find_child_path(snd_dir, sn, context.temp_allocator); ok {
				snd_found += 1
			}
		}
	}
	if snd_found == len(snd_names) {
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Match Sound Effects (Sounds/*.wav)", allocator),
			detail   = fmt.aprintf("%d/%d sounds found", snd_found, len(snd_names), allocator = allocator),
			severity = .Optional,
			status   = .Ok,
		})
	} else {
		append(&rep.missing_optional, strings.clone("Sounds/*.wav (match sound effects)", allocator))
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Match Sound Effects (Sounds/*.wav)", allocator),
			detail   = fmt.aprintf("%d/%d found — match audio partially/fully muted", snd_found, len(snd_names), allocator = allocator),
			severity = .Optional,
			status   = snd_found > 0 ? .Partial : .Missing,
		})
	}

	// 8. Optional / Recommended: qstart/ Quick Start countries
	qs_dir, has_qs_dir := find_child_path(root, "qstart", context.temp_allocator)
	qs_count := 0
	if has_qs_dir && os.is_dir(qs_dir) {
		qs_pattern, _ := filepath.join({qs_dir, "*.qst"}, context.temp_allocator)
		qs_matches, _ := filepath.glob(qs_pattern, context.temp_allocator)
		qs_count = len(qs_matches)
	}
	if qs_count > 0 {
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Quick Start Presets (qstart/*.qst)", allocator),
			detail   = fmt.aprintf("%d countries available", qs_count, allocator = allocator),
			severity = .Optional,
			status   = .Ok,
		})
	} else {
		append(&rep.missing_optional, strings.clone("qstart/*.qst (Quick Start Game countries)", allocator))
		append(&rep.items, File_Check_Item{
			label    = strings.clone("Quick Start Presets (qstart/*.qst)", allocator),
			detail   = strings.clone("Optional — Quick Start list will be empty", allocator),
			severity = .Optional,
			status   = .Missing,
		})
	}

	rep.valid = len(rep.missing_required) == 0
	if rep.valid {
		if len(rep.missing_optional) == 0 {
			rep.summary = strings.clone("All required and optional CM 01/02 files verified!", allocator)
		} else {
			rep.summary = fmt.aprintf("All required database files verified (%d optional asset group(s) missing).", len(rep.missing_optional), allocator = allocator)
		}
	} else {
		rep.summary = fmt.aprintf("Missing %d required file(s). Please select a complete CM 01/02 folder.", len(rep.missing_required), allocator = allocator)
	}
	return rep
}

// Detect a local ./game directory (useful as an initial suggestion on first run, never skipping setup).
detect_local_game_dir :: proc(allocator := context.allocator) -> (path: string, found: bool) {
	if os.exists("game/Data/index.dat") {
		if cwd, err := os.get_working_directory(context.temp_allocator); err == nil && len(cwd) > 0 {
			joined, _ := filepath.join({cwd, "game"}, allocator)
			return joined, true
		}
		return strings.clone("game", allocator), true
	}
	if len(os.args) == 0 {return "", false}
	dir := filepath.dir(os.args[0])
	for _ in 0..<6 {
		if len(dir) == 0 {break}
		candidate, _ := filepath.join({dir, "game"}, context.temp_allocator)
		probe, _ := filepath.join({candidate, "Data", "index.dat"}, context.temp_allocator)
		if os.exists(probe) {
			return strings.clone(candidate, allocator), true
		}
		parent := filepath.dir(dir)
		if parent == dir {break}
		dir = parent
	}
	return "", false
}

// Open native OS folder chooser dialog and return selected path.
pick_folder_native :: proc(allocator := context.allocator) -> (path: string, ok: bool) {
	when ODIN_OS == .Darwin {
		desc := os.Process_Desc{
			command = {
				"/usr/bin/osascript",
				"-e",
				`POSIX path of (choose folder with prompt "Select Championship Manager 01/02 installation folder")`,
			},
		}
		state, stdout, stderr, err := os.process_exec(desc, context.temp_allocator)
		_ = stderr
		if err != nil || !state.exited || state.exit_code != 0 {
			return "", false
		}
		chosen := strings.trim_space(string(stdout))
		for len(chosen) > 1 && chosen[len(chosen)-1] == '/' {
			chosen = chosen[:len(chosen)-1]
		}
		if len(chosen) == 0 {return "", false}
		return strings.clone(chosen, allocator), true
	} else when ODIN_OS == .Linux {
		desc := os.Process_Desc{
			command = {"zenity", "--file-selection", "--directory", "--title=Select Championship Manager 01/02 Folder"},
		}
		state, stdout, stderr, err := os.process_exec(desc, context.temp_allocator)
		_ = stderr
		if err != nil || !state.exited || state.exit_code != 0 {
			return "", false
		}
		chosen := strings.trim_space(string(stdout))
		if len(chosen) == 0 {return "", false}
		return strings.clone(chosen, allocator), true
	} else when ODIN_OS == .Windows {
		desc := os.Process_Desc{
			command = {
				"powershell", "-NoProfile", "-Command",
				"Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.FolderBrowserDialog; $f.Description = 'Select Championship Manager 01/02 folder'; if ($f.ShowDialog() -eq 'OK') { Write-Output $f.SelectedPath }",
			},
		}
		state, stdout, stderr, err := os.process_exec(desc, context.temp_allocator)
		_ = stderr
		if err != nil || !state.exited || state.exit_code != 0 {
			return "", false
		}
		chosen := strings.trim_space(string(stdout))
		if len(chosen) == 0 {return "", false}
		return strings.clone(chosen, allocator), true
	} else {
		return "", false
	}
}
