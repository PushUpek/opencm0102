package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
put32 :: proc(b:[]u8,at:int,v:u32){for j in 0..<4 {b[at+j]=u8(v>>uint(8*j))}}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=12+1024*(12+44+131072) || u32le(raw)!=0x31504b43 || u32le(raw[4:])!=1024 || u32le(raw[8:])!=65536 {os.exit(2)};defer delete(raw)
 pos:=12;changed,empty:=0,0
 for k in 0..<1024 {
  row:=raw[pos:pos+12];pos+=12;tactics:=raw[pos:pos+44];pos+=44;before:=raw[pos:pos+65536];pos+=65536;after:=raw[pos:pos+65536];pos+=65536
  input:g.Keeper_Lookup_Input;input.side=i8(u32le(row[4:]));for side in 0..<2 {input.cached[side]=u32le(before[0xf59e+side*4:]);for j in 0..<11 {at:=(side*11+j)*2;input.tactics[side][j]=u16(tactics[at])|u16(tactics[at+1])<<8}}
  for &player,j in input.players {copy(player[:],before[0x4796+j*446:0x4796+(j+1)*446])}
  result,ok:=g.keeper_lookup(input);expected:[65536]u8;copy(expected[:],before)
  for &player,j in result.players {copy(expected[0x4796+j*446:0x4796+(j+1)*446],player[:])};for side in 0..<2 {put32(expected[:],0xf59e+4*side,result.cached[side])}
  if !ok || result.selected!=u32le(row[8:]) {fmt.eprintf("keeper mismatch case=%d selected=%d expected=%d\n",k,result.selected,u32le(row[8:]));os.exit(3)}
  for v,j in expected {if v!=after[j] {fmt.eprintf("keeper write mismatch case=%d byte=%x\n",k,j);os.exit(3)};if v!=before[j] {changed+=1}}
  if result.selected==0 {empty+=1}
 }
 if changed==0 || empty==0 {os.exit(2)};fmt.printf("keeper cases=1024 changed-bytes=%d empty=%d mismatches=0\n",changed,empty)
}
