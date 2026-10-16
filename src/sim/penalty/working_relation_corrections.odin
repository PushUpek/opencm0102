package penalty

Working_Relation_Context :: struct {
 active:bool,
 relations:^Working_Relations,
 clubs,managers:[2]u32, // identity tokens, indexed by match side
 side:u8,
 staff59,staff5b:i8,
}
// 006EE745..006EEA75; phases stop after opponent club/manager, own club/manager.
working_relation_corrections :: proc(values:[34]f32,x:Working_Relation_Context,p:Precision,phase:int=4)->(r:[34]f32,ok:bool) {
 if p!=.Bits_24 && p!=.Bits_53 && p!=.Bits_64 {return {},false}
 if phase<1 || phase>4 || x.side>1 {return {},false}
 // Bound exponent differences for the exact dyadic addition accumulator.
 for value in values {b:=(transmute(u32)value)&0x7fffffff;if b!=0 && (b<0x2f800000 || b>0x4f800000) {return {},false}}
 r=values
 if !x.active {return r,true}
 side:=int(x.side);opponent:=1-side
 for stage in 0..<phase {
  if stage<2 {
   target:=x.clubs[opponent];positive:=Working_Relation_Group.Club_10;negative:=Working_Relation_Group.Club_04
   if stage==1 {target=x.managers[opponent];positive=.Manager_28;negative=.Manager_1C}
   if working_relation_matches(true,x.relations,target,positive) {
    wrc_adjust(&r,0xf5,rf_i(5),false,p)
    amount:=rf_mul(rf_i(25-int(x.staff5b)),rf_32(transmute(f32)u32(0x3e4ccccd)),p)
    wrc_adjust(&r,0x75,amount,false,p)
   } else if working_relation_matches(true,x.relations,target,negative) {
    amount:=rf_mul(rf_i(50-int(x.staff5b)-int(x.staff59)),rf_32(transmute(f32)u32(0x3dcccccd)),p)
    wrc_adjust(&r,0xf5,amount,true,p);wrc_adjust(&r,0x75,amount,true,p)
   }
  } else if stage==2 {
   if working_relation_matches(true,x.relations,x.clubs[side],.Club_04) {
    wrc_adjust(&r,0xf5,rf_i(5),false,p)
   } else if working_relation_matches(true,x.relations,x.clubs[side],.Club_10) {
    amount:=rf_mul(rf_i(25-int(x.staff5b)),rf_32(transmute(f32)u32(0x3e4ccccd)),p)
    wrc_adjust(&r,0xf5,amount,true,p)
   }
  } else {
   if working_relation_matches(true,x.relations,x.managers[side],.Manager_28) {
    amount:=rf_mul(rf_i(25-int(x.staff5b)),rf_32(transmute(f32)u32(0x3e4ccccd)),p)
    wrc_adjust(&r,0xf5,amount,true,p);wrc_adjust(&r,0xe1,amount,true,p)
   } else if working_relation_matches(true,x.relations,x.managers[side],.Manager_1C) {
    wrc_adjust(&r,0xf5,rf_i(5),false,p);wrc_adjust(&r,0xe1,rf_i(5),false,p)
   }
  }
 }
 return r,true
}
wrc_adjust :: proc(values:^[34]f32,offset:int,amount:Refresh_Dyadic,subtract:bool,p:Precision) {
 j:=(offset-0x71)/4;old:=values[j]
 // x87 nearest-even: -0 - +0 stays -0; -0 + +0 becomes +0.
 if subtract && amount.n==0 && transmute(u32)old==0x80000000 {return}
 result:=rf_add(rf_32(old),amount,p)
 if subtract {result=rf_sub(rf_32(old),amount,p)}
 values[j]=rf_store(result)
}
