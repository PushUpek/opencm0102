package main

import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"

check_display_live :: proc(path: string) {
	data, err := os.read_entire_file(path, context.allocator)
	if err != nil || len(data) < 8 {os.exit(2)}
	defer delete(data)
	template_count, windows := int(u32le(data)), int(u32le(data[4:]))
	if template_count <= 0 || template_count > 4096 || windows <= 0 || windows > 165 {os.exit(2)}
	templates := make([]g.Commentary_Display_Template, template_count)
	defer delete(templates)
	pos := 8
	for &row in templates {
		if len(data)-pos < 8 {os.exit(2)}
		key := u32le(data[pos:])
		size := int(u32le(data[pos+4:]))
		pos += 8
		if size > len(data)-pos {os.exit(2)}
		row = {u16(key), i16(key>>16), data[pos:pos+size]}
		pos += size
	}
	ring :: g.COMMENTARY_RING_BYTES
	if len(data)-pos != windows*(4+2*ring) {os.exit(2)}
	for _ in 0..<windows {
		root := int(u32le(data[pos:]))
		pos += 4
		queue: [ring]u8
		copy(queue[:], data[pos:pos+ring])
		fragments := 0
		for queue[5] != 0 {
			take, ok := g.commentary_display_take(queue[:], templates)
			if !ok || fragments >= 1024 {fail(root, "display dequeue")}
			fragments += int(take.found)
		}
		for byte, j in queue {
			if byte != data[pos+ring+j] {fail(root, "display ring bytes")}
		}
		fmt.printf("after_root=%d fragments=%d ring_bytes=%d\n", root, fragments, ring)
		pos += 2*ring
	}
}
