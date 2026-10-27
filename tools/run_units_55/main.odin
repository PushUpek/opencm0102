package main

import "core:fmt"
import "core:os"
import "core:encoding/json"
import r "../../src/sim/random"
import m "../../src/sim/match"

main :: proc() {
 if len(os.args) != 4 {fmt.eprintln("usage: run_units_55 <fixture> <random-table> <report.json>");os.exit(1)}
 tb, te := os.read_entire_file(os.args[2], context.allocator)
 if te != nil || len(tb) != 204000 {os.exit(2)}
 defer delete(tb)
 table: [51000]i32
 for &v, j in table {at := j*4;v = i32(u32(tb[at])|u32(tb[at+1])<<8|u32(tb[at+2])<<16|u32(tb[at+3])<<24)}
 s, ok := m.match_load(os.args[1], table[:])
 if !ok {fmt.eprintln("fixture load failed");os.exit(2)}
 defer free(s)
 Step :: struct {attempt: int, result: m.Match_Loop_Result, rng: r.State}
 Report :: struct {
  format: string,
  requested_units: int,
  fixture_sha256: string,
  steps: [dynamic]Step,
  completed_units, attempts: int,
  first_boundary: u32,
  reason: string,
 }
 report := Report{format = "cm-loop-attempt-v1", requested_units = 55, fixture_sha256 = string(s.fixture_sha256[:])}
 defer delete(report.steps)
 completed, attempts := 0, 0
 last: m.Match_Loop_Result
 for attempt in 1..=55 {
  last = m.match_loop_step(s, table[:])
  attempts += 1
  append(&report.steps, Step{attempt = attempt, result = last, rng = s.model.random})
  if last.boundary != 0 || !last.ok {break}
  completed += int(last.unit_advanced)
 }
 report.completed_units = completed
 report.attempts = attempts
 report.first_boundary = last.boundary
 report.reason = last.reason
 output, encode_error := json.marshal(report)
 if encode_error != nil {fmt.eprintln(encode_error);os.exit(2)}
 defer delete(output)
 if err := os.write_entire_file(os.args[3], output); err != nil {fmt.eprintln(err);os.exit(2)}
 fmt.printf("requested=55 attempts=%d completed=%d clock=%d boundary=%08x reason=%s\n", attempts, completed, s.clock, last.boundary, last.reason)
 if !last.ok {os.exit(3)}
}
