package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	{
		r := m.ball_jitter({old_x = 4, old_y = 5, param5 = 0, draws = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}, draw_count = 4})
		if r.x != 4 || r.y != 5 || r.forced || r.loops != 1 {os.exit(3)}
		cases += 1
	}
	{
		r := m.ball_jitter({old_x = 1, old_y = 5, param5 = 0, draw4 = 1, draws = {2, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}, draw_count = 2})
		if r.x != -1 || r.y != 8 || !r.forced {os.exit(3)}
		cases += 1
	}
	{
		r := m.ball_jitter({old_x = 7, old_y = 5, param5 = 0, draw4 = 1, draws = {2, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}, draw_count = 2})
		if r.x != 9 || r.y != 8 || !r.forced {os.exit(3)}
		cases += 1
	}
	{
		r := m.ball_jitter({old_x = 4, old_y = 5, param5 = 0, draws = {1, 3, 2, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}, draw_count = 4})
		if r.x != 6 || r.y != 7 || r.forced {os.exit(3)}
		cases += 1
	}
	{
		r := m.ball_jitter({old_x = 4, old_y = 12, param5 = 1, draws = {0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0}, draw_count = 8})
		if r.x != 4 || r.y != 11 || r.loops != 2 {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
