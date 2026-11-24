package records

// A proof for the first unplayed round, independent of table tie order and
//auxiliary rank-history allocations. At least one other club can still reach
//more than the largest points total after this single fixture.006854A0 must
//therefore return false whichever club is placed first by006827D0.
league_first_round_nonqualifying :: proc(league:[218]u8,members:[]u8,fixture:[80]u8)->bool{
 l:=league;f:=fixture
 if ftlg_u32(l[:],0)!=0x969D1C||l[0x43]!=2||i8(l[0x44])== -2||ftlg_u32(l[:],0xAD)!=0||ftlg_u32(l[:],0xA3)!=0{return false}
 count:=int(i16(ftlg_u16(l[:],0x3E)));rounds:=i32(i16(ftlg_u16(l[:],0xA7)))
 if count<3||count>20||len(members)!=count*59||rounds<2||rounds>61||l[0xC2]!=3||l[0xC3]!=1{return false}
 if ftlg_u32(f[:],0x1C)==0||ftlg_u32(f[:],0x1C)==ftlg_u32(f[:],0x20){return false}
 home,away:=false,false
 for j in 0..<count{
  row:=members[j*59:][:59]
  if ftlg_u32(row,0)==0||ftlg_u32(row,5)!=0{return false}
  for k in 0..<j{if ftlg_u32(members,k*59)==ftlg_u32(row,0){return false}}
  for b in row[0x11:0x37]{if b!=0{return false}}
  if ftlg_u32(row,0)==ftlg_u32(f[:],0x1C){if home{return false};home=true}
  if ftlg_u32(row,0)==ftlg_u32(f[:],0x20){if away{return false};away=true}
 }
 return home&&away
}

// Generalization of the unplayed-round proof to any early round of the same
// standard league layout: if every club can still strictly exceed the highest
// possible points total after this fixture, 006854A0 must return false.
league_early_round_nonqualifying :: proc(league:[218]u8,members:[]u8,fixture:[80]u8)->bool{
 l:=league;f:=fixture
 if ftlg_u32(l[:],0)!=0x969D1C||l[0x43]!=2||i8(l[0x44])== -2||ftlg_u32(l[:],0xAD)!=0||ftlg_u32(l[:],0xA3)!=0{return false}
 count:=int(i16(ftlg_u16(l[:],0x3E)));rounds:=i32(i16(ftlg_u16(l[:],0xA7)))
 if count<3||count>20||len(members)!=count*59||rounds<2||rounds>61||l[0xC2]!=3||l[0xC3]!=1{return false}
 if ftlg_u32(f[:],0x1C)==0||ftlg_u32(f[:],0x1C)==ftlg_u32(f[:],0x20){return false}
 home,away:=false,false
 max_pts:=i32(-1000000)
 min_reachable:=i32(1000000)
 for j in 0..<count{
  row:=members[j*59:][:59]
  if ftlg_u32(row,0)==0||ftlg_u32(row,5)!=0{return false}
  for k in 0..<j{if ftlg_u32(members,k*59)==ftlg_u32(row,0){return false}}
  played:=i32(row[0x11])
  if played<0||played>=rounds{return false}
  pts:=i32(i16(ftlg_u16(row,0x19)))
  if pts>max_pts{max_pts=pts}
  rem:=rounds-played-1
  if rem<0{return false}
  reachable:=pts+rem*3
  if reachable<min_reachable{min_reachable=reachable}
  if ftlg_u32(row,0)==ftlg_u32(f[:],0x1C){if home{return false};home=true}
  if ftlg_u32(row,0)==ftlg_u32(f[:],0x20){if away{return false};away=true}
 }
 return home&&away&&min_reachable>max_pts+3
}
