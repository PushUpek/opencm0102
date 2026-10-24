package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){if len(os.args)!=2 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)<12 {os.exit(2)};defer delete(raw);count:=int(u32le(raw[4:]));if u32le(raw)!=0x314c4553||u32le(raw[8:])!=944||count<=0||count>32||len(raw)!=12+count*944{os.exit(2)};changed:=0
 for k in 0..<count {b:=raw[12+k*944:];out,ok:=n.action_selection_effect(u32le(b[8:]),u32le(b[12:]),u32le(b[16:]),i16(u16(u32le(b[20:]))),n.Precision(u32le(b[4:])));if u32le(b)!=u32(k)||!ok||out!=u32le(b[24:]) {fmt.eprintf("case=%d expected=%08x actual=%08x ok=%v\n",k,u32le(b[24:]),out,ok);os.exit(3)}
 for j in 0..<12 {if b[28+j]!=b[40+j]{fmt.eprintln("RNG changed",k);os.exit(3)}}
 for j in 0..<446 {expected:=b[52+j];if j>=0x4d&&j<0x51 {expected=u8(out>>uint((j-0x4d)*8))};if b[498+j]!=expected {fmt.eprintln("player write",k,j);os.exit(3)}}
 if u32le(b[52+0x4d:])!=u32le(b[8:])||u32le(b[52+0xd5:])!=u32le(b[12:]) {os.exit(3)};changed+=int(out!=u32le(b[8:]))
 };fmt.printf("cases=%d changed=%d RNG=0 mismatches=0\n",count,changed)
}
