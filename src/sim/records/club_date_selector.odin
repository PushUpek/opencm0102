package records

// 005409B0, nonnull record only. SUB wraps at 32 bits; CMP/SETGE is signed.
club_record_upper_partition :: proc(record_id, global_2350, global_235c:u32)->bool {
 threshold:=u32((u64(global_235c)+0x1_0000_0000-u64(global_2350))&0xffff_ffff)
 return i32(record_id)>=i32(threshold)
}

// 0076D780 returns a byte. A nonzero full stack flag chooses 1, even if AL=0.
// Null records invoke original diagnostics and are outside this value API.
club_date_selector :: proc(record_id, global_2350, global_235c, flag:u32)->u8 {
 if flag!=0 {return 1}
 if club_record_upper_partition(record_id,global_2350,global_235c) {return 2}
 return 0
}
