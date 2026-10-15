package main
import "core:os"
import "core:fmt"
import p "../../src/sim/penalty"
input_bits :: proc(i:int,extended:bool)->u32 {
 if !extended || i<65536 {
  j:=i&16383
  switch i>>14 {case 0:return 0x41800000+u32(j);case 1:return 0x42000000-8192+u32(j);case 2:return 0x47800000-16383+u32(j);case:return 0x41800000+u32((u64(j)*1664525+1013904223)%0x6000001)}
 }
 j:=i-65536
 if j<12*65536 {band,raw:=j/65536,j%65536;return (u32(131+band)<<23)+u32(raw)*128+((u32(raw)*73)&127)}
 j-=12*65536
 if j<15*2049 {k:=1+j/2049;return transmute(u32)f32(16+k*k*k*k)+u32(j%2049)-1024}
 j-=15*2049
 x:=u32(j)+0x9e3779b9;x~=x>>16;x*=0x7feb352d;x~=x>>15;x*=0x846ca68b;x~=x>>16
 return 0x41800001+x%0x6000000
}
main :: proc() {
 if len(os.args)!=2 && len(os.args)!=3 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 extended:=len(os.args)==3 && os.args[2]=="extended"
 count:=65536;if extended {count=65536+12*65536+15*2049+131072}
 if len(data)!=3*count*2*4 {os.exit(2)}
 counts:[3]int;index:=0
 for prec,mode in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {for i in 0..<count {
  bits:=input_bits(i,extended)
  passive,pass_ok:=p.working_8d_power(transmute(f32)bits,false,prec)
  if !pass_ok || transmute(u32)passive!=bits {os.exit(4)}
  original_passive:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24
  if original_passive!=bits {os.exit(4)}
  index+=4
  expected:=u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24;index+=4
  value,ok:=p.working_8d_power(transmute(f32)bits,true,prec)
  if !ok {os.exit(4)}
  actual:=transmute(u32)value
  if actual!=expected {if counts[mode]<5 {fmt.printf("Mismatch p=%d i=%d bits=%x actual=%x expected=%x\n",prec,i,bits,actual,expected)};counts[mode]+=1}
 }}
 if counts[0]+counts[1]+counts[2]!=0 {fmt.eprintln(counts);os.exit(3)}
 for prec in ([3]p.Precision{.Bits_24,.Bits_53,.Bits_64}) {
  for b in ([5]u32{0,0x80000000,0x3f800000,0x417fffff,0x41800000}) {
   v,ok:=p.working_8d_power(transmute(f32)b,true,prec);if !ok || transmute(u32)v!=b {os.exit(5)}
  }
 }
 for b in ([4]u32{0xbf800000,0x47800001,0x7f800000,0x7fc00000}) {_,ok:=p.working_8d_power(transmute(f32)b,true,.Bits_53);if ok {os.exit(5)}}
 _,ok:=p.working_8d_power(20,true,p.Precision(12));if ok {os.exit(5)}
 fmt.println(index/4)
}
