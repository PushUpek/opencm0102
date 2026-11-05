package main
import "core:os"
import "core:fmt"
import n "../../src/sim/numeric"

word :: proc(data:[]u8)->u32 {
 return u32(data[0])|u32(data[1])<<8|u32(data[2])<<16|u32(data[3])<<24
}
main :: proc(){
 data,err:=os.read_entire_file(os.args[1],context.allocator)
 if err!=nil||len(data)%20!=0{os.exit(2)}
 checked,rejected:=0,0
 for offset:=0;offset<len(data);offset+=20 {
  row:=data[offset:]
  base,valid:=n.sb_f32(word(row));if !valid{os.exit(2)}
  got,ok:=n.dispatch_skill_cube_bound(base,i32(word(row[4:])),i32(word(row[8:])),true,true)
  if !ok{rejected+=1;continue}
  if got!=i32(word(row[16:])){fmt.eprintln(offset/20,word(row),got,i32(word(row[16:])));os.exit(3)}
  checked+=1
 }
 fmt.printf("checked=%d rejected=%d mismatches=0\n",checked,rejected)
}
