package numeric

// Reachable 006C76A1..006C76BD, including 00945FF0 and __ftol.
// Caller has a nonnegative weighted count <3. Under masked exceptions,
// nearest-even PC24/53/64 the observed integral results are 2700/800/100.
// Only the consumed EAX result is reproduced; x87 transcendental residue
// is not exported or claimed to equal integer multiplication internally.
choice_power_bonus :: proc(count:u8,precision:Precision)->(value:i32,ok:bool) {
 if count>=3 || (precision!=.Bits_24 && precision!=.Bits_53 && precision!=.Bits_64) {return 0,false}
 base:=3-i32(count)
 return 100*base*base*base,true
}
