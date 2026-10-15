package tactics
// Complete 0x005B8960, stable tactic: asymmetric rejection of the 0x08 bit.
tactic_predicate_5b8960 :: proc(t:^Partial_Tactic)->bool {
 for slot in 0..<11 {
  first,second:=t.first[slot],t.second[slot]
  if first&0x880!=0 && first&0x78!=0 {return false}
  if second&0x880!=0 && second&0x70!=0 {return false}
 }
 return true
}
