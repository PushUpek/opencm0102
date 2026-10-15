package legacy_match
import t "../tactics"
import p "../../sim/penalty"

// Partial value model of the embedded tactics at M+0x91E2+side*0x18E3.
Position_Context :: struct {
 tactics: [2]t.Partial_Tactic,
 slot_flags: [2][11]u64,
 counters: [2]u8,
}
Player_Position :: struct { slot,alternate_slot,side:i8 }

// Readers 0x006C38C0, 0x006C38F0 and 0x006C3920 return a zero low
// word for invalid signed slots. Invalid sides are outside the original contract.
position_masks :: proc(m:^Position_Context,player:Player_Position)->(first,second,alternate:u16,ok:bool) {
 if player.side<0 || player.side>1 {return 0,0,0,false}
 side:=int(player.side)
 if player.slot>=0 && player.slot<11 {
  first=m.tactics[side].first[int(player.slot)]
  second=m.tactics[side].second[int(player.slot)]
 }
 if player.alternate_slot>=0 && player.alternate_slot<11 {
  alternate=m.tactics[side].first[int(player.alternate_slot)]
 }
 return first,second,alternate,true
}

// Compose the verified readers with the verified penalty interval. Attribute
// refresh, later derived fields and live match capture remain separate.
compute_position_penalty :: proc(m:^Position_Context,player:Player_Position,a:p.Position_Attributes,
 versatility:u8,update:bool,precision:p.Precision)->(value:i16,ok:bool) {
 if player.side<0 || player.side>1 || player.slot<0 || player.slot>10 {return 0,false}
 first,second,_,valid:=position_masks(m,player)
 if !valid {return 0,false}
 side,slot:=int(player.side),int(player.slot)
 counter:u8
 value,counter,ok=p.compute(a,first,second,m.slot_flags[side][slot]&0x200000!=0,
  update,versatility,m.counters[side],precision)
 if ok {m.counters[side]=counter}
 return
}
