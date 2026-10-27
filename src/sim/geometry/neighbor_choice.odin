package geometry
import n "../numeric"
import r "../random"
Neighbor_Cell :: struct {count:i8,ids:[11]u8}
Neighbor_Input :: struct {state:Role_State,cells:[2][108]Neighbor_Cell,subject_index:u8,attribute_105,attribute_107:u8,incoming_x,incoming_y:u8,random:r.State,precision:n.Precision,flags:u8,attribute_106:u8,line_af,line_b0:i8,opposing_flags:u32}
Neighbor_Event :: struct {x,y:u8,score:i128,best_before:u32}
Neighbor_Result :: struct {accepted:bool,x,y:u8,random:r.State,draws:r.Draw_Trace,event_count:u32,events:[9]Neighbor_Event}
// Complete applicable 006BCE80 flags-0 path, the literal 006C6A30 call contract.
neighbor_choice_zero :: proc(input:Neighbor_Input,table:[]i32)->(out:Neighbor_Result,ok:bool) {
 if input.flags!=0 {return {},false}
 return neighbor_choice(input,table)
}

// Flags 4 and 12 add the per-row line gate; bit 8 permits backward bonuses.
// Other flag combinations still require their independent call contracts.
neighbor_choice :: proc(input:Neighbor_Input,table:[]i32)->(out:Neighbor_Result,ok:bool) {
 if input.flags!=0 && input.flags!=4 && input.flags!=12 {return {},false}
 out.x=input.incoming_x;out.y=input.incoming_y;out.random=input.random
 if input.subject_index>=40 || !r.valid(input.random,table,input.precision) {return {},false}
 state:=input.state;subject:=state.players[input.subject_index]
 if subject.side<0 || subject.side>1 || subject.x<0 || subject.x>8 || subject.y<0 || subject.y>11 {return {},false}
 noise:i32
 if input.attribute_107==0 {
  if input.attribute_105==0 {return out,true}
  first,valid:=r.bounded_traced(&out.random,table,6,input.precision,&out.draws,0x6bceec);if !valid {return {},false}
  second,valid2:=r.bounded_traced(&out.random,table,6,input.precision,&out.draws,0x6bcef5);if !valid2 {return {},false};noise=first-second
 }
 out.x=255;out.y=255;best:=15*(n.NEIGHBOR_SCALE/2)
 subject_word:=role_word(&state,subject,subject.slot)
 side:=1-int(subject.side)
 for y in max(0,int(subject.y)-1)..=min(11,int(subject.y)+1) {
  line:=i32(-10)
  if input.flags&4!=0 {
   line=subject.side==1?i32(input.line_b0)-i32(y):i32(y)-i32(input.line_af)
   if i8(input.attribute_107)<2 {
    first,valid:=r.bounded_traced(&out.random,table,3,input.precision,&out.draws,0x6bcf8a);if !valid {return {},false}
    second,valid2:=r.bounded_traced(&out.random,table,3,input.precision,&out.draws,0x6bcf93);if !valid2 {return {},false}
    line=i32(i8(line-first+second))
   } else {line=i32(i8(line))}
   if input.attribute_106!=0 && input.opposing_flags&0x400!=0 {line=i32(i8(line+1))}
   if line>2 {continue}
  }
  for x in max(0,int(subject.x)-1)..=min(8,int(subject.x)+1) {
   if subject_word&0x30!=0 && subject_word&0x880!=0 && x>=2 && x<=6 && (subject.x<2 || subject.x>6) {continue}
   cell:=input.cells[side][y+x*12];if cell.count>11 {return {},false}
   count:u8
   for k in 0..<max(0,int(cell.count)) {
    id:=cell.ids[k];if id>=40 {return {},false};p:=state.players[id]
    if p.slot>=0 && i8(p.busy)<2 {count+=1}
   }
   distance_bits:u32=0x459c4000
   if count==0 {
    distances:=DISTANCE_BITS
    for k in side*20..<side*20+20 {
     p:=state.players[k];if p.slot<0 {continue}
     word:u16
     if p.has_match>1 {return {},false}
     if p.has_match!=0 && p.slot<11 {if p.side<0 || p.side>1 {return {},false};word=role_word(&state,p,p.slot)}
     if word&1!=0 {continue}
     if p.x<0 || p.x>8 || p.y<0 || p.y>11 {return {},false}
     bits:=distances[abs(int(p.y)-y)*9+abs(int(p.x)-x)]
     if bits<distance_bits {distance_bits=bits};if bits==0 {break}
    }
   }
   backward:=(subject.side==0 && y<int(subject.y)) || (subject.side==1 && y>int(subject.y))
   center_bonus:=x==4 || (x>2 && subject.x<4 && x<=int(subject.x)) || (x<6 && subject.x>4 && x>=int(subject.x))
   penalty:i32
   if subject.x>4 && x>int(subject.x) {penalty=i32(subject.x-4)*3}
   if subject.x<4 && x<int(subject.x) {penalty=i32(4-subject.x)*3}
   score:=n.neighbor_score(noise,count,distance_bits,backward,y==int(subject.y),y<3 || y>8,x>2 && x<6,center_bonus,penalty,input.precision,max(line,0),input.flags&8!=0)
   out.events[out.event_count]=Neighbor_Event{u8(x),u8(y),score,n.neighbor_f32_bits(best)};out.event_count+=1
   if score>=best {best=n.round_dyadic(score,.Bits_24);out.x=u8(x);out.y=u8(y)}
  }
 }
 out.accepted=out.x<128;return out,true
}
