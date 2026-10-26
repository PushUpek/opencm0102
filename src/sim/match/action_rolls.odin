package match

// 006CFE10 (cm_action_entry) — the leading injury/severity rolls.
//
// local_16[0] = -1; local_16[1] = 0xFF; risk[0] = risk[1] = 4.0
// first  = i8(rng(rng(0x66)))
// if first > 0x32 && rng(3) != 0: first = i8(rng(rng(0x4C)))
// second = i8(rng(rng(0x66)))
// if second > 0x32 && rng(3) != 0: second = i8(rng(rng(0x4C)))
//
// The nested bound is a draw in itself; rng(0) returns 0 without consuming.
// The injury/recovery branch that follows (DAT_00b63D28, player+0x69) stays a
// boundary.

Action_Rolls :: struct {
	ok: bool,
	bytes: [4]i8,
	risk: [2]f32,
}

CM_ACTION_ROLL :: 0x006CFE10

action_rolls :: proc(rng: proc "contextless" (int) -> int) -> (out: Action_Rolls) {
	roll := proc(rng: proc "contextless" (int) -> int) -> i8 {
		limit := rng(0x66)
		value := i8(rng(limit))
		if value > 0x32 && rng(3) != 0 {
			limit = rng(0x4C)
			value = i8(rng(limit))
		}
		return value
	}
	out.bytes[0] = -1
	out.bytes[1] = i8(-1)
	out.bytes[2] = roll(rng)
	out.bytes[3] = roll(rng)
	out.risk = {4.0, 4.0}
	out.ok = true
	return out
}
