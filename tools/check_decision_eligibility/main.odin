package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc() {
 if len(os.args)!=2&&len(os.args)!=3 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil || len(raw)!=12+32768*930 || u32le(raw)!=0x31474544 || u32le(raw[4:])!=32768 || u32le(raw[8:])!=930 {os.exit(2)};defer delete(raw)
 paired:[]u8
 defer delete(paired)
 if len(os.args)==3{paired,e=os.read_entire_file(os.args[2],context.allocator);if e!=nil||len(paired)!=len(raw){os.exit(2)};for j in 0..<12{if raw[j]!=paired[j]{os.exit(2)}}}
 for k in 0..<32768 {
  b:=raw[12+k*930:];clubs:[4]r.External_Club;competitions:[4]r.External_Competition;availability:[17][2]u8;mapping:[160]u32;blocks:[17][2]u32
  for &c,i in clubs {o:=12+i*12;c={i32(u32le(b[o:])),i32(u32le(b[o+4:])),i32(u32le(b[o+8:]))}}
  for &c,i in competitions {o:=60+i*9;c={year=i32(u32le(b[o:])),owner_score=i32(u32le(b[o+4:])),has_owner=b[o+8]!=0}}
  for &v,i in availability {v={b[96+i*2],b[97+i*2]}}
  for &v,i in blocks {v={u32le(b[130+i*8:]),u32le(b[134+i*8:])}}
  for &v,i in mapping {v=u32le(b[266+i*4:])}
  side:=u32le(b[906:]);if side>1 {os.exit(3)}
  input:=r.Decision_Eligibility_Input{graph={clubs=clubs[:],competitions=competitions[:],availability=availability[:],generated=mapping[:],base_count=i32(u32le(b)),generated_count=i32(u32le(b[4:])),year=i32(u32le(b[8:])),subject=side},calendar_blocks=blocks[:],side=u8(side),fixture_type=b[910],fixture_byte=b[911],side_state={b[912],b[913]},side_flags={u32le(b[914:]),u32le(b[918:])}}
  eligible,valid:=r.decision_eligible(input);allowed,ok:=r.decision_fixture_gate(input)
  if !valid || !ok || eligible!=(u32le(b[922:])!=0) || allowed!=(u32le(b[926:])!=0) {fmt.eprintf("eligibility mismatch case=%d eligible=%v allowed=%v valid=%v/%v expected=%d/%d\n",k,eligible,allowed,valid,ok,u32le(b[922:]),u32le(b[926:]));os.exit(3)}
  if len(paired)>0{check_calendar_lazy(k,input,b,paired[12+k*930:])}
 }
 fmt.println("cases=32768 comparisons=65536 mismatches=0")
 if len(paired)>0{if lazy_resolved==0||lazy_required==0{os.exit(3)};fmt.printf("calendar_lazy_cases=32768 resolved=%d required=%d strict_guards=%d mismatches=0\n",lazy_resolved,lazy_required,lazy_strict_guards)}
}
