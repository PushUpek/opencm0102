package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
import "core:bytes"
probe_entries:int
probe_observer :: proc "contextless" (state:r.State,bound:i32,precision:r.Precision){probe_entries+=1}
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
state :: proc(b:[]u8)->r.State{return {crt=u32le(b),index=int(u32le(b[4:])),bias=u32le(b[8:])}}
fail :: proc(k:int,s:string){fmt.eprintf("direction-apply case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=3&&len(os.args)!=4{os.exit(1)};b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(b)!=12+24576*2232||u32le(b[4:])!=24576||u32le(b[8:])!=2232{os.exit(2)};defer delete(b)
 paired:[]u8;defer delete(paired)
 if len(os.args)==4{paired,e=os.read_entire_file(os.args[3],context.allocator);if e!=nil||len(paired)!=len(b)||!bytes.equal(paired[:12],b[:12]){os.exit(2)}}
 agree_count,differ_count:=0,0
 phase:=u32le(b)==0x31504841;if !phase&&u32le(b)!=0x31445044{os.exit(2)}
 tb,te:=os.read_entire_file(os.args[2],context.allocator);if te!=nil||len(tb)!=204000{os.exit(2)};defer delete(tb);table:[51000]i32;for &x,j in table{x=i32(u32le(tb[j*4:]))};draws:=0
 for k in 0..<24576{
  row:=b[12+k*2232:];v:[24]u32;for &x,j in v{x=u32le(row[j*4:])};if v[0]!=u32(k)||v[22]!=u32(phase){fail(k,"ID/mode")}
  if phase {
   i:=g.Action_Begin_Phase_Input{};copy(i.phase[:],row[1880:1896]);for &x,j in i.arguments{x=v[4+j]};o:=g.action_begin_phase(i)
   for x,j in o{if x!=row[1896+j]{fail(k,"phase bytes")}}
   for j in 0..<892{if row[96+j]!=row[988+j]{fail(k,"phase player writes")}};if v[21]!=0{fail(k,"phase RNG")}
   continue
  }
  i:=g.Action_Direction_Apply_Input{tokens={0x20004796,v[2]!=0?0x20004796:0x20006a6e},match_present=v[3]!=0,flag=u8(v[4]),kind=u8(v[5]),score=i8(v[6]),special=u8(v[7]),extra=u8(v[8]),match_mode=u8(v[9]),clock=i16(v[10]),counters={u8(v[11]),u8(v[11]>>8)},random=state(row[48:]),precision=r.Precision(v[1])};copy(i.players[0][:],row[96:542]);copy(i.players[1][:],row[542:988]);o,ok:=g.action_direction_apply(i,table[:]);if !ok{fail(k,"domain")}
  if u32(o.flag)|(v[18]&0xffffff00)!=v[18]||v[18]&0xffffff00!=0xaabbcc00||o.float_bits!=v[19]||u32(o.counters[0])|u32(o.counters[1])<<8!=v[20]||o.random!=state(row[60:])||o.draws.count!=v[21]{fmt.eprintln(k,o.flag,o.float_bits,o.draws.count,"native",v[18:22]);fail(k,"outputs/PRNG")}
  for side in 0..<2{for x,j in o.players[side]{if x!=row[988+side*446+j]{fmt.eprintln("player",k,side,j,x,row[988+side*446+j]);fail(k,"player")}}}
  for j in 0..<int(o.draws.count){d:=o.draws.records[j];a:=row[1912+j*40:];if d.site!=u32le(a)||d.bound!=i32(u32le(a[4:]))||d.result!=i32(u32le(a[8:]))||d.before!=state(a[12:])||d.after!=state(a[24:])||d.depth!=u32le(a[36:]){fail(k,"ordered RNG")}}
  if len(paired)>0{
   other:=paired[12+k*2232:12+(k+1)*2232]
   for j in 0..<15{if j!=6&&u32le(other[j*4:])!=v[j]{fail(k,"paired input header")}}
   if !bytes.equal(row[96:988],other[96:988])||!bytes.equal(row[1880:1896],other[1880:1896]){fail(k,"paired input records")}
   native_same:=bytes.equal(row[60:88],other[60:88])&&bytes.equal(row[988:1880],other[988:1880])&&bytes.equal(row[1912:2232],other[1912:2232])
   r.bounded_entry_observer=probe_observer
   same,valid:=g.action_direction_apply_agrees(i,i8(u32le(other[24:])),table[:])
   if r.bounded_entry_observer!=probe_observer||probe_entries!=0{fail(k,"speculative observer entries")}
   r.bounded_entry_observer=nil
   if !valid||same!=native_same{fail(k,"native paired confluence")}
   if same{agree_count+=1}else{differ_count+=1}
  }
  draws+=int(o.draws.count)
 }
 fmt.printf("cases=24576 phase=%t RNG=%d mismatches=0\n",phase,draws)
 if len(paired)>0{
  if agree_count==0||differ_count==0{fail(0,"paired coverage")}
  fmt.printf("paired_agree=%d paired_differ=%d speculative_observer_entries=%d mismatches=0\n",agree_count,differ_count,probe_entries)
 }
}
