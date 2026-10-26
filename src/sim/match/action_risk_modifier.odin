package match

// 006CFE10 (cm_action_entry) — per-action-type risk modifier.
//
// The switch on the action code multiplies player+0xD9 by a factor and the
// current risk; 0x2C/0x2F additionally double the injury class byte, and 0x22
// depends on a hidden __ftol operand (not ported).

ACTION_RISK_MODIFIER_BOUNDARY :: 0x006CFE10

action_risk_modifier :: proc(code: i32, attribute: f32, risk: f32) -> (value: f32, doubled: bool, ok: bool) {
	factor: f64
	switch code {
	case 0x01:
		factor = 0.035714287
	case 0x0C:
		factor = 0.09090909
	case 0x13, 0x21, 0x2D, 0x2E:
		factor = 0.1
	case 0x15:
		factor = 0.06666667
	case 0x29:
		factor = 0.125
	case 0x2A:
		factor = 0.02
	case 0x2B:
		factor = 0.0625
	case 0x2C:
		factor = 0.5555556
		doubled = true
	case 0x2F:
		factor = 0.47619048
		doubled = true
	case 0x22:
		return 0, false, false
	case:
		factor = 0.2
	}
	return f32(f64(attribute)*factor*f64(risk)), doubled, true
}
