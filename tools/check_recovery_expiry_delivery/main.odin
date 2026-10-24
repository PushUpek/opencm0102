package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+4096*905||u32le(raw)!=0x35584552||u32le(raw[4:])!=4096||u32le(raw[8:])!=905 {os.exit(2)}
 for k in 0..<4096 {
  b:=raw[12+k*905:];input:r.Recovery_Expiry_Input;input.id=i32(u32le(b[8:]));input.record_count=i32(u32le(b[12:]));input.injury_count=3;input.flag=u32le(b[20:]);input.club_present=u32le(b[24:])!=0
  copy(input.row[:],b[40:71]);copy(input.injury[:],b[102:150]);history:r.Injury_History;history.length=int(u32le(b[28:]));copy(history.bytes[:],b[198:406])
  // Row offsets own history identity; these caller values are deliberately ignored.
  history.head= -123;history.tail= -456
  source:r.Notify_Message_Input;for j in 0..<3 {source.names[j]=u32le(b[614+j*4:])}
  source.source_word10=u16(u32le(b[626:]));source.source_word12=u16(u32le(b[630:]));source.global_flag=u8(u32le(b[634:]));copy(source.current[:],b[638:646])
  gate:r.Club_Notify_Input;gate.club_id=23;gate.manager_present=true;gate.manager_id=16;gate.global_count=32;gate.global_2350=8;gate.global_235c=32;gate.allocated_manager_rows=1
  previous,destination:[223]u8;for j in 0..<223 {previous[j]=0xa5;destination[j]=0xa5}
  prev_id:=u32le(b[658:]);mark:=u32le(b[662:]);for j in 0..<4 {previous[214+j]=u8(prev_id>>u32(j*8));destination[218+j]=u8(mark>>u32(j*8))}
  full,ok:=r.recovery_expiry_delivery(input,history,gate,source,u32le(b[646:]),u32le(b[650:]),u32le(b[654:]),previous,destination);out:=full.expiry
  if full.delivery.queue.next!=u32le(b[666:])||full.delivery.queue.unread!=u32le(b[670:])||full.delivery.queue.counter!=u32le(b[674:])||u32(full.delivery.admitted)!=u32le(b[678:]) {fmt.eprintf("expiry delivery metadata %d\n",k);os.exit(3)}
  for j in 0..<223 {if full.delivery.queue.slot[j]!=b[682+j] {fmt.eprintf("expiry delivery payload %d byte %d\n",k,j);os.exit(3)}}
  if !ok||u32le(b)!=u32(k)||u32(out.archived)!=u32le(b[36:])||out.history.length!=int(u32le(b[32:])) {fmt.eprintf("expiry-history metadata %d\n",k);os.exit(3)}
  for j in 0..<31 {if out.row[j]!=b[71+j] {fmt.eprintf("expiry-history row %d\n",k);os.exit(3)}}
  for j in 0..<48 {if out.injury[j]!=b[150+j] {fmt.eprintf("expiry-history injury %d\n",k);os.exit(3)}}
  for j in 0..<208 {if out.history.bytes[j]!=b[406+j] {fmt.eprintf("expiry-history file %d\n",k);os.exit(3)}}
 }
 fmt.println("cases=4096 continuous expiry/history/delivery mismatches=0")
}
