package penalty

Derived_Attributes :: [63]i16

// Original dispatch table at 0x006F05E8, verified separately from category math.
DERIVED_CATEGORIES :: [63]u8{
	0,0,1,2,2,2,3,3,3,1,3,3,1,1,1,4,4,4,4,1,5,6,2,2,2,2,2,2,2,2,3,3,
	3,1,1,1,1,1,1,7,7,0,1,1,1,1,1,1,1,1,1,5,5,2,5,5,5,2,1,6,3,3,1,
}

// Mathematical field conversion only; preserves per-operation x87 precision
// and the final low-word store. Category and gameplay attribute are distinct.
transform_derived :: proc(category: u8, old, positional_penalty: i16, precision: Precision) -> (result: i16, ok: bool) {
	if category>7 || (precision!=.Bits_24 && precision!=.Bits_53 && precision!=.Bits_64) { return 0,false }
	d :: i128(1)<<60
	x,p := i128(old),i128(positional_penalty)
	n: i128
	switch category {
	case 0:
		n = round_dyadic(x*(5*d/2),precision)
		n = round_dyadic(10*(p+25)*d+n,precision)
	case 1:
		n = round_dyadic(x*(d/2),precision)
		n = round_dyadic(5*(p+45)*d+n,precision)
	case 2:
		left := round_dyadic(3*p*d+418*d,precision)
		n = round_dyadic(x*149879795598890112,precision) // binary64 0.13
		n = round_dyadic(left+n,precision)
	case 3,4:
		coefficient := i128(2421135159674378752) // binary64 2.1
		if category==4 { coefficient=2594073385365405696 } // binary64 2.25
		n = round_dyadic(x*coefficient,precision)
		right := round_dyadic(p*(5*d/2),precision)
		n = round_dyadic(n+right,precision)
		n = round_dyadic(n+75*d,precision)
	case 5:
		n = round_dyadic(x*2075258708292324608,precision) // binary64 1.8
		n = round_dyadic(n+50*d,precision)
	case 6:
		n = round_dyadic(x*(7*d/2),precision)
	case 7:
		n = round_dyadic(x*893514166070306432,precision) // binary64 0.775
		n = round_dyadic(7*(p+30)*d+n,precision)
	}
	return transmute(i16)u16((n/d)&0xffff),true
}

derive_attributes :: proc(old: Derived_Attributes, positional_penalty: i16, precision: Precision) -> (result: Derived_Attributes, ok: bool) {
	categories:=DERIVED_CATEGORIES
	for &value,i in result {
		valid: bool
		value,valid=transform_derived(categories[i],old[i],positional_penalty,precision)
		if !valid { return {},false }
	}
	return result,true
}
