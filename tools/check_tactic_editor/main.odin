package main
import "core:os"
import "core:fmt"
import t "../../src/legacy/tactics"
u32le :: proc(b: []u8)->int {return int(u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24)}
put16 :: proc(b: []u8,v: u16) {b[0]=u8(v&255);b[1]=u8(v>>8)}
encode :: proc(b: []u8,tactic: t.Partial_Tactic,summary: u32) {
	for s in 0..<11 {
		put16(b[s*2:],tactic.first[s]);put16(b[22+s*2:],tactic.second[s]);b[44+s]=tactic.markers[s]
		for st in 0..<2 {for c in 0..<12 {
			p:=tactic.grid[s][st][c];o:=59+s*96+st*48+c*4
			put16(b[o:],transmute(u16)p.x);put16(b[o+2:],transmute(u16)p.y)
		}}
	}
	for i in 0..<4 {b[55+i]=u8((summary>>uint(i*8))&255)}
}
main :: proc() {
	if len(os.args)!=3 {os.exit(1)}
	bundle,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil {os.exit(1)};defer delete(bundle)
	expected,e:=os.read_entire_file(os.args[2],context.allocator);if e!=nil {os.exit(1)};defer delete(expected)
	if len(bundle)<4 {os.exit(2)}
	count:=u32le(bundle);offset,out_offset,total,accepted,blocked:=4,0,0,0,0
	for case_index in 0..<count {
		if offset+4>len(bundle) {os.exit(2)}
		size:=u32le(bundle[offset:]);offset+=4
		if size<0 || offset+size+4>len(bundle) {os.exit(2)}
		decoded,ok:=t.decode_pct(bundle[offset:offset+size]);if !ok {os.exit(2)};offset+=size
		editor:=t.Partial_Editor{tactic=decoded}
		actions:=u32le(bundle[offset:]);offset+=4
		for step in 0..<actions {
			if offset+20>len(bundle) {os.exit(2)}
			slot:=u32le(bundle[offset:]);mode:=u32le(bundle[offset+4:]);locked:=u32le(bundle[offset+8:]);cell:=u32le(bundle[offset+12:]);point:=u32le(bundle[offset+16:]);offset+=20
			editor.mode=t.Editor_Mode(mode);editor.locked=locked!=0;editor.changed=false;editor.has_undo=false;editor.backup={}
			before_summary:=t.formation_summary(editor.tactic.first)
			_,valid:=t.set_editor_point(&editor,slot,cell&65535,cell>>16,{i16(point&65535),i16(point>>16)})
			actual: [2242]u8
			encode(actual[:1115],editor.tactic,t.formation_summary(editor.tactic.first))
			if valid {accepted+=1;encode(actual[1115:2230],editor.backup,before_summary)} else {blocked+=1}
			actual[2230]=u8(valid);actual[2234]=u8(editor.has_undo);actual[2238]=u8(editor.changed)
			if out_offset+len(actual)>len(expected) {os.exit(2)}
			for byte,i in actual {if byte!=expected[out_offset+i] {fmt.eprintf("Mismatch case=%d step=%d byte=%d: %x != %x\n",case_index,step,i,byte,expected[out_offset+i]);os.exit(3)}}
			out_offset+=len(actual);total+=1
		}
	}
	if offset!=len(bundle) || out_offset!=len(expected) {os.exit(2)}
	fmt.println(count,total,accepted,blocked)
}
