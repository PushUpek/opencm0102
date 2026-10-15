package numeric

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
