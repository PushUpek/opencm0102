package main
import "core:os"
import "core:fmt"
import m "../../src/legacy/match"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=83*2*15*16*16 {os.exit(2)}
 flags:=[4]u8{0,1,128,255};index:=0
 for entry in 0..<83 {for side in 0..<2 {for profile in 0..<15 {for control in 0..<16 {
  pairs:[82]m.Club_Alias_Pair;for &pair,i in pairs {pair={u32(1000+i*2),u32(1001+i*2)}}
  selected:=entry%82
  switch profile {
  case 4:for &pair in pairs {pair.source=777}
  case 5:for &pair in pairs {pair.target=777}
  case 6:pairs[selected].target=0xffffffff
  case 7:pairs[selected].target=0xfffffffe
  case 8:pairs[selected].source=0xffffffff
  case 9:pairs[selected].source=0xfffffffe
  case 10:for &pair in pairs {pair={777,777}}
  case 11:pairs[selected].target=0
  case 12:pairs[selected].source=0
  }
  club:=m.Club_Alias_Record{has_country=profile!=1,country=i32(11+(profile%3)*11),flag244=flags[control%4]}
  club.id=pairs[selected].source;if side==1 {club.id=pairs[selected].target};if entry==82 {club.id=9000}
  if profile==2 {club.country=44};if profile==3 {club.flag244=0}
  direction:i32=123456;out:=&direction;if control&8==0 {out=nil}
  result,ok:=m.club_alias(&club,{11,22,33},pairs[:],out,control&4!=0);if !ok {os.exit(3)}
  for value,j in ([4]u32{u32(result.present),result.index,u32(club.flag244),transmute(u32)direction}) {
   expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
   if value!=expected {fmt.eprintf("Alias mismatch entry=%d side=%d profile=%d control=%d part=%d actual=%x expected=%x\n",entry,side,profile,control,j,value,expected);os.exit(4)}
  }
 }}}}
 fmt.println(index/16)
}
