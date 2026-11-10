package records
import n "../numeric"

Coach_Tactical_Score_Input :: struct {
 attributes:[70]u8,
 score:i32,
 policy:u32,
 options:u64,
 slot_options:u8,
 team_options:u32,
 precision:n.Precision,
}
// Complete006E4321..006E4860. Keep the original ordered option tests.
coach_tactical_score :: proc(i:Coach_Tactical_Score_Input)->(i32,bool) {
 pc:=i.precision;if pc!=.Bits_24&&pc!=.Bits_53&&pc!=.Bits_64{return 0,false}
 score:=i.score;if i.policy&0x8000==0{return score,true}
 a:=i.attributes;opts:=i.options;slot:=i.slot_options;team:=i.team_options
 if opts&4!=0||(opts&1!=0&&team&2!=0){
  score+=i32(i8(a[0x37]))/7-coach_tactical_term(i32(i8(a[0x40]))-10,0xBFE5555555555555,pc)
 }else if opts&8!=0||(opts&1!=0&&team&4!=0){
  score+=coach_tactical_term(i32(i8(a[0x36]))-10,0x3FD999999999999A,pc)-coach_tactical_term(i32(i8(a[0x3C]))-10,0xBFD999999999999A,pc)-coach_tactical_term(i32(i8(a[0x2E]))-10,0xBFD999999999999A,pc)
 }else if opts&0x10!=0||(opts&1!=0&&team&8!=0){
  score+=coach_tactical_term(i32(i8(a[0x36]))-10,0x3FE5555555555555,pc)-coach_tactical_term(i32(i8(a[0x3C]))-10,0xBFE5555555555555,pc)-coach_tactical_term(i32(i8(a[0x2E]))-10,0xBFE5555555555555,pc)
 }
 if opts&0x8000!=0||(opts&0x2000!=0&&team&0x100!=0){
  x:=i32(i8(a[0x3C]))-15;y:=i32(i8(a[0x44]))-15
  score+=i32(i8(a[0x1E]))/10+coach_tactical_term(abs(y)*y,0x3FD999999999999A,pc)-coach_tactical_term(abs(x)*x,0xBFD999999999999A,pc)
 }else if slot&1!=0{
  score+=i32(i8(a[0x33]))/12+i32(i8(a[0x43]))/12-coach_tactical_term(i32(i8(a[0x28]))-10,0xBFE5555555555555,pc)
 }
 if slot&2!=0{score+=i32(i8(a[0x39]))/7}else if slot&4!=0{score+=i32(i8(a[0x32]))/7}
 if opts&0x40!=0{score+=coach_tactical_term(i32(i8(a[0x3B]))-20,0x3FD2492492492492,pc)
 }else if opts&0x100!=0{score+=coach_tactical_term(i32(i8(a[0x30]))-20,0x3FD2492492492492,pc)}
 if opts&0x200000!=0{score+=i32(i8(a[0x1A]))-20+i32(i8(a[0x33]))/9+i32(i8(a[0x43]))/10}
 if opts&0x20000!=0{score+=(i32(i8(a[0x2E]))-10)/4}else if opts&0x40000000!=0{score+=(10-i32(i8(a[0x2E])))/4}
 if opts&0x80000000!=0{score+=(10-i32(i8(a[0x2E])))/4}else if opts&0x80000!=0{score+=(i32(i8(a[0x2E]))-10)/4}
 if opts&0x800000!=0{score+=i32(i8(a[0x27]))/15+i32(i8(a[0x43]))/15+(i32(i8(a[0x3C]))-10)/2}
 if opts&0x2000000!=0{score+=i32(i8(a[0x26]))/7}
 if opts&0x8000000!=0{score+=(i32(i8(a[0x3D]))-10)/2+(i32(i8(a[0x40]))-10)/3}
 if opts&0x20000000!=0{score+=i32(i8(a[0x27]))/14+i32(i8(a[0x31]))/14+(i32(i8(a[0x28]))-10)/2}
 return score,true
}

@(private)
coach_tactical_term :: proc(value:i32,bits:u64,pc:n.Precision)->i32{return n.sb_ftol(n.sb_mul(n.sb_int(value),n.sb_f64(bits),pc))}
