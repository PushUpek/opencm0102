package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
u16le :: proc(b:[]u8)->u16 {return u16(b[0])|u16(b[1])<<8}
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=12+55296*468 || u32le(raw)!=0x31444746 || u32le(raw[4:])!=55296 || u32le(raw[8:])!=468 {os.exit(2)};defer delete(raw)
 for k in 0..<55296 {
  b:=raw[12+k*468:];input:g.Forward_Input
  for side in 0..<2 {for &v,i in input.counts[side] {v=i8(b[side*108+i])}}
  for &p,i in input.state.players {at:=216+i*5;p.slot=i8(b[at]);p.side=i8(b[at+1]);p.x=i8(b[at+2]);p.y=i8(b[at+3]);p.has_match=b[at+4]}
  for side in 0..<2 {for &v,i in input.state.tactics[side] {v=u16le(b[416+(side*11+i)*2:])}}
  input.subject_index=b[460];input.ignore_cell=b[461];pc:=u32le(b[462:]);if pc!=24 && pc!=53 && pc!=64 {os.exit(2)}
  neighbor,neighbor_ok:=g.forward_neighbor(input);clear,clear_ok:=g.forward_roster_clear(input)
  if !neighbor_ok || !clear_ok || u8(neighbor)!=b[466] || u8(clear)!=b[467] {fmt.eprintf("guard mismatch case=%d neighbor=%v/%d clear=%v/%d\n",k,neighbor,b[466],clear,b[467]);os.exit(3)}
 }
 fmt.println("cases=55296 comparisons=110592 mismatches=0")
}
