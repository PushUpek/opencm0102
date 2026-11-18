package main
import "core:fmt"
import "core:os"
import n "../../src/sim/numeric"
import rec "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(2)};raw,err:=os.read_entire_file(os.args[1],context.allocator);assert(err==nil);defer delete(raw)
 count:=int(u32le(raw[4:]));assert(u32le(raw)==0x314D5446&&u32le(raw[8:])==124&&len(raw)==12+count*124)
 differences:=0
 for j in 0..<count{
  row:[31]u32;for k in 0..<31{row[k]=u32le(raw[12+j*124+k*4:])}
  pcs:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64}
  input:=rec.Late_Team_Publication_Input{precision=pcs[row[0]],score_bits=row[1],manager_relation={i16(row[2]),i16(row[3]),i16(row[4])},competition_strength=i16(row[5]),opposition_strength=i16(row[6]),club_strength=i16(row[7]),fixture40=u8(row[8]),fixture_id=transmute(i32)row[9],stage=u8(row[10]),manager_country=row[11],club_country=row[12],competition_country=row[13],history_sum=u64(row[14])|u64(row[15])<<32,history_count=u64(row[16])|u64(row[17])<<32,force_floor=u8(row[19]),manager_present=row[20]!=0,manager_info_present=row[21]!=0,previous_manager={i16(row[22]),i16(row[23]),i16(row[24])},previous_clubs={0x5A5A,0x5A5A},side=u8(row[25]),club_id=0,club_limit_235c=10000,partition_2350=1}
  value,valid:=rec.late_team_publication(input);assert(valid)
  if j==0{
   trials:=[4]rec.Late_Team_Publication_Input{input,input,input,input};trials[0].stage=8;trials[1].club_id=9998;trials[2].history_sum=7;trials[2].history_count=1;trials[3].score_bits=0x7FC00000
   for trial in trials{_,accepted:=rec.late_team_publication(trial);assert(!accepted)}
  }
  got:=[5]u32{u32(value.manager[0]),u32(value.manager[1]),u32(value.manager[2]),u32(value.clubs[0]),u32(value.clubs[1])};want:[5]u32;copy(want[:],row[26:])
  if got!=want{differences+=1;if differences<6{fmt.eprintf("case=%d input=%v got=%v want=%v\n",j,row[:26],got,want)}}
 }
 fmt.printf("cases=%d late_team_publication=true mismatches=%d\n",count,differences)
 if differences!=0{os.exit(3)}
}
