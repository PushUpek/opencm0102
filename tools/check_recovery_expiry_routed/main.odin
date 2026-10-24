package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+2624*1259||u32le(raw)!=0x37524552||u32le(raw[4:])!=2624||u32le(raw[8:])!=1259 {os.exit(2)}
 for k in 0..<2624 {
  b:=raw[12+k*1259:];input:r.Recovery_Expiry_Input;input.id=i32(u32le(b[8:]));input.record_count=i32(u32le(b[12:]));input.injury_count=3;input.flag=u32le(b[20:]);input.club_present=u32le(b[24:])!=0
  copy(input.row[:],b[40:71]);copy(input.injury[:],b[102:150]);history:r.Injury_History;history.length=int(u32le(b[28:]));copy(history.bytes[:],b[198:406])
  // Row offsets own history identity; these caller values are deliberately ignored.
  history.head= -123;history.tail= -456
  source:r.Notify_Message_Input;for j in 0..<3 {source.names[j]=u32le(b[614+j*4:])}
  source.source_word10=u16(u32le(b[626:]));source.source_word12=u16(u32le(b[630:]));source.global_flag=u8(u32le(b[634:]));copy(source.current[:],b[638:646])
  nodes:[4]r.Club_Notify_Node;managers:[2]r.Club_Notify_Manager;flags:[4]u8;pairs:[82]r.Club_Alternate_Pair
  for j in 0..<4 {nodes[j]={i32(u32le(b[925+j*12:])),i32(u32le(b[929+j*12:])),u32le(b[933+j*12:])};flags[j]=u8((j+1)*37)}
  for j in 0..<2 {m:=b[973+j*28:];managers[j]={i32(u32le(m)),u32le(m[4:]),u32le(m[8:]),u8(u32le(m[12:])),u8(u32le(m[16:])),u32le(m[20:])!=0,i32(u32le(m[24:]))}}
  selected:=k/32;profile:=k/4%8
  for j in 0..<82 {pairs[j]={u32(0x100000+j),u32(0x200000+j)}}
  left,right:=u32(24),u32(2);if profile==3 {left=2;right=24};if profile==1||profile==7 {right=0xffff_ffff}
  pairs[selected]={left,right};if profile==7 {pairs[(selected+1)%82]={25,0xffff_ffff}}
  full,ok:=r.recovery_expiry_routed(input,history,nodes[:],managers[:],flags[:],pairs[:],{0xffff_fff1,0xffff_fff2,102},source,u32le(b[646:]),u32le(b[654:]));out:=full.expiry
  if full.prepared.manager_token!=u32le(b[1255:]) {os.exit(3)}
  for j in 0..<4 {if full.prepared.flags[j]!=b[1029+j] {os.exit(3)}}
  for j in 0..<222 {expected:=u8(0xa5);if full.prepared.produced {expected=full.prepared.message[j]};if expected!=b[1033+j] {fmt.eprintf("prepared %d byte %d\n",k,j);os.exit(3)}}
  if u32(full.creation.allocated_bytes!=0)!=u32le(b[905:])||full.creation.allocated_bytes!=u32le(b[909:])||full.creation.total!=u32le(b[913:])||full.creation.start!=u32le(b[917:])||full.creation.block_hash!=u32le(b[921:]) {os.exit(3)}
  if full.creation.queue.next!=u32le(b[666:])||full.creation.queue.unread!=u32le(b[670:])||full.creation.queue.counter!=u32le(b[674:])||u32(full.prepared.produced)!=u32le(b[678:]) {fmt.eprintf("expiry delivery metadata %d\n",k);os.exit(3)}
  for j in 0..<223 {if full.creation.queue.slot[j]!=b[682+j] {fmt.eprintf("expiry delivery payload %d byte %d\n",k,j);os.exit(3)}}
  if !ok||u32le(b)!=u32(k)||u32(out.archived)!=u32le(b[36:])||out.history.length!=int(u32le(b[32:])) {fmt.eprintf("expiry-history metadata %d\n",k);os.exit(3)}
  for j in 0..<31 {if out.row[j]!=b[71+j] {fmt.eprintf("expiry-history row %d\n",k);os.exit(3)}}
  for j in 0..<48 {if out.injury[j]!=b[150+j] {fmt.eprintf("expiry-history injury %d\n",k);os.exit(3)}}
  for j in 0..<208 {if out.history.bytes[j]!=b[406+j] {fmt.eprintf("expiry-history file %d\n",k);os.exit(3)}}
 }
 fmt.println("cases=2624 continuous expiry/parent-alternate/routing mismatches=0")
}
