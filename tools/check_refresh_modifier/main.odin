package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
signed :: proc(v:int)->i8 {return transmute(i8)u8(v&255)}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*16*8*256*7 {os.exit(2)}
 floats:=[8]f32{0,0.0000152587890625,-0.0000152587890625,0.125,5.5,20,65536,-65536}
 bases:=[8]i16{-32768,-1,0,29,30,31,150,32767};index:=0
 for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for profile in 0..<16 {for path in 0..<8 {for raw in 0..<256 {
  modern:=path==0;staff_id:=i32(profile);if modern {staff_id=16}
  club_id:i32=42;if path==7 {club_id=90}
  first,second:=0,1;if path==3 {first = -1};if path==4 {second = -1}
  links:=[2]p.Refresh_Link{{42,u8(raw)},{42,u8(255-raw)}}
  if path==2||path==4||path==5 {links[0].club_id=7};if path==5 {links[1].club_id=8}
  h,valid:=p.refresh_link_adjustment(path!=6,staff_id,club_id,16,90,first,second,links[:],true,club_id)
  common,modifier,ok:=p.refresh_initial_modifier(bases[profile%8],floats[profile%8],floats[(profile+3)%8],modern,u8(profile*17),signed(profile*29),signed(profile*19),signed(profile*17),signed(255-profile*13),signed(profile*31),signed(profile*23),h,precision)
  expected:=transmute(i16)(u16(data[index])|u16(data[index+1])<<8)
  bits:=u32(data[index+2])|u32(data[index+3])<<8|u32(data[index+4])<<16|u32(data[index+5])<<24
  if !valid||!ok||common!=expected||transmute(u32)modifier!=bits||h!=transmute(i8)data[index+6] {fmt.eprintf("Mismatch precision=%d profile=%d path=%d raw=%d common=%d/%d modifier=%x/%x helper=%d/%d\n",precision,profile,path,raw,common,expected,transmute(u32)modifier,bits,h,transmute(i8)data[index+6]);os.exit(3)}
  index+=7
 }}}}
 fmt.println(index/7)
}
