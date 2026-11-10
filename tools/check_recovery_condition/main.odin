package main
import "core:fmt"
import "core:os"
import r "../../src/sim/records"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(2)};raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
 if len(raw)<12||u32le(raw)!=0x314E4352||u32le(raw[8:])!=178{os.exit(2)};count:=int(u32le(raw[4:]));if len(raw)!=12+count*178{os.exit(2)}
 pcs:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64}
 for k in 0..<count{
  row:=raw[12+k*178:][:178];if u32le(row)>2{os.exit(2)}
  input:=r.Recovery_Refresh_Input{precision=pcs[u32le(row)],id=transmute(i32)u32le(row[4:]),record_count=i32(u32le(row[8:])),record_present=u32le(row[12:])!=0,info_present=u32le(row[16:])!=0,index_limit=i32(u32le(row[24:])),club24=u32le(row[28:])!=0,club39=u32le(row[32:])!=0,info34=i8(u32le(row[36:]))}
  copy(input.row[:],row[40:71]);copy(input.current[:],row[71:79]);copy(input.date_scratch[:],row[79:87])
  got,value,ok:=r.recovery_condition_clubless(input,row[87:135],u32le(row[20:])!=0)
  expected_row:[31]u8;expected_scratch:[8]u8;copy(expected_row[:],row[135:166]);copy(expected_scratch[:],row[166:174])
  if !ok||value!=i16(u32le(row[174:]))||got.row!=expected_row||got.date_scratch!=expected_scratch{fmt.eprintf("recovery condition mismatch case=%d pc=%d value=%d expected=%d row_equal=%v scratch_equal=%v valid=%v\n",k,u32le(row),value,transmute(i32)u32le(row[174:]),got.row==expected_row,got.date_scratch==expected_scratch,ok);os.exit(3)}
 }
 fmt.printf("cases=%d recovery_condition=true mismatches=0\n",count)
}
