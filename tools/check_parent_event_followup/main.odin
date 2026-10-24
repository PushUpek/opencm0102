package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 && len(os.args)!=3 {os.exit(1)};selected:=-1;if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0')}}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+12800*330||u32le(raw)!=0x31464550||u32le(raw[4:])!=12800||u32le(raw[8:])!=330 {os.exit(2)};checked,calls:=0,0
 for k in 0..<12800 {
  if selected>=0 && selected!=k {continue};checked+=1;b:=raw[12+k*330:];v:[20]u32;for j in 0..<20 {v[j]=u32le(b[j*4:])}
  input:r.Parent_Event_Followup_Input;input.source_present=v[2]!=0;input.club_present=v[3]!=0;input.aux_present=v[4]!=0;input.argument_club_present=v[5]!=0;input.source_id=v[6];input.names={v[7],v[8],v[9]};input.argument_club_id=v[10];input.club_id=v[11];input.route=v[12];input.extra=v[13];input.club_nation=v[14];input.source_nation=v[15];input.club_nation_id=0x12340000+u32(k)+v[14]-1;input.aux_word=i16(v[16]);input.global_flag=u8(v[19]);for j in 0..<4 {input.current[j]=u8(v[17]>>uint(8*j));input.current[4+j]=u8(v[18]>>uint(8*j))}
  out:=r.parent_event_followup(input)
  if v[0]!=u32(k)||v[1]!=u32(k/256) {os.exit(3)}
  for value,j in out.message {if value!=b[80+j] {fmt.eprintf("followup case=%d message byte=%d\n",k,j);os.exit(3)}}
  for c,j in out.calls {values:=[3]u32{c.site,c.kind,c.target};for value,q in values {if value!=u32le(b[302+j*12+q*4:]) {os.exit(3)}}}
  if out.count!=u32le(b[326:]) {os.exit(3)};calls+=int(out.count)
 }
 if checked==0 {os.exit(1)};fmt.printf("cases=%d mismatches=0 attempted_calls=%d\n",checked,calls)
}
