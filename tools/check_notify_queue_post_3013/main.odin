package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+4096*1167||u32le(raw)!=0x3150414e||u32le(raw[4:])!=4096||u32le(raw[8:])!=1167 {os.exit(2)}
 for k in 0..<4096 {
  b:=raw[12+k*1167:];input,previous,dest:[223]u8;copy(input[:],b[52:275]);copy(previous[:],b[275:498]);copy(dest[:],b[498:721])
  out,ok:=r.notify_queue_record_existing(u32le(b[4:]),u32le(b[8:]),u32le(b[12:]),input,previous,dest)
  if !ok||u32le(b)!=u32(k)||u32le(b[16:])!=1||out.next!=u32le(b[20:])||out.unread!=u32le(b[24:])||out.counter!=u32le(b[28:]) {fmt.eprintf("queue metadata %d\n",k);os.exit(3)}
  post:=r.notify_queue_post_3013(out.copied,u32le(b[32:]),u16(u32le(b[36:])),u32le(b[40:])!=0,0xa5)
  if post.calls!=u32le(b[44:])||u32(post.text_head)!=u32le(b[48:]) {os.exit(3)}
  for j in 0..<223 {if out.message[j]!=b[721+j]||out.slot[j]!=b[944+j] {fmt.eprintf("queue %d byte %d\n",k,j);os.exit(3)}}
 }
 fmt.println("cases=4096 original3013 action handler mismatches=0")
}
