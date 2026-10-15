package legacy_match
import t "../tactics"
// 0x006D5AF0 scans the selected side, unlike the earlier opponent helper.
forward_tactic_predicate :: proc(m:^Position_Context,side:i8)->(value,ok:bool) {
 if m==nil || side<0 || side>1 {return false,false}
 return t.tactic_predicate_5b8960(&m.tactics[int(side)]),true
}
