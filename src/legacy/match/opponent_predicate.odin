package legacy_match
import t "../tactics"
// 0x006ECC07..0x006ECC1A calls 0x006D5B20 with !player.side.
// The helper scans the opposite side's embedded tactic, not the player's mask table.
opponent_tactic_predicate :: proc(m:^Position_Context,side:i8)->(value,ok:bool) {
 if m==nil || side<0 || side>1 {return false,false}
 return t.tactic_predicate_5b8dc0(&m.tactics[1-int(side)]),true
}
