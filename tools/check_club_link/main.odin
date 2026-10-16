package main
import "core:os"
import "core:fmt"
import m "../../src/legacy/match"
import p "../../src/sim/penalty"
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=16*4*4*256*16 {os.exit(2)};index:=0
 ids:=[4]i32{3,89,90,95};staffids:=[4]i32{0,15,16,127};clubids:[132]i32;for &id,i in clubids {id=i32(i)}
 for path in 0..<16 {for profile in 0..<4 {for si in 0..<4 {for raw in 0..<256 {
  id:=ids[profile];first:i32=0;second:i32=1;if path==9 {first = -1};if path==10 {second = -1};if path==11 {second = -2};if path==15 {second=99}
  a,b:i32=4,4;if path==0||path==4||path==15 {a=id};if path==1||path==4 {b=id};if path==2||path==6||path==7||path==8||path==10||path==11||(path>=12&&path<=14) {a=2};if path==3 {b=2}
  links:=[2]p.Refresh_Link{{a,u8(raw)},{b,u8(255-raw)}};rows:[16]m.Club_Link_Range;for &r in rows {r={first,second}}
  aliases:[82]m.Club_Alias_Pair;for &pair,i in aliases {pair={u32(1000+i*2),u32(1001+i*2)}}
  aliases[0]={2,transmute(u32)id};if path==6 {aliases[0]={transmute(u32)id,2}};if path==7 {aliases[0].source=0xffffffff};if path==8 {aliases[0].source=0xfffffffe}
  db:=m.Club_Link_Database{16,rows[:],links[:],clubids[:],{11,22,33},aliases[:]}
  club:=m.Club_Alias_Record{id=transmute(u32)id,has_country=path!=14,country=11,flag244=u8(1+(raw%3)*127)};if path==12 {club.country=44};if path==13 {club.flag244=0}
  flag:=club.flag244;cp:=&club;if raw/64==1 {cp=nil}
  selected,ok:=m.lookup_club_link(&db,raw/64!=0,staffids[si],cp);after_lookup:=club.flag244;club.flag244=flag
  adjustment,valid:=m.club_link_adjustment(&db,staffids[si],cp,{16,100,5});if !ok||!valid {fmt.eprintf("Invalid link path=%d profile=%d si=%d raw=%d\n",path,profile,si,raw);os.exit(3)}
  for value,j in ([4]u32{transmute(u32)i32(selected),u32(after_lookup),transmute(u32)i32(adjustment),u32(club.flag244)}) {expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4;if value!=expected {fmt.eprintf("Link mismatch path=%d profile=%d si=%d raw=%d part=%d actual=%x expected=%x\n",path,profile,si,raw,j,value,expected);os.exit(4)}}
 }}}}
 fmt.println(index/16)
}
