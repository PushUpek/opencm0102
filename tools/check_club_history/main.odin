package main

import "core:fmt"
import "core:os"
import m "../../src/sim/match"
import n "../../src/sim/numeric"

main :: proc() {
	if len(os.args) != 2 {os.exit(2)}
	bytes, err := os.read_entire_file(os.args[1], context.allocator)
	assert(err == nil)
	row_size :: m.CLUB_HISTORY_ROW_SIZE
	stride :: 3 + 2*row_size
	cases :: 6144
	assert(len(bytes) == cases*stride)
	modes := [3]n.Precision{.Bits_24, .Bits_53, .Bits_64}

	for index in 0..<cases {
		at := index*stride
		assert(bytes[at] < 3)
		row: [row_size]u8
		copy(row[:], bytes[at+3:at+3+row_size])
		m.club_history_after_match(&row, i8(bytes[at+1]), i8(bytes[at+2]), modes[bytes[at]])
		want := bytes[at+3+row_size:at+stride]
		for value, offset in row {
			if value != want[offset] {
				fmt.eprintf("case=%d mode=%v offset=%d port=%02x x86=%02x\n",
					index, modes[bytes[at]], offset, value, want[offset])
				os.exit(3)
			}
		}
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
