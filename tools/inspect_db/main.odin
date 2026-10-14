package main

import "core:fmt"
import "core:os"
import "core:strings"

// Index layout established from cm0102.exe SHA-256 0c78e7da...9bff86,
// loader 0x00528540. This diagnostic deliberately rejects unknown index tails.
Entry :: struct {
	name: string,
	kind, count, offset, format: u32,
}

le32 :: proc(b: []u8) -> u32 {
	return u32(b[0]) | u32(b[1])<<8 | u32(b[2])<<16 | u32(b[3])<<24
}

fail :: proc(message: string) -> ! {
	fmt.eprintln(message)
	os.exit(1)
}

main :: proc() {
	if len(os.args) != 2 { fail("usage: inspect_db <Data directory>") }
	root := os.args[1]
	path := fmt.aprintf("%s/index.dat", root)
	defer delete(path)
	data, err := os.read_entire_file(path, context.allocator)
	if err != nil { fail("cannot read index.dat") }
	defer delete(data)
	if len(data) != 8 + 22*67 { fail("unsupported index length (expected 1482 bytes)") }
	entries: [22]Entry
	for &e, i in entries {
		r := data[8+i*67:8+(i+1)*67]
		end := 0
		for end < 51 && r[end] != 0 { end += 1 }
		if end == 0 || end == 51 { fail("invalid index filename") }
		e.name = string(r[:end])
		if strings.contains_any(e.name, "/\\:") || e.name == ".." { fail("unsafe index filename") }
		e.kind, e.count, e.offset, e.format = le32(r[51:]), le32(r[55:]), le32(r[59:]), le32(r[63:])
		if e.format != 1 && e.format != 2 { fail("unsupported table format") }
	}
	fmt.println("file,type,count,offset,format,section_bytes,record_bytes,basis")
	for e in entries {
		p := fmt.aprintf("%s/%s", root, e.name)
		b, read_err := os.read_entire_file(p, context.allocator)
		delete(p)
		if read_err != nil { fail("cannot read indexed data file") }
		limit := u64(len(b))
		for other in entries {
			if other.name == e.name && other.offset > e.offset {
				limit = min(limit, u64(other.offset))
			}
		}
		if u64(e.offset) > limit { fail("section outside file") }
		span := limit-u64(e.offset)
		size: u64
		basis := "inferred_from_extent"
		switch e.kind {
		case 0, 1: if e.format == 2 { size = 581; basis = "reader_0054db50" }
		case 6:
			if e.format == 1 { size = 157; basis = "reader_0054e780" }
			else { size = 110; basis = "reader_0054e630" }
		case 9: if e.format == 2 { size = 68; basis = "reader_0054e880" }
		case 10: if e.format == 2 { size = 70; basis = "reader_0054f030" }
		}
		if e.count == 0 {
			// A zero-count section may share its offset with the next section.
			span = 0
		} else if size != 0 {
			if u64(e.count)*size != span { fail("section extent disagrees with decoded reader") }
		} else {
			if span % u64(e.count) != 0 { fail("section is not an integral number of records") }
			size = span/u64(e.count)
		}
		fmt.printf("%s,%d,%d,%d,%d,%d,%d,%s\n", e.name, e.kind, e.count, e.offset, e.format, span, size, basis)
		delete(b)
	}
}
