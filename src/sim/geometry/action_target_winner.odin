package geometry
Action_Target_Winner :: struct {player:u32,score:i16,command:u8}
// Original006C983C..006C986B, reached only after eligibility checks.
// Strict signed16 comparison: a tie preserves the earlier selected player.
// This is a reduction of supplied FINAL scores, not a scoring algorithm.
action_target_winner :: proc(current:Action_Target_Winner,candidate:u32,raw_score:i32,command:u8)->(out:Action_Target_Winner,changed,ok:bool){
 if candidate==0 {return current,false,false}
 score:=i16(raw_score)
 if current.player==0||score>current.score {return {candidate,score,command},true,true}
 return current,false,true
}
