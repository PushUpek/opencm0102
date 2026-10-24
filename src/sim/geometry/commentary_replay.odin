package geometry
import r "../random"

Commentary_Replay_Input :: struct {
 snapshot:[134]u8,ball:[2]u8,players:[40][446]u8,
 cells:[108][2][11]u8,counts:[108][2]i8,tactics:[2][11]u16,
 carrier:i32,random:r.State,precision:r.Precision,
}
Commentary_Replay_Result :: struct {snapshot:[134]u8,random:r.State,draws:[dynamic]r.Draw_Record}
@(private)
commentary_replay_draw :: proc(o:^Commentary_Replay_Result,table:[]i32,p:r.Precision,bound:i32,site:u32)->(i32,bool){
 if len(o.draws)>1<<20{return 0,false}
 trace:r.Draw_Trace;value,ok:=r.bounded_traced(&o.random,table,bound,p,&trace,site);if !ok{return 0,false}
 append(&o.draws,..trace.records[:trace.count]);return value,true
}
// 006D1770, non-null134B output, valid slots. Caller owns/deletes draws.
// Invalid negative slots enter original diagnostic/UI paths outside this port.
commentary_replay :: proc(input:Commentary_Replay_Input,table:[]i32)->(o:Commentary_Replay_Result,ok:bool){
 i:=input
 if !r.valid(i.random,table,i.precision)||i.carrier< -1||i.carrier>=40{return {},false}
 o.snapshot=i.snapshot;o.random=i.random
 defer {if !ok{delete(o.draws)}}
 o.snapshot[0]=i.ball[0];o.snapshot[1]=i.ball[1]
 for j in 0..<22{o.snapshot[7+j*6]=0}
 for x in 0..<9{for y in 0..<12{
  cell:=x*12+y;center_x,center_y:=u8(x*3+1),u8(y*3+1);used:[9]i8
  first,valid:=commentary_replay_draw(&o,table,i.precision,2,0x6d1892);if !valid{return o,false}
  for turn in 0..<2 {
   side:=int(first);if turn==1{side=1-side}
   count:=i.counts[cell][side];if count>11{return o,false}
   for j in 0..<int(max(count,0)) {
    id:=int(i.cells[cell][side][j]);if id>=40{return o,false};player:=i.players[id];slot:=i8(player[0x19]);if slot<0||slot>10||player[0x27]>1{return o,false}
    dx,dy:=i32(1),i32(1)
    if id!=int(i.carrier) {
     attempts:=i16(0)
     for {
      if attempts==32767{return o,false}
      site_x,site_y:=u32(0x6d1989),u32(0x6d1992);if turn==1{site_x=0x6d1b6f;site_y=0x6d1b78}
      dx,valid=commentary_replay_draw(&o,table,i.precision,3,site_x);if !valid{return o,false};dy,valid=commentary_replay_draw(&o,table,i.precision,3,site_y);if !valid{return o,false};attempts+=1
      if i.carrier>=0&&i.players[i.carrier][0x102]==u8(x)&&i.players[i.carrier][0x103]==u8(y)&&dx==1&&dy==1{continue}
      if i32(used[dx*3+dy])>i32(attempts)/50{continue}
      break
     }
    }
    at:=2+6*(side*11+int(slot));o.snapshot[at]=center_x+u8(dx)-1;o.snapshot[at+1]=center_y+u8(dy)-1;o.snapshot[at+2]=player[0]
    role:u16;if choice_u32(player,0x19e)!=0{role=i.tactics[player[0x27]][slot]};o.snapshot[at+3]=u8(role);o.snapshot[at+4]=u8(role>>8);o.snapshot[at+5]=1
    used[dx*3+dy]=1
   }
  }
 }}
 return o,true
}
