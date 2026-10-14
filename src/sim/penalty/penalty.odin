package penalty

import "core:math/bits"

// Precision-control modes with round-to-nearest-even. The actual control word
// used by a running CM match has not yet been captured: callers choose explicitly.
Precision :: enum { Bits_24 = 24, Bits_53 = 53, Bits_64 = 64 }

round_dyadic :: proc(n: i128, precision: Precision) -> i128 {
	negative := n < 0
	magnitude := u128(n)
	if negative { magnitude = u128(-n) }
	if magnitude == 0 { return 0 }
	shift := max(0, 128 - int(bits.leading_zeros(magnitude)) - int(precision))
	if shift > 0 {
		q := magnitude >> uint(shift)
		remainder := magnitude & ((u128(1) << uint(shift))-1)
		half := u128(1) << uint(shift-1)
		if remainder > half || (remainder == half && q & 1 != 0) { q += 1 }
		magnitude = q << uint(shift)
	}
	if negative { return -i128(magnitude) }
	return i128(magnitude)
}

// Original instructions 0x006EF5AF..0x006EF5D4, target SHA-256 recorded in research.
// Domain: int16 penalty and integer versatility 1..20. This is the scaling step,
// not the complete positional penalty. It supports nearest-even x87 arithmetic.
scale :: proc(value: i16, versatility: u8, precision: Precision) -> (result: i16, ok: bool) {
	if versatility < 1 || versatility > 20 { return 0, false }
	if precision != .Bits_24 && precision != .Bits_53 && precision != .Bits_64 { return 0, false }
	// Exact binary64 constants, represented with the common denominator 2^57.
	a :: i128(155500287933848480) // 1.079
	b :: i128(5692549928996307)   // 0.0395
	product := round_dyadic(i128(versatility)*b, precision)
	factor := round_dyadic(a-product, precision)
	scaled := round_dyadic(factor*i128(value), precision)
	// Signed division truncates toward zero, matching __ftol. Store low 16 bits.
	integer := scaled / (i128(1)<<57)
	return transmute(i16)u16(integer & 0xffff), true
}
