package geometry

Role_Player :: struct {slot,alternate_slot,field_20,side:i8,busy:u8,x,y:i8,has_match:u8}
Role_State :: struct {players:[40]Role_Player,tactics:[2][11]u16,cached:[2]i32}
Role_Input :: struct {subject_index:u32,state:Role_State}
Role_Result :: struct {distance_bits:u32,weight:u8,selected:i32,local_49:u8,local_4c:u32}

role_word :: proc(state:^Role_State,p:Role_Player,slot:i8)->u16 {
 if slot<0 || slot>=11 {return 0}
 return state.tactics[p.side][slot]
}

// 006CE110. Process both arrays, preserving valid caches even across sides.
// The last displaced entry wins; the first active fallback wins.
resolve_role_cache :: proc(state:^Role_State,requested_side:i8)->i32 {
 for side in 0..<2 {
  cached:=state.cached[side]
  if cached>=0 && state.players[cached].slot<0 {state.cached[side]=-1}
  if state.cached[side]>=0 {continue}
  displaced:i32=-1
  for i in side*20..<side*20+20 {
   p:=state.players[i]
   if state.cached[side]<0 && p.slot>=0 && p.slot<11 && role_word(state,p,p.slot)==1 {state.cached[side]=i32(i)}
   if p.alternate_slot>=0 && p.alternate_slot<11 && role_word(state,p,p.alternate_slot)==1 && p.slot== -2 && p.field_20== -1 {displaced=i32(i)}
  }
  if state.cached[side]>=0 {continue}
  for i in side*20..<side*20+20 {
   p:=&state.players[i]
   if p.slot<0 {continue}
   role:i8=0
   if displaced>=0 {role=state.players[displaced].alternate_slot;state.players[displaced].alternate_slot=p.slot}
   state.cached[side]=i32(i)
   if role_word(state,p^,role)==1 {p.slot=role}
   break
  }
 }
 if requested_side==1 {return state.cached[1]}
 return state.cached[0]
}

// 00711046..007110BA. Validation is transactional. Parent dispatcher guards
// and subsequent score/event logic remain outside this boundary.
role_cache_step :: proc(input:Role_Input)->(result:Role_Result,after:Role_State,ok:bool) {
 after=input.state
 if input.subject_index>=40 {return {},after,false}
 for c in input.state.cached {if c< -1 || c>=40 {return {},after,false}}
 sides:[2][20]Distance_Candidate
 for p,i in input.state.players {
  if p.side<0 || p.side>1 || p.has_match>1 {return {},after,false}
  word:u16
  if p.has_match!=0 {word=role_word(&after,p,p.slot)}
  sides[i/20][i%20]=Distance_Candidate{p.slot,word,p.busy,p.x,p.y}
 }
 subject:=input.state.players[input.subject_index]
 if subject.has_match==0 {return {},after,false}
 prep,valid:=prepare_opponent_spatial_queries(subject.side,subject.x,subject.y,sides)
 if !valid {return {},after,false}
 opponent:i8=0;if subject.side==0 {opponent=1}
 selected:=resolve_role_cache(&after,opponent)
 return Role_Result{distance_bits=prep.distance_bits,weight=prep.weight,selected=selected},after,true
}
