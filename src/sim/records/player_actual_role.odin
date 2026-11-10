package records

// Original005B7D20. The flank threshold stays15 in its second loop.
player_actual_role :: proc(a:[70]u8)->u16 {
 role:u16
 for threshold:=15;threshold>=10;threshold-=1{
  if i32(i8(a[0xF]))>=i32(threshold){role|=1}
  if i32(i8(a[0x11]))>=i32(threshold){role|=4}
  if i32(i8(a[0x10]))>=i32(threshold){role|=2}
  if i32(i8(a[0x12]))>=i32(threshold){role|=8
  }else if i32(i8(a[0x14]))>=i32(threshold){role|=0x20
  }else if i32(i8(a[0x13]))>=i32(threshold){role|=0x10}
  if i32(i8(a[0x15]))>=i32(threshold){role|=0x40}
  if role!=0{break}
 }
 if i8(a[0x17])>=15{role|=0x800}
 if i8(a[0x18])>=15{role|=0x80}
 if i8(a[0x19])>=15{role|=0x200}
 return role
}

