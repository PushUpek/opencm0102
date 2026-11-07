package main
import "core:os"
import "core:fmt"
import g "../../src/sim/geometry"
import r "../../src/sim/random"
u32le :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
main :: proc(){
 if len(os.args)!=2{os.exit(1)}
 data,error:=os.read_entire_file(os.args[1],context.allocator);if error!=nil||len(data)<8||u32le(data)!=0x31544753{os.exit(2)};defer delete(data)
 count:=int(u32le(data[4:]));if len(data)!=8+116*count{os.exit(2)}
 table:[51000]i32;draws:=0
 for index in 0..<count {
  row:=data[8+index*116:8+(index+1)*116];seed:=i32(row[9])
  for j in 1..<9{table[j]=seed*101+37*i32(j)}
  pc:=seed%3==0?r.Precision.Bits_24:seed%3==1?r.Precision.Bits_53:r.Precision.Bits_64
  input:=g.Selection_Action_Target_Input{x=i8(row[1]),y=i8(row[2]),ball_x=i8(row[7]),ball_y=i8(row[8]),side=row[0],angle=transmute(i16)(u16(row[10])|u16(row[11])<<8),phase=row[3],variant=row[4],field10b=row[5],match_mode=i8(row[6]),precision=pc}
  actual,ok:=g.selection_action_target(input,table[:])
  expected:=[6]u8{row[12],row[13],row[14],row[15],row[16],row[17]}
  observed:=[6]u8{actual.command,u8(actual.x),u8(actual.y),1,seed<2?u8(0):u8(1),u8(actual.draws.count)}
  if !ok||expected!=observed||actual.random!=(r.State{index=int(actual.draws.count)}){fmt.eprintf("selection-target case=%d input=%v expected=%v actual=%v ok=%v\n",index,input,expected,observed,ok);os.exit(3)}
  for draw,j in actual.draws.records[:actual.draws.count]{
   at:=20+j*12;want_site,want_bound,want_value:=u32le(row[at:]),i32(u32le(row[at+4:])),i32(u32le(row[at+8:]))
   if draw.site!=want_site||draw.bound!=want_bound||draw.result!=want_value{fmt.eprintf("selection-target RNG case=%d draw=%d actual=%v original=%X/%d/%d\n",index,j,draw,want_site,want_bound,want_value);os.exit(3)}
   draws+=1
  }
 }
 fmt.printf("cases=%d RNG=%d mismatches=0\n",count,draws)
}
