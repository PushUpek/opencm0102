package geometry
import r "../random"
import date "../../legacy/date"

Commentary_Actor_Input :: struct {
 player:[446]u8,code:i16,marked:u32,clock:i16,
 staff_present:bool,staff_id,staff_count,parent_id:i32,staff_date:date.Raw_Date,
 current:[8]u8,registry:[][23]u8,assist_self,assist_present:bool,
 role:u16,info11:i8,random:r.State,precision:r.Precision,
}
Commentary_Actor_Result :: struct {
 value:bool,flag_written:bool,random:r.State,draws:r.Draw_Trace,
 date7,date30:[8]u8,queries:u32,
}
@(private)
actor_year_leap :: proc(y:u16)->bool{return y%4==0&&(y%100!=0||y%400==0)}
// 0054C8E0 positive-delta path, including its unusual previous-year test.
actor_subtract_date :: proc(current:[8]u8,days:i16)->[8]u8{
 day:=i16(u16(current[0])|u16(current[1])<<8);year:=u16(current[2])|u16(current[3])<<8
 day=i16(u16(day)-u16(days))
 for day<0{previous:=year-1;day=i16(u16(day)+u16(actor_year_leap(previous)?366:365));year=previous}
 o:[8]u8;event_put16(o[:],0,u16(day));event_put16(o[:],2,year);event_put32(o[:],4,u32(actor_year_leap(year)));return o
}
@(private)
actor_compare_key :: proc(input_row:[23]u8,staff,parent:i32,kind:i16)->i32{
 row:=input_row;pairs:=[3][2]i32{{staff,i32(choice_u32_from_slice(row[:],8))},{parent,i32(choice_u32_from_slice(row[:],12))},{-1,i32(choice_u32_from_slice(row[:],19))}};for pair in pairs{if pair[0]!=pair[1]{return i32(u32(pair[0])-u32(pair[1]))}}
 return i32(kind)-i32(i16(u16(row[17])|u16(row[18])<<8))
}
@(private)
actor_query :: proc(i:^Commentary_Actor_Input,o:^Commentary_Actor_Result,kind:i16,threshold:[8]u8)->bool{
 o.queries+=1;staff:=i.staff_present?i.staff_id:i32(-1)
 // Exact CRT bsearch subdivision, not a linear search with different duplicates.
 first,count:=0,len(i.registry)
 for count>0{
  half:=(count-1)/2;at:=first+half;cmp:=actor_compare_key(i.registry[at],staff,i.parent_id,kind)
  if cmp==0{row:=i.registry[at];year:=u16(row[2])|u16(row[3])<<8;limit:=u16(threshold[2])|u16(threshold[3])<<8;return limit<year||limit==year&&i16(u16(threshold[0])|u16(threshold[1])<<8)<=i16(u16(row[0])|u16(row[1])<<8)}
  if cmp<0{count=half}else{first=at+1;count-=half+1}
 }
 return false
}
@(private)
actor_draw :: proc(i:^Commentary_Actor_Input,o:^Commentary_Actor_Result,table:[]i32,bound:i32,site:u32)->(i32,bool){return r.bounded_traced(&o.random,table,bound,i.precision,&o.draws,site)}
// Entire00717470 for initialized date globals, valid raw records and registry.
commentary_actor :: proc(input:Commentary_Actor_Input,table:[]i32)->(o:Commentary_Actor_Result,ok:bool){
 i:=input;if !r.valid(i.random,table,i.precision){return {},false};p:=i.player;o.random=i.random;o.date7=actor_subtract_date(i.current,7);o.date30=actor_subtract_date(i.current,30);ok=true
 if i.code<0x1f40||i.code>0x21e4||i.marked!=0||i.staff_present&&i.staff_id>=i.staff_count{return}
 elapsed:=i32(i.clock)/11-i32(i8(p[0x1f]));rating:=i32(choice_i16(p,0x35));threshold:=min(elapsed*33+4000,6500)
 eligible:=p[0xc]==0&&p[0x10]==0&&i8(p[0x17])<9&&p[3]<3
 switch i.code{
 case 0x219e,0x219f,0x21b4:
  first,last:=0,40
  if i.code==0x219e{if !eligible||rating>threshold{return}}else{
   site:=u32(0x7177d8);if i.code==0x21b4{site=0x717a22;first=40;last=60}else{last=30}
   d,v:=actor_draw(&i,&o,table,2000,site);if !v{return {},false};if rating<d+7000{return}
  }
  for kind in first..<last{if actor_query(&i,&o,i16(kind),o.date7){o.value=true;return}}
 case 0x21a0:
  if !i.staff_present{return {},false}
  current:=date.Raw_Date{day=i16(u16(i.current[0])|u16(i.current[1])<<8),year=u16(i.current[2])|u16(i.current[3])<<8}
  if date.difference(current,i.staff_date)<90{return};d,v:=actor_draw(&i,&o,table,2000,0x717847);if !v{return {},false};if rating<=d+7000{return}
  for &row in i.registry{if i32(choice_u32_from_slice(row[:],8))==i.staff_id&&row[16]==2{o.value=true;return}}
 case 0x21a1,0x21a2:
  if !i.assist_self||!i.assist_present{return};n:=i32(p[10])
  if i.code==0x21a1{
   if n<5||choice_i16(p,0x39)<=250{return};d,v:=actor_draw(&i,&o,table,6,0x7178ab);if !v{return {},false};if elapsed/n>=d+12{return}
  }else{
   if n==0||n>=3{return};d,v:=actor_draw(&i,&o,table,25,0x717924);if !v{return {},false};if i32(i.clock)/11<=d+50||elapsed/n<=30{return}
  };o.value=actor_query(&i,&o,0x52,o.date7)
 case 0x21b0,0x21b3:
  site:=u32(0x717990);if i.code==0x21b3{site=0x7179c4};d,v:=actor_draw(&i,&o,table,1000,site);if !v{return {},false};if rating<=d+8000{return};o.value=actor_query(&i,&o,i.code==0x21b0?0x34:0x33,i.code==0x21b0?o.date7:o.date30)
 case 0x21b1,0x21b2:
  if !eligible||rating>threshold{return};o.value=actor_query(&i,&o,i.code==0x21b1?0x34:0x33,i.code==0x21b1?o.date7:o.date30)
 case 0x21b5:
  d,v:=actor_draw(&i,&o,table,1000,0x717a78);if !v{return {},false};o.value=rating>d+8000&&p[0x30]!=0
 case 0x21b6:
  d,v:=actor_draw(&i,&o,table,2000,0x717ab8);if !v{return {},false};o.value=rating>d+7250&&p[0xc]==1&&elapsed>65&&p[0x30]!=0;o.flag_written=o.value
 case 0x21b7:o.value=p[0x30]!=0&&eligible&&elapsed>54&&rating<=threshold
 case 0x21b8:
  if rating>=6500{return};d,v:=actor_draw(&i,&o,table,3,0x717b4e);if !v{return {},false};if i32(p[0x14])<=d||i.role&4==0{return}
  d,v=actor_draw(&i,&o,table,4,0x717b81);if !v{return {},false};if i32(i.info11)<=d+15||p[0xc]!=0{return}
  d,v=actor_draw(&i,&o,table,6,0x717ba6);if !v{return {},false};if i32(i8(p[0x17]))>=d{return}
  d,v=actor_draw(&i,&o,table,50,0x717bc9);if !v{return {},false};o.value=elapsed>d+30
 case:o.value=true
 }
 return
}
