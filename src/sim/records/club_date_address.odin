package records

// 0076E040: address only; no host-pointer dereference or inferred table bounds.
// The selector is a signed byte even when its stack argument has upper bits.
club_date_address :: proc(table_base, record_id, selector: u32) -> u32 {
 signed_selector := u32(i32(i8(u8(selector))))
 return u32(u64(table_base) + u64(record_id)*110 + u64(signed_selector)*20 + 58)
}
