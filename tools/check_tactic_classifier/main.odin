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
	count:=u32le(bundle);offset:=4
	if len(expected)!=count*59 {os.exit(2)}
	stats: [9]int
	for case_index in 0..<count {
		if offset+4>len(bundle) {os.exit(2)}
		size:=u32le(bundle[offset:]);offset+=4
		if size<0 || offset+size>len(bundle) {os.exit(2)}
		decoded,ok:=t.decode_pct(bundle[offset:offset+size]);if !ok {os.exit(2)};offset+=size
		for slot in 0..<11 {
			trace,valid:=t.set_grid_point(&decoded,slot,0,0,0,decoded.grid[slot][0][0]);if !valid {os.exit(2)}
			stats[int(trace.second_rule)]+=1
			if trace.changed_first {stats[4]+=1}
			if trace.preserved_first {stats[5]+=1}
			if trace.rankings[0].count>1 || trace.rankings[1].count>1 {stats[6]+=1}
			if trace.rankings[0].score==trace.rankings[1].score {stats[7]+=1}
			if trace.anchor_state==1 {stats[8]+=1}
		}
		actual: [59]u8
		for slot in 0..<11 {
			values:=[2]u16{decoded.first[slot],decoded.second[slot]}
			for value,i in values {
				pos:=i*22+slot*2;actual[pos]=u8(value&255);actual[pos+1]=u8(value>>8)
			}
			actual[44+slot]=decoded.markers[slot]
		}
		summary:=t.formation_summary(decoded.first)
		for i in 0..<4 {actual[55+i]=u8((summary>>uint(i*8))&255)}
		for byte,i in actual {if byte!=expected[case_index*59+i] {
			fmt.eprintf("Mismatch case=%d byte=%d: %x != %x\n",case_index,i,byte,expected[case_index*59+i]);os.exit(3)
		}}
	}
	if offset!=len(bundle) {os.exit(2)}
	fmt.print(count)
	for value in stats {fmt.print(" ",value)}
	fmt.println()
}
