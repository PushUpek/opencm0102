package main
import "core:os"
import "core:fmt"
import rec "../../src/sim/records"
import n "../../src/sim/numeric"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 data,error:=os.read_entire_file(os.args[1],context.allocator);if error!=nil{os.exit(1)};defer delete(data)
 if len(data)>=12&&u32le(data)==0x314c4552{check_relations(data);return}
 if len(data)<12||u32le(data)!=0x31544152||u32le(data[8:])!=128{os.exit(2)}
 count:=int(u32le(data[4:]));if len(data)!=12+count*128{os.exit(2)}
 manager_calls,relation_calls:=0,0
 for k in 0..<count{
  row:[32]u32;for &v,j in row{v=u32le(data[12+k*128+j*4:])}
  i:=rec.Player_Rating_Input{seed=row[2],player_id=row[3],coach_id=row[4],coach_present=row[5]!=0,owner_present=row[6]!=0,manager_present=row[7]!=0,mode=u8(row[9]),supplied=i16(row[10]),current=i16(row[11]),potential=i16(row[12]),relation9=i16(row[13]),relation11=i16(row[14]),relation13=i16(row[15]),age=i8(row[16]),role=u8(row[17]),manager04=i16(row[18]),manager17=i8(row[19]),manager18=i8(row[20]),player_club=row[21],coach_club=row[22],player_country=row[23],coach_country=row[24],player_nation=row[25],coach_nation=row[26],precision=n.Precision(row[1])}
  actual,ok:=rec.player_rating(i)
  if !ok||actual.value!=i16(row[27])||actual.manager_calls!=int(row[28])||actual.relation_calls!=int(row[29])||row[30]!=1||row[31]!=1{fmt.eprintln("rating",k,i,"actual",actual,"expected",i16(row[27]),row[28],row[29],"ok",ok);os.exit(3)}
  manager_calls+=actual.manager_calls;relation_calls+=actual.relation_calls
 }
 // Different primary nationality must not silently become a supplied relation.
 rejected:=rec.Player_Rating_Input{supplied= -1,coach_present=true,player_nation=1,coach_nation=2,precision=.Bits_64}
 _,ok:=rec.player_rating(rejected);if ok{os.exit(3)}
 fmt.printf("rating cases=%d manager_calls=%d relation_calls=%d unsupported_rejected=true mismatches=0\n",count,manager_calls,relation_calls)
}

check_relations :: proc(data:[]u8){
 count:=int(u32le(data[4:]));if u32le(data[8:])!=128||len(data)!=12+count*128{os.exit(2)}
 for k in 0..<count {
  row:[32]u32;for &v,j in row{v=u32le(data[12+k*128+j*4:])}
  i:=rec.Player_Rating_Input{coach_present=row[1]!=0,owner_present=row[2]!=0,player_club=row[3],coach_club=row[4],player_country=row[5],coach_country=row[6],player_nation=row[7],coach_nation=row[8],coach_secondary=row[9],player_nation_id=row[10],coach_nation_id=row[11],coach_secondary_id=row[12],player_country_id=row[13],partner_id=row[14],staff_limit=row[15],coach_club_rating=i16(row[16]),relation9=i16(row[17]),relation11=i16(row[18]),relation13=i16(row[19]),eligibility_present=true}
  for &v,j in i.nation_ids{v=row[20+j]}
  value,ok:=rec.player_rating_relation(i)
  if !ok||value!=i16(row[30])||row[31]!=1{fmt.eprintln("relation",k,i,value,ok,"expected",i16(row[30]));os.exit(3)}
 }
 unsupported:=rec.Player_Rating_Input{eligibility_present=true,coach_present=true,player_nation=1,coach_nation=2,player_nation_id=150,coach_nation_id=61,nation_ids={61,161,207,129,93,11,134,95,200,150}}
 _,ok:=rec.player_rating_relation(unsupported);if ok{os.exit(3)}
 fmt.printf("relation cases=%d unsupported_usa=true mismatches=0\n",count)
}
