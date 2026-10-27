package geometry
import n "../numeric"
import r "../random"

Neighbor_Move_Input :: struct{previous:Neighbor_Input,source:[446]u8,aux26:i8,angles:[407]i16}
Neighbor_Move_Event :: struct{x,y:u8,score:n.Shot_Binary,best_before:u32}
Neighbor_Move_Result :: struct{accepted:bool,x,y:u8,random:r.State,event_count:int,events:[9]Neighbor_Move_Event}
// The actual flags 2/3 branch of 006BCE80: skip the current cell, require
// facing, use raw occupancy and auxiliary RNG, then preserve the original
// preference for the incoming target. The winning score is stored as f32.
neighbor_choice_move :: proc(configuration:Neighbor_Move_Input,table:[]i32)->(out:Neighbor_Move_Result,ok:bool){
 input:=configuration.previous;source:=configuration.source
 if input.flags!=2&&input.flags!=3||input.subject_index>=40||!r.valid(input.random,table,input.precision){return {},false}
 state:=input.state;subject:=state.players[input.subject_index]
 if subject.side<0||subject.side>1||subject.x<0||subject.x>8||subject.y<0||subject.y>11{return {},false}
 out.random=input.random;out.x=255;out.y=255;pc:=input.precision;side:=1-int(subject.side)
 best:=n.sb_f64(0x401E000000000000);word:=role_word(&state,subject,subject.slot)
 for y in max(0,int(subject.y)-1)..=min(11,int(subject.y)+1){
  for x in max(0,int(subject.x)-1)..=min(8,int(subject.x)+1){
   if x==int(subject.x)&&y==int(subject.y){continue}
   index:=(x-int(subject.x))*24+y-int(subject.y)+203;if index<0||index>=407{return {},false}
   current,target:=choice_i16(source,0x19A),configuration.angles[index]
   facing:=current==target
   if !facing{
    threshold:=i16(n.sb_ftol(n.sb_add(n.sb_mul(n.sb_int(i32(i8(source[0x10C]))),n.sb_f64(0x4002000000000000),pc),n.sb_int(45),pc)))
    difference:=i16(abs(i32(current)-i32(target)));if difference>180{difference=i16(360-i32(difference))}
    facing=difference<threshold
   }
   if !facing{continue}
   if word&0x30!=0&&word&0x880!=0&&x>=2&&x<=6&&(subject.x<2||subject.x>6)&&input.flags&1==0{continue}
   cell:=input.cells[side][y+x*12];if cell.count<0||cell.count>11{return {},false}
   count:=int(cell.count)
   if count!=0{
    first,valid:=r.bounded(&out.random,table,i32(configuration.aux26),pc);if !valid{return {},false}
    second,second_ok:=r.bounded(&out.random,table,3,pc);if !second_ok{return {},false}
    if second<first{count=max(0,count-2)}
   }
   score:=n.sb_sub(n.sb_f64(0x3FE0000000000000),n.sb_int(i32(count)),pc)
   right:=x>int(subject.x)||(x==int(subject.x)&&x>4)
   left:=x<int(subject.x)||(x==int(subject.x)&&x<4)
   hand:=i8(source[0x2C]);penalize:=false
   if hand==0{penalize=subject.side==0?right:left}else if hand==1{penalize=subject.side==0?left:right}
   if penalize{score=n.sb_sub(score,n.sb_mul(n.sb_int(i32(i8(source[0x2D]))),n.sb_f64(0x3FC0000000000000),pc),pc)}
   distance_bits:u32=0x459C4000
   for j in side*20..<side*20+20{
    player:=state.players[j];if player.slot<0{continue}
    role:u16;if player.has_match!=0&&player.slot<11{if player.side<0||player.side>1{return {},false};role=role_word(&state,player,player.slot)}
    if role&1!=0{continue}
    if player.x<0||player.x>8||player.y<0||player.y>11{return {},false}
    distances:=DISTANCE_BITS;bits:=distances[abs(int(player.y)-y)*9+abs(int(player.x)-x)]
    if bits<distance_bits{distance_bits=bits};if bits==0{break}
   }
   distance,distance_ok:=n.sb_f32(distance_bits);if !distance_ok{return {},false}
   score=n.sb_add(n.sb_mul(distance,distance,pc),score,pc)
   backward:=subject.side==0&&y<int(subject.y)||subject.side==1&&y>int(subject.y)
   if backward{score=n.sb_sub(score,n.sb_f64(0x4012000000000000),pc)}else{
    score=n.sb_add(score,y==int(subject.y)?n.sb_f64(0x3FE0000000000000):n.sb_int(4),pc)
    if input.flags&1!=0&&(y<3||y>8)&&x>2&&x<6{score=n.sb_add(score,n.sb_f64(0x400C000000000000),pc)}
    center:=x==4||(x>2&&subject.x<4&&x<=int(subject.x))||(x<6&&subject.x>4&&x>=int(subject.x))
    if center{score=n.sb_add(score,n.sb_int(3),pc)}
    if (subject.x<2||subject.x>6)&&(x<2||x>6)&&input.flags&1==0{
     attr,ok_attr:=n.sb_f32(choice_u32(source,0xE1));if !ok_attr{return {},false}
     score=n.sb_add(n.sb_mul(attr,n.sb_f64(0x3FD0000000000000),pc),score,pc)
    }
    outward:=subject.x>=4&&x>int(subject.x)||subject.x<4&&x<int(subject.x)
    if outward{score=n.sb_sub(score,n.sb_mul(n.sb_int(abs(i32(subject.x)-4)),n.sb_f64(0x4004000000000000),pc),pc)}
    if x==int(input.incoming_x)&&y==int(input.incoming_y){score=n.sb_add(score,n.sb_f64(0x4004000000000000),pc)}
   }
   best_bits,best_ok:=n.action_risk_store(best);if !best_ok{return {},false}
   out.events[out.event_count]={u8(x),u8(y),score,best_bits};out.event_count+=1
   bits,bits_ok:=n.action_risk_store(score);if !bits_ok{return {},false}
   if n.sb_compare(score,best)>=0{best,_=n.sb_f32(bits);out.x=u8(x);out.y=u8(y)}
  }
 }
 out.accepted=out.x<128;return out,true
}
