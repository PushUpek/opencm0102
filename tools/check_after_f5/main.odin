package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
import rng "../../src/sim/random"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
signed :: proc(x:int)->i8 {return transmute(i8)u8(x&255)}
main :: proc() {
 if len(os.args)!=3 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 table_bytes,e2:=os.read_entire_file(os.args[2],context.allocator);if e2!=nil || len(table_bytes)!=51000*4 {os.exit(1)};defer delete(table_bytes)
 table:[51000]i32;for &v,i in table {v=transmute(i32)u32le(table_bytes[i*4:])}
 if len(data)!=3*3*32*8*256*156 {os.exit(2)}
 bit_values:=[12]u32{0,0x80000000,0x37800000,0xb7800000,0x3f800001,0xbf800001,0x41800001,0xc1800001,0x47800000,0xc7800000,0x4b000001,0xcb000001}
 ids:=[5]i32{0,15,16,17,2147483647}
 database:=[8]u8{0,8,9,127,128,255,9,8}
 qualities:=[8]i8{-128,9,10,14,15,16,127,-1}
 moods:=[8]i8{-76,-75,-26,-25,0,127,-128,14}
 ages:=[6]i8{-128,0,17,23,36,127}
 strengths:=[6]i16{3749,3750,3751,4000,32767,-32768}
 reputations:=[6]i16{3499,3500,3501,3750,32767,-32768}
 index,draws,wraps:=0,0,0
 for phase in 0..<3 {for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for profile in 0..<32 {for pattern in 0..<8 {for raw in 0..<256 {
  values:[34]f32;for &v,j in values {v=transmute(f32)bit_values[(raw+j+profile)%12]}
  input:=p.Working_After_F5_Input{staff_id=ids[profile%5],staff_limit=16,database_0a=database[pattern],staff_5b=qualities[profile%8],staff_5a=signed(raw*13+profile),age=ages[profile%6],has_link=pattern%4!=0,link_flags=0,link_44=moods[profile%8],has_other=pattern%3!=0,other_44=i8(15-raw%2),other_0b=strengths[raw%6],club_80=reputations[pattern%6]}
  if pattern%2!=0 {input.link_flags=0x40000}
  seed:=u32(raw)*2654435761+u32(profile)
  cursor:=(raw*199+profile*17)%51000;if raw%3==0 {cursor=50999}
  state:=rng.State{seed,cursor,seed&32767}
  result,ok:=p.working_after_f5_gate(values,input,precision)
  if phase>=1 && ok {result,ok=p.working_after_f5_random(result,input,&state,table[:],precision)}
  if phase>=2 && ok {result,ok=p.working_after_f5_other(result,input,precision)}
  if !ok {fmt.eprintf("Invalid phase=%d p=%d profile=%d pattern=%d raw=%d\n",phase,precision,profile,pattern,raw);os.exit(3)}
  for v,j in result.values {
   expected:=u32le(data[index:]);index+=4
   if transmute(u32)v!=expected {fmt.eprintf("Mismatch phase=%d p=%d profile=%d pattern=%d raw=%d offset=%x actual=%x expected=%x\n",phase,precision,profile,pattern,raw,0x71+j*4,transmute(u32)v,expected);os.exit(3)}
  }
  draw:i32=-2147483648;if result.random_drawn {draw=result.random_value;draws+=1;if state.index<cursor {wraps+=1}}
  observed:=[5]u32{u32(result.continues),state.crt,u32(state.index),state.bias,transmute(u32)draw}
  for value,part in observed {expected:=u32le(data[index:]);index+=4;if value!=expected {fmt.eprintf("State mismatch phase=%d p=%d profile=%d pattern=%d raw=%d part=%d actual=%x expected=%x\n",phase,precision,profile,pattern,raw,part,value,expected);os.exit(3)}}
 }}}}}
 if index!=len(data) {os.exit(2)}
 fmt.println(index/156,draws,wraps)
}
