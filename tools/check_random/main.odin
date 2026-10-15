package main
import "core:os"
import "core:fmt"
import r "../../src/sim/random"
u32le :: proc(b: []u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
check :: proc(expected: []u8,offset: ^int,state: r.State,value: i32) {
	if offset^+16>len(expected) {os.exit(2)}
	values:=[4]u32{state.crt,u32(state.index),state.bias,transmute(u32)value}
	for v,i in values {if v!=u32le(expected[offset^+i*4:]) {fmt.eprintf("Mismatch snapshot=%d field=%d: %x != %x\n",offset^/16,i,v,u32le(expected[offset^+i*4:]));os.exit(3)}}
	offset^+=16
}
main :: proc() {
	if len(os.args)!=4 {os.exit(1)}
	bundle,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil {os.exit(1)};defer delete(bundle)
	expected,e:=os.read_entire_file(os.args[2],context.allocator);if e!=nil {os.exit(1)};defer delete(expected)
	table_bytes,e2:=os.read_entire_file(os.args[3],context.allocator);if e2!=nil || len(table_bytes)!=r.TABLE_COUNT*4 {os.exit(1)};defer delete(table_bytes)
	table: [r.TABLE_COUNT]i32
	for &v,i in table {v=transmute(i32)u32le(table_bytes[i*4:]);if v<0 || v>65535 {os.exit(2)}}
	if len(bundle)<4 {os.exit(2)}
	count:=int(u32le(bundle));offset,out_offset,draws,wraps:=4,0,0,0
	for sequence in 0..<count {
		if offset+20>len(bundle) {os.exit(2)}
		h: [5]u32;for &v,i in h {v=u32le(bundle[offset+i*4:])};offset+=20
		precision: r.Precision
		switch h[3] {case 0x7f:precision=.Bits_24;case 0x27f:precision=.Bits_53;case 0x37f:precision=.Bits_64;case:os.exit(2)}
		state: r.State
		if h[0]==0 {if h[1]==0 {os.exit(2)};state=r.seed_explicit(h[1])}
		else if h[0]==1 {state={h[1],int(h[2]),h[1]&32767}}
		else {os.exit(2)}
		check(expected,&out_offset,state,0)
		for step in 0..<int(h[4]) {
			if offset+4>len(bundle) {os.exit(2)}
			bound:=transmute(i32)u32le(bundle[offset:]);offset+=4
			old:=state
			value,ok:=r.bounded(&state,table[:],bound,precision);if !ok {os.exit(2)}
			if state.index<old.index || (old.index==r.TABLE_COUNT-1 && state.index==0) {wraps+=1}
			check(expected,&out_offset,state,value);draws+=1
		}
	}
	if offset!=len(bundle) || out_offset!=len(expected) {os.exit(2)}
	fmt.println(count,draws,out_offset/16,wraps)
}
