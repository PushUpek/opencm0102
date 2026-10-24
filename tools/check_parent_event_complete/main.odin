package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
import n "../../src/sim/numeric"
import rng "../../src/sim/random"
u32le :: proc(b:[]u8)->u32 {return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k,j:int){fmt.eprintf("parent complete mismatch case=%d offset=%d\n",k,j);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 && len(os.args)!=3 {os.exit(1)}
 selected:=-1
 if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0');if selected>=9600 {os.exit(1)}}}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 PREFIX :: 204012
 if len(raw)!=PREFIX+9600*5108 || u32le(raw)!=0x314f4550 || u32le(raw[4:])!=9600 || u32le(raw[8:])!=5108 {os.exit(2)}
 table:=make([]i32,51000);defer delete(table);for j in 0..<51000 {table[j]=i32(u32le(raw[12+j*4:]))}
 checked,draws,calls,policies:int
 for k in 0..<9600 {
  if selected>=0 && selected!=k {continue};checked+=1
  b:=raw[PREFIX+k*5108:];v:[12]u32;for j in 0..<12 {v[j]=u32le(b[j*4:])}
  if v[0]!=u32(k)||v[1]!=u32(k/192) {fail(k,0)}
  input:r.Parent_Event_Club_Input;input.club_present=v[2]!=0;input.manager=v[3];input.boss=v[4];input.manager_id=i32(v[5])
  for j in 0..<50 {input.roster[j]=u32le(b[48+j*4:])}
  for j in 0..<8 {input.attrs[j]={i8(b[248+j*2]),i8(b[249+j*2])};input.relation_map[j]=u32le(b[264+j*4:]);for q in 0..<6 {input.relations[j][q]=u32le(b[296+(j*6+q)*4:])}}
  p:[8]u32;for j in 0..<8 {p[j]=u32le(b[4540+j*4:])}
  prefix:r.Parent_Event_Prefix_Input;prefix.source_present=p[1]!=0;prefix.aux_present=p[2]!=0;prefix.source_id=0;prefix.count=i32(p[3]);prefix.flag=u8(p[4]);precisions:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64};prefix.precision=precisions[p[0]]
  for j in 0..<3 {prefix.words[j]=i16(u16(b[4572+j*2])|u16(b[4573+j*2])<<8)}
  extra:[12]u32;for j in 0..<12 {extra[j]=u32le(b[4642+j*4:])}
  list:r.Parent_Event_List;list.count=u16(extra[4]);list.head=u32(list.count>0);list.tail=u32(list.count);list.cursor=extra[5]
  logical:=u32((k/3)%64)
  for j in 0..<int(list.count) {for q in 0..<12 {list.nodes[j].payload[q]=u8(u32(j*31+q)+logical)};list.nodes[j].previous=u32(j);if j+1<int(list.count) {list.nodes[j].next=u32(j+2)}}
  date:=r.Parent_Date{i16(u16(extra[0])),u16(extra[0]>>16),extra[1]};scratch:=r.Parent_Date{i16(u16(extra[8])),u16(extra[8]>>16),extra[9]}
  state:=rng.State{v[8],int(v[6]),v[7]}
  dispatch:[6]u32;for j in 0..<6 {dispatch[j]=u32le(b[4834+j*4:])}
  full_input:=r.Parent_Event_Complete_Input{r.Parent_Event_Registered_Input{{prefix,input},date,scratch,i8(extra[2]),extra[3],u8(extra[7]),list,extra[6]!=0},{dispatch[0],dispatch[1],dispatch[2]},dispatch[3],dispatch[4],u8(dispatch[5])}
  complete,ok:=r.parent_event_complete(full_input,&state,table);if !ok {fail(k,1)}
  registered:=complete.registered
  combined:=registered.combined;out:=combined.club
  if p[6]==2 {
   repeated:=prefix;repeated.words=combined.prefix.words;repeated.flag=combined.prefix.flag
   repeat_input:=full_input;repeat_input.registered.combined.prefix=repeated;repeat_input.registered.scratch=registered.date.scratch;repeat_input.registered.date_flag=registered.date.flag;repeat_input.registered.list=registered.list
   again,again_ok:=r.parent_event_complete(repeat_input,&state,table)
   if !again_ok || again.registered.combined.prefix.updated || again.registered.combined.prefix.trace.count!=0 || again.registered.combined.club.call_count!=0 || again.registered.combined.club.draw_count!=0 || again.registered.allocation_count!=0 || again.registered.followup[0]!=0 || again.followup.count!=0 || again.registered.list!=registered.list || again.registered.combined.prefix.words!=combined.prefix.words || again.registered.combined.prefix.flag!=combined.prefix.flag {fail(k,2)}
  }
  for j in 0..<3 {
   if combined.prefix.words[j]!=i16(u16(b[4578+j*2])|u16(b[4579+j*2])<<8) {fail(k,4578+j*2)}
   for value,q in combined.prefix.extended[j] {off:=4584+j*10+q;if value!=b[off] {fail(k,off)}}
   integer:=combined.prefix.integers[j];if u32(integer)!=u32le(b[4614+j*4:]) {fail(k,4614+j*4)}
   high:u32=0;if integer<0 {high=0xffff_ffff};if high!=u32le(b[4626+j*4:]) {fail(k,4626+j*4)}
  }
  if u32(combined.prefix.flag)!=u32le(b[4638:]) || p[7]!=3*u32(combined.prefix.updated) {fail(k,4638)}
  total_draws:=out.draw_count+combined.prefix.trace.count
  for j in 0..<8 {for q in 0..<6 {off:=488+(j*6+q)*4;if out.relations[j][q]!=u32le(b[off:]) {fail(k,off)}}}
  for j in 0..<160 {d:r.Parent_Event_Club_Draw
   if j<int(combined.prefix.trace.count) {t:=combined.prefix.trace.records[j];d={t.site,t.bound,t.result,u32(t.before.index),u32(t.after.index)}} else if j<int(total_draws) {d=out.draws[j-int(combined.prefix.trace.count)]}
   values:=[5]u32{d.site,u32(d.bound),u32(d.result),d.before,d.after};for value,q in values {off:=680+j*20+q*4;if value!=u32le(b[off:]) {fail(k,off)}}}
  for j in 0..<53 {c:=out.calls[j];values:=[3]u32{c.site,c.first,c.second};for value,q in values {off:=3880+j*12+q*4;if value!=u32le(b[off:]) {fail(k,off)}}}
  values:=[6]u32{total_draws,out.call_count,out.policy_count,out.policy_result,u32(state.index),state.bias};for value,q in values {off:=4516+q*4;if value!=u32le(b[off:]) {fail(k,off)}}
  if state.crt!=v[11] {fail(k,44)}
  for j in 0..<4 {
   for value,q in registered.list.nodes[j].payload {off:=4690+j*12+q;if value!=b[off] {fail(k,off)}}
   values:=[2]u32{registered.list.nodes[j].next,registered.list.nodes[j].previous};for value,q in values {off:=4738+j*8+q*4;if value!=u32le(b[off:]) {fail(k,off)}}
  }
  tail:=[16]u32{u32(registered.list.count),registered.list.head,registered.list.tail,registered.list.cursor,registered.allocation_sizes[0],registered.allocation_sizes[1],registered.allocation_count,registered.followup[0],registered.followup[1],registered.followup[2],registered.followup[3],registered.followup[4],u32(u16(registered.date.scratch.day))|u32(registered.date.scratch.year)<<16,registered.date.scratch.leap,u32(registered.date.flag),registered.date.registrations}
  for value,q in tail {off:=4770+q*4;if value!=u32le(b[off:]) {fail(k,off)}}
  for value,j in complete.followup.message {off:=4858+j;if value!=b[off] {fail(k,off)}}
  for c,j in complete.followup.calls {values:=[3]u32{c.site,c.kind,c.target};for value,q in values {off:=5080+j*12+q*4;if value!=u32le(b[off:]) {fail(k,off)}}}
  if complete.followup.count!=u32le(b[5104:]) {fail(k,5104)}
  draws+=int(total_draws);calls+=int(out.call_count);policies+=int(out.policy_count)
 }
 fmt.printf("cases=%d mismatches=0 draws=%d relation_calls=%d policy_calls=%d\n",checked,draws,calls,policies)
}
