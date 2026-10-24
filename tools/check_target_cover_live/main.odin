package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
u16le :: proc(b:[]u8)->u16{return u16(b[0])|u16(b[1])<<8}
fail :: proc(k:int,s:string){fmt.eprintf("cover case=%d %s\n",k,s);os.exit(3)}
main :: proc(){if len(os.args)!=2 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)<12+870||u32le(raw)!=0x32544341||u32le(raw[8:])!=870 {os.exit(2)};defer delete(raw);count:=int(u32le(raw[4:]));if count<1||count>32||len(raw)!=12+count*870 {os.exit(2)};counts:[3]int
 for k in 0..<count {b:=raw[12+k*870:];if u32le(b)!=u32(k) {fail(k,"id")};i:g.Action_Target_Cover_Input;i.precision=n.Precision(u32le(b[4:]));copy(i.source[:],b[8:454]);i.goal_angle=i16(u16le(b[818:]));i.bucket_count=i8(b[820]);for side in 0..<2 {for j in 0..<11 {i.roles[side][j]=u16le(b[774+(side*11+j)*2:])}}
 for &player,j in i.players {p:=b[454+j*8:];player[0x19]=p[0];player[0x27]=p[1];player[0x102]=p[2];player[0x103]=p[3];if u32le(p[4:])!=0 {player[0x19e]=1}}
 out,ok:=g.action_target_cover(i);if !ok {fail(k,"domain")};if out.threshold!=u32le(b[822:])||u32(out.value)!=u32le(b[826:])||u32(out.threshold_called)!=u32le(b[830:])||out.role_calls!=u32le(b[834:])||out.distance_calls!=u32le(b[838:]) {fmt.eprintf("model=%v threshold=%x\n",out,out.threshold);fail(k,"result/helpers")};for j in 0..<3 {if u32le(b[842+j*4:])!=u32le(b[854+j*4:]) {fail(k,"RNG changed")}};counts[out.value]+=1
 };fmt.printf("cases=%d values0/1/2=%v mismatches=0\n",count,counts)
}
