package match

// 00703E37..00703ECA: rerun 007103E0 for each active, idle player except
// the shooter, in roster order, while phase is 5. Callee execution frames
// are separate from the shot's still-live dispatcher frame. Arena, PRNG and
// the shared event registry retain all real effects of the nested calls.
loop_shot_long_reactions :: proc(s:^Match_State,table:[]i32,shooter:int)->Loop_Off_Ball {
 if read_u32(s.fixture.arena[:],0xFF324)<113||s.loop_checkpoint==0x00703E37{return {ok=true,subject=shooter,boundary=0x00703E37}}
 nested:=new(Match_State);nested^=s^;defer free(nested)
 a:=nested.fixture.arena[:];previous:=a[0x8EA9];a[0x8EA9]=5
 for index in 0..<40{
  p:=PLAYERS+index*STRIDE;slot:=i8(a[p+0x19])
  if slot<0||slot>10||a[p+0x2B]!=0||p==shooter{continue}
  reaction:=loop_parent_nested_off_ball(nested,table,p)
  if !reaction.ok||reaction.boundary!=0{
   s^=nested^
   return reaction
  }
 }
 a[0x8EA9]=previous
 s.fixture.arena=nested.fixture.arena
 s.model.random=nested.model.random
 return {ok=true,subject=shooter}
}
