package random
import "core:fmt"

import n "../numeric"
Precision :: n.Precision
TABLE_COUNT :: 51000
State :: struct { crt: u32, index: int, bias: u32 }

// Optional diagnostic observer, installed only by the single-threaded replay
// checker. It observes entries (including recursion) without changing State.
bounded_entry_observer: proc "contextless" (State, i32, Precision)

// CRT 0x009469FA / 0x00946A04; arithmetic wraps at 32 bits.
crt_next :: proc(state: ^u32) -> u32 {
	state^=state^*214013+2531011
	return (state^>>16)&32767
}
// Deterministic part of 0x0090D0A0. Resolve clock-derived seed 0 externally.
seed_explicit :: proc(seed: u32) -> (state: State) {
	state.crt=seed
	state.index=int(crt_next(&state.crt)%51000)
	state.bias=crt_next(&state.crt)%65535
	return
}
valid :: proc(state: State,table: []i32,precision: Precision) -> bool {
	return len(table)==TABLE_COUNT && state.index>=0 && state.index<TABLE_COUNT && state.bias<=32767 && (precision==.Bits_24 || precision==.Bits_53 || precision==.Bits_64)
}

// 0x0090CFC0, including signed bounds, recursive large-bound branch and zero no-op.
// Table must contain the verified nonnegative values from the target EXE.
Debug_Draws: bool
Debug_Player: int

bounded :: proc(state: ^State,table: []i32,bound: i32,precision: Precision,loc := #caller_location) -> (result: i32,ok: bool) {
	if bounded_entry_observer != nil {bounded_entry_observer(state^, bound, precision)}
	if !valid(state^,table,precision) {return 0,false}
	if Debug_Draws {fmt.eprintln("DRAW",bound,loc.line,loc.file_path,Debug_Player)}
	if bound==0 {return 0,true}
	state.index+=1
	if state.index==TABLE_COUNT {state.index=0;state.bias=crt_next(&state.crt)&65535}
	sum:=i32(state.bias)+table[state.index]
	if bound>=-65535 && bound<=65535 {
		result=sum%bound
		if bound<1 {result= -result}
		return result,true
	}
	// Exact binary64 at 0x00970A70: 1/65535, denominator 2^64.
	coefficient :: i128(281479271743489)
	denominator :: i128(1)<<64
	product:=n.round_dyadic(i128(bound)*coefficient,precision)
	product=n.round_dyadic(product*i128(sum%65535),precision)
	base:=transmute(i32)u32((product/denominator)&0xffffffff)
	recursive_bound:=(transmute(i32)(u32(bound)*10))/65535
	correction,_:=bounded(state,table,recursive_bound,precision)
	result=transmute(i32)(u32(base)+u32((correction+5)/10))
	ceiling:=transmute(i32)(u32(bound)-1)
	if result>ceiling {result=ceiling}
	return result,true
}
