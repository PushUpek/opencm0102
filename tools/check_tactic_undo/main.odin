package main
import "core:os"
import "core:fmt"
import t "../../src/legacy/tactics"
u16le :: proc(b: []u8)->u16 {return u16(b[0])|u16(b[1])<<8}
u32le :: proc(b: []u8)->u32 {return u32(u16le(b))|u32(u16le(b[2:]))<<16}
decode :: proc(b: []u8)->t.Partial_Tactic {
 r:t.Partial_Tactic
 for s in 0..<11 {
  r.first[s]=u16le(b[s*2:]);r.second[s]=u16le(b[22+s*2:]);r.markers[s]=b[44+s]
  for st in 0..<2 {for c in 0..<12 {o:=55+s*96+st*48+c*4;r.grid[s][st][c]={transmute(i16)u16le(b[o:]),transmute(i16)u16le(b[o+2:])}}}
 };return r
}
main :: proc() {
 if len(os.args)!=3 {os.exit(1)}
 input,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)}
 expected,e2:=os.read_entire_file(os.args[2],context.allocator);if e2!=nil {os.exit(1)}
 count:=int(u32le(input));if len(input)!=4+count*2234||len(expected)!=count*2234 {os.exit(2)}
 for i in 0..<count {
  b:=input[4+i*2234:][:2234];want:=expected[i*2234:][:2234]
  ed:=t.Partial_Editor{tactic=decode(b),backup=decode(b[1111:]),has_undo=u32le(b[2222:])!=0,changed=u32le(b[2226:])!=0,backup_changed=u32le(b[2230:])!=0,locked=i%2==0,mode=t.Editor_Mode(1+i%3)}
  accepted:=t.undo_editor(&ed)
  if accepted!=(u32le(b[2222:])!=0)||ed.tactic!=decode(want)||ed.backup!=decode(want[1111:])||ed.has_undo!=(u32le(want[2222:])!=0)||ed.changed!=(u32le(want[2226:])!=0) {fmt.eprintln("Mismatch",i);os.exit(3)}
  if t.undo_editor(&ed) {os.exit(4)}
 };fmt.println(count,"undo cases; zero mismatches")
}
