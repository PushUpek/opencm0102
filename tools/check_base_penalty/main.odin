package main

import "core:fmt"
import "core:os"
import penalty "../../src/sim/penalty"

main :: proc() {
	if len(os.args) != 2 { fmt.eprintln("usage: check_base_penalty <oracle.bin>"); os.exit(1) }
	data, err := os.read_entire_file(os.args[1], context.allocator)
	if err != nil { fmt.eprintln(err); os.exit(1) }
	defer delete(data)
	if len(data) != 3*16*8*2*8192*2 { fmt.eprintln("unexpected oracle length"); os.exit(1) }
	arrows := [?]u16{0,0x808,0x804,0x810,0x840,0x88,0x82,0x101}
	precisions := [?]penalty.Precision{.Bits_24,.Bits_53,.Bits_64}
	index, total := 0, 0
	for precision in precisions {
		mismatches := 0
		for profile in 0..<16 {
			a: penalty.Position_Attributes
			for &v,j in a {
				if profile == 0 { v = 0 } else if profile == 1 { v = 20 }
				else { v = u8((profile*7+j*11+profile*j*3)%21) }
			}
			for arrow in arrows {
				for flag in 0..<2 {
					for mask in 0..<8192 {
						expected := transmute(i16)(u16(data[index]) | u16(data[index+1])<<8)
						index += 2
						actual, ok := penalty.base(a,u16(mask),arrow,flag!=0,precision)
						if !ok || actual != expected {
							if mismatches < 5 { fmt.printf("mismatch: bits=%d profile=%d mask=%x arrow=%x flag=%d expected=%d actual=%d\n",precision,profile,mask,arrow,flag,expected,actual) }
							mismatches += 1
						}
					}
				}
			}
		}
		fmt.printf("precision=%d cases=2097152 mismatches=%d\n",precision,mismatches)
		total += mismatches
	}
	if total != 0 { os.exit(1) }
}
