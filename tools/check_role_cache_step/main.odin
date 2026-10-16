package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)<8 || u32le(raw)!=0x32534352 {os.exit(2)};defer delete(raw)
 count:=int(u32le(raw[4:]));if len(raw)!=8+count*477 {os.exit(2)}
 changes:=0
 for n in 0..<count {
  b:=raw[8+n*477:];precision:=u32le(b);if precision!=24 && precision!=53 && precision!=64 {os.exit(2)}
  input:g.Role_Input;input.subject_index=u32le(b[4:])
  for side in 0..<2 {input.state.cached[side]=i32(u32le(b[8+side*4:]))}
  for side in 0..<2 {for slot in 0..<11 {at:=16+(side*11+slot)*2;input.state.tactics[side][slot]=u16(b[at])|u16(b[at+1])<<8}}
  for i in 0..<40 {p:=b[60+i*8:];input.state.players[i]=g.Role_Player{i8(p[0]),i8(p[1]),i8(p[2]),i8(p[3]),p[4],i8(p[5]),i8(p[6]),p[7]}}
  result,after,ok:=g.role_cache_step(input)
  mismatch:=!ok || result.distance_bits!=u32le(b[380:]) || result.weight!=b[384] || result.selected!=i32(u32le(b[385:])) || result.local_49!=0 || result.local_4c!=0
  for side in 0..<2 {mismatch=mismatch || after.cached[side]!=i32(u32le(b[389+side*4:]))}
  for i in 0..<40 {
   mismatch=mismatch || after.players[i].slot!=i8(b[397+i*2]) || after.players[i].alternate_slot!=i8(b[398+i*2])
   before:=input.state.players[i];p:=after.players[i]
   if p.slot!=before.slot || p.alternate_slot!=before.alternate_slot {changes+=1}
   mismatch=mismatch || p.side!=before.side || p.field_20!=before.field_20 || p.busy!=before.busy || p.x!=before.x || p.y!=before.y || p.has_match!=before.has_match
  }
  mismatch=mismatch || after.tactics!=input.state.tactics
  if mismatch {fmt.eprintf("role-cache mismatch case=%d result=%v caches=%v\n",n,result,after.cached);os.exit(3)}
 }
 // Domain guards must reject without any persistent partial mutation.
 valid:g.Role_Input
 valid.state.cached={-1,-1}
 for &p in valid.state.players {p.slot=-1;p.has_match=1;p.x=4;p.y=5}
 for scenario in 0..<6 {
  bad:=valid
  switch scenario {
  case 0:bad.subject_index=40
  case 1:bad.state.cached[0]=40
  case 2:bad.state.cached[1]=-2
  case 3:bad.state.players[0].has_match=0
  case 4:bad.state.players[39].side=2
  case 5:bad.state.players[20].slot=0;bad.state.players[20].x=9
  }
  _,after,ok:=g.role_cache_step(bad)
  if ok || after!=bad.state {fmt.eprintf("non-transactional rejection scenario=%d\n",scenario);os.exit(4)}
 }
 fmt.printf("cases=%d comparisons=%d mismatches=0 changed_players=%d\n",count,count*85,changes)
}
