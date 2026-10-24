package numeric

// 0071004F..007100AB: original f32 1.05 (0x3F866666), retained PC
// product across its first f32 store, then the staff floor and upper100 cap.
action_post_energy :: proc(raw:u32,staff5d:i8,p:Precision)->(u32,bool){
 a:=raw&0x7fffffff
 if a!=0&&(a<0x37800000||a>0x459c4000){return 0,false}
 v,ok:=action_loop_load(raw);if !ok{return 0,false}
 if p!=.Bits_24&&p!=.Bits_53&&p!=.Bits_64{return 0,false}
 coefficient,_:=sb_f32(0x3f866666)
 v=action_loop_mul(v,coefficient,p)
 minimum:=sb_int((25-i32(staff5d))*2)
 if sb_compare(v,minimum)<=0{v=minimum}
 if sb_compare(v,sb_int(100))>0{v=sb_int(100)}
 return action_risk_store(v)
}
