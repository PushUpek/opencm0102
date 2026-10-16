package geometry

// 006C3A00. Unlike minimum_candidate_distance, skip exactly word 1,
// not every odd word. Maximum weighted sum is 20*3=60, without byte overflow.
weighted_nearby_count :: proc(candidates:[20]Distance_Candidate,target_x,target_y:i8,include_busy:u8)->(count:u8,ok:bool) {
 total:u8
 for c in candidates {
  if c.slot<0 || c.tactical_word==1 || (include_busy==0 && c.busy!=0) {continue}
  distance,valid:=pitch_distance(c.x,c.y,target_x,target_y)
  if !valid {return 0,false}
  if distance==0 {total+=3} else if distance<=1.5 {total+=1}
 }
 return total,true
}

Spatial_Preparation :: struct {distance_bits:u32,weight:u8}

// Original dispatcher span 00711046..00711095, stopping before 00711096.
// Only prepares two query outputs; no action is executed and no RNG/state changes.
prepare_opponent_spatial_queries :: proc(subject_side,subject_x,subject_y:i8,sides:[2][20]Distance_Candidate)->(result:Spatial_Preparation,ok:bool) {
 if subject_side<0 || subject_side>1 {return {},false}
 opponent:=0;if subject_side==0 {opponent=1}
 candidates:=sides[opponent]
 distance,valid:=minimum_candidate_distance(candidates,subject_x,subject_y,1)
 if !valid {return {},false}
 weight,count_valid:=weighted_nearby_count(candidates,subject_x,subject_y,1)
 if !count_valid {return {},false}
 return Spatial_Preparation{transmute(u32)distance,weight},true
}
