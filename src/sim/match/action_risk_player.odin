package match

// 006CFE10 (cm_action_entry) — per-player risk block, with the injury system
// injected.
//
//   risk = 4.0; class = -1
//   if injured:
//       risk = 6.0; class = injury_class
//       if rng(0x19) != 0: severity <<= 1
//   risk = action_risk_scale(energy, club attr) * risk
//   if refresh:
//       f = refresh * 0.5 + 1.5; if f > 3.0: f = 3.0
//       risk *= f
//
// The original obtains `injured`/`class`/`refresh` from DAT_00b63D28 and
// 0062EC00/0062ED70 (the injury system); they are explicit inputs here so the
// arithmetic and the RNG order are testable without the global registry.

Injury_Input :: struct {
	injured: bool,
	class: u8,
	refresh: u8,
}

action_risk_player :: proc(
	arena: []u8,
	player_at: int,
	severity: i8,
	injury: Injury_Input,
	rng: proc "contextless" (int) -> int,
) -> (risk: f32, class_byte: i8, severity_after: i8, ok: bool) {
	risk = 4.0
	class_byte = -1
	severity_after = severity
	if injury.injured {
		risk = 6.0
		class_byte = i8(injury.class)
		if rng(0x19) != 0 {
			severity_after = i8(u8(i32(severity)<<1))
		}
	}
	scaled, scaled_ok := action_risk_scale(arena, player_at, risk)
	if !scaled_ok {return 0, 0, 0, false}
	risk = scaled
	if injury.refresh != 0 {
		f := f64(injury.refresh)*0.5+1.5
		if f > 3.0 {f = 3.0}
		risk = f32(f64(risk)*f)
	}
	return risk, class_byte, severity_after, true
}
