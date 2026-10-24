package main
import "core:os"
import "core:fmt"
import r "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return r.ldb_word(b)}
main :: proc(){if len(os.args)!=3 {os.exit(1)};raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil||len(raw)!=12+432*1108||u32le(raw)!=0x32544c43||u32le(raw[4:])!=432||u32le(raw[8:])!=1108 {os.exit(2)};defer delete(raw)
 db,de:=os.read_entire_file(os.args[2],context.allocator);if de!=nil {os.exit(2)};defer delete(db)
 keys:=[6]string{"<%s - Player Name (eg. Collymore)> goes AWOL","<%s - Player Name (eg. Collymore)> in transfer row","<%s - Player Name (eg. Collymore)> misses training","<%s - Player Name (eg. Collymore)> fails to return from leave","<%s - Player Name (eg. Collymore)> decided to report for training today and indicated a willingness to play for the club again.\n\nUnfortunately his return has caused some unrest among his team-mates.","<%s - Player Name (eg. Collymore)> has failed to return for training after his leave of absence.\n\nHis agent has contacted the club and indicated that the player has no intention of returning in the immediate future."}
 addresses:=[6]u32{0x988170,0x9881a0,0x9881d4,0x988208,0x988248,0x9884cc}
 for k in 0..<432 {b:=raw[12+k*1108:];if u32le(b)!=u32(k)||u32le(b[4:])!=addresses[k/8%6] {os.exit(3)}
  record,found,valid:=r.language_ldb_lookup(db,transmute([]u8)keys[k/8%6],u32le(b[12:]));if !valid||!found||record.language_id!=u32le(b[8:]) {os.exit(3)};name,nok:=r.ldb_z(b[20:84]);if !nok {os.exit(2)}
  out,length,ok:=r.localization_translated_headline(record,name);if !ok||length!=u32le(b[16:]) {fmt.eprintf("translated case=%d format=%s language=%d\n",k,string(record.format),record.language_id);os.exit(3)}
  for value,j in out {if value!=b[84+j] {fmt.eprintf("translated case=%d byte=%d model=%x original=%x\n",k,j,value,b[84+j]);os.exit(3)}}
 };fmt.println("cases=432 languages=9 mismatches=0 resource lookup+translated headlines")}
