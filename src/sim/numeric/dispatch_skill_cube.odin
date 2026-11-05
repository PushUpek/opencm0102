package numeric

// 00712EAF consumes the truncated sum, rather than storing the power itself.
// The fractional domain keeps a margin around integer transitions where a
// residue from the original CRT power can affect FTOL.
dispatch_skill_cube_bound :: proc(base:Shot_Binary,bonus,rank_delta:i32,allow_half,allow_fractional:bool)->(i32,bool){
 pc:=Precision.Bits_53
 if base.negative||sb_compare(base,sb_int(32))>0{return 0,false}
 scaled:=base
 if allow_half{scaled=sb_add(base,base,pc)}
 half_step:=sb_compare(scaled,sb_int(sb_ftol(scaled)))==0
 if !half_step&&!allow_fractional{return 0,false}
 value:=sb_add(sb_add(sb_power(base,3,pc),sb_int(bonus),pc),sb_int(rank_delta),pc)
 bound:=sb_ftol(value)
 if !half_step{
  if bound < -1048576||bound>1048576{return 0,false}
  fraction:=sb_sub(value,sb_int(bound),pc)
  fraction.negative=false
  margin:=sb_f64(0x3eb0000000000000) // 2^-20
  if sb_compare(fraction,margin)<=0||sb_compare(fraction,sb_sub(sb_int(1),margin,pc))>=0{return 0,false}
 }
 return bound,true
}
