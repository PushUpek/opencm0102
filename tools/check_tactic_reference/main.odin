package main
import "core:os"
import "core:fmt"
import t "../../src/legacy/tactics"
main :: proc() {
	if len(os.args)!=2 {os.exit(1)}
	data,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil {os.exit(1)};defer delete(data)
	offset,count:=0,0
	for mask in 0..<8192 {
		_,_,valid:=t.split_position(u16(mask));if !valid {continue}
		for state in 0..<2 {for x in 0..<3 {for y in 0..<4 {
			p,ok:=t.reference_point(u16(mask),state,x,y)
			if !ok || offset+4>len(data) {os.exit(2)}
			ex:=i16(u16(data[offset])|u16(data[offset+1])<<8)
			ey:=i16(u16(data[offset+2])|u16(data[offset+3])<<8)
			if p.x!=ex || p.y!=ey {fmt.eprintf("Mismatch mask=%x state=%d cell=%d,%d: %v != %d,%d\n",mask,state,x,y,p,ex,ey);os.exit(3)}
			offset+=4;count+=1
		}}}
	}
	if offset!=len(data) {os.exit(4)}
	fmt.printf("Matched %d original reference points\n",count)
}
