package tactics
// Complete 0x005B8DC0 for a stable, valid tactic. No semantic name inferred.
tactic_predicate_5b8dc0 :: proc(t:^Partial_Tactic)->bool {
 for slot in 0..<11 {
  first,second:=t.first[slot],t.second[slot]
  if first&0x880!=0 && first&0x0c!=0 {return false}
  if second&0x880!=0 && second&0x0c!=0 {return false}
 }
 return true
}
