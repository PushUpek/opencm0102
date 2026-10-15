package main
import "core:os"
import "core:fmt"
import t "../../src/legacy/tactics"
u32le :: proc(b: []u8)->int {return int(u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24)}
main :: proc() {
	if len(os.args)!=3 {os.exit(1)}
	bundle,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil {os.exit(1)};defer delete(bundle)
	expected,e:=os.read_entire_file(os.args[2],context.allocator);if e!=nil {os.exit(1)};defer delete(expected)
	if len(bundle)<4 {os.exit(2)}
	count:=u32le(bundle);offset,compared:=4,0
	if len(expected)!=count*550 {os.exit(2)}
	for i in 0..<count {
		if offset+4>len(bundle) {os.exit(2)}
		size:=u32le(bundle[offset:]);offset+=4
		if size<0 || offset+size>len(bundle) {os.exit(2)}
		decoded,ok:=t.decode_pct(bundle[offset:offset+size]);if !ok {os.exit(2)};offset+=size
		for slot in 0..<11 {
			actual: [50]u8
			v,o,valid:=t.overview_visibility(&decoded,slot);if !valid {os.exit(2)};actual[0]=u8(v);actual[1]=u8(o)
			pos:=2
			for state in 0..<2 {for x in 0..<3 {for y in 0..<4 {
				v,o,ok:=t.grid_visibility(&decoded,slot,state,x,y);if !ok {os.exit(2)}
				actual[pos]=u8(v);actual[pos+1]=u8(o);pos+=2
			}}}
			for value,j in actual {if value!=expected[i*550+slot*50+j] {fmt.eprintf("Mismatch case=%d slot=%d byte=%d\n",i,slot,j);os.exit(3)}}
			compared+=25
		}
	}
	if offset!=len(bundle) {os.exit(2)}
	fmt.println(count,compared)
}
