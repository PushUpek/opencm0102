package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
signed :: proc(v:int)->i8 {return transmute(i8)u8(v&255)}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*16*8*12*256*7 {os.exit(2)}
 floats:=[8]f32{0,0.0000152587890625,-0.0000152587890625,0.125,5.5,20,65536,-65536}
 bases:=[8]i16{-32768,-1,0,29,30,31,150,32767};index:=0
 for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for profile in 0..<16 {for path in 0..<8 {for cfg in 0..<12 {for raw in 0..<256 {
  modern:=path==0;staff_id:=i32(profile);if modern {staff_id=16}
  club_id:i32=42;if path==7 {club_id=90}
  first,second:=0,1;if path==3 {first = -1};if path==4 {second = -1}
  links:=[2]p.Refresh_Link{{42,u8(raw)},{42,u8(255-raw)}}
  if path==2||path==4||path==5 {links[0].club_id=7};if path==5 {links[1].club_id=8}
  h,valid:=p.refresh_link_adjustment(path!=6,staff_id,club_id,16,90,first,second,links[:],true,club_id)
  masks:=[4]u16{0,1,0x101,1}
  x:p.Refresh_Section_Input
  x.player_05=bases[profile%8];x.earlier=floats[profile%8];x.context_value=floats[(profile+3)%8]
  x.modern_record=modern;x.database_byte=u8(profile*17);x.field_100=signed(profile*29)
  x.player_21=signed(profile*19);x.field_17=signed(profile*17);x.field_118=signed(255-profile*13)
  x.field_119=signed(profile*31);x.correction=signed(profile*23);x.link_adjustment=h
  x.first_mask=masks[raw%4];x.has_record=true;x.has_competition=cfg!=1
  x.record_type=8;if cfg==0 {x.record_type=6}
  x.competition_value=12;if cfg==2 {x.competition_value=0};if cfg==9 {x.competition_value=32767};if cfg==11 {x.competition_value=40}
  x.staff_age=18
  switch cfg {case 3:x.staff_age=24;case 5:x.staff_age=19;case 6:x.staff_age=21;case 7:x.staff_age=22;case 8:x.staff_age=23;case 10:x.staff_age = -128}
  x.staff_5a=4;if cfg==11 {x.staff_5a=127}
  x.player_0f=0;if cfg==4 {x.player_0f=20}
  x.related_modern=cfg%2!=0
  strength:=int(x.staff_5a)*150
  if x.player_0f!=20 {if x.staff_age>21 {strength+=750} else if x.staff_age>18 {strength+=250}}
  strength=int(transmute(i16)u16(strength&65535));target:=int(transmute(i16)u16((int(x.competition_value)*500)&65535))
  deficits:=[8]int{0,1249,1250,1251,2499,2500,2501,4500}
  x.player_0d=transmute(i16)u16((target-strength-deficits[profile%8])&65535)
  x.player_07=transmute(i16)u16((profile*5309-32768)&65535);if profile==15 {x.player_07=32767}
  common,modifier,ok:=p.refresh_common_section(x,precision)
  expected:=transmute(i16)(u16(data[index])|u16(data[index+1])<<8)
  bits:=u32(data[index+2])|u32(data[index+3])<<8|u32(data[index+4])<<16|u32(data[index+5])<<24
  if !valid||!ok||common!=expected||transmute(u32)modifier!=bits||h!=transmute(i8)data[index+6] {fmt.eprintf("Mismatch precision=%d profile=%d path=%d raw=%d common=%d/%d modifier=%x/%x helper=%d/%d\n",precision,profile,path,raw,common,expected,transmute(u32)modifier,bits,h,transmute(i8)data[index+6]);os.exit(3)}
  index+=7
 }}}}}
 fmt.println(index/7)
}
