package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	c :: proc(name: string, got, want: m.Ball_Out_Result) {
		if got.handled != want.handled || got.state != want.state || got.side != want.side || got.commentary != want.commentary {
			fmt.eprintf("ball-out %s got=%v want=%v\n", name, got, want);os.exit(3)
		}
	}
	c("in play", m.ball_out_decision({x = 4, y = 5, param_1 = 0}), {handled = false, state = 0, side = 0})
	cases += 1
	c("top p1", m.ball_out_decision({x = 4, y = -1, param_1 = 1}), {handled = true, state = 4, side = 0, commentary = 0x1f77})
	cases += 1
	c("top p0", m.ball_out_decision({x = 4, y = -1, param_1 = 0}), {handled = true, state = 3, side = 1, commentary = 0x1f75})
	cases += 1
	c("bottom p1", m.ball_out_decision({x = 4, y = 12, param_1 = 1}), {handled = true, state = 3, side = 0, commentary = 0x1f75})
	cases += 1
	c("bottom p0", m.ball_out_decision({x = 4, y = 12, param_1 = 0}), {handled = true, state = 4, side = 1, commentary = 0x1f77})
	cases += 1
	c("left", m.ball_out_decision({x = -1, y = 5, param_1 = 0}), {handled = true, state = 2, side = 1, commentary = 0x1f76})
	cases += 1
	c("right p1", m.ball_out_decision({x = 9, y = 5, param_1 = 1}), {handled = true, state = 2, side = 0, commentary = 0x1f76})
	cases += 1
	c("already active", m.ball_out_decision({x = 4, y = -1, state = 3, side = 1, param_1 = 1}), {handled = true, state = 3, side = 1})
	cases += 1
	fmt.printf("cases=%d mismatches=0\n", cases)
}
