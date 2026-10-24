package records
import rng "../random"

Notify_Active_Trace :: struct {count:u32,records:[16]rng.Draw_Record}
Notify_Active_Input :: struct {
 message:Notify_Message_Input,
 source57,source59,source5b,source5d,morale,aux44:u8,
 flags:u32,aux_word:u16,
 player_is_aux,manager_present,source_rel_present,manager_rel_present:bool,
 source_rel,manager_rel:[6]u32,
 mapping_row:[79]u8,
}
Notify_Active_Result :: struct {
 message:[222]u8,
 source57,source59,source5d,morale,aux44:u8,
 flags:u32,source_rel:[6]u32,mapping_row:[79]u8,
 trace:Notify_Active_Trace,
 removed:[3]u32,removed_count:u32,helper_trace:u32,
 player_lookup_cached:bool,
}
notify_active_draw :: proc(out:^Notify_Active_Result,state:^rng.State,table:[]i32,bound:i32,site:u32)->(i32,bool){
 if out.trace.count>=16 {return 0,false}
 trace:rng.Draw_Trace
 value,ok:=rng.bounded_traced(state,table,bound,.Bits_53,&trace,site)
 if !ok || trace.count!=1 {return 0,false}
 out.trace.records[out.trace.count]=trace.records[0];out.trace.count+=1
 return value,true
}
notify_active_u32 :: proc(b:[]u8)->u32{return u32(b[0])|u32(b[1])<<8|u32(b[2])<<16|u32(b[3])<<24}
// Present player/source61/club. player+35 low6bits=5; event context AD9C6C=null.
// Distinct source/manager/extra blocks; optional player==source61 is explicit.
notify_reaction_81_active :: proc(input:Notify_Active_Input,state:^rng.State,table:[]i32)->(out:Notify_Active_Result,ok:bool){
 if u8(input.message.kind)!=81 || u8(input.message.route)==0 {return out,false}
 out.source57=input.source57;out.source59=input.source59;out.source5d=input.source5d
 out.morale=input.morale;out.aux44=input.aux44;if input.player_is_aux {out.aux44=out.morale}
 out.flags=input.flags;out.source_rel=input.source_rel;out.mapping_row=input.mapping_row
 base:=input.message;base.kind=0
 out.message,ok=notify_message_payload(base);if !ok {return out,false};recovery_put32(out.message[9:],81)
 _,ok=notify_active_draw(&out,state,table,32000,0x63101e);if !ok {return out,false}
 changed:=false
 masks:=[3]u32{0x20000,0x20,0x40}
 sites:=[3][2]u32{{0x631073,0x63107c},{0x6310a5,0x6310ae},{0x6310d4,0x6310dd}}
 for mask,j in masks {
  if out.flags&mask==0 {continue}
  first,first_ok:=notify_active_draw(&out,state,table,i32(i8(input.source5b)),sites[j][0])
  second,second_ok:=notify_active_draw(&out,state,table,25,sites[j][1])
  if !first_ok || !second_ok {return out,false}
  if first>second {
   out.flags &= ~mask;out.removed[out.removed_count]=mask;out.removed_count+=1;changed=true;out.player_lookup_cached=true
   // 00549D60: first matching schedule pair wins, and the helper returns.
   if notify_active_u32(out.mapping_row[0x37:])==mask {
    recovery_put32(out.mapping_row[0x27:],0xffff_ffff);recovery_put32(out.mapping_row[0x37:],0xffff_ffff)
   } else if notify_active_u32(out.mapping_row[0x4b:])==mask {
    recovery_put32(out.mapping_row[0x3b:],0xffff_ffff);recovery_put32(out.mapping_row[0x4b:],0xffff_ffff)
   }
  }
 }
 improve:=changed
 if !changed {
  value,value_ok:=notify_active_draw(&out,state,table,i32(i8(input.source5b)),0x631107)
  if !value_ok {return out,false};improve=value!=0
 }
 if improve {v:=i32(i8(out.morale))+15;if v>100 {v=100};if v< -100 {v= -100};out.morale=u8(i8(v))}
 reaction:u32=0
 if changed {
  reaction=2
  if input.manager_present {
   out.helper_trace=1;found:=false
   if input.manager_rel_present {for j in 3..<6 {if input.manager_rel[j]==1 {found=true}}}
   if found {
    out.helper_trace=0x12
    if input.source_rel_present {for j in 3..<6 {if out.source_rel[j]==2 {out.source_rel[j]=0;break}}}
   }
   value,value_ok:=notify_active_draw(&out,state,table,i32(i8(input.source59)),0x631178)
   if !value_ok {return out,false}
   if value>5 {
    out.helper_trace=(out.helper_trace<<4)|3
    if input.source_rel_present {
     done:=false
     for j in 0..<3 {if out.source_rel[j]==2 {done=true}}
     if !done {for j in 3..<6 {if out.source_rel[j]==2 {out.source_rel[j]=0;done=true;break}}}
     if !done {for j in 0..<3 {if out.source_rel[j]==0 {out.source_rel[j]=2;done=true;break}}}
     if !done {
      choice,choice_ok:=notify_active_draw(&out,state,table,3,0x547ab2)
      if !choice_ok {return out,false}
      if choice>=0 && choice<3 {out.source_rel[int(choice)]=2}
     }
    }
   }
  }
 }
 bound:=i32(i8(input.source5b))+i32(i8(input.source59))
 if i16(input.aux_word)>7250 {bound-=5}
 first,first_ok:=notify_active_draw(&out,state,table,bound,0x6311fb)
 second,second_ok:=notify_active_draw(&out,state,table,20,0x631204)
 if !first_ok || !second_ok {return out,false}
 if input.player_is_aux {out.aux44=out.morale}
 if first<second {
  choice,choice_ok:=notify_active_draw(&out,state,table,4,0x631216)
  if !choice_ok {return out,false}
  if choice==0 || choice==1 {if i8(out.source57)<20 {out.source57+=1}}
  if choice!=1 {
   if i8(out.source5d)>1 {out.source5d-=1}
   if i8(out.aux44)>1 {out.aux44-=1}
  }
  if choice==0 || choice==1 {if i8(out.source59)>1 {out.source59-=1}}
 }
 if input.player_is_aux {out.morale=out.aux44}
 recovery_put32(out.message[41:],reaction);recovery_put32(out.message[45:],1)
 return out,true
}
