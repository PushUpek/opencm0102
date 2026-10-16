package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
u16le :: proc(b:[]u8)->u16 {return u16(b[0])|u16(b[1])<<8}
u32le :: proc(b:[]u8)->u32 {return u32(u16le(b))|u32(u16le(b[2:]))<<16}
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=12+196608*34 || u32le(raw)!=0x31444341 || u32le(raw[4:])!=196608 || u32le(raw[8:])!=34 {os.exit(2)};defer delete(raw)
 for k in 0..<196608 {b:=raw[12+k*34:];input:=g.Action_Direction_Input{action=i16(u16le(b)),source_x=i8(b[2]),source_y=i8(b[3]),target_x=i8(b[4]),target_y=i8(b[5]),current_angle=i16(u16le(b[6:])),match_angle=i16(u16le(b[8:])),table_angle=i16(u16le(b[10:])),argument=u32le(b[12:]),field=u32le(b[16:]),state=b[20],attribute_30=i8(b[21]),attribute_3b=i8(b[22]),precision=n.Precision(b[23])}
 r,ok:=g.action_direction(input)
 if !ok || r.value!=b[24] || r.output!=i16(u16le(b[25:])) || r.threshold_called!=(b[27]!=0) || r.threshold!=i32(u32le(b[28:])) || r.delta!=i16(u16le(b[32:])) {fmt.eprintf("action mismatch case=%d got=%v expected value=%d output=%d called=%d threshold=%d delta=%d\n",k,r,b[24],i16(u16le(b[25:])),b[27],i32(u32le(b[28:])),i16(u16le(b[32:])));os.exit(3)}
 }
 fmt.println("cases=196608 mismatches=0")
}
