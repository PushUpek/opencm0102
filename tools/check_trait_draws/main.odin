package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
import rng "../../src/sim/random"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=3 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 tb,e2:=os.read_entire_file(os.args[2],context.allocator);if e2!=nil || len(tb)!=204000 {os.exit(1)};defer delete(tb)
 table:[51000]i32;for &v,i in table {v=transmute(i32)u32le(tb[i*4:])}
 if len(data)!=2*3*32*8*256*168 {os.exit(2)}
 flags_list:=[8]u32{0,0x20000,0x40,0x20040,0x40000,0x60040,0x60000,0x40040}
 a_values:=[8]i8{-128,4,5,19,20,24,25,127};b_values:=[8]i8{-128,5,6,127,1,0,9,10};d_values:=[4]i8{-128,9,10,127}
 strengths:=[6]i16{-32768,5249,5250,5251,32767,0}
 bits:=[12]u32{0,0x80000000,0x37800000,0xb7800000,0x3f800001,0xbf800001,0x41800001,0xc1800001,0x47800000,0xc7800000,0x4b000001,0xcb000001}
 index,draws,fast,wraps,double_draws:=0,0,0,0,0
 for phase in 1..=2 {for precision in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for profile in 0..<32 {for pattern in 0..<8 {for raw in 0..<256 {
  values:[34]f32;for &v,j in values {v=transmute(f32)bits[(raw+j+profile)%12]}
  a,b,d:=a_values[raw%8],b_values[profile%8],d_values[pattern%4];flags:=flags_list[pattern]
  other:=(a<5 && b<6 && d<10 && flags&0x20040!=0)||raw%2!=0
  input:=p.Working_Trait_Input{active=true,flags=flags,staff5a=a,staff5b=b,staff5d=d,has_other=other,other0d=strengths[(raw/8)%6]}
  seed:=u32(raw)*2654435761+u32(profile);cursor:=(raw*199+profile*17)%51000
  switch raw%4 {case 0:cursor=50999;case 1:cursor=50998;case 2:cursor=0}
  state:=rng.State{seed,cursor,seed&32767}
  result,ok:=p.working_trait_draws(values,input,&state,table[:],precision,phase)
  if !ok {fmt.eprintf("Invalid phase=%d profile=%d pattern=%d raw=%d\n",phase,profile,pattern,raw);os.exit(3)}
  for value,j in result.values {expected:=u32le(data[index:]);index+=4;if transmute(u32)value!=expected {fmt.eprintf("Trait mismatch phase=%d p=%d profile=%d pattern=%d raw=%d offset=%x actual=%x expected=%x\n",phase,precision,profile,pattern,raw,0x71+j*4,transmute(u32)value,expected);os.exit(3)}}
  actual:=[8]u32{state.crt,u32(state.index),state.bias,u32(result.draw_count),u32(result.draw_bounds[0]),u32(result.draw_bounds[1]),transmute(u32)result.draw_values[0],transmute(u32)result.draw_values[1]}
  for value,j in actual {expected:=u32le(data[index:]);index+=4;if value!=expected {fmt.eprintf("Trait state mismatch phase=%d p=%d profile=%d pattern=%d raw=%d part=%d actual=%x expected=%x\n",phase,precision,profile,pattern,raw,j,value,expected);os.exit(3)}}
  draws+=int(result.draw_count);fast+=int(result.fast_count)
  if result.draw_count==2 {double_draws+=1}
  if result.draw_count!=0 && state.index<cursor {wraps+=1}
 }}}}}
 fmt.println(index/168,draws,fast,wraps,double_draws)
}
