package main
import "core:fmt"
import "core:os"
import rec "../../src/sim/records"
u :: proc(b:[]u8,at:int=0)->u32{return u32(b[at])|u32(b[at+1])<<8|u32(b[at+2])<<16|u32(b[at+3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(2)};b,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(b)!=12+8192*788||u(b)!=0x31454E53||u(b,4)!=8192||u(b,8)!=788{os.exit(2)};defer delete(b)
 positives:=0
 for j in 0..<8192{
  row:=b[12+j*788:][:788];i:=rec.Staff_Full_Name_Input{staff_present=u(row)!=0,session_present=u(row,8)!=0,current_human_present=u(row,12)!=0,literal=row[224:][:64]}
  mask:=u(row,4);if mask&1!=0{i.first=row[32:][:64]};if mask&2!=0{i.last=row[96:][:64]};if mask&4!=0{i.common=row[160:][:64]}
  result,ok:=rec.staff_full_name_equal(i);mode:=[3]u32{0x7f,0x27f,0x37f};same:=true
  for byte,k in result.name{if byte!=row[288+k]{same=false;break}}
  if !ok||u32(result.equal)!=u(row,20)||u32(result.length)!=u(row,24)||u(row,28)!=mode[j%3]||!same{fmt.eprintln("staff name mismatch",j,result.equal,u(row,20));os.exit(3)}
  if result.equal{positives+=1}
  i.staff_present=true;i.session_present=true;i.current_human_present=true;i.alias_table=1
  _,valid:=rec.staff_full_name_equal(i);if valid{fmt.eprintln("staff alias guard",j);os.exit(3)}
 }
 fmt.printf("cases=8192 staff_full_name_equal=true mismatches=0 positives=%d alias_guard=true\n",positives)
}
