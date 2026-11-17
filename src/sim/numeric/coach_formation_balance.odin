package numeric

Coach_Formation_Balance_Input :: struct {
 counts:[4]u32, // binary32: defenders, attacking midfield, forwards, defensive midfield
 bias:u64,
 sum,denominator:i32,
 style:u8,
 precision:Precision,
}

//006E060D..006E06BD, without the explicit-manager adjustments.
coach_formation_bias :: proc(weight:i16,metric:u64,precision:Precision)->(u64,bool){
 if precision!=.Bits_53||metric>>52&2047==2047{return 0,false}
 value:=sb_f64(metric)
 if sb_compare(value,sb_int(3))>0{value=sb_int(3)}
 w:=sb_int(i32(min(weight,i16(3000))))
 fallback:=sb_mul(sb_sub(sb_int(3000),w,precision),sb_int(5),precision)
 value=sb_add(sb_mul(value,w,precision),fallback,precision)
 value=coach_balance_mul(value,sb_f64(0x3F747AE147AE147B),precision)
 if value.mantissa==0{return u64(value.negative)<<63,true}
 return action_direction_double_bits(value),true
}

@(private)
coach_balance_mul :: proc(a,b:Shot_Binary,p:Precision)->Shot_Binary{
 value:=sb_mul(a,b,p)
 if value.mantissa==0{value.negative=a.negative!=b.negative}
 return value
}

//006E0A9A..006E0B81. Count inputs are actual half-integer slot totals.
// Original CRT exponent2 and this whole interval are checked together at
// the actual match PC53. PC64 CRT return residues are outside this domain.
coach_formation_balance :: proc(i:Coach_Formation_Balance_Input)->(u64,bool){
 pc:=i.precision
 if pc!=.Bits_53||i.denominator<2000{return 0,false}
 counts:[4]Shot_Binary
 for bits,j in i.counts{
  value,valid:=sb_f32(bits);if !valid||value.negative||sb_compare(value,sb_f64(0x4030800000000000))>0{return 0,false}
  twice:=sb_mul(value,sb_int(2),pc);if sb_compare(twice,sb_int(sb_ftol(twice)))!=0{return 0,false}
  counts[j]=value
 }
 bias:=sb_f64(i.bias);if i.bias&0x7fffffffffffffff==0{bias.negative=i.bias>>63!=0}
 magnitude:=bias;magnitude.negative=false
 if i.bias>>52&2047==2047||sb_compare(magnitude,sb_int(10000))>0||magnitude.mantissa!=0&&sb_compare(magnitude,sb_f64(0x3EB0C6F7A0B5ED8D))<0{return 0,false}
 d,m,a,left:=counts[0],counts[1],counts[2],counts[3]
 // Each square is exact in the half-integer input domain; keep original
 // addition/subtraction order after the four real CRT calls.
 value:=sb_mul(a,a,pc);value=sb_add(value,value,pc)
 value=sb_add(value,sb_mul(m,m,pc),pc)
 square:=sb_mul(d,d,pc);value=sb_sub(value,sb_add(square,square,pc),pc)
 value=sb_sub(value,sb_mul(left,left,pc),pc)
 value=sb_sub(sb_int(32),value,pc)
 difference:=sb_sub(d,a,pc)
 absolute:=sb_sub(difference,sb_mul(m,sb_f64(0x3FE0000000000000),pc),pc);absolute.negative=false
 value=sb_sub(value,sb_mul(sb_sub(difference,m,pc),absolute,pc),pc)
 balance:=sb_sub(sb_int(44),sb_mul(value,sb_f64(0x3FE999999999999A),pc),pc)
 factor:=sb_int(1)
 switch i.style{
 case 1:factor=sb_add(sb_mul(balance,sb_f64(0x3F8EB851EB851EB8),pc),sb_int(1),pc)
 case 3:factor=sb_sub(sb_int(1),sb_mul(balance,sb_f64(0x3F8EB851EB851EB8),pc),pc)
 case 4:factor=sb_sub(sb_int(1),sb_mul(balance,sb_f64(0x3F9999999999999A),pc),pc)
 }
 weighted:=coach_balance_mul(factor,bias,pc)
 ratio,valid:=sb_div(sb_int(i.sum),sb_int(i.denominator),pc);if !valid{return 0,false}
 result:=coach_balance_mul(ratio,weighted,pc)
 if result.mantissa==0{return u64(result.negative)<<63,true}
 return action_direction_double_bits(result),true
}
