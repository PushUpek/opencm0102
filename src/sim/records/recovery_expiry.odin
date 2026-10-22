package records

Recovery_Expiry_Input :: struct {
 id,record_count:i32,
 injury_count:int,
 flag:u32,
 club_present:bool,
 row:[31]u8,
 injury:[48]u8,
}
// Whole 0062E700 for a present record, bounded to paths that need neither
// file-backed history nor club notifications. No manager+8 bound is read.
recovery_expiry_silent :: proc(input:Recovery_Expiry_Input)->(row:[31]u8,injury:[48]u8,ok:bool){
 row=input.row;injury=input.injury
 if input.id>=input.record_count {return row,injury,true}
 if input.id<0 {return row,injury,false}
 index:=i32(recovery_u32(row[14:]))
 if index== -1 {return row,injury,true}
 if index<0||int(index)>=input.injury_count {return row,injury,false}
 if injury[0]!=0x51 || (input.flag!=0&&input.club_present) {return row,injury,false}
 injury[0]=0xff
 recovery_put32(row[14:],0xffff_ffff)
 return row,injury,true
}
