#+build !js
package main

import "core:os"
import "core:path/filepath"
import "core:strings"
import vfs "../platform/vfs"

IS_WASM :: false

save_dir_path :: proc() -> string {
	return "."
}

resolve_save_path :: proc(name: string, allocator := context.allocator) -> string {
	return strings.clone(name, allocator)
}

hof_file_path :: proc() -> string {
	return "opencm0102-hof.txt"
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

platform_pick_game_folder :: proc() {}
platform_clear_game_files :: proc() {}
platform_persist_config   :: proc() {}
platform_persist_save     :: proc(path: string) {_ = path}
platform_delete_save      :: proc(path: string) {_ = path}
platform_export_save      :: proc(path: string) {_ = path}
platform_import_save      :: proc() {}

platform_get_web_folder_label :: proc(allocator := context.temp_allocator) -> string {
	_ = allocator
	return ""
}

platform_cli_args :: proc() -> (cli_data_dir, cli_exe_or_tbl, screenshot_dir: string) {
	for i := 1; i < len(os.args); i += 1 {
		if os.args[i] == "--screenshot-dir" && i + 1 < len(os.args) {
			screenshot_dir = os.args[i + 1]
			i += 1
		} else if len(cli_data_dir) == 0 && !strings.has_prefix(os.args[i], "--") {
			cli_data_dir = os.args[i]
		} else if len(cli_exe_or_tbl) == 0 && !strings.has_prefix(os.args[i], "--") {
			cli_exe_or_tbl = os.args[i]
		}
	}
	return
}

platform_exit_error :: proc() {
	os.exit(1)
}

// Keep vfs referenced in case unused
_ :: vfs.exists
