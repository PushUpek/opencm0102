package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
main :: proc(){if len(os.args)!=2{os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+384*2148||r.ldb_word(raw)!=0x31464745||r.ldb_word(raw[4:])!=384||r.ldb_word(raw[8:])!=2148{os.exit(2)};defer delete(raw)
for k in 0..<384{b:=raw[12+k*2148:];if r.ldb_word(b)!=u32(k)||r.ldb_word(b[4:])!=2{os.exit(3)};word,wok:=r.ldb_z(b[24:88]);pre,pok:=r.ldb_z(b[88:96]);out,ok:=r.grammar_french_metadata(word,string(pre),{i32(r.ldb_word(b[16:])),i32(r.ldb_word(b[20:]))});if !wok||!pok||!ok||u32(out.non_null)!=r.ldb_word(b[8:])||out.length!=r.ldb_word(b[12:]){fmt.eprintln(k,out);os.exit(3)};for v,j in out.text{if v!=b[100+j]{fmt.eprintln(k,j,v,b[100+j]);os.exit(3)}}}
fmt.println("cases=384 mismatches=0 French article raw metadata")}
