package main

import "core:fmt"
import "core:os"
import penalty "../../src/sim/penalty"

main :: proc() {
	if len(os.args) != 2 { fmt.eprintln("usage: check_penalty <oracle.bin>"); os.exit(1) }
	data, err := os.read_entire_file(os.args[1], context.allocator)
	if err != nil { fmt.eprintln(err); os.exit(1) }
	defer delete(data)
	if len(data) != 3*20*65536*2 { fmt.eprintln("unexpected oracle length"); os.exit(1) }
	precisions := [?]penalty.Precision{.Bits_24, .Bits_53, .Bits_64}
	index, mismatches := 0, 0
	for precision in precisions {
		mode_mismatches := 0
		for v in 1..=20 {
			for p in -32768..=32767 {
				expected := transmute(i16)(u16(data[index]) | u16(data[index+1])<<8)
				index += 2
				actual, ok := penalty.scale(i16(p), u8(v), precision)
				if !ok || actual != expected {
					if mode_mismatches < 5 { fmt.printf("mismatch: bits=%d p=%d v=%d expected=%d actual=%d\n",precision,p,v,expected,actual) }
					mode_mismatches += 1
				}
			}
		}
		fmt.printf("precision=%d cases=1310720 mismatches=%d\n",precision,mode_mismatches)
		mismatches += mode_mismatches
	}
	if mismatches != 0 { os.exit(1) }
}
