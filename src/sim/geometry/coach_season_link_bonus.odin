package geometry
import n "../numeric"

//006E5B79..006E5E12, bounded to the real008C7260 early-NULL arm.
// A set season flag remains unknown; no missing lookup result is assumed.
coach_season_link_bonus :: proc(input:Coach_Domestic_Score_Input,initial:i16)->(bonus:i32,ok:bool,cache_written:bool){
 i:=input;pc:=i.precision
 flags:=choice_u32_from_slice(i.link[:],0x45)
 if flags!=0 {
  constant,ceiling:=n.sb_f64(0x3FD999999999999A),n.sb_int(-5)
  if flags&0x2808!=0{constant=n.sb_f64(0x3FE5555555555555);ceiling=n.sb_int(-25)}
  value:=n.sb_mul(n.sb_int(i32(i8(i.link[0x44]))),constant,pc)
  if n.sb_compare(ceiling,value)<0{value=ceiling};bonus=n.sb_ftol(value)
 }
 state:=i.link[0x4F]>>4
 switch state {
 case 1,2,3:
  if state==1{bonus+=25}else if state==2{bonus+=15}else{
   if i.policy&0x800000!=0{bonus+=10}else{
    initial_percent:=i32(initial)/100
    value:=n.sb_mul(n.sb_int(initial_percent),n.sb_f64(0x4004000000000000),pc)
    value=n.sb_sub(value,n.sb_int(225),pc)
    value=n.sb_add(n.sb_int((i32(i8(i.link[0x3E]))-i32(i8(i.link[0x3F])))*5),value,pc)
    bonus+=n.sb_ftol(value)
   }
  }
  if i.policy&0x800000==0&&transmute(i32)choice_u32_from_slice(i.staff[:],0)<i.staff_limit{
   if !i.season_flags_known{return 0,false,false}
   if i.season_flags[0]&0x20!=0{
    if !i.season_table_known||len(i.season_table)%14!=0{return 0,false,false}
    id:=transmute(i32)choice_u32_from_slice(i.staff[:],0)
    for j in 0..<len(i.season_table)/14{
     key:=transmute(i32)choice_u32_from_slice(i.season_table,j*14)
     if key<0||(j>0&&key<transmute(i32)choice_u32_from_slice(i.season_table,(j-1)*14)){return 0,false,false}
    }
    low,high:=0,len(i.season_table)/14;found_idx:=-1
    for low<high{mid:=(low+high)/2;key:=transmute(i32)choice_u32_from_slice(i.season_table,mid*14);if key==id{found_idx=mid;break};if key<id{low=mid+1}else{high=mid}}
    if found_idx>=0{
     //004CF5A0 writes the first link cache before008C7560 qualification.
     if transmute(i32)choice_u32_from_slice(i.database_row[:],0)!=i.link_index||!i.nation76_known{return 0,false,false}
     cache_written=true
     if i.nation76==14{
      if !i.nationality_primary_known{return 0,false,false}
      eu:=i.nationality_primary7f==2||(i.nationality_ids_known&&i.nationality_primary_id==i.special_nationality_id)||(i.nationality_secondary_present&&i.nationality_secondary7f==2)
      if !eu{
       if !i.nationality_ids_known{return 0,false,false}
       //0053D740(staff,NULL)==0 and arg3==1 => 008C7560 returns1; 006E5D69..DA4 adds 50 - pct/2.
       row:=i.season_table[found_idx*14:][:14]
       w4:=i32(u16(row[4])|u16(row[5])<<8)
       w6:=i32(u16(row[6])|u16(row[7])<<8)
       total:=w4+w6
       pct:=i8(0)
       if total!=0{pct=i8((w4*100)/total)}
       if total==0||pct<70{bonus+=50-i32(pct)/2}
      }
     }
    }
   }
  }
 case 7:bonus-=20
 }
 if i.live_present{
  fraction:=n.sb_mul(n.sb_int(i32(i.clock)),n.sb_f64(0x3F4B4E81B4E81B4F),pc)
  bonus=n.sb_ftol(n.sb_mul(n.sb_sub(n.sb_int(1),fraction,pc),n.sb_int(bonus),pc))
 }
 return bonus,true,cache_written
}
