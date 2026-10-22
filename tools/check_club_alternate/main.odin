package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=16+82*8+1312*72||u32le(raw)!=0x31544143||u32le(raw[4:])!=1312||u32le(raw[8:])!=72||u32le(raw[12:])!=82 {os.exit(2)}
 baseline:[82]r.Club_Alternate_Pair
 for j in 0..<82 {baseline[j]={u32le(raw[16+j*8:]),u32le(raw[20+j*8:])}}
 for k in 0..<1312 {
  b:=raw[672+k*72:];pairs:=baseline;selected:=int(u32le(b[4:]));profile:=u32le(b[8:]);if selected>=82 {os.exit(3)}
  pairs[selected]={u32le(b[36:]),u32le(b[40:])}
  if profile==14&&selected>0 {pairs[selected-1]={0,0}}
  out:=r.club_alternate(u32le(b[12:]),u32le(b[16:])!=0,u32le(b[20:]),{100,101,102},u32le(b[24:]),u8(u32le(b[28:])),u32le(b[32:]),pairs[:])
  if u32le(b)!=u32(k)||out.direction!=u32le(b[44:])||u32(out.flag)!=u32le(b[48:])||u32(out.found)!=u32le(b[52:])||out.offset!=u32le(b[56:]) {fmt.eprintf("alternate mismatch %d\n",k);os.exit(3)}
  if u32le(b[60:])!=0 {
   root_manager:u32;if profile==15 {root_manager=2}
   targets:=[2]u32{1,2}
   token,flag,ok:=r.club_alternate_resolve(u32le(b[12:]),u32le(b[16:])!=0,u32le(b[20:]),{100,101,102},u8(u32le(b[28:])),pairs[:],root_manager,targets[:],8,32)
   if !ok||token!=u32le(b[64:])||u32(flag)!=u32le(b[68:]) {fmt.eprintf("resolver mismatch %d\n",k);os.exit(3)}
  }
 }
 fmt.println("cases=1312 alternate/manager-resolver mismatches=0")
}
