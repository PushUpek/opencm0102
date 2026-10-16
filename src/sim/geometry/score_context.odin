package geometry

// Raw bytes preserve original wrapping arithmetic and signed/unsigned reads.
Score_Context_Input :: struct {
 side,mode,home,away,previous_home,previous_away:u8,
 fixture_type:i16,flags:u16,period:i16,
}
Score_Context_Result :: struct {values:[5]u8,returned:u8}

// 006CE310 with five distinct output pointers, as at 007110E2.
// Does not change scores or match state; no RNG. 004B0850 contributes AL only.
score_context :: proc(input:Score_Context_Input)->(result:Score_Context_Result) {
 home_index,away_index:=0,1
 home_adjust,away_adjust:i32
 if input.side!=0 {home_index=1;away_index=0}
 if input.mode!=0 {if input.side==0 {home_adjust=1} else {away_adjust=1}}
 result.values[home_index]=input.home;result.values[away_index]=input.away
 if input.fixture_type<1000 && i32(input.fixture_type)%10==3 {result.values[4]=1}
 if input.previous_home!=255 {
  result.values[home_index]=u8(u16(input.home)+u16(input.previous_home))
  result.values[away_index]=u8(u16(input.away)+u16(input.previous_away))
  result.values[3]=1
  home_total:=i32(i8(result.values[home_index]))+home_adjust
  away_total:=i32(i8(result.values[away_index]))+away_adjust
  if home_total==away_total && (input.flags&4)==0 && ((input.flags&0x4000)==0 || input.period>990) {
   previous:=i32(i8(input.previous_home))
   if input.side==0 {
    if i32(input.away)+home_adjust<previous {result.values[2]=1}
   } else if previous<i32(input.away)+away_adjust {result.values[2]=1}
  }
 }
 if result.values[2]!=0 {result.returned=1} else {result.returned=u8(i32(result.values[0])-i32(result.values[1]))}
 return
}
