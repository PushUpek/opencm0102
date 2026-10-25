package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	table := make([]i16, 407*2)
	defer delete(table)
	for i in 0..<len(table) {table[i] = i16(i)}
	cases := 0
	{
		r := m.ball_place_deterministic({x = 4, y = 5, side = -1, old_x = 4, old_y = 5, old_angle = 77, draw_state = 2, angle_table = table})
		if r.angle != 77 || r.angle_from_table || r.state != 2 {os.exit(3)}
		cases += 1
	}
	{
		r := m.ball_place_deterministic({x = 5, y = 5, side = -1, old_x = 4, old_y = 5, old_angle = 77, draw_state = 2, angle_table = table})
		if r.angle != 24*2 || !r.angle_from_table {os.exit(3)}
		cases += 1
	}
	{
		r := m.ball_place_deterministic({x = 4, y = 6, side = -1, old_x = 4, old_y = 5, old_angle = 77, draw_state = 1, angle_table = table})
		if r.angle != 2 {os.exit(3)}
		cases += 1
	}
	{
		r := m.ball_place_deterministic({x = 4, y = 5, side = 0, old_x = 4, old_y = 5, old_angle = 0, draw_state = 0, angle_table = table, counter = {5, 3}})
		if r.counter[0] != 6 || r.counter[1] != -7 {os.exit(3)}
		cases += 1
	}
	{
		r := m.ball_place_deterministic({x = 4, y = 5, side = 1, old_x = 4, old_y = 5, old_angle = 0, draw_state = 0, angle_table = table, counter = {0, 0}})
		if r.counter[0] != 0 || r.counter[1] != 1 {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
