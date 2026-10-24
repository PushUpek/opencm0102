package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+8192*1120||u32le(raw)!=0x3354524e||u32le(raw[4:])!=8192||u32le(raw[8:])!=1120 {os.exit(2)}
 for k in 0..<8192 {b:=raw[12+k*1120:];v:[24]u32;for j in 0..<24 {v[j]=u32le(b[j*4:])};i:=r.Render_3013_Input{v[0]!=0,v[1],i32(v[2]),i32(v[3]),i32(v[4]),v[5],v[6]!=0,v[7]!=0};o,ok:=r.render_3013_plan(i);if !ok {os.exit(3)}
 want:=[14]u32{o.name_style,o.player,o.template_key,o.text_calls,o.lookup_calls,o.link_count,o.links[0][0],o.links[0][1],o.links[1][0],o.links[1][1],o.links[2][0],o.links[2][1],o.second_club,o.first_club}
 for value,j in want {if value!=v[10+j] {fmt.eprintf("render case=%d field=%d model=%x native=%x\n",k,j,value,v[10+j]);os.exit(3)}}
 args:=[3][]u8{[]u8{'P','l','a','y','e','r'},[]u8{'C','l','u','b'},[]u8{'N','a','t','i','o','n'}}
 if o.template_key==0x9883e0 {args[2]=args[1]}
 if o.template_key==0x9885a4 {args[1]=args[2]}
 if o.template_key==0x988698 {args[1],args[2]=args[2],args[1]}
 if o.template_key>=0x9887bc {args[0],args[1]=args[1],args[0];if o.template_key==0x988990 {args[2]=args[0]}}
 result,result_ok:=r.render_3013_english(i,args,0);if !result_ok||result.plan!=o {os.exit(3)};text:=result.text;for byte,j in text {if (j>int(result.length)?u8(0xa5):byte)!=b[96+j] {fmt.eprintf("connected text case=%d byte=%d\n",k,j);os.exit(3)}}
 };fmt.println("cases=8192 mismatches=0 (all17 English templates; native renderer+formatter+grammar; supplied Player/Club/Nation names and GUI external)")
}
