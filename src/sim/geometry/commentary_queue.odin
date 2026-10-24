package geometry
import r "../random"

// Raw 006D6F70 queue layout. Definition inputs are the game's data, not outcomes.
Commentary_Definition :: struct {kind:u8,history:i8,urgent,clear:bool,count:i16,bound:i32,weights:[8]i16}
Commentary_Queue_Input :: struct {
 queue:[0x2d6c]u8,code:i16,player,side,other,other_side:u8,extra:u32,
 match_mode:u8,fixture_filter:bool,clock,period:i16,minute_clock:bool,
 definition:Commentary_Definition,kinds:[677]u8,random:r.State,precision:r.Precision,
}
Commentary_Queue_Result :: struct {queue:[0x2d6c]u8,mark_offset:u32,marked,finished:bool,random:r.State,draws:r.Draw_Trace}
@(private)
commentary_word :: proc(q:[]u8,off:int)->i16{return i16(u16(q[off])|u16(q[off+1])<<8)}
@(private)
commentary_put :: proc(q:[]u8,off:int,v:i16){q[off]=u8(v);q[off+1]=u8(u16(v)>>8)}

// Full queue operation for the direct messages reached by current route tests.
// Filtering, replay snapshots and recursive message families require other ports.
commentary_queue :: proc(i:Commentary_Queue_Input,table:[]i32)->(o:Commentary_Queue_Result,ok:bool){
 if !r.valid(i.random,table,i.precision){return {},false}
 if i8(i.side)<0||i8(i.side)>1||i8(i.other_side)< -1||i8(i.other_side)>1||i.code<0x1f40||i.code>=0x21e5{return {queue=i.queue,random=i.random},true}
 switch i.code{case 0x2168,0x211d,0x2133,0x216d,0x1f40,0x21de:case:return {},false}
 if i.match_mode!=2||i.fixture_filter||i.queue[3]!=0||i.definition.count>8||i.definition.history>12{return {},false}
 weights:=i.definition.weights
 return commentary_queue_stage(i,table,weights[:])
}

@(private)
commentary_queue_stage :: proc(i:Commentary_Queue_Input,table:[]i32,weights:[]i16)->(o:Commentary_Queue_Result,ok:bool){
 if !r.valid(i.random,table,i.precision){return {},false}
 o.queue=i.queue;o.random=i.random
 if i8(i.side)<0||i8(i.side)>1||i8(i.other_side)< -1||i8(i.other_side)>1||i.code<0x1f40||i.code>=0x21e5{return o,true}
 d:=i.definition
 if d.count>1&&int(d.count)>len(weights){return {},false}
 q:=o.queue[:]
 for off in ([3]int{8,12,14}){if commentary_word(q,off)<0||commentary_word(q,off)>=12{return {},false}}
 if commentary_word(q,6)<0||commentary_word(q,6)>700{return {},false}
 o.marked=true;o.mark_offset=u32(4*(i32(i.code)+1000*i32(i8(i.side)))-0x7ae2)
 if i32(choice_u32_from_slice(q,0x2d68))!=i32(i.period){event_put32(q,0x2d68,u32(i32(i.period)));for off in ([3]int{8,12,14}){commentary_put(q,off,0)};q[5]=0;q[2]=0}
 minute:=u8(i.clock/11);if i.minute_clock{minute=u8(i.clock)}
 chosen:=i.side
 switch i.period{case 0,1:chosen=minute;case 495:chosen=44;case 990:chosen=89;case 1155:chosen=104;case 1320:chosen=119}
 if i32(i8(chosen))>=i32(minute){chosen=minute}
 index:=int(commentary_word(q,8));at:=0x30+14*index;q[at+4]=chosen;commentary_put(q,at+2,0)
 if d.count>1 {
  draw,valid:=r.bounded_traced(&o.random,table,d.bound,i.precision,&o.draws,0x6d71b9);if !valid{return {},false}
  sum:=i32(0)
  for j in 0..<int(d.count){sum+=i32(weights[j]);if draw<sum{commentary_put(q,at+2,i16(j));break}}
 }
 commentary_put(q,at,i.code);q[at+5]=i.player;q[at+6]=i.side;q[at+7]=i.other;q[at+8]=i.other_side;event_put32(q,at+9,i.extra);q[at+13]=255
 if d.history>0||d.urgent||q[1]!=255 {
  first:=index;old:=int(commentary_word(q,14))
  for j:=1;j<int(d.history);j+=1{if first!=old{first=(first+11)%12}}
  if first==old&&first!=index{first=(first+1)%12}
  history:=int(commentary_word(q,6));current:=first
  for history<700 {
   code:=commentary_word(q,0x30+current*14)
   if code>=0x1f40&&code<0x21e5 {
    copy(q[0x720+history*14:0x720+(history+1)*14],q[0x30+current*14:0x30+(current+1)*14]);q[0x720+history*14+13]=255
    history+=1;commentary_put(q,6,i16(history));if current==index{break}
   }else if code!=0{return o,true}
   current=(current+1)%12
  }
  commentary_put(q,14,i16(current))
 }
 if d.clear {
  read:=int(commentary_word(q,12));stop:=read
  if q[2]==0{stop=0}
  if !(q[2]==0&&read==index){
   current:=(index+11)%12
   for j in 0..<12 {
    code:=int(u16(commentary_word(q,0x30+current*14))&0x7fff)-0x1f40
    if code>=0&&code<677&&(i.kinds[code]==1||i.kinds[code]==2){break}
    if q[0]==0{break}
    commentary_put(q,0x30+current*14,0)
    if current==stop{break};current=(current+11)%12
   }
  }
 }
 if int(commentary_word(q,12))==index&&q[2]!=0{read:=(index+1)%12;commentary_put(q,12,i16(read));q[0x30+read*14+13]=255;commentary_put(q,0x30+read*14,i16(u16(commentary_word(q,0x30+read*14))&0x7fff))}
 next:=(index+1)%12;commentary_put(q,8,i16(next));if next==0{q[2]=1}
 if int(commentary_word(q,14))==next{commentary_put(q,14,i16((next+1)%12))}
 if q[0]==0||q[0]==3&&d.kind==1||d.kind==2||d.urgent {
  q[5]=1;commentary_put(q,10,i16(next));if d.urgent{q[4]=0;q[1]=i.side}
 }
 if q[4]!=0{q[1]=255;q[4]=0}
 if q[1]!=255{commentary_put(q,10,i16(next));q[5]=1;if i.side!=q[1]{q[4]=1}}
 o.finished=true
 return o,true
}
