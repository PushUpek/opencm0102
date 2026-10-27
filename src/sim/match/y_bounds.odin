package match

// 006C3AA0: side 1 maximum (initial 6)+1 -> 8EAF;
// side 0 minimum (initial 5)-1 -> 8EB0. Active role==1 is excluded.
// Keep the historical exported name for callers.
update_y_max :: proc(arena: []u8, match_at: int) -> bool {
 if match_at < 0 || match_at+0x8EB1 > len(arena) {return false}
 maximum, minimum := i8(6), i8(5)
 for side in 0..<2 {
  for index in 0..<20 {
   at := match_at+0x4796+side*0x22D8+index*0x1BE
   if at+0x104 > len(arena) {return false}
   if i8(arena[at+0x19]) < 0 {continue}
   role := u16(0)
   if read_u32(arena, at+0x19E) != 0 {role = role_query(arena, match_at, at)}
   if role == 1 {continue}
   y := i8(arena[at+0x103])
   if side == 1 {maximum = max(maximum, y)} else {minimum = min(minimum, y)}
  }
 }
 arena[match_at+0x8EAF] = u8(i32(maximum)+1)
 arena[match_at+0x8EB0] = u8(i32(minimum)-1)
 return true
}
