package penalty
Working_D5_Input :: struct {skill3c:i8,competition_matches:bool,category:i16}
working_d5_attribute :: proc(x:Working_D5_Input,age,mode:i8,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 offset:f64=7
 if age>38 {offset=2.25} else if age>35 {offset=4.75} else if age>33 {offset=5.75}
 else if age<20 {offset=6.75} else if age<24 {offset=7.25} else if age<30 {offset=7.5}
 n:=rf_add(rf_mul(rf_i(int(x.skill3c)),rf_64(0.65),p),rf_64(offset),p)
 value=rf_store(n)
 deduction:f64=0;if mode==1 {deduction=0.5} else if mode==8 {deduction=0.75} else if mode==32 {deduction=0.25}
 if deduction!=0 {value=rf_store(rf_sub(rf_32(value),rf_64(deduction),p))}
 if age<32 && x.competition_matches {
  bonus:f64=0;if x.category<5 {bonus=1.25} else if x.category<9 {bonus=1}
  if bonus!=0 {value=rf_store(rf_add(rf_32(value),rf_64(bonus),p))}
 }
 return value,true
}
