package match

// 00713CC5..00713BDE: release the temporary pressure list and leave AL=0.
// The Odin pressure/choice adapters own fixed values; their dynamic outputs
// are released in their existing helpers. No game-arena write is suppressed.
loop_dispatch_finish :: proc(s:^Match_State,p:int)->Loop_Off_Ball {
 put_u32(s.loop_dispatch_frame[:],0x2B4,0xFFFFFFFF)
 put_u32(s.loop_dispatch_frame[:],0x7A,0)
 s.loop_dispatch_value=0
 if s.loop_checkpoint==0x00713BDE{return {ok=true,subject=p,boundary=0x00713BDE}}
 return {ok=true,subject=p,terminal=true}
}
