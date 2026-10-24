package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){if len(os.args)!=2 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+1024*784||u32le(raw)!=0x31525754||u32le(raw[4:])!=1024||u32le(raw[8:])!=784 {os.exit(2)};defer delete(raw);changes,ties:=0,0
for k in 0..<1024 {b:=raw[12+k*784:];if u32le(b)!=u32(k) {os.exit(3)};state:=g.Action_Target_Winner{u32le(b[4:]),i16(u32le(b[8:])),u8(u32le(b[12:]))}
for j in 0..<32 {a:=b[16+j*24:];old:=state;changed,ok:bool;state,changed,ok=g.action_target_winner(state,u32le(a),i32(u32le(a[4:])),u8(u32le(a[8:])));if !ok||state.player!=u32le(a[12:])||i32(state.score)!=i32(u32le(a[16:]))||u32(state.command)!=u32le(a[20:]) {fmt.eprintf("winner case=%d step=%d\n",k,j);os.exit(3)};changes+=int(changed);ties+=int(old.player!=0&&old.score==i16(u32le(a[4:])))}
};fmt.printf("cases=1024 steps=32768 changes=%d ties=%d mismatches=0\n",changes,ties)
}
