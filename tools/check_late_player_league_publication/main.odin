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
 count:=int(u32le(raw[4:]));assert(u32le(raw)==0x3240504C&&u32le(raw[8:])==172&&len(raw)==12+count*172)
 r.bounded_entry_observer=observe
 differences:=0
 for j in 0..<count{
  row:[43]u32;for k in 0..<43{row[k]=u32le(raw[12+j*172+k*4:])}
  trace_count=0;trace_hash=2166136261
  pcs:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64}
  input:=rec.Late_Player_Publication_Input{precision=pcs[row[0]],random={row[24],int(row[25]),row[26]},score_bits=row[1],fixture_id=transmute(i32)row[5],fixture40=u8(row[4]),stage=u8(row[6]),force_floor=u8(row[23]),competition_strength=i16(row[3]),opposition_strength=i16(row[7]),staff_country=row[8],club_country=row[9],competition_country=row[10],relation9=i16(row[11]),relation11=i16(row[12]),relation13=i16(row[13]),potential=i16(row[14]),temperament=i8(row[15]),attribute17=i8(row[16]),activity=i16(row[17]),history_sum=u64(row[18])|u64(row[19])<<32,history_count=u64(row[20])|u64(row[21])<<32,man_of_match=row[27],club_id=0,club_limit_235c=10000,partition_2350=1,staff_id=0,staff_limit=1,database_row_present=true}
  input.staff_age=i8(row[37]);input.club_strength=i16(row[38]);input.world_pointer=row[40];input.league_inputs_present=true;input.competition_id=transmute(i32)row[41]
  for k in 0..<9{input.classification_ids[k]=1000+i32(k)}
  if row[42]!=0{
   input.quality_head=0x1000;input.quality_records_present[0]=true
   input.quality_records[0][4]=row[42]==1?0:1;input.quality_records[0][0x4F]=u8(row[39])
   if row[42]==2{input.database_row[4]=1;input.quality_records_present[1]=true;input.quality_records[1][0x4F]=u8(row[39])}
   else{for k in 4..<8{input.database_row[k]=255}}
  }
  if j==0{
   trial:=input;trial.fixture_id=72;trial.fixture40=0;trial.competition_strength=20
   trial.quality_head=0x1000;trial.quality_records_present[0]=true
   unsupported:=[6]rec.Late_Player_Publication_Input{trial,trial,trial,trial,trial,trial}
   unsupported[0].world_pointer=1;unsupported[0].league_inputs_present=false
   unsupported[1].quality_records_present[0]=false
   unsupported[2].quality_records[0][4]=1;unsupported[2].database_row[4]=1
   unsupported[3].quality_records[0][4]=1;unsupported[3].database_row[4]=1;unsupported[3].quality_records_present[1]=true;unsupported[3].quality_records[1][4]=1
   unsupported[4].staff_age= -1
   unsupported[5].club_strength=10001
   for sample in unsupported{_,accepted:=rec.late_player_publication(sample,table[:]);assert(!accepted&&trace_count==0)}
  }
  value,valid:=rec.late_player_publication(input,table[:]);assert(valid)
  got:=[9]u32{u32(value.ratings[0]),u32(value.ratings[1]),u32(value.ratings[2]),u32(value.attribute17),value.random.crt,u32(value.random.index),value.random.bias,trace_count,trace_hash};want:[9]u32;copy(want[:],row[28:37])
  if got!=want{
   differences+=1;if differences<5{fmt.eprintf("case=%d input=%v got=%v want=%v\n",j,row[:28],got,want)}
  }
 }
 fmt.printf("cases=%d late_player_league_publication=true mismatches=%d\n",count,differences)
 if differences!=0{os.exit(3)}
}
