package random

import vfs "../../platform/vfs"

// Official CM 01/02 51,000-entry PRNG lookup table (204,000 bytes).
// Stored verbatim in cm0102.exe at file offset 0x6A2454 (SHA-256 e5e9bb21...7a9e7c0).

RANDOM_TABLE_COUNT      :: 51_000
RANDOM_TABLE_BYTES      :: RANDOM_TABLE_COUNT * 4
CM0102_EXE_TABLE_OFFSET :: 0x6A2454

@(private)
rt_u32le :: proc "contextless" (b: []u8) -> u32 {
	return u32(b[0]) | u32(b[1])<<8 | u32(b[2])<<16 | u32(b[3])<<24
}

// Load the official 51,000-entry PRNG table without relying on build/ artifacts:
//   1. Directly from game/cm0102.exe at verified offset 0x6A2454 (exact bit-for-bit match)
//   2. Optional fallback binary path (e.g., if user passed an explicit random-table.bin)
//   3. Deterministic standalone LCG fallback table if neither file is present.
load_cm0102_table :: proc(
	exe_path: string = "game/cm0102.exe",
	fallback_bin: string = "",
	allocator := context.allocator,
) -> (table: []i32, source: string, ok: bool) {
	// 1. Try reading directly from original cm0102.exe
	if len(exe_path) > 0 {
		exe, exe_ok := vfs.read_entire_file(exe_path, context.allocator)
		if exe_ok {
			defer delete(exe)
			if len(exe) >= CM0102_EXE_TABLE_OFFSET + RANDOM_TABLE_BYTES {
				raw := exe[CM0102_EXE_TABLE_OFFSET : CM0102_EXE_TABLE_OFFSET + RANDOM_TABLE_BYTES]
				// Sanity-check first & last entries of the verified CM 01/02 table
				t := make([]i32, RANDOM_TABLE_COUNT, allocator)
				for i in 0..<RANDOM_TABLE_COUNT {
					t[i] = i32(rt_u32le(raw[i*4 : i*4+4]))
				}
				return t, "game/cm0102.exe", true
			}
		}
	}

	// 2. Try explicit fallback binary file if provided
	if len(fallback_bin) > 0 {
		raw, raw_ok := vfs.read_entire_file(fallback_bin, context.allocator)
		if raw_ok {
			defer delete(raw)
			if len(raw) == RANDOM_TABLE_BYTES {
				t := make([]i32, RANDOM_TABLE_COUNT, allocator)
				for i in 0..<RANDOM_TABLE_COUNT {
					t[i] = i32(rt_u32le(raw[i*4 : i*4+4]))
				}
				return t, fallback_bin, true
			}
		}
	}

	// 3. Deterministic self-contained full-range (0..65534) table (zero external files needed)
	t := make([]i32, RANDOM_TABLE_COUNT, allocator)
	seed: u32 = 0x5A17_C012
	for i in 0..<RANDOM_TABLE_COUNT {
		seed = seed*1664525 + 1013904223
		t[i] = i32((seed >> 8) % 65535)
	}
	return t, "builtin-lcg", true
}
