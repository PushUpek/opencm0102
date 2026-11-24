package main
import "core:os"
import "core:fmt"
import rec "../../src/sim/records"
u :: proc(a:[]u8,at:int=0)->u32{return u32(a[at])|u32(a[at+1])<<8|u32(a[at+2])<<16|u32(a[at+3])<<24}
w :: proc(a:[]u8,at:int,v:u32){for j in 0..<4{a[at+j]=u8(v>>u32(j*8))}}
main :: proc(){
 if len(os.args)!=2{os.exit(2)};b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(b)!=12+8192*64||u(b)!=0x3152464C||u(b,4)!=8192||u(b,8)!=64{os.exit(2)};defer delete(b)
 for j in 0..<8192{
  row:=b[12+j*64:][:64];n:=int(u(row));rounds:=u(row,4);l:[218]u8;f:[80]u8;members:[20*59]u8
  w(l[:],0,0x969D1C);l[0x3E]=u8(n);l[0x43]=2;l[0x44]=255;l[0xA7]=u8(rounds);l[0xC2]=3;l[0xC3]=1
  w(f[:],0x1C,0x30000000);w(f[:],0x20,0x30000100);f[0x43]=u8(u(row,8));f[0x44]=u8(u(row,12))
  for k in 0..<n{w(members[:],k*59,0x30000000+u32(k)*256);if u(row,16)!=0{w(members[:],k*59+9,0x31000000+u32(k)*100)}}
  known:=rec.league_first_round_nonqualifying(l,members[:n*59],f)
  modes:=[3]u32{0x7F,0x27F,0x37F};mode:=modes[j%3]
  if !known||u(row,24)!=0||u(row,28)!=u32(j%3)||u(row,32)!=mode{fmt.eprintln("first round mismatch",j);os.exit(3)}
  // Explicit unknown guards: populated season, head-to-head, virtual rule,
  //point scheme, insufficient rounds, duplicate clubs and missing participant.
  for guard in 0..<7{
   a:=l;players:=members;fixture:=f
   switch guard{case 0:players[0x11]=1;case 1:w(players[:],5,1);case 2:w(a[:],0,1);case 3:a[0xC2]=2;case 4:a[0xA7]=1;case 5:w(players[:],59,0x30000000);case 6:w(fixture[:],0x20,0x1234)}
   if rec.league_first_round_nonqualifying(a,players[:n*59],fixture){fmt.eprintln("first round guard",j,guard);os.exit(3)}
  }
 }
 fmt.println("cases=8192 league_first_round=true mismatches=0 guards=7")
}
