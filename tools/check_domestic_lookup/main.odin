package main
import "core:os"
import "core:fmt"
import rec "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(2)}
 raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil||len(raw)!=12+8192*132*4||u32le(raw)!=0x314B4C44{os.exit(2)};defer delete(raw)
 for j in 0..<8192{
  row:=raw[12+j*132*4:];count:=int(u32le(row));if count>128{os.exit(2)}
  ids:[128]i32;for i in 0..<count{ids[i]=i32(u32le(row[8+i*4:]))}
  index,ok:=rec.domestic_standings_lookup(ids[:count],i32(u32le(row[4:])))
  if !ok||index!=int(i32(u32le(row[520:]))){fmt.eprintln("lookup mismatch",j,index);os.exit(3)}
 }
 fmt.println("cases=8192 domestic_lookup=true mismatches=0")
}
