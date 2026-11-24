package main
import "core:os"
import "core:fmt"
import rec "../../src/sim/records"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(2)}
 raw,e:=os.read_entire_file(os.args[1],context.allocator);if e!=nil{os.exit(2)};defer delete(raw)
 if len(raw)<12||u32le(raw)!=0x32474C43||u32le(raw[8:])!=3149||len(raw)!=12+int(u32le(raw[4:]))*3149{os.exit(2)}
 count:=int(u32le(raw[4:]));for j in 0..<count{
  row:=raw[12+j*3149:][:3149];i:=rec.Coach_League_Eligibility_Input{special_manager=u32le(row)!=0,secondary_manager=u32le(row[4:])!=0,competition_present=true,competition=0x20000100,competition_id=i32(u32le(row[12:])),competition_count=i32(u32le(row[16:])),secondary_competition=u32le(row[20:])!=0?u32(0x20000100):0,club=u32le(row[24:]),special_ids={10,11,12,13,14,15}}
  copy(i.league[:],row[32:][:181]);i.members=row[575:][:118];children:[2]rec.Coach_League_Members
  for k in 0..<2{copy(children[k].record[:],row[213+k*181:][:181]);children[k].members=row[575+k*118:][:118]};i.children=children[:]
  i.standings_present=true;copy(i.standings[:],row[815:][:0x56A]);i.standings_rows=row[2201:][:8*0x76];i.club_id=i32(u32le(row[3145:]));
  got,ok:=rec.coach_league_eligibility(i);wanted:=u32le(row[811:]);if !ok||u32(got)!=wanted{fmt.eprintln("coach league mismatch",j,got,ok,wanted);os.exit(3)}
 }
 fmt.printf("cases=%d coach_league_standings=true mismatches=0\n",count)
}
