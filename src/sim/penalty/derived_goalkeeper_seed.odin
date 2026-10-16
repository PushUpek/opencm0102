package penalty

// 006EECBE..006EECE9. The caller retains this signed byte in BL.
derived_goalkeeper_seed :: proc(player0f:i8,p:Precision)->(seed:i8,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 if player0f>15 {return 20,true}
 // Original binary64 0.75 and 5 are exact; the full expression precedes __ftol.
 return i8((3*int(player0f)+20)/4),true
}
