package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
import d "../../src/legacy/date"
signed :: proc(v:int)->i8 {return transmute(i8)u8(v&255)}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*16*7*16*256*17 {os.exit(2)}
 floats:=[8]f32{0,0.0000152587890625,-0.0000152587890625,0.125,5.5,20,65536,-65536}
 bases:=[8]i16{-32768,-1,0,29,30,31,150,32767};index:=0
 for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for profile in 0..<16 {for path in 0..<8 {if path!=6 {for raw in 0..<16 {for age in -128..<128 {
  modern:=path==0;staff_id:=i32(profile);if modern {staff_id=16}
  club_id:i32=42;if path==7 {club_id=90}
  first,second:=0,1;if path==3 {first = -1};if path==4 {second = -1}
  links:=[2]p.Refresh_Link{{42,u8(raw*17)},{42,u8(255-raw*17)}}
  if path==2||path==4||path==5 {links[0].club_id=7};if path==5 {links[1].club_id=8}
  h,valid:=p.refresh_link_adjustment(path!=6,staff_id,club_id,16,90,first,second,links[:],true,club_id)
  selected:=first
  if first>=0 && links[first].club_id!=club_id {selected=second;if second<0||links[second].club_id!=club_id {selected = -1}}
  if modern {selected = -1}
  x:p.Refresh_Source_Input
  x.link_adjustment=h;x.player_0d=bases[profile%8];x.club_80=transmute(i16)u16((profile*4703-32768)&65535)
  x.has_link=selected>=0
  if selected>=0 {x.packed_4f=links[selected].packed_4f;x.link_44=signed(profile*23);if selected==1 {x.link_44=signed(255-profile*13)}}
  x.modern_club=path==7;x.staff_22=u8(profile*17);x.player_2f=signed(raw*17)
  x.date_difference=d.difference({i16(profile*31),u16(2001+profile%3)},{i16(profile*17),u16(1995+profile%8)})
  actual,ok:=p.refresh_source(x,precision)
  qualities:=[8]i8{-128,-1,0,9,10,11,20,127}
  initial,adjusted,scaled,valid_float:=p.refresh_earlier(actual,i8(age),signed(profile*17),qualities[profile%8],x.date_difference,transmute(i16)u16((age*257)&65535),precision)
  if !valid||!ok||!valid_float||transmute(u8)actual!=data[index] {fmt.eprintf("Earlier source mismatch p=%d profile=%d path=%d raw=%d age=%d\n",precision,profile,path,raw,age);os.exit(3)}
  ctx,valid_ctx:=p.refresh_context_float(signed(profile*17),qualities[profile%8],0,u8(6+(profile%2)*2),0,13,scaled,u16(profile%2),precision)
  if !valid_ctx {fmt.eprintln("Generated context input rejected");os.exit(3)}
  index+=1
  for value,part in ([4]f32{initial,adjusted,scaled,ctx}) {
   bits:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24
   if transmute(u32)value!=bits {fmt.eprintf("Earlier mismatch p=%d profile=%d path=%d raw=%d age=%d part=%d actual=%x expected=%x\n",precision,profile,path,raw,age,part,transmute(u32)value,bits);os.exit(3)}
   index+=4
  }
 }}}}}}
 fmt.println(index/17)
}
