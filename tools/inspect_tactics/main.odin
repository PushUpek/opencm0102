package main

import "core:fmt"
import "core:os"
import tactics "../../src/legacy/tactics"

main :: proc() {
	if len(os.args)<2 {fmt.eprintln("usage: inspect_tactics <file.pct> ...");os.exit(1)}
	fmt.println("file,slot,version,first_mask,second_mask,marker")
	for path in os.args[1:] {
		data,err:=os.read_entire_file(path,context.allocator)
		if err!=nil {fmt.eprintln(path,err);os.exit(1)}
		t,ok:=tactics.decode_pct(data)
		delete(data)
		if !ok {fmt.eprintln(path,"unsupported or malformed tactic");os.exit(1)}
		for slot in 0..<11 {fmt.printf("%s,%d,%d,%d,%d,%d\n",path,slot,t.version,t.first[slot],t.second[slot],t.markers[slot])}
	}
}
