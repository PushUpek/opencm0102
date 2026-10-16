package main
import "core:os"
import "core:fmt"
import m "../../src/legacy/match"
import p "../../src/sim/penalty"
import d "../../src/legacy/date"
word :: proc(data:[]u8,off:int)->i16 {return transmute(i16)(u16(data[off])|u16(data[off+1])<<8)}
integer :: proc(data:[]u8,off:int)->i32 {return transmute(i32)(u32(data[off])|u32(data[off+1])<<8|u32(data[off+2])<<16|u32(data[off+3])<<24)}
main :: proc() {
 if len(os.args)!=3 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 output,f:=os.read_entire_file(os.args[2],context.allocator);if f!=nil {os.exit(1)};defer delete(output)
 if len(data)<20 {os.exit(2)}
 limits:=m.Source_Limits{integer(data,0),integer(data,4),integer(data,8)}
 count:=int(integer(data,16));if count!=31 || len(data)!=20+count*(110+70+581+446+79+160) || len(output)!=count*18 {os.exit(2)}
 today:=d.Raw_Date{word(data,12),transmute(u16)word(data,14)}
 rows:=make([]m.Club_Link_Range,int(limits.staff));defer delete(rows)
 cursor,out:=20,0
 for c in 0..<count {
  staff:=data[cursor:cursor+110];cursor+=110
  player:=data[cursor:cursor+70];cursor+=70
  club_bytes:=data[cursor:cursor+581];cursor+=581
  cursor+=446
  raw_row:=data[cursor:cursor+79];cursor+=79
  raw_links:=data[cursor:cursor+160];cursor+=160
  staff_id:=integer(staff,0);club_id:=integer(club_bytes,0)
  if staff_id<limits.staff {rows[staff_id]={integer(raw_row,0),integer(raw_row,4)}}
  links:=[2]p.Refresh_Link{{integer(raw_links,4),raw_links[79]},{integer(raw_links,84),raw_links[159]}}
  db:=m.Club_Link_Database{staff_limit=limits.staff,staff_rows=rows,links=links[:]}
  for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {
   club:=m.Club_Alias_Record{id=transmute(u32)club_id,flag244=club_bytes[0x244]}
   selected,valid:=m.lookup_club_link(&db,true,staff_id,&club)
   adjustment,adjust_valid:=m.club_link_adjustment(&db,staff_id,&club,limits)
   x:=p.Refresh_Source_Input{link_adjustment=adjustment,player_0d=word(player,0xd),club_80=word(club_bytes,0x80),has_link=selected>=0,modern_club=club_id>=limits.clubs-2*limits.extra_clubs,staff_22=staff[0x22],date_difference=d.difference(today,{word(staff,0x3e),transmute(u16)word(staff,0x40)}),player_2f=transmute(i8)player[0x2f]}
   if selected>=0 {x.link_44=transmute(i8)raw_links[selected*80+0x44];x.packed_4f=raw_links[selected*80+0x4f]}
   source,ok:=p.refresh_source(x,precision)
   if !valid || !adjust_valid || !ok || i32(selected)!=integer(output,out) || adjustment!=transmute(i8)output[out+4] || source!=transmute(i8)output[out+5] {
    fmt.eprintf("Live source mismatch case=%d precision=%d link=%d/%d adjustment=%d/%d source=%d/%d\n",c,precision,selected,integer(output,out),adjustment,transmute(i8)output[out+4],source,transmute(i8)output[out+5]);os.exit(3)
   }
   out+=6
  }
 }
 fmt.println("cases=93 comparisons=279 mismatches=0")
}
