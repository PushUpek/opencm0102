package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+162*1120||u32le(raw)!=0x3254524e||u32le(raw[4:])!=162||u32le(raw[8:])!=1120 {os.exit(2)}
 db,de:=os.read_entire_file(os.args[2],context.allocator);if de!=nil {os.exit(2)};defer delete(db)
 for k in 0..<162 {b:=raw[12+k*1120:];v:[24]u32;for j in 0..<24 {v[j]=u32le(b[j*4:])};i:=r.Render_3013_Input{v[0]!=0,v[1],i32(v[2]),i32(v[3]),i32(v[4]),v[5],v[6]!=0,v[7]!=0};result,ok:=r.render_3013_translated(i,[]u8{'P','l','a','y','e','r'},db,v[9]);o:=result.plan;if result.language_id!=v[8] {os.exit(3)};if !ok {os.exit(3)}
 want:=[14]u32{o.name_style,o.player,o.template_key,o.text_calls,o.lookup_calls,o.link_count,o.links[0][0],o.links[0][1],o.links[1][0],o.links[1][1],o.links[2][0],o.links[2][1],o.second_club,o.first_club}
 for value,j in want {if value!=v[10+j] {fmt.eprintf("render case=%d field=%d model=%x native=%x\n",k,j,value,v[10+j]);os.exit(3)}}
 for byte,j in result.text {if byte!=b[96+j] {fmt.eprintf("connected text case=%d byte=%d\n",k,j);os.exit(3)}}
 };fmt.println("cases=162 mismatches=0 (native renderer+resource lookup+translated formatter; name/GUI and file/allocation adapters external)")
}
