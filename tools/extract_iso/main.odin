package main

import "core:fmt"
import "core:os"
import iso "../../src/legacy/iso"

print_progress :: proc(done, total: int, current_file: string, user_data: rawptr) {
	_ = user_data
	if len(current_file) > 0 {
		fmt.printf("\r[%d/%d] Extracting %-36s", done + 1, total, current_file)
	} else {
		fmt.printf("\r[%d/%d] Done!                                          \n", done, total)
	}
}

main :: proc() {
	if len(os.args) < 3 {
		fmt.eprintln("Usage: cm0102-extract <path/to/CM0102.iso> <output_dir> [--no-qstart]")
		os.exit(1)
	}

	iso_path := os.args[1]
	out_dir := os.args[2]
	include_qstart := true
	for i := 3; i < len(os.args); i += 1 {
		if os.args[i] == "--no-qstart" || os.args[i] == "--minimal" {
			include_qstart = false
		}
	}

	fmt.printf("Extracting CM 01/02 files from %s -> %s (qstart=%v)...\n", iso_path, out_dir, include_qstart)
	res := iso.extract_cm0102_iso(iso_path, out_dir, iso.Extract_Options{
		include_qstart = include_qstart,
		progress_cb    = print_progress,
	})
	defer iso.destroy_extract_result(&res)

	if !res.ok {
		fmt.eprintf("\nError: %s\n", res.error_msg)
		os.exit(1)
	}

	mb := f64(res.bytes_extracted) / (1024.0 * 1024.0)
	fmt.printf("Extracted %d files (%.1f MB) to %s\n", res.files_extracted, mb, out_dir)
}
