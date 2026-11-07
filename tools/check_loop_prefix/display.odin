package main

import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
import m "../../src/sim/match"
import r "../../src/sim/random"

Live_Display :: struct {
 data: []u8,
 templates: []g.Commentary_Display_Template,
 glyphs: map[u16]g.Commentary_Glyph_Metrics,
}

load_display :: proc(path: string, display: ^Live_Display) -> bool {
 data, err := os.read_entire_file(path,context.allocator)
 display.data = data
 if err!=nil || len(data)<8 {return false}
 templates, glyphs := int(u32le(data)), int(u32le(data[4:]))
 pos := 8
 if templates<1 || templates>4096 || glyphs<1 || glyphs>(len(data)-pos)/16 {return false}
 display.glyphs = make(map[u16]g.Commentary_Glyph_Metrics)
 for _ in 0..<glyphs {
  code := u32le(data[pos:])
  if code>0xFFFF || u16(code) in display.glyphs {return false}
  display.glyphs[u16(code)] = {i32(u32le(data[pos+4:])),i32(u32le(data[pos+8:])),i32(u32le(data[pos+12:]))}
  pos += 16
 }
 display.templates = make([]g.Commentary_Display_Template,templates)
 for &row in display.templates {
  if len(data)-pos<8 {return false}
  key, size := u32le(data[pos:]), int(u32le(data[pos+4:]))
  pos += 8
  if size>len(data)-pos {return false}
  row = {u16(key),i16(key>>16),data[pos:pos+size]}
  pos += size
 }
 return pos==len(data)
}

close_display :: proc(display: ^Live_Display) {
 delete(display.glyphs)
 delete(display.templates)
 delete(display.data)
}

display_between_roots :: proc(display: ^Live_Display,s: ^m.Match_State,table: []i32,completed: int) -> bool {
 first := observed_count
 widths, ok := m.match_loop_display(s,table,display.templates,display.glyphs)
 count := observed_count
 // Report caller draws separately. The root trace contains only draws inside match roots.
 observed_count = first
 if !ok || count>len(observed) {return false}
 for draw in observed[first:count] {
  fmt.printf("live-display draw %d %d %d %d %d %d\n",completed,
    draw.state.crt,draw.state.index,draw.state.bias,draw.bound,u32(draw.precision))
 }
 if widths>0 {fmt.printf("live-display widths %d %d\n",completed,widths)}
 return true
}
