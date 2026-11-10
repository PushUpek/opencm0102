package main
import "core:fmt"
import "core:os"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(2)}
 raw,err:=os.read_entire_file(os.args[1],context.allocator);if err!=nil{os.exit(2)};defer delete(raw)
 if len(raw)>=12&&u32le(raw)==0x32504343{check_sort(raw);return}
 if len(raw)<12||u32le(raw)!=0x31504343||u32le(raw[8:])!=64{os.exit(2)}
 count:=int(u32le(raw[4:]));if len(raw)!=12+count*64{os.exit(2)}
 for j in 0..<count{
  row:=raw[12+j*64:];pc:=u32le(row);if pc>2{os.exit(2)}
  modes:=[3]r.Precision{.Bits_24,.Bits_53,.Bits_64};v:[2]g.Coach_Candidate
  for side in 0..<2{w:=row[4+side*28:];v[side]={present=u32le(w)!=0,aux_present=u32le(w[4:])!=0,slot=i8(u32le(w[8:])),role=u16(u32le(w[12:])),goalkeeper=i8(u32le(w[16:])),performance=i16(u32le(w[20:])),energy_bits=u32le(w[24:])}}
  got,ok:=g.coach_candidate_compare(v[0],v[1],modes[pc]);wanted:=transmute(i32)u32le(row[60:])
  if !ok||got!=wanted{fmt.eprintf("coach comparator mismatch case=%d got=%d expected=%d valid=%v\n",j,got,wanted,ok);os.exit(3)}
 }
 fmt.printf("cases=%d coach_candidate_compare=true mismatches=0\n",count)
}

check_sort :: proc(raw:[]u8){
 count:=int(u32le(raw[4:]));if u32le(raw[8:])!=648||len(raw)!=12+count*648{os.exit(2)}
 modes:=[3]r.Precision{.Bits_24,.Bits_53,.Bits_64}
 for j in 0..<count{
  row:=raw[12+j*648:];pc,amount:=u32le(row),int(u32le(row[4:]));if pc>2||amount<0||amount>20{os.exit(2)}
  entries:[20]g.Coach_Candidate;list:[20]int
  for side in 0..<20{w:=row[8+side*28:];entries[side]={present=u32le(w)!=0,aux_present=u32le(w[4:])!=0,slot=i8(u32le(w[8:])),role=u16(u32le(w[12:])),goalkeeper=i8(u32le(w[16:])),performance=i16(u32le(w[20:])),energy_bits=u32le(w[24:])};list[side]=side}
  if !g.coach_candidate_sort(entries[:],list[:amount],modes[pc]){os.exit(3)}
  for i in 0..<amount{wanted:=int(u32le(row[568+i*4:]))-1;if list[i]!=wanted{fmt.eprintf("coach sort mismatch case=%d at=%d got=%d expected=%d\n",j,i,list[i],wanted);os.exit(3)}}
 }
 fmt.printf("cases=%d coach_candidate_sort=true mismatches=0\n",count)
}
