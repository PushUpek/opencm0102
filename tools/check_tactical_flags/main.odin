package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u64le :: proc(b:[]u8)->u64 {return u64(u32le(b))|u64(u32le(b[4:]))<<32}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=12+32*(512*8+512*10) || u32le(raw)!=0x31474c46 || u32le(raw[4:])!=32 || u32le(raw[8:])!=512 {os.exit(2)};defer delete(raw)
 offset:=12
 for pattern in 0..<32 {
  entries:[2][256]u64;for side in 0..<2 {for &value in entries[side] {value=u64le(raw[offset:]);offset+=8}}
  for k in 0..<512 {b:=raw[offset:];offset+=10;flags,ok:=g.tactical_flags(b[0],i8(b[1]),entries);if !ok || flags!=u64le(b[2:]) {fmt.eprintf("flags mismatch pattern=%d row=%d\n",pattern,k);os.exit(3)}}
 }
 fmt.println("cases=16384 comparisons_u32=32768 mismatches=0")
}
