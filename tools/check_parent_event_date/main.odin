package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2 && len(os.args)!=3 {os.exit(1)}
 selected:=-1;if len(os.args)==3 {selected=0;for ch in os.args[2] {if ch<'0'||ch>'9' {os.exit(1)};selected=selected*10+int(ch-'0')}}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+12800*80||u32le(raw)!=0x31444550||u32le(raw[4:])!=12800||u32le(raw[8:])!=80 {os.exit(2)}
 checked:=0
 for k in 0..<12800 {
  if selected>=0 && selected!=k {continue};checked+=1;b:=raw[12+k*80:];v:[20]u32;for j in 0..<20 {v[j]=u32le(b[j*4:])}
  out,ok:=r.parent_date_helper({{i16(v[2]),u16(v[3]),v[4]},{i16(v[8]),u16(v[9]),v[10]},v[5],u8(v[6]),v[7]})
  values:=[8]u32{u32(u16(out.output.day))|u32(out.output.year)<<16,out.output.leap,u32(u16(out.source.day))|u32(out.source.year)<<16,out.source.leap,u32(u16(out.scratch.day))|u32(out.scratch.year)<<16,out.scratch.leap,u32(out.flag),out.registrations}
  if !ok || v[0]!=u32(k) || v[1]!=u32(k/256) {os.exit(3)}
  for value,j in values {if value!=v[12+j] {fmt.eprintf("date mismatch case=%d field=%d got=%x expected=%x\n",k,j,value,v[12+j]);os.exit(3)}}
 }
 if checked==0 {os.exit(1)};fmt.printf("cases=%d mismatches=0\n",checked)
}
