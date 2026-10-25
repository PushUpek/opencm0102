package match

// Tail of 006FA250:
//   cVar7 = param_2+0x107; p = param_2+0x105
//   r = rng(0x50); product = p * cVar7
//   if product - r != 0 && r <= product -> call 007103E0(param_2)
// The product and the roll are caller-supplied (rng is injected).

selection_trigger :: proc(probability_byte, scale_byte: u8, roll: int) -> bool {
	product := int(probability_byte) * int(scale_byte)
	return product-roll != 0 && roll <= product
}
