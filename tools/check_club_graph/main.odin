package main
import "core:os"
import "core:fmt"
import m "../../src/legacy/match"
main :: proc() {
 if len(os.args)!=2 {os.exit(1)}
 data,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil {os.exit(1)};defer delete(data)
 if len(data)!=6*32*256*12 {os.exit(2)};index:=0
 clubs:[132]m.Resolver_Club;for &club,i in clubs {club.id=i32(i)}
 humans:[4]m.Resolver_Human;states:[32]m.Resolver_Session;rows:[132]m.Source_Row;staff:[32]i32
 for &id,i in staff {id=i32(i*101-500)}
 root_ids:=[6]i32{3,89,90,94,95,99};flags:=[4]i32{0,1,-1,-2147483648};bytes:=[4]u8{0,1,128,255};human_ids:=[4]i32{15,16,17,16}
 for path in 0..<6 {for profile in 0..<32 {for raw in 0..<256 {
  for &h,j in humans {h={human_ids[j],(profile+j)%2!=0,i32(399+(profile+j)%3)}}
  for &s,i in states {s={flags[profile%4],flags[(profile/4)%4],bytes[(profile+i)%4],bytes[(profile/2+i)%4]}}
  parent_id:i32=3;if profile%3==0 {parent_id=95}else if profile%3==1 {parent_id=90}
  grand_id:i32=3;if profile%2!=0 {grand_id=90}
  clubs[3]={root_ids[path],u32(raw%5),true,0};clubs[90]={parent_id,u32((raw/5)%5),true,2};clubs[92]={grand_id,u32((raw/25)%5),true,0}
  controlled,ok:=m.resolve_club_control(clubs[:],humans[:],states[:],4,{32,100,5},profile&1!=0,bytes[(profile/2)%4],u32((raw+profile)%5),profile&8!=0)
  row,valid:=m.source_row_index_graph(clubs[:],humans[:],states[:],4,profile&16!=0,{32,100,5})
  if !ok || !valid {fmt.eprintf("Invalid graph path=%d profile=%d raw=%d\n",path,profile,raw);os.exit(3)}
  if row>=0 && row<132 {
   r:=&rows[int(row)];r.target_id=staff[profile]
   for &v,slot in r.staff_indices {pattern:=raw%24;v=i32((profile+1)%32);if pattern==20 {v = -1};if pattern<20 && slot==(pattern+int(row))%20 {v=i32(profile)};if pattern==22 && (slot==0 || slot==19) {v=i32(profile)};if pattern==23 && slot==19 {v=i32(profile)}}
  }
  slot,valid2:=m.select_source_slot_graph(clubs[:],humans[:],states[:],4,profile&16!=0,(raw/24)%2!=0,{32,100,5},rows[:],staff[:]);if !valid2 {os.exit(3)}
  for value,j in ([3]i32{i32(controlled),row,i32(slot)}) {expected:=transmute(i32)(u32(data[index])|u32(data[index+1])<<8|u32(data[index+2])<<16|u32(data[index+3])<<24);index+=4;if value!=expected {fmt.eprintf("Graph mismatch path=%d profile=%d raw=%d part=%d actual=%d expected=%d\n",path,profile,raw,j,value,expected);os.exit(4)}}
 }}}
 fmt.println(index/12)
}
