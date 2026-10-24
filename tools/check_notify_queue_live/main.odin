package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)<12 {os.exit(2)}
 count:=int(u32le(raw[4:]));if count<2||count>12800||count%2!=0 {os.exit(2)}
 if len(raw)!=12+count*1147||u32le(raw)!=0x3151514e||u32le(raw[8:])!=1147 {os.exit(2)}
 for k in 0..<count {
  b:=raw[12+k*1147:];input,previous,dest:[223]u8;copy(input[:],b[32:255]);copy(previous[:],b[255:478]);copy(dest[:],b[478:701])
  source:r.Notify_Message_Input
  source.first=u32le(input[5:]);source.kind=u32le(input[9:]);source.source_id=u32le(input[13:])
  for j in 0..<3 {source.names[j]=u32le(input[17+j*4:])}
  source.source_word10=u16(u32le(input[29:]));source.source_word12=u16(u32le(input[33:]));source.extra=u32le(input[37:]);source.global_flag=input[213];copy(source.current[:],input[205:213])
  payload,payload_ok:=r.notify_message_payload(source);if !payload_ok {os.exit(3)}
  for j in 0..<214 {if payload[j]!=input[j] {fmt.eprintf("live prepared field %d byte %d\n",k,j);os.exit(3)}}
  out,ok:=r.notify_queue_existing(u32le(b[4:]),u32le(b[8:]),u32le(b[12:]),input,previous,dest)
  if !ok||u32le(b)!=u32(k)||u32le(b[16:])!=1||out.next!=u32le(b[20:])||out.unread!=u32le(b[24:])||out.counter!=u32le(b[28:]) {fmt.eprintf("queue metadata %d\n",k);os.exit(3)}
  for j in 0..<223 {if out.message[j]!=b[701+j]||out.slot[j]!=b[924+j] {fmt.eprintf("queue %d byte %d\n",k,j);os.exit(3)}}
 }
 fmt.printf("cases=%d live-derived preparation and original queue mismatches=0\n",count)
}
