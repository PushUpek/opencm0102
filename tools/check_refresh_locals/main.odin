package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
import d "../../src/legacy/date"
import m "../../src/legacy/match"
signed :: proc(v:int)->i8 {return transmute(i8)u8(v&255)}
word :: proc(v:int)->i16 {return transmute(i16)u16(v&65535)}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=3*32*4*256*14 {os.exit(2)}
 bases:=[8]i16{-32768,-1,0,29,30,31,150,32767}
 ages:=[14]i8{-128,0,17,18,19,20,21,22,23,24,31,35,36,127};qualities:=[8]i8{-128,-1,0,9,10,11,20,127}
 ids:[32]i32;rows:[132]m.Source_Row;index:=0
 for &id,j in ids {id=i32(j*101-500)}
 for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for profile in 0..<32 {for pattern in 0..<4 {for raw in 0..<256 {
  r:=&rows[3];r.target_id=ids[profile]
  for &v,slot in r.staff_indices {v = -1;if pattern==0&&slot==profile%20 {v=i32(profile)};if pattern==2&&(slot==profile%20||slot==19) {v=i32(profile)};if pattern==3&&slot==0 {v=0}}
  if pattern==3 {r.target_id=ids[0]}
  slot,valid:=m.select_source_slot({id=3},true,false,{16,100,5},rows[:],ids[:])
  j:=(profile%2)*20+int(slot)
  x:p.Refresh_Source_Input
  x.link_adjustment=i8(raw&15)-10;x.player_0d=bases[(profile+j)%8];x.club_80=word(profile*4703-32768)
  x.has_link=true;x.link_44=signed(profile*23);x.packed_4f=u8(raw)
  x.date_difference=d.difference({i16(profile*31),u16(2001+profile%3)},{i16(j*11),u16(1997+j%7)})
  x.player_2f=signed(raw)
  source,ok:=p.refresh_source(x,precision)
  mask:u16=0
  if int(slot)<11 {if (profile+j)%3==1 {mask=1} else if (profile+j)%3==2 {mask=0x101}}
  a,b,c,valid_float:=p.refresh_source_locals(source,word(profile*4003+j*1001),signed(profile*17+j*7),signed(profile*13+j*11),ages[(profile+j)%14],signed(profile*17+j),qualities[(profile+j)%8],x.date_difference,mask,precision)
  if !valid||!ok||!valid_float||slot!=transmute(i8)data[index]||source!=transmute(i8)data[index+1] {fmt.eprintf("Local source mismatch p=%d profile=%d pattern=%d raw=%d\n",precision,profile,pattern,raw);os.exit(3)}
  index+=2
  for value,part in ([3]f32{a,b,c}) {
   bits:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24
   if transmute(u32)value!=bits {fmt.eprintf("Local mismatch p=%d profile=%d pattern=%d raw=%d part=%d actual=%x expected=%x\n",precision,profile,pattern,raw,part,transmute(u32)value,bits);os.exit(3)}
   index+=4
  }
 }}}}
 if index!=len(data) {os.exit(2)}
 fmt.println(index/14)
}
