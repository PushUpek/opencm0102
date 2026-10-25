package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	mk :: proc(n: int) -> m.Active_Queue {
		q := m.Active_Queue{count = n}
		for i in 0..<n {q.slots[i] = u32(i) + 7}
		return q
	}
	{
		q := mk(2);st: [44]u16
		r := m.queue_walk(&q, st)
		if r.visited != 2 || r.appended != 0 || q.count != 2 {os.exit(3)}
		cases += 1
	}
	{
		q := mk(2);st: [44]u16;st[0] = 0x104
		r := m.queue_walk(&q, st)
		if r.visited != 3 || r.appended != 1 || q.count != 3 || q.slots[2] != 7 {os.exit(3)}
		cases += 1
	}
	{
		q := mk(2);st: [44]u16;st[0] = 0x76
		r := m.queue_walk(&q, st)
		if r.visited != 3 || r.appended != 1 || q.count != 3 {os.exit(3)}
		cases += 1
	}
	{
		q := mk(2);st: [44]u16;st[0] = 0x105
		r := m.queue_walk(&q, st)
		if r.visited != 2 || r.appended != 0 || q.count != 2 {os.exit(3)}
		cases += 1
	}
	{
		q := mk(21);st: [44]u16;st[0] = 0x104
		r := m.queue_walk(&q, st)
		if r.visited != 22 || r.appended != 1 || q.count != 22 || r.capacity_hit {os.exit(3)}
		cases += 1
	}
	{
		q := mk(22);st: [44]u16;st[0] = 0x104
		r := m.queue_walk(&q, st)
		if r.visited != 22 || r.appended != 0 || !r.capacity_hit {os.exit(3)}
		cases += 1
	}
	{
		q := mk(2);st: [44]u16;st[0] = 0x104;st[2] = 0x104
		r := m.queue_walk(&q, st)
		if r.visited != 4 || r.appended != 2 || q.count != 4 {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
