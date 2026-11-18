package main
import "core:fmt"
import "core:os"
import n "../../src/sim/numeric"
import r "../../src/sim/random"
import rec "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
trace_count,trace_hash:u32
observe :: proc "contextless"(state:r.State,bound:i32,pc:n.Precision){trace_count+=1;trace_hash=(trace_hash~u32(bound))*16777619}
main :: proc(){
 if len(os.args)!=3{os.exit(2)}
 raw,err:=os.read_entire_file(os.args[1],context.allocator);assert(err==nil);defer delete(raw)
 bytes,e:=os.read_entire_file(os.args[2],context.allocator);assert(e==nil);defer delete(bytes)
 table:=[r.TABLE_COUNT]i32{};for j in 0..<r.TABLE_COUNT{table[j]=transmute(i32)u32le(bytes[j*4:])}
 count:=int(u32le(raw[4:]));assert(u32le(raw)==0x3150504C&&u32le(raw[8:])==148&&len(raw)==12+count*148)
 r.bounded_entry_observer=observe
 differences:=0
 for j in 0..<count{
  row:[37]u32;for k in 0..<37{row[k]=u32le(raw[12+j*148+k*4:])}
  trace_count=0;trace_hash=2166136261
  pcs:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64}
  input:=rec.Late_Player_Publication_Input{precision=pcs[row[0]],random={row[24],int(row[25]),row[26]},score_bits=row[1],fixture_id=transmute(i32)row[5],fixture40=u8(row[4]),stage=u8(row[6]),force_floor=u8(row[23]),competition_strength=i16(row[3]),opposition_strength=i16(row[7]),staff_country=row[8],club_country=row[9],competition_country=row[10],relation9=i16(row[11]),relation11=i16(row[12]),relation13=i16(row[13]),potential=i16(row[14]),temperament=i8(row[15]),attribute17=i8(row[16]),activity=i16(row[17]),history_sum=u64(row[18])|u64(row[19])<<32,history_count=u64(row[20])|u64(row[21])<<32,man_of_match=row[27],club_id=0,club_limit_235c=10000,partition_2350=1,staff_id=0,staff_limit=1,database_row_present=true}
  if j==0{
   unsupported:=[6]rec.Late_Player_Publication_Input{input,input,input,input,input,input}
   unsupported[0].stage=8
   unsupported[1].club_id=9998
   unsupported[2].fixture_id=72;unsupported[2].fixture40=0;unsupported[2].world_pointer=1
   unsupported[3].fixture_id=72;unsupported[3].fixture40=0;unsupported[3].competition_strength=20;unsupported[3].database_row[0]=1;unsupported[3].quality_head=1
   unsupported[4].history_sum=7;unsupported[4].history_count=1
   unsupported[5].history_sum=0x401C000000000000;unsupported[5].history_count=1
   before:=trace_count
   for trial in unsupported{_,accepted:=rec.late_player_publication(trial,table[:]);assert(!accepted&&trace_count==before)}
  }
  value,valid:=rec.late_player_publication(input,table[:]);assert(valid)
  got:=[9]u32{u32(value.ratings[0]),u32(value.ratings[1]),u32(value.ratings[2]),u32(value.attribute17),value.random.crt,u32(value.random.index),value.random.bias,trace_count,trace_hash};want:[9]u32;copy(want[:],row[28:])
  if got!=want{
   differences+=1;if differences<5{fmt.eprintf("case=%d input=%v got=%v want=%v\n",j,row[:28],got,want)}
  }
 }
 fmt.printf("cases=%d late_player_publication=true mismatches=%d\n",count,differences)
 if differences!=0{os.exit(3)}
}
