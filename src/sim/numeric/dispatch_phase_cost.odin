package numeric

// 007130BA..007130CF: consumed FTOL(pow(i8(phase),3)*-200), without FSTP64.
// Original CRT tested for all signed-byte inputs and both math flags.
// PC64 has sub-integer residues outside the explicitly validated game phases.
dispatch_phase_cost :: proc(phase:i8,p:Precision)->(i32,bool) {
 if p!=.Bits_24&&p!=.Bits_53&&p!=.Bits_64{return 0,false}
 if p==.Bits_64&&(phase< -1||phase>4){return 0,false}
 value:=i32(phase);cube:=value*value*value
 return sb_ftol(sb_mul(sb_int(cube),sb_int(-200),p)),true
}
