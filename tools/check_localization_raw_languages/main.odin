package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return r.ldb_word(b)}
main :: proc(){if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+576*1248||u32le(raw)!=0x384d4c43||u32le(raw[4:])!=576||u32le(raw[8:])!=1248 {os.exit(2)};defer delete(raw);db,de:=os.read_entire_file(os.args[2],context.allocator);if de!=nil {os.exit(2)};defer delete(db)
 for k in 0..<576 {b:=raw[12+k*1248:];if u32le(b)!=u32(k) {os.exit(3)};key,kok:=r.localization_3013_template(u32le(b[4:]));if !kok {os.exit(3)};record,found,valid:=r.language_ldb_lookup(db,transmute([]u8)key,u32le(b[12:]));if !valid||!found||record.language_id!=u32le(b[8:]) {os.exit(3)};args:[3][]u8;for &arg,j in args {arg,kok=r.ldb_z(b[32+j*64:32+(j+1)*64]);if !kok {os.exit(2)}}
 leading:u32;for leading<u32(len(key))&&key[leading]==' ' {leading+=1};out,length,ok:=r.localization_raw_name_metadata(record,args,{i32(u32le(b[24:])),i32(u32le(b[28:]))},leading);if !ok||length!=u32le(b[16:])||u32le(b[20:])!=leading {fmt.eprintf("case=%d domain=%v length=%d expected=%d translated=%v args=%v out=%s native=%s\n",k,ok,length,u32le(b[16:]),record.translated,record.args,string(out[:length]),string(b[224:224+int(u32le(b[16:]))]));os.exit(3)};for value,j in out {if value!=b[224+j] {fmt.eprintf("case=%d byte=%d model=%x native=%x\n",k,j,value,b[224+j]);os.exit(3)}}
 };fmt.println("cases=576 languages=9 mismatches=0 raw-name FF/FF")}
