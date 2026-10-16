package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=12+12288*2072 || u32le(raw)!=0x314c5845 || u32le(raw[4:])!=12288 || u32le(raw[8:])!=2072 {os.exit(2)};defer delete(raw)
 for k in 0..<12288 {
  b:=raw[12+k*2072:];clubs:[4]r.External_Club;competitions:[4]r.External_Competition;availability:[17][2]u8;mapping:[160]u32;entries:[160][2]i32
  for &c,i in clubs {o:=12+i*12;c={i32(u32le(b[o:])),i32(u32le(b[o+4:])),i32(u32le(b[o+8:]))}}
  for &c,i in competitions {o:=60+i*9;c={year=i32(u32le(b[o:])),owner_score=i32(u32le(b[o+4:])),has_owner=b[o+8]!=0}}
  for &v,i in availability {v={b[96+i*2],b[97+i*2]}}
  for &v,i in mapping {v=u32le(b[130+i*4:])}
  for &v,i in entries {v={i32(u32le(b[770+i*8:])),i32(u32le(b[774+i*8:]))}}
  input:=r.External_Input{clubs=clubs[:],competitions=competitions[:],availability=availability[:],generated=mapping[:],entries=entries[:],record_count=u32le(b[2054:]),base_count=i32(u32le(b)),generated_count=i32(u32le(b[4:])),year=i32(u32le(b[8:])),subject=u32le(b[2050:]),selector=i8(b[2062]),mode=i32(u32le(b[2058:]))}
  out,ok:=r.external_lookup(input)
  if !ok || out.eligible!=(b[2063]!=0) || out.index!=i32(u32le(b[2064:])) || out.token!=u32le(b[2068:]) {fmt.eprintf("external mismatch case=%d got=%v valid=%v expected eligible=%d index=%d token=%d\n",k,out,ok,b[2063],i32(u32le(b[2064:])),u32le(b[2068:]));os.exit(3)}
 }
 fmt.println("cases=12288 comparisons=36864 mismatches=0")
}
