package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return r.ldb_word(b)}
main :: proc(){if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+48*1240||u32le(raw)!=0x354d4c43||u32le(raw[4:])!=48||u32le(raw[8:])!=1240 {os.exit(2)};defer delete(raw);db,de:=os.read_entire_file(os.args[2],context.allocator);if de!=nil {os.exit(2)};defer delete(db)
 for k in 0..<48 {b:=raw[12+k*1240:];if u32le(b)!=u32(k) {os.exit(3)};key,kok:=r.localization_3013_template(u32le(b[4:]));if !kok {os.exit(3)};record,found,valid:=r.language_ldb_lookup(db,transmute([]u8)key,u32le(b[12:]));if !valid||!found||record.language_id!=u32le(b[8:]) {os.exit(3)};args:[3][]u8;for &arg,j in args {arg,kok=r.ldb_z(b[24+j*64:24+(j+1)*64]);if !kok {os.exit(2)}}
 leading:u32;for leading<u32(len(key))&&key[leading]==' ' {leading+=1};out,length,ok:=r.localization_prepositions(record,args,{100,100},leading);if !ok||length!=u32le(b[16:])||u32le(b[20:])!=leading {fmt.eprintf("case=%d domain/length\n",k);os.exit(3)};for value,j in out {if value!=b[216+j] {fmt.eprintf("case=%d byte=%d model=%x native=%x\n",k,j,value,b[216+j]);os.exit(3)}}
 };fmt.println("cases=48 profiles=3 mismatches=0 French/Italian prepositions under neutral metadata100/100")}
