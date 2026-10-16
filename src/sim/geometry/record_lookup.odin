package geometry

// 006E1CD0: first pointer-identity match among all 20 records. There is no
// active-slot filter and no special rejection of a null target.
record_lookup :: proc(records:[20]u32,target:u32)->i32 {
 for token,i in records {if token==target {return i32(i)}}
 return -1
}
