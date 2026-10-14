package main

import "core:fmt"
import "core:os"
import penalty "../../src/sim/penalty"

main :: proc() {
	if len(os.args)!=2 { fmt.eprintln("usage: check_derived <oracle.bin>");os.exit(1) }
	data,err:=os.read_entire_file(os.args[1],context.allocator)
	if err!=nil {fmt.eprintln(err);os.exit(1)}
	defer delete(data)
	if len(data)!=(3*17*8*65536+3*17*256*63)*2 {fmt.eprintln("unexpected oracle length");os.exit(1)}
	penalties:=[?]i16{-32768,-32767,-1000,-255,-128,-127,-100,-80,-60,-40,-20,-1,0,1,20,255,32767}
	precisions:=[?]penalty.Precision{.Bits_24,.Bits_53,.Bits_64}
	index,total:=0,0
	for precision in precisions {
		mismatches:=0
		for p in penalties {
			for category in 0..<8 {
				for old in -32768..=32767 {
					expected:=transmute(i16)(u16(data[index])|u16(data[index+1])<<8)
					index+=2
					actual,ok:=penalty.transform_derived(u8(category),i16(old),p,precision)
					if !ok || expected!=actual {
						if mismatches<5 {fmt.printf("category mismatch bits=%d category=%d old=%d p=%d expected=%d actual=%d\n",precision,category,old,p,expected,actual)}
						mismatches+=1
					}
				}
			}
		}
		fmt.printf("categories precision=%d comparisons=8912896 mismatches=%d\n",precision,mismatches)
		total+=mismatches
	}
	for precision in precisions {
		mismatches:=0
		for p in penalties {
			for seed in 0..<256 {
				input:penalty.Derived_Attributes
				for &value,i in input {value=transmute(i16)u16((seed*257+i*911)&65535)}
				actual,ok:=penalty.derive_attributes(input,p,precision)
				for value,i in actual {
					expected:=transmute(i16)(u16(data[index])|u16(data[index+1])<<8)
					index+=2
					if !ok || expected!=value {
						if mismatches<5 {fmt.printf("dispatcher mismatch bits=%d seed=%d index=%d p=%d expected=%d actual=%d\n",precision,seed,i,p,expected,value)}
						mismatches+=1
					}
				}
			}
		}
		fmt.printf("dispatcher precision=%d comparisons=274176 mismatches=%d\n",precision,mismatches)
		total+=mismatches
	}
	if total!=0 {os.exit(1)}
}
