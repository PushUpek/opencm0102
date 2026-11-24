package main
import "core:fmt"
import "core:os"
import rec "../../src/sim/records"
u32le :: proc(a:[]u8)->u32{return u32(a[0])|u32(a[1])<<8|u32(a[2])<<16|u32(a[3])<<24}
put32 :: proc(a:[]u8,at:int,v:u32){for k in 0..<4{a[at+k]=u8(v>>uint(8*k))}}
put16 :: proc(a:[]u8,at:int,v:u16){a[at]=u8(v);a[at+1]=u8(v>>8)}
main :: proc(){
 if len(os.args)!=2{os.exit(2)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);assert(e==nil);defer delete(raw)
 count:=int(u32le(raw[4:]));assert(u32le(raw)==0x31474C46&&u32le(raw[8:])==64&&len(raw)==12+count*64)
 differences,unknown,classified:=0,0,0
 for j in 0..<count{
  row:[16]u32;for k in 0..<16{row[k]=u32le(raw[12+j*64+4*k:])}
  input:=rec.Full_Time_League_Gate_Input{fixture_id=7,special_ids={100,101,102},league_present=row[3]!=0,first_club_present=true,fixture42=u8(row[8]),club=200}
  if row[1]!=0{input.special_ids[row[1]-1]=7}
  put32(input.competition[:],0x5D,row[2]);put32(input.league[:],4,0x123400)
  put16(input.league[:],0x3E,u16(row[5]));input.league[0x43]=u8(row[4]);put32(input.league[:],0xB1,row[6]);input.league[0xD9]=u8(row[9]);put16(input.league[:],0xA9,u16(row[10]))
  put32(input.first_club[:],0x57,row[7]&1!=0?0x123400:0);put32(input.first_club[:],0x60,row[7]&2!=0?0x123400:0)
  members:[118]u8
  put32(members[:],0,row[11]==1?200:100);put32(members[:],59,row[11]==2?200:100);members[0x37]=u8(row[12]);members[59+0x37]=u8(row[12])
  if row[6]!=0{input.members=members[:int(row[5])*59]}
  result:=rec.full_time_league_gate(input)
  actual:=[3]u32{result.classified?1:0,result.known?(result.qualifies?1:0):0xFFFFFFFF,1}
  want:=[3]u32{row[13],row[14],row[15]}
  if !result.known{unknown+=1};if result.classified{classified+=1}
  if actual!=want{differences+=1;if differences<=4{fmt.eprintf("case=%d input=%v actual=%v want=%v\n",j,row[:13],actual,want)}}
 }
 fmt.printf("cases=%d full_time_league_gate=true mismatches=%d unknown=%d classified=%d\n",count,differences,unknown,classified)
 if differences!=0{os.exit(3)}
}
