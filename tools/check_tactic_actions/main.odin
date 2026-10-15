package main
import "core:os"
import "core:fmt"
import t "../../src/legacy/tactics"
u32le :: proc(b: []u8)->int {return int(u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24)}
put16 :: proc(b: []u8,v: u16) {b[0]=u8(v&255);b[1]=u8(v>>8)}
main :: proc() {
	if len(os.args)!=3 {os.exit(1)}
	bundle,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil {os.exit(1)};defer delete(bundle)
	expected,e:=os.read_entire_file(os.args[2],context.allocator);if e!=nil {os.exit(1)};defer delete(expected)
	if len(bundle)<4 {os.exit(2)}
	count:=u32le(bundle);offset,out_offset,total:=4,0,0
	changed,duplicates,averages:=0,0,0
	for case_index in 0..<count {
		if offset+4>len(bundle) {os.exit(2)}
		size:=u32le(bundle[offset:]);offset+=4
		if size<0 || offset+size+4>len(bundle) {os.exit(2)}
		decoded,ok:=t.decode_pct(bundle[offset:offset+size]);if !ok {os.exit(2)};offset+=size
		actions:=u32le(bundle[offset:]);offset+=4
		for step in 0..<actions {
			if offset+16>len(bundle) {os.exit(2)}
			slot:=u32le(bundle[offset:]);state:=u32le(bundle[offset+4:]);cell:=u32le(bundle[offset+8:]);point:=u32le(bundle[offset+12:]);offset+=16
			before:=decoded.markers
			trace,valid:=t.set_grid_point(&decoded,slot,state,cell&65535,cell>>16,{i16(point&65535),i16(point>>16)});if !valid {os.exit(2)}
			if trace.changed_first {changed+=1}
			if trace.averaged_second {averages+=1}
			for v,i in decoded.markers {if i!=slot && before[i]!=v {duplicates+=1}}
			actual: [1115]u8
			for s in 0..<11 {
				put16(actual[s*2:],decoded.first[s]);put16(actual[22+s*2:],decoded.second[s]);actual[44+s]=decoded.markers[s]
				for st in 0..<2 {for c in 0..<12 {
					p:=decoded.grid[s][st][c];o:=59+s*96+st*48+c*4
					put16(actual[o:],transmute(u16)p.x);put16(actual[o+2:],transmute(u16)p.y)
				}}
			}
			summary:=t.formation_summary(decoded.first)
			for i in 0..<4 {actual[55+i]=u8((summary>>uint(i*8))&255)}
			if out_offset+len(actual)>len(expected) {os.exit(2)}
			for byte,i in actual {if byte!=expected[out_offset+i] {
				fmt.eprintf("Mismatch case=%d action=%d byte=%d: %x != %x\n",case_index,step,i,byte,expected[out_offset+i]);os.exit(3)
			}}
			out_offset+=len(actual);total+=1
		}
	}
	if offset!=len(bundle) || out_offset!=len(expected) {os.exit(2)}
	fmt.println(count,total,changed,duplicates,averages)
}
