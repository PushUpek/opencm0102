package geometry
// 007163C0 -> 005B5270. Each normalized row represents the original 8-byte
// entries for signed slots -128..127. Preserve both EAX (low) and EDX (high).
tactical_flags :: proc(side:u8,slot:i8,entries:[2][256]u64)->(flags:u64,ok:bool) {
 if side>1 {return 0,false}
 return entries[side][int(slot)+128],true
}
