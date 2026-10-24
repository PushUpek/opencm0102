package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k,step,field:int){fmt.eprintf("sequence case=%d step=%d field=%d\n",k,step,field);os.exit(3)}
main :: proc(){
 if len(os.args)!=2&&len(os.args)!=3 {os.exit(1)};selected:=-1;if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0')}};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+128*18616||u32le(raw)!=0x3753514e||u32le(raw[4:])!=128||u32le(raw[8:])!=18616 {os.exit(2)}
 image:=make([]u8,3200*223);defer delete(image);images:[2][]u8;for &im in images {im=make([]u8,3200*223)};defer {for im in images {delete(im)}};ring:=make([][223]u8,3200);defer delete(ring)
 for k in 0..<128 {if selected>=0&&k!=selected {continue};
  b:=raw[12+k*18616:];if u32le(b)!=u32(k) {fail(k,0,0)}
  fill:=u8(u32le(b[8:])>>8);for &v,j in image {v=u8(u32(fill)+u32(j)*37+(u32(j)>>8))};state:r.Parent_Growing_Queue_State;state.counter=u32le(b[4:]);state.total=u32le(b[12:]);state.ring=ring;for &slot,j in ring {for &v,q in slot {v=image[j*223+q]}};for j in 0..<16 {state.partitions[j]={0xffff_ffff,0xffff_ffff,0}}
  input:r.Parent_Distribution_Input
  for j in 0..<16 {input.active[j]=1;input.primary[j]=u8(j/2+1)}
  for j in 0..<223 {input.message[j]=u8((k+j*3)%256)};r.recovery_put32(input.message[:],3013);r.recovery_put32(input.message[214:],k%8<4?0:state.counter+1)
  allocated:=state.total
  targets:=[24]u32{1,2,1,3,2,4,5,6,1,2,6,1,3,6,7,8,1,7,8,2,3,4,6,1}
  for step in 0..<24 {
   bb:=b[16+step*775:];input.target=targets[step];fail_at:u32
   if (u32le(b[8:])&255)%3!=0&&(step==6||step==14) {fail_at=(u32le(b[8:])&255)%3}
   for im,j in images {for &v,q in im {v=u8(u32(fill)+u32(step)*17+u32(j+1)*23+u32(q)*37+(u32(q)>>8))}}
   lost_before:=state.buffer_lost;total_before:=state.total
   out,ok:=r.parent_event_growing_queue(input,false,0,&state,fail_at,true,fill,nil,images[:]);if !ok||out.access_fault {fail(k,step,1)}
   if out.recovered_buffer {allocated=state.total}
   if state.buffer_lost {if out.allocation_count>1 {allocated=state.total-100}} else {allocated=state.total}
   values:=[10]u32{out.distribution.count,out.distribution.result,state.counter,out.distribution.diagnostics,out.writes,state.total,allocated,u32(state.buffer_lost),out.clears_delivery_global?0:0x12345678,out.allocation_count}
   for value,j in values {if value!=u32le(bb[223+j*4:]) {fail(k,step,223+j*4)}}
   for byte,j in out.distribution.message {if byte!=bb[j] {fail(k,step,j)}}
   for p,j in state.partitions {for value,q in p {if value!=u32le(bb[263+j*12+q*4:]) {fail(k,step,263+j*12+q*4)}}
    hash:u32;if p[0]!=0xffff_ffff&&p[0]+100<=allocated {hash=r.parent_queue_block_hash(ring[p[0]:p[0]+100])}
    if hash!=u32le(bb[455+j*4:]) {fail(k,step,455+j*4)}
   }
   for j in 0..<16 {expected:[4]u32;if u32(j)<out.allocation_count {size:=out.allocation_sizes[j];expected={j==0&&(lost_before||total_before==0)?1:2,size,(size+15)&0xffff_fff0,u32(fail_at==0||u32(j+1)!=fail_at)}};for value,q in expected {if value!=u32le(bb[519+j*16+q*4:]) {fail(k,step,519+j*16+q*4)}}}
   input.message=out.distribution.message;if state.buffer_lost {allocated=0}
  }
 };fmt.println("cases=128 steps=3072 mismatches=0 (old partitions reused after fresh recovery)")
}
