package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
import n "../../src/sim/numeric"
import r "../../src/sim/random"

main :: proc() {
 data, err := os.read_entire_file("build/random-table.bin", context.allocator)
 if err != nil { fmt.println("table read failed"); os.exit(1) }
 table: [51000]i32
 for &v, j in table { v = i32(u32le(data[j*4:])) }
 state := r.State{crt = 1160853019, index = 9361, bias = 17713}
 result, ok := g.action_severity_prefix(state, table[:], .Bits_53)
 fmt.println("ok", ok, "count", result.draw_count)
 for i in 0..<int(result.draw_count) {
  d := result.draws[i]
  fmt.println("draw", i, "bound", d.bound, "result", d.result, "site", d.site)
 }
}
u32le :: proc(b: []u8) -> u32 { return u32(b[0]) | u32(b[1])<<8 | u32(b[2])<<16 | u32(b[3])<<24 }
