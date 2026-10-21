package geometry

Keeper_Lookup_Input :: struct {players:[40][446]u8,tactics:[2][11]u16,cached:[2]u32,side:i8}
Keeper_Lookup_Result :: struct {players:[40][446]u8,cached:[2]u32,selected:u32}
// Actual 006CE110: refreshes BOTH caches, even when only one side is requested.
// Tokens preserve roster identity (0=null, index+1 otherwise).
keeper_lookup :: proc(input:Keeper_Lookup_Input)->(out:Keeper_Lookup_Result,ok:bool) {
 out.players=input.players;out.cached=input.cached
 for side in 0..<2 {
  cache:=out.cached[side];if cache>40 {return {},false}
  if cache!=0 && i8(out.players[cache-1][0x19])<0 {out.cached[side]=0}
  if out.cached[side]!=0 {continue}
  substitute:= -1
  for j in side*20..<side*20+20 {
   player:=out.players[j];slot:=i8(player[0x19]);previous:=i8(player[0x1a]);owner:=i8(player[0x27]);if owner<0 || owner>1 {return {},false}
   if out.cached[side]==0 && slot>=0 && slot<11 && input.tactics[owner][slot]==1 {out.cached[side]=u32(j+1)}
   if previous>=0 && previous<11 && input.tactics[owner][previous]==1 && slot== -2 && i8(player[0x20])== -1 {substitute=j}
  }
  if out.cached[side]!=0 {continue}
  for j in side*20..<side*20+20 {
   slot:=i8(out.players[j][0x19]);if slot<0 {continue}
   replacement:i8=0
   if substitute>=0 {replacement=i8(out.players[substitute][0x1a]);out.players[substitute][0x1a]=u8(slot)}
   out.cached[side]=u32(j+1)
   owner:=i8(out.players[j][0x27]);if owner<0 || owner>1 {return {},false}
   if input.tactics[owner][replacement]==1 {out.players[j][0x19]=u8(replacement)}
   break
  }
 }
 selected_side:=0;if input.side==1 {selected_side=1};out.selected=out.cached[selected_side]
 return out,true
}
