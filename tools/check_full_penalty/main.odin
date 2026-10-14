package main

import "core:fmt"
import "core:os"
import penalty "../../src/sim/penalty"

main :: proc() {
	if len(os.args) != 2 { fmt.eprintln("usage: check_full_penalty <oracle.bin>");os.exit(1) }
	data,err := os.read_entire_file(os.args[1],context.allocator)
	if err != nil { fmt.eprintln(err);os.exit(1) }
	defer delete(data)
	if len(data) != 3*16*12*4*8192*3 { fmt.eprintln("unexpected oracle length");os.exit(1) }
	arrows := [?]u16{0,0x808,0x804,0x810,0x840,0x88,0x82,0x101,0x220,0x240,0x1000,0xffff}
	precisions := [?]penalty.Precision{.Bits_24,.Bits_53,.Bits_64}
	index,total := 0,0
	for precision in precisions {
		mismatches := 0
		for profile in 0..<16 {
			a: penalty.Position_Attributes
			for &v,j in a {
				if profile == 0 { v=0 } else if profile == 1 { v=20 }
				else { v=u8((profile*7+j*11+profile*j*3)%21) }
			}
			for arrow_pattern in arrows {
				for flags in 0..<4 {
					for mask in 0..<8192 {
						arrow := arrow_pattern
						if arrow == 0xffff { arrow=u16(mask) }
						expected := transmute(i16)(u16(data[index])|u16(data[index+1])<<8)
						expected_counter := data[index+2]
						index += 3
						actual,counter,ok := penalty.compute(a,u16(mask),arrow,flags&1!=0,flags&2!=0,
							u8(1+(profile+mask)%20),u8((254+profile*23)&255),precision)
						if !ok || actual!=expected || counter!=expected_counter {
							if mismatches<5 { fmt.printf("mismatch bits=%d profile=%d mask=%x arrow=%x flags=%d expected=%d/%d actual=%d/%d\n",precision,profile,mask,arrow,flags,expected,expected_counter,actual,counter) }
							mismatches+=1
						}
					}
					}
				}
			}
		fmt.printf("precision=%d cases=6291456 mismatches=%d\n",precision,mismatches)
		total+=mismatches
	}
	if total!=0 {os.exit(1)}
}
