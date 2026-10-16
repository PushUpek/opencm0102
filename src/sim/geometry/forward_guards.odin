package geometry

Forward_Input :: struct {state:Role_State,counts:[2][108]i8,subject_index:u8,ignore_cell:u8}
forward_neighbor :: proc(input:Forward_Input)->(value:bool,ok:bool) { // 006CBAD0
 if input.subject_index>=40 {return false,false}
 p:=input.state.players[input.subject_index]
 if p.side<0 || p.side>1 || p.x<0 || p.x>8 || p.y<0 || p.y>11 {return false,false}
 side:=1-int(p.side);y:=int(p.y)+1;if p.side==1 {y=int(p.y)-1}
 if y<0 || y>11 {return false,true}
 x:=int(p.x)
 if x<8 && input.counts[side][y+(x+1)*12]==0 {return true,true}
 if x>0 && input.counts[side][y+(x-1)*12]==0 {return true,true}
 return input.counts[side][y+x*12]==0,true
}
forward_roster_clear :: proc(input:Forward_Input)->(value:bool,ok:bool) { // 006BD5B0
 if input.subject_index>=40 {return false,false}
 state:=input.state;subject:=state.players[input.subject_index]
 if subject.side<0 || subject.side>1 || subject.x<0 || subject.x>8 || subject.y<0 || subject.y>11 {return false,false}
 side:=1-int(subject.side)
 if input.ignore_cell==0 && input.counts[side][int(subject.y)+int(subject.x)*12]!=0 {return false,true}
 for k in side*20..<side*20+20 {
  p:=state.players[k];if p.slot<0 {continue}
  word:u16
  if p.has_match>1 {return false,false}
  if p.has_match!=0 && p.slot<11 {
   if p.side<0 || p.side>1 {return false,false}
   word=role_word(&state,p,p.slot)
  }
  if word==1 {continue}
  ahead:=p.y>subject.y;if subject.side==1 {ahead=p.y<subject.y}
  // Original integer inequalities x-1 < candidate.x < x+1 mean exact
  // equality for signed-byte coordinates, not an adjacent three-column lane.
  if ahead && p.x==subject.x {return false,true}
 }
 return true,true
}
