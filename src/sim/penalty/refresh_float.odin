package penalty
import "core:math/bits"

// Bounded exact dyadic arithmetic for this fragment, with explicit x87 rounding.
Refresh_Dyadic :: struct {n:i128,e:int}
rf_normalize :: proc(v:Refresh_Dyadic)->Refresh_Dyadic {
 r:=v
 if r.n==0 {return {}}
 for r.n%2==0 {r.n/=2;r.e+=1}
 return r
}
rf_round :: proc(v:Refresh_Dyadic,p:Precision)->Refresh_Dyadic {return rf_normalize({round_dyadic(v.n,p),v.e})}
rf_i :: proc(v:int)->Refresh_Dyadic {return rf_normalize({i128(v),0})}
rf_32 :: proc(v:f32)->Refresh_Dyadic {
 b:=transmute(u32)v;n:=i128((b&0x7fffff)|0x800000);e:=int((b>>23)&255)-150
 if b&0x7fffffff==0 {return {}}
 if b>>31!=0 {n = -n}
 return rf_normalize({n,e})
}
rf_64 :: proc(v:f64)->Refresh_Dyadic {
 b:=transmute(u64)v;n:=i128((b&0xfffffffffffff)|0x10000000000000);e:=int((b>>52)&2047)-1075
 if b&0x7fffffffffffffff==0 {return {}}
 if b>>63!=0 {n = -n}
 return rf_normalize({n,e})
}
rf_add :: proc(a,b:Refresh_Dyadic,p:Precision)->Refresh_Dyadic {
 if a.n==0 {return rf_round(b,p)}
 if b.n==0 {return rf_round(a,p)}
 e:=min(a.e,b.e)
 return rf_round({(a.n<<uint(a.e-e))+(b.n<<uint(b.e-e)),e},p)
}
rf_sub :: proc(a,b:Refresh_Dyadic,p:Precision)->Refresh_Dyadic {return rf_add(a,{-b.n,b.e},p)}
rf_mul :: proc(a,b:Refresh_Dyadic,p:Precision)->Refresh_Dyadic {return rf_round({a.n*b.n,a.e+b.e},p)}
rf_div :: proc(a,b:Refresh_Dyadic,p:Precision)->Refresh_Dyadic {
 if a.n==0 {return {}}
 n,d:=u128(abs(a.n)),u128(abs(b.n))
 k:=int(bits.leading_zeros(d))-int(bits.leading_zeros(n))
 if k>=0 {if n<d<<uint(k) {k-=1}} else {if n<<uint(-k)<d {k-=1}}
 shift:=int(p)-1-k
 if shift>=0 {n<<=uint(shift)} else {d<<=uint(-shift)}
 q,rem:=n/d,n%d
 if rem>d-rem || (rem==d-rem && q&1!=0) {q+=1}
 signed:=i128(q)
 if (a.n<0)!=(b.n<0) {signed = -signed}
 return rf_normalize({signed,a.e-b.e-shift})
}
rf_store :: proc(a:Refresh_Dyadic)->f32 {
 v:=rf_round(a,.Bits_24);x:=f64(v.n)
 for i in 0..<abs(v.e) {if v.e<0 {x/=2} else {x*=2}}
 return f32(x)
}

// 0x006EC4CD..0x006EC646 produces local float [ESP+0x1C].
// Earlier local [ESP+0x18] is supplied by the caller; it is not local +0x14.
refresh_context_float :: proc(counter,staff_5b,player_2c:i8,record_type:u8,match_phase:u8,
 competition_value:i16,earlier:f32,first_mask:u16,p:Precision)->(value:f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return 0,false}
 // Bound the exact arithmetic domain; upstream generation remains separate.
 if !rc_float_valid(earlier) {return 0,false}
 if counter==0 {return 0,true}
 special:=record_type==8 || record_type==10
 n:=rf_add(rf_i(int(counter)),rf_i(10),p)
 n=rf_mul(n,rf_32(transmute(f32)u32(0x3fa66666)),p)
 offset:=rf_64(2.5)
 if special {offset=rf_64(3.5)}
 n=rf_add(n,offset,p)
 n=rf_sub(n,rf_mul(rf_i(int(staff_5b)-10),rf_64(transmute(f64)u64(0x3fc5555555555555)),p),p)
 n=rf_sub(n,rf_mul(rf_i(int(player_2c)-10),rf_64(0.25),p),p)
 n=rf_sub(n,rf_mul(rf_32(earlier),rf_64(0.5),p),p)
 if !special {
  denom:=rf_32(transmute(f32)u32(0x3faccccd))
  if match_phase==0 && competition_value>12 {
   denom=rf_mul(rf_i(int(competition_value)-10),rf_32(transmute(f32)u32(0x3d2aaaab)),p)
   denom=rf_add(denom,rf_32(transmute(f32)u32(0x3faccccd)),p)
  }
  n=rf_div(n,denom,p)
 }
 head:=rf_add(rf_i(int(counter)/2),rf_64(2.5),p)
 n=rf_add(head,n,p)
 n=rf_add(n,n,p)
 value=rf_store(n)
 if first_mask==1 {value=rf_store(rf_mul(rf_32(value),rf_32(transmute(f32)u32(0x3f06bca2)),p))}
 if value<1 {value=1}
 return value,true
}
