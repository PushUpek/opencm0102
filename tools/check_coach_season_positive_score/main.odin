package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
import rec "../../src/sim/records"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
put32 :: proc(b:[]u8,v:u32){for j in 0..<4{b[j]=u8(v>>uint(j*8))}}
put16 :: proc(b:[]u8,v:u16){b[0]=u8(v);b[1]=u8(v>>8)}
main :: proc(){
 if len(os.args)!=2{os.exit(2)};raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
 if len(raw)<12||u32le(raw)!=0x31444343||u32le(raw[8:])!=636{os.exit(2)};count:=int(u32le(raw[4:]));if len(raw)!=12+count*636{os.exit(2)}
 pcs:=[3]n.Precision{.Bits_24,.Bits_53,.Bits_64}
 for k in 0..<count{
  row:=raw[12+k*636:][:636];v:[32]u32;for &x,j in v{x=u32le(row[j*4:])};if v[0]>2{os.exit(2)}
  i:=g.Coach_Domestic_Score_Input{staff_present=v[2]!=0,info_present=v[3]!=0,live_present=v[4]!=0,seed=v[5],staff_limit=i32(v[7]),staff_token=0x1000,club_token=0x3000,club_present=true,player_club_present=true,team_present=true,nation_present=true,nation11c=1,policy=v[1],role=u16(v[19]),other_role=u16(v[20]),options=u64(v[21])|u64(v[22])<<32,slot_options=u8(v[23]),team_options=v[24],clock=i16(v[17]),period=i16(v[18]),database_present=true,link_index=0,history_count=i32(v[30]),first_present=v[27]!=0,sixth_present=v[28]!=0,precision=pcs[v[0]],injuries=row[229:277]}
  copy(i.attributes[:],row[128:198]);copy(i.recovery.row[:],row[198:229]);copy(i.first[:],row[277:309]);copy(i.sixth[:],row[309:341])
  i.recovery.current={200,0,0xD1,7,1,0,0,0};i.recovery.date_scratch={0x57,0x13,0x68,0x24,0x11,0x77,0xaa,0x55};i.recovery.club39=true;i.recovery.info34=i8(i.attributes[0x34]);i.recovery.index_limit=0
  put32(i.staff[:],v[6]);i.staff[0x18]=u8(v[8]);put32(i.staff[0x39:],v[9]==0?0x3000:0x4000);put32(i.staff[0x61:],0x6000)
  put32(i.club[:],0);put32(i.club[0x53:],0x5000);put32(i.player_club[0x53:],v[9]<2?0x5000:0x1000)
  put32(i.database_row[:],v[10]!=0?0:0xffffffff);put32(i.database_row[4:],0xffffffff);put32(i.link[4:],0)
  i.live[0]=u8(v[14]);i.live[0x19]=u8(v[13]);i.live[0x1F]=u8(v[15]);put16(i.live[0x35:],u16(v[16]));put32(i.live[0x4D:],v[11]);put32(i.live[0x59:],v[12])
  if v[25]!=0{put32(i.team[0x3B:],i.staff_token)};if v[26]!=0{put32(i.team[6+int(v[26]-1)*4:],i.staff_token)}
  i.coach_present=true;i.coach_token=0x7000;i.manager_present=k%16384%5!=0
  copy(i.coach[:],row[384:494]);copy(i.manager[:],row[494:528])
  put32(i.coach[0x39:],i.club_token);put32(i.coach[0x69:],i.manager_present?0x8000:0)
  put32(i.club[0xCF:],i.coach_token);put32(i.team[0x1B:],i.coach_token);put32(i.team[0x1F:],i.manager_present?0x8000:0)
  copy(i.link[:],row[528:608]);i.season_flags_known=true;copy(i.season_flags[:],row[622:630]);i.season_table_known=true;i.season_table=row[608:622];i.nationality_primary_known=true;i.nationality_primary7f=row[630];i.nation76_known=true;i.nation76=row[631]
  result,ok:=g.coach_domestic_score(i);expected:=transmute(i32)u32le(row[341:]);after:[31]u8;scratch:[8]u8;copy(after[:],row[345:376]);copy(scratch[:],row[376:384])
  cache:=transmute(i32)u32le(row[632:]);cache_ok:=(!result.link_cache_written&&cache== -2)||(result.link_cache_written&&cache==result.link_cache_index)
  if !cache_ok||!ok||result.value!=expected||result.recovery.row!=after||result.recovery.date_scratch!=scratch{fmt.eprintf("coach domestic mismatch case=%d pc=%d got=%v expected=%d row_equal=%v scratch_equal=%v valid=%v\n",k,v[0],result,expected,result.recovery.row==after,result.recovery.date_scratch==scratch,ok);os.exit(3)}
 }
 fmt.printf("cases=%d coach_season_positive_score=true mismatches=0\n",count)
}
