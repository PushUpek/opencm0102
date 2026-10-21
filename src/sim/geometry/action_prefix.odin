package geometry
import r "../random"

Action_Prefix_Input :: struct {
 field4d:u32,
 source_side:u8,
 source_is_current:bool,
 argument:u8,
 counters:[2]u8,
 roster:Action_Side_Adjust_Input,
 random:r.State,
}
Action_Prefix_Result :: struct {
 roster:Action_Side_Adjust_Result,
 counters:[2]u8,
 random:r.State,
 draws:r.Draw_Trace,
 continuation:bool,
 bound,first_result:i32,
 // Only meaningful at 0070ED1F. The saved caller registers and uninitialized
 // bytes of the physical frame are deliberately not fabricated.
 ebp:u32,bl:u8,
 local_frame:[56]u8,
 frame_known:[56]bool,
 stack_delta:i32,
}
// Original 0070EC80..0070ED1F and source-identity rejection via real RET4.
// Finite f32 +4D with magnitude <=2^31; original ftol's low signed word
// is used, including values which wrap that word. Roster domain is checked
// only if the original side-adjust branch is reached.
action_prefix :: proc(input:Action_Prefix_Input,table:[]i32)->(out:Action_Prefix_Result,ok:bool) {
 if !r.valid(input.random,table,input.roster.precision) {return {},false}
 magnitude:=input.field4d&0x7fffffff;if magnitude>0x4f000000 {return {},false}
 integer:=i64(f64(transmute(f32)input.field4d))
 word:=transmute(i16)u16(u64(integer)&0xffff)
 difference:=i32(10000)-i32(word)
 out.bound=(difference*difference)/50000
 out.random=input.random;out.counters=input.counters;out.roster.field1a2=input.roster.field1a2
 out.first_result,ok=r.bounded_traced(&out.random,table,out.bound,input.roster.precision,&out.draws,0x70ecb8);if !ok {return {},false}
 // RET4 consumed the return address and one argument relative to callee entry.
 out.stack_delta=8
 if !input.source_is_current {return out,true}
 if input.source_side>1 {return {},false}
 out.continuation=true;out.stack_delta= -56;out.ebp=transmute(u32)out.first_result;out.bl=input.argument
 for at in ([10]int{0x12,0x13,0x18,0x1c,0x20,0x21,0x22,0x23,0x30,0x31}) {out.frame_known[at]=true}
 out.frame_known[0x32]=true;out.frame_known[0x33]=true
 if input.argument!=0 {
  config:=input.roster;config.side=u8(input.source_side==0)
  out.roster,ok=action_side_adjust(config);if !ok {return {},false}
  out.counters[input.source_side]+=10
 }
 return out,true
}
