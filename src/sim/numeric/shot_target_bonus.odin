package numeric

// 00703CA8 and 00703CC4 mask only DL/AL, retaining the upper negative bits.
shot_target_bonus :: proc(value,action:u8)->u16 {
 bonus:=u16(220)
 if action==51{bonus=400}
 if value==14||value==15{bonus/=2}
 return bonus
}
