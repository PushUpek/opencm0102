package legacy_match
import p "../../sim/penalty"
// Compact snapshots avoid exponential recursive LLVM alignment work.
// Internal value records only; no game-memory layout or external ABI.
Refresh_Through_F5_Result :: struct #packed {previous:Refresh_Through_ED_Result,field_f5:f32,corrected:[34]f32}
refresh_through_f5 :: proc(x:^Refresh_Pipeline_Input,working:^Working_Attribute_Input,
 positions:^Position_Context,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37,skill_38,skill_39,skill_3a,skill_3e,skill_41:i8,
 player_0d:i16,player_12:u8,manager_0e:i8,skill43:i8,context71:p.Working_71_Input,skill1d:i8,skill1c:i8,skill1f:i8,skill20:i8,skill22:i8,skill28:i8,skill29:i8,skill2e:i8,skill36:i8,d5_context:p.Working_D5_Input,skill3f:i8,skill40:i8,skill42:i8,f5_context:p.Working_F5_Context,precision:p.Precision)->(r:Refresh_Through_F5_Result,ok:bool) {
 r.previous,ok=refresh_through_ed(x,working,positions,skill_23,skill_24,skill_26,skill_27,skill_2a,skill_2b,skill_31,skill_32,skill_33,skill_35,skill_37,skill_38,skill_39,skill_3a,skill_3e,skill_41,player_0d,player_12,manager_0e,skill43,context71,skill1d,skill1c,skill1f,skill20,skill22,skill28,skill29,skill2e,skill36,d5_context,skill3f,skill40,skill42,precision)
 if !ok {return {},false}
 ed:=r.previous
 e5:=ed.previous
  e1:=e5.previous
  d5:=e1.previous
  d9:=d5.previous
  c1:=d9.previous
  ad:=c1.previous
  a1:=ad.previous
  v_9d:=a1.previous
  v_89:=v_9d.previous
  v_85:=v_89.previous
  v_81:=v_85.previous
  v_75:=v_81.previous
  v_79:=v_75.previous
  v_71:=v_79.previous
  f1:=v_71.previous
  e9:=f1.previous
  dd:=e9.previous
  d1:=dd.previous
  cd:=d1.previous
  c9:=cd.previous
  c5:=c9.previous
  bounded:=c5.previous
  spatial:=bounded.previous
  curved:=spatial.previous
  shot:=curved.previous
  headed:=shot.previous
  handled:=headed.previous
  newest:=handled.previous
  full:=newest.previous
  completed:=full.previous
  extended:=completed.masked
  combined:=extended.previous
  result:=combined.prefix

 values:[34]f32
 values[(113-0x71)/4]=v_71.field_71
 values[(117-0x71)/4]=v_75.field_75
 values[(121-0x71)/4]=v_79.field_79
 values[(125-0x71)/4]=combined.working
 values[(129-0x71)/4]=v_81.field_81
 values[(133-0x71)/4]=v_85.field_85
 values[(137-0x71)/4]=v_89.field_89
 values[(141-0x71)/4]=completed.value
 values[(145-0x71)/4]=full.decisions
 values[(149-0x71)/4]=full.field_95
 values[(153-0x71)/4]=newest.field_99
 values[(157-0x71)/4]=v_9d.field_9d
 values[(161-0x71)/4]=a1.field_a1
 values[(165-0x71)/4]=handled.handling
 values[(169-0x71)/4]=headed.heading
 values[(173-0x71)/4]=ad.field_ad
 values[(177-0x71)/4]=shot.longshots
 values[(181-0x71)/4]=curved.field_b5
 values[(185-0x71)/4]=spatial.b9.value
 values[(189-0x71)/4]=bounded.field_bd
 values[(193-0x71)/4]=c1.field_c1
 values[(197-0x71)/4]=c5.field_c5
 values[(201-0x71)/4]=c9.field_c9
 values[(205-0x71)/4]=cd.cd.value
 values[(209-0x71)/4]=d1.field_d1
 values[(213-0x71)/4]=d5.field_d5
 values[(217-0x71)/4]=d9.field_d9
 values[(221-0x71)/4]=dd.field_dd
 values[(225-0x71)/4]=e1.field_e1
 values[(229-0x71)/4]=e5.field_e5
 values[(233-0x71)/4]=e9.field_e9
 values[(237-0x71)/4]=ed.field_ed
 values[(241-0x71)/4]=f1.field_f1
 first,_,_,masks_ok:=position_masks(positions,working.player);if !masks_ok {return {},false}
 r.corrected=p.working_before_f5_corrections(values,f5_context,first,x.current.player_0f,i8(player_12),precision)
 r.field_f5,ok=p.working_f5_attribute(context71.player44,x.current.staff_age,x.current.field_100,x.staff_5b,result.locals[4],result.locals[1],precision)
 r.corrected[(0xf5-0x71)/4]=r.field_f5
 return
}
