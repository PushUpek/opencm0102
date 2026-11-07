package main

import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
import r "../../src/sim/random"

check_render_rng_live :: proc(path, table_path: string) {
	data, err := os.read_entire_file(path, context.allocator)
	raw, table_err := os.read_entire_file(table_path, context.allocator)
	if err != nil || table_err != nil || len(data) < 8 || len(raw) != r.TABLE_COUNT*4 {os.exit(2)}
	defer delete(data)
	defer delete(raw)
	table: [r.TABLE_COUNT]i32
	for &entry, j in table {entry = i32(u32le(raw[j*4:]))}
	windows := int(u32le(data))
	glyph_count := int(u32le(data[4:]))
	pos := 8
	if glyph_count > (len(data)-pos)/16 {os.exit(2)}
	glyphs := make(map[u16]g.Commentary_Glyph_Metrics)
	defer delete(glyphs)
	for _ in 0..<glyph_count {
		code := u32le(data[pos:])
		if code > 0xFFFF || u16(code) in glyphs {os.exit(2)}
		glyphs[u16(code)] = {i32(u32le(data[pos+4:])), i32(u32le(data[pos+8:])), i32(u32le(data[pos+12:]))}
		pos += 16
	}
	for _ in 0..<windows {
		if len(data)-pos < 36 {os.exit(2)}
		root, count := int(u32le(data[pos:])), int(u32le(data[pos+4:]))
		cw := u32le(data[pos+8:])
		precision: r.Precision
		switch (cw>>8)&3 {
		case 0: precision = .Bits_24
		case 2: precision = .Bits_53
		case 3: precision = .Bits_64
		case: os.exit(2)
		}
		current, expected := state(data[pos+12:]), state(data[pos+24:])
		pos += 36
		if count < 1 || count > (len(data)-pos)/4 {os.exit(2)}
		draws := 0
		for _ in 0..<count {
			if len(data)-pos < 4 {os.exit(2)}
			width := i16(u32le(data[pos:]))
			pos += 4
			if glyph_count != 0 {
				if len(data)-pos < 4 {os.exit(2)}
				size := int(u32le(data[pos:]))
				pos += 4
				if size > len(data)-pos {os.exit(2)}
				measured, valid := g.commentary_text_width(data[pos:pos+size], glyphs)
				if !valid || measured != width {fail(root, "font metrics width")}
				width = measured
				pos += size
			}
			before := current
			_, ok := g.commentary_name_mode(width, &current, table[:], precision)
			if !ok {fail(root, "formatter name mode")}
			draws += int(current != before)
		}
		if current != expected {fail(root, "formatter RNG state")}
		fmt.printf("after_root=%d widths=%d draws=%d calculated=%v\n", root, count, draws, glyph_count != 0)
	}
	if pos != len(data) {os.exit(2)}
}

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
