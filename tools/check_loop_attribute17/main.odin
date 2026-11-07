package main
import "core:fmt"
import "core:os"
import m "../../src/sim/match"
import n "../../src/sim/numeric"
main :: proc(){
 assert(len(os.args)==2)
 data,err:=os.read_entire_file(os.args[1],context.allocator);assert(err==nil&&len(data)%8==0)
 state:=new(m.Match_State);defer free(state)
 a:=state.fixture.arena[:];p:=m.PLAYERS
 modes:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64}
 for index in 0..<len(data)/8{
  row:=data[index*8:][:8]
  a[p+0x17]=row[1];m.put_u16(a,p+0x35,u16(row[4])|u16(row[5])<<8)
  m.put_u32(a,0x477A,row[3]!=0?u32(0xFFFFFFFF):u32(0))
  state.model.precision=modes[row[0]]
  changed,ok:=m.loop_attribute17(state,nil,p,i8(row[2]))
  if !ok||a[p+0x17]!=row[6]||u8(changed)!=row[7]{fmt.eprintf("case=%d input=%v port=%d,%v x86=%d,%d\n",index,row[:6],a[p+0x17],changed,row[6],row[7]);os.exit(3)}
 }
 fmt.printf("cases=%d mismatches=0\n",len(data)/8)
}
