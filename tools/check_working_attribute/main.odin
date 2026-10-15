package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
import m "../../src/legacy/match"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*16*16*256*8 {os.exit(2)}
 commons:=[7]i16{-32768,-1,0,150,151,32766,32767}
 words:=[16]i16{-32768,-256,-128,-1,0,1,10,20,40,100,127,128,255,256,32766,32767}
 ages:=[5]i8{-128,0,36,37,127}
 mods:=[8]f32{0,0.0000152587890625,-0.0000152587890625,0.125,5.5,20,65536,-65536}
 index:=0;states:[32]m.Human_Control_State
 for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for profile in 0..<16 {for path in 0..<16 {for raw in 0..<256 {
  side:=profile%2;slot:=profile%11;if path==13 {slot = -1} else if path==14 {slot=11} else if path==15 {slot=127}
  present:=path!=0 && path!=7 && path<13
  id:=16;if path==1 {id=15} else if path==8 {id = -1} else if path==4 || path==12 {id=17} else if path==5 || path==11 {id=47} else if path==6 {id=32} else if path==9 {id=31}
  ex,bl:i32
  if path==3 {ex=1} else if path==5 {ex = -1} else if path==9 {ex = -2147483648}
  if path==4 {bl=1} else if path==5 {bl = -1}
  if id>=16 {states[id-16]={ex,bl}}
  club_id:i32=3;if path==10 {club_id=95} else if path==11 {club_id=99}
  x:m.Working_Attribute_Input
  x.common=commons[profile%7];x.skill=transmute(i8)u8(raw);x.age=ages[profile%5];x.modifier=mods[profile%8]
  x.clubs[side]={id=club_id,has_human=present,human_staff_id=i32(id)};x.clubs[1-side]={id=4}
  x.limits={32,100,5};x.human_states=states[:];x.player={slot=i8(slot),side=i8(side)}
  positions:m.Position_Context
  for s in 0..<2 {
   j:=profile;if s!=side {j=15-profile}
   byte:=raw;if s==side {byte=255-raw}
   x.managers[s]={present=!(s==side && (path==7 || path==8)),field_04=words[j],field_21=transmute(i8)u8(byte)}
   for i in 0..<11 {mask:=u16(raw+(profile<<8));if s!=side {mask=~mask};positions.tactics[s].first[i]=mask}
  }
  actual,high,ok:=m.working_attribute_7d(&x,&positions,precision)
  expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  flag:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  if !ok || transmute(u32)actual!=expected || u32(high)!=flag {fmt.eprintf("Working attribute mismatch p=%d profile=%d path=%d raw=%d actual=%x expected=%x high=%v flag=%d\n",precision,profile,path,raw,transmute(u32)actual,expected,high,flag);os.exit(3)}
 }}}}
 fmt.println(index/8)
}
