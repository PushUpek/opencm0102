package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	a: [m.ARENA_LEN]u8
	base := u32(m.FIXTURE_BASE + m.PLAYERS)
	a[0x8eb8] = 2
	put32 :: proc(a: []u8, at: int, v: u32) {for i in 0..<4 {a[at+i] = u8(v>>uint(i*8))}}
	put32(a[:], 0x8f7e, base)
	put32(a[:], 0x8f82, base+u32(m.STRIDE))
	cases := 0
	{
		q, ok := m.queue_from_arena(a[:])
		if !ok || q.count != 2 || q.slots[0] != base || q.slots[1] != base+u32(m.STRIDE) {os.exit(3)}
		cases += 1
	}
	{
		a[0x8eb8] = 0xff
		_, ok := m.queue_from_arena(a[:])
		if ok {os.exit(3)}
		cases += 1
	}
	{
		a[0x8eb8] = 23
		_, ok := m.queue_from_arena(a[:])
		if ok {os.exit(3)}
		cases += 1
	}
	{
		a[0x8eb8] = 1
		put32(a[:], 0x8f7e, 0x1000)
		_, ok := m.queue_from_arena(a[:])
		if ok {os.exit(3)}
		cases += 1
	}
	{
		a[0x8eb8] = 1
		put32(a[:], 0x8f7e, base+1)
		_, ok := m.queue_from_arena(a[:])
		if ok {os.exit(3)}
		cases += 1
	}
	{
		q := m.Active_Queue{count = 21}
		if !m.queue_append(&q, base) || q.count != 22 {os.exit(3)}
		if m.queue_append(&q, base) {os.exit(3)}
		cases += 1
	}
	{
		q := m.Active_Queue{count = 0}
		if !m.queue_append(&q, base) || q.slots[0] != base {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
