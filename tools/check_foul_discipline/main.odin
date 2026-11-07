package main

import "core:fmt"
import "core:os"

import n "../../src/sim/numeric"
import m "../../src/sim/match"
import r "../../src/sim/random"

u32le :: proc(b: []u8) -> u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u16le :: proc(b: []u8) -> u16 {return u16(b[0])|u16(b[1])<<8}

fail :: proc(i: int, what: string) {
	fmt.eprintf("foul-discipline case=%d %s\n", i, what)
	os.exit(3)
}

put_u32 :: proc(a: []u8, at: int, v: u32) {
	a[at] = u8(v); a[at+1] = u8(v>>8); a[at+2] = u8(v>>16); a[at+3] = u8(v>>24)
}
put_u16 :: proc(a: []u8, at: int, v: u16) {
	a[at] = u8(v); a[at+1] = u8(v>>8)
}

precision_of :: proc(cw: u32) -> n.Precision {
	switch (cw >> 8) & 3 {
	case 0: return .Bits_24
	case 2: return .Bits_53
	case 3: return .Bits_64
	}
	return .Bits_24
}

main :: proc() {
	if len(os.args) != 2 {os.exit(1)}
	tb, te := os.read_entire_file("build/random-table.bin", context.allocator)
	if te != nil || len(tb) != 204000 {os.exit(2)}
	defer delete(tb)
	table: [51000]i32
	for &v, j in table {v = i32(u32le(tb[j*4:]))}
	body, be := os.read_entire_file(os.args[1], context.allocator)
	if be != nil || len(body) < 12 || u32le(body) != 0x43534446 || u32le(body[4:]) != 1 {os.exit(2)}
	defer delete(body)
	count := int(u32le(body[8:]))
	if len(body) != 12 + count*52 {os.exit(2)}
	s := new(m.Match_State)
	defer free(s)
	cases := 0
	for i in 0 ..< count {
		rec := body[12+i*52:12+i*52+52]
		a := s.fixture.arena[:]
		for j in 0 ..< len(a) {a[j] = 0}
		referee := u32(m.FIXTURE_BASE + 0x2000)
		player := m.PLAYERS
		put_u32(a, 0xF5B6, referee)
		a[0x2000+0x25] = rec[12]
		a[0x2000+0x24] = rec[13]
		a[player+0x14] = u8(u32le(rec[8:]))
		a[player+0x23] = rec[15]
		a[player+0x24] = rec[14]
		a[player+0x19] = rec[16]
		put_u16(a, player+0x35, 0x0100)
		clock := u32le(rec[4:])
		put_u16(a, 0x8ED0, u16(clock))
		s.model.precision = precision_of(u32le(rec))
		s.model.random = r.State{crt = u32le(rec[20:]), index = int(u32le(rec[24:])), bias = u32le(rec[28:])}
		out, ok := m.foul_discipline(s, table[:], player, rec[17], rec[18])
		if !ok {fail(i, "port rejected")}
		live_out := rec[32]
		if live_out == 0xff {
			if out != 0 {fail(i, fmt.tprintf("out %d but live wrote nothing", out))}
		} else if out != live_out {fail(i, fmt.tprintf("out %d live %d", out, live_out))}
		if a[player+0x24] != rec[33] {fail(i, "bookings +24")}
		if a[player+0x25] != rec[34] {fail(i, "card +25")}
		if a[player+0x26] != rec[35] {fail(i, "card +26")}
		if a[player+0x19] != rec[36] {fail(i, "guard +19")}
		if u16le(a[player+0x35:]) != u16le(rec[38:]) {fail(i, fmt.tprintf("rating %d live %d", u16le(a[player+0x35:]), u16le(rec[38:])))}
		if s.model.random.crt != u32le(rec[40:]) {fail(i, "crt")}
		if s.model.random.index != int(u32le(rec[44:])) {fail(i, "index")}
		if s.model.random.bias != u32le(rec[48:]) {fail(i, "bias")}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
