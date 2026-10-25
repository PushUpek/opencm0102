package match

import "core:math"

// 007164B0 — bounded attempt roll (224 B).
//
//   value = trunc(pow(f32[+0x1A2], 2.0))          # constant 2.0 @0x00968950
//   target = (param_2 != 0 and param_2 == i32[+0x1A6]) ? 8 : 1
//   code = param_1 - 1
//   case 0: bound = 110 - (i8)(u8)value
//   case 1: bound = trunc(400000.0 / value)        # 0x0096D860
//   case 2: bound = trunc(2000000.0 / value)       # 0x0096AFF8
//   case 3: bound = trunc(4000000.0 / value)       # 0x0096D858
//   case 4: bound = trunc(8000000.0 / value)       # 0x0096D850
//   default: return 0
//   return rng(bound) < target
//
// A zero value would divide by zero in x87; the port reports ok=false instead.
// math.pow is a binary64 approximation of the x87 pow (documented).

attempt_roll :: proc(arena: []u8, player_at: int, param_1: u8, param_2: i32, rng: proc "contextless" (int) -> int) -> (success: bool, ok: bool) {
	if player_at < 0 || player_at+0x1AA > len(arena) {return false, false}
	field := transmute(f32)read_u32(arena, player_at+0x1A2)
	value := i32(math.pow(f64(field), 2.0))
	target: i32 = 1
	if param_2 != 0 && param_2 == i32(read_u32(arena, player_at+0x1A6)) {target = 8}
	code := i32(param_1)-1
	bound: int
	switch code {
	case 0:
		bound = 110-int(i8(u8(value)))
	case 1:
		if value == 0 {return false, false}
		bound = int(400000.0/f64(value))
	case 2:
		if value == 0 {return false, false}
		bound = int(2000000.0/f64(value))
	case 3:
		if value == 0 {return false, false}
		bound = int(4000000.0/f64(value))
	case 4:
		if value == 0 {return false, false}
		bound = int(8000000.0/f64(value))
	case:
		return false, true
	}
	draw := rng(bound)
	return i32(draw) < target, true
}
