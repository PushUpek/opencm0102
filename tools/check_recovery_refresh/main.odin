package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
fail :: proc(k:int,s:string){fmt.eprintf("recovery-refresh mismatch case=%d %s\n",k,s);os.exit(3)}
main :: proc(){
 if len(os.args)!=2 {os.exit(1)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(2)};defer delete(raw)
 if len(raw)!=12+24576*232||(u32le(raw)!=0x31564652&&u32le(raw)!=0x31564c52)||u32le(raw[4:])!=24576||u32le(raw[8:])!=232 {os.exit(2)}
 lookup:=u32le(raw)==0x31564c52
 precision:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64};updates,elapsed_total:=0,0
 for k in 0..<24576 {
  b:=raw[12+k*232:];pc,scenario,ability:=u32le(b[4:]),u32le(b[8:]),u32le(b[12:])
  if u32le(b)!=u32(k)||pc!=u32(k%3)||scenario!=u32(k/768%8)||ability!=u32(k/3%256) {fail(k,"input")}
  input:r.Recovery_Refresh_Input
  input.record_present=scenario!=4||lookup;input.id=i32(u32le(b[16:]));input.record_count=8;input.index_limit=i32(u32le(b[220:]))
  input.info_present=u32le(b[16+0x61:])!=0;input.info34=i8(u8(ability));input.precision=precision[pc]
  input.club24=u32le(b[16+0x24:])!=0;input.club39=u32le(b[16+0x39:])!=0
  copy(input.row[:],b[126:157]);copy(input.current[:],b[188:196]);copy(input.date_scratch[:],b[196:204])
  out:r.Recovery_Refresh_Result;ok:bool;token:u32
  if lookup {out,token,ok=r.recovery_lookup_clubless(input,9)}else{out,ok=r.recovery_refresh_clubless(input)}
  if !ok {fail(k,"domain")}
  if token!=u32le(b[224:]) {fail(k,"returned row token")}
  hinted:=input;hinted.row=out.row
  hint,hint_ok:=r.recovery_hint(hinted);if !hint_ok||u32(hint)!=u32le(b[228:]) {fail(k,"hint")}

  for v,i in out.row {if v!=b[157+i] {fail(k,"row")}}
  for v,i in out.date_scratch {if v!=b[204+i] {fail(k,"date scratch")}}
  if out.elapsed!=i32(u32le(b[212:]))||out.updated!=(u32le(b[216:])!=0) {fail(k,"elapsed/update count")}
  if out.updated {updates+=1;elapsed_total+=int(out.elapsed)}
  // The first refresh publishes the current date; another call must hit cache
  // and leave both the row and shared date scratch unchanged.
  again:=input;again.row=out.row;again.date_scratch=out.date_scratch
  second,second_ok:=r.recovery_refresh_clubless(again)
  if !second_ok||second.updated||second.row!=out.row||second.date_scratch!=out.date_scratch {fail(k,"repeat cache")}
  if out.updated {
   unsupported:=input;unsupported.club39=true
   _,accepted:=r.recovery_refresh_clubless(unsupported);if accepted {fail(k,"club domain rejection")}
   unsupported=input;unsupported.row[14]=0;unsupported.row[15]=0;unsupported.row[16]=0;unsupported.row[17]=0
   _,accepted=r.recovery_refresh_clubless(unsupported);if accepted {fail(k,"injury domain rejection")}
  }
 }
 fmt.printf("lookup=%v cases=24576 updates=%d elapsed_sum=%d mismatches=0\n",lookup,updates,elapsed_total)
}
