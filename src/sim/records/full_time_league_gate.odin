package records

// Raw004B0700 classification and the non-qualifying006854A0 routes.
// A possible late standings calculation remains explicitly unknown.
Full_Time_League_Gate_Input :: struct {
 fixture_id:i32,
 special_ids:[3]i32,
 competition:[107]u8,
 league_present:bool,
 league:[218]u8,
 first_club_present:bool,
 first_club:[107]u8,
 members:[]u8,
 fixture42:u8,
 club:u32,
}
Full_Time_League_Gate_Result :: struct {classified,qualifies,known:bool}

full_time_league_gate :: proc(raw:Full_Time_League_Gate_Input)->(out:Full_Time_League_Gate_Result){
 input:=raw
 if input.fixture_id<0||input.fixture_id>=65536{return}
 classified:=false
 for id in input.special_ids{if input.fixture_id==id{classified=true;break}}
 if !classified&&ftlg_u32(input.competition[:],0x5D)!=0&&input.league_present{
  count:=i32(i16(ftlg_u16(input.league[:],0x3E)))
  if input.league[0x43]==2&&count!=0&&ftlg_u32(input.league[:],0xB1)!=0{
   if !input.first_club_present{return}
   competition:=ftlg_u32(input.league[:],4)
   classified=ftlg_u32(input.first_club[:],0x57)==competition||ftlg_u32(input.first_club[:],0x60)==competition
  }
 }
 out.classified=classified
 if !classified{out.known=true;return}
 if !input.league_present{return}
 if input.fixture42!=255||input.league[0xD9]&1==0||i16(ftlg_u16(input.league[:],0xA9))<24{out.known=true;return}
 count:=int(i16(ftlg_u16(input.league[:],0x3E)))
 if count<=0{out.known=true;return}
 if count>512||len(input.members)!=count*59{return}
 for j in 0..<count{
  member:=input.members[j*59:][:59]
  if ftlg_u32(member,0)!=input.club{continue}
  status:=i8(member[0x37])
  if status==5||status==2||status==3||status== -2||status== -4||status== -5{out.known=true}
  return
 }
 out.known=true
 return
}

@(private) ftlg_u32 :: proc(a:[]u8,at:int)->u32{return u32(a[at])|u32(a[at+1])<<8|u32(a[at+2])<<16|u32(a[at+3])<<24}
@(private) ftlg_u16 :: proc(a:[]u8,at:int)->u16{return u16(a[at])|u16(a[at+1])<<8}
