package records

Recovery_Expiry_History_Result :: struct {
 row:[31]u8,
 injury:[48]u8,
 history:Injury_History,
 archived:bool,
}
// Whole successful expiry with file-image history and notifications disabled.
// Archives the original injury before invalidating its type and row index.
recovery_expiry_history :: proc(input:Recovery_Expiry_Input,history:Injury_History)->(out:Recovery_Expiry_History_Result,ok:bool){
 out.row=input.row;out.injury=input.injury;out.history=history
 if input.id>=input.record_count {return out,true}
 if input.id<0 {return out,false}
 index:=i32(recovery_u32(out.row[14:]))
 if index== -1 {return out,true}
 if index<0||int(index)>=input.injury_count {return out,false}
 if input.flag!=0&&input.club_present {return out,false}
 if out.injury[0]!=0x51 {
  h:=history;h.head=i32(recovery_u32(out.row[20:]));h.tail=i32(recovery_u32(out.row[24:]))
  h,ok=injury_history_add(h,out.injury);if !ok {return out,false}
  out.history=h;out.archived=true
  recovery_put32(out.row[20:],u32(h.head));recovery_put32(out.row[24:],u32(h.tail))
 }
 out.injury[0]=0xff;recovery_put32(out.row[14:],0xffff_ffff)
 return out,true
}
