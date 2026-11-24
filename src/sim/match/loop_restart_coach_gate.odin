package match
import r "../random"
import rec "../records"
import g "../geometry"
import n "../numeric"

// 006C56F1 onward, through the reached second-coach 005FD210 caller.
loop_restart_coach_gate :: proc(s:^Match_State,table:[]i32)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision;side:=int(a[0x8EAE])
 if side!=255{
  if side>1{return {}}
  style:=a[0x1AB+side]
  if style==3||style==4{
   draw,ok:=r.bounded(&s.model.random,table,10,pc);if !ok{return {}}
   delay:=i8(draw);put_u16(a,0x8ED0,read_u16(a,0x8ED0)+u16(i16(delay)))
   added,valid:=r.bounded(&s.model.random,table,i32(delay)/2,pc);if !valid{return {}};a[0x8EB7]+=u8(added)
   if a[0x1AB+int(side==0)]==1{
    if read_u32(a,0xFF324)<113||s.loop_checkpoint==0x00716450{return {ok=true,boundary=0x00716450}}
    for index in 0..<20{
     p:=PLAYERS+(int(side==0)*20+index)*STRIDE
     token:=read_u32(a,p+0x69);if token==0{continue}
     staff,found:=loop_record(a,token,0x5E);if !found{return {subject=p}}
     energy,valid:=n.restart_delay_energy(read_u32(a,p+0x1A2),i8(staff[0x5D]),delay,pc);if !valid{return {subject=p}}
     put_u32(a,p+0x1A2,energy)
    }
   }
  }
 }
 limit:=read_u32(a,0xFF174)
 for which in 0..<2{
  token:=read_u32(a,0x9032+which*0xD0+0x1B)
  guarded:=false;id:=u32(0)
  if token!=0{
   coach,ok:=loop_record(a,token,110);if !ok{return {}};id=read_u32(coach,0)
   guarded=transmute(i32)id>=transmute(i32)(limit-16)&&transmute(i32)id<transmute(i32)limit&&coach[0x5F]!=0
  }
  if guarded{
   if read_u32(a,0xFF1B0)!=0x314C4143{return {ok=true,boundary=0x006C595A}}
   s.loop_restart_calendar_args={id,read_u32(a,0xFF1B4),id-limit+16}
   boundary:=which==1?u32(0x006C5985):u32(0x006C57DC)
   if s.loop_checkpoint==boundary||read_u32(a,0xFF1C0)!=0x324C4143{return {ok=true,boundary=boundary}}
   count:=int(read_u32(a,0xFF1B4));index:=transmute(i32)(id-limit+16);flag:=u32(0)
   if index>=0&&int(index)<count {
    if index>=32{return {}}
    token:=read_u32(a,0xFF1C4+int(index)*4);if token==0{return {ok=true,boundary=boundary}}
    row,valid:=loop_record(a,token,4);if !valid{return {}};flag=read_u32(row,0)
   }
   s.loop_restart_notify=rec.notify_manager_flag(transmute(i32)id,limit,count,flag)
   returned:=which==1?u32(0x006C598A):u32(0x006C57E1)
   if s.loop_checkpoint==returned{return {ok=true,boundary=returned}}
   if s.loop_restart_notify==0{
    if a[0x9032+which*0xD0+0x19]!=0{return {ok=true,boundary=0x0053B900}}
    continue
   }
  }
  draw,ok:=r.bounded(&s.model.random,table,50,pc);if !ok{return {}}
  if draw+10<i32(s.loop_restart_minute)&&i32(i16(read_u16(a,0x8ED0)))-i32(i16(read_u16(a,0x8ECC+which*2)))>55{
   coach:=loop_coach_prepare(s,table,which);if !coach.ok||coach.boundary!=0{return coach}
   put_u16(a,0x8ECC+which*2,read_u16(a,0x8ED0))
   refreshed:=loop_team_refresh(s,table,which);if !refreshed.ok||refreshed.boundary!=0{return refreshed}
  }
  if which==0{
   period:=read_u16(a,0x8ED4);minute:=s.loop_restart_minute
   mark:=0
   if period==495&&minute>39&&minute<46&&a[0x8D48]==0{mark=0x8D48}
   if period==990&&minute>84&&minute<91&&a[0x8D49]==0{mark=0x8D49}
   if mark!=0{
    if read_u32(a,0xFF324)<132||s.loop_checkpoint==0x006D6F70{return {ok=true,boundary=0x006D6F70}}
    //006C58B6/5913: signed added ticks divided by11, minimum2.
    extra:=max(i32(2),i32(i8(a[0x8EB7]))/11)
    notice:=loop_commentary_apply(s,table,0,{0x21C1,FIXTURE_BASE,u32(a[0x8EAE]),0,0,0,u32(i32(i8(extra))),1})
    if !notice.ok||notice.boundary!=0{return notice}
    a[mark]=1
   }
  }
 }
 // Reached strategy loop: no changed AI side, no extra policy for the human side.
 for which in 0..<2{
  token:=read_u32(a,0x9032+which*0xD0+0x1B);guarded:=false
  if token!=0{
   coach,valid:=loop_record(a,token,110);if !valid{return {}};id:=read_u32(coach,0)
   guarded=transmute(i32)id>=transmute(i32)(limit-16)&&transmute(i32)id<transmute(i32)limit&&coach[0x5F]!=0
   if guarded{
    flag,valid:=loop_restart_notify_flag(s,id);if !valid{return {ok=true,boundary=0x005FD210}}
    if flag==0{if a[0x9032+which*0xD0+0x19]!=0{return {ok=true,boundary=0x0053B900}};continue}
   }
  }
  if s.loop_restart_changed[which] {
   if read_u32(a,0xFF324)>=137&&s.loop_checkpoint==0&&a[0x1AB+which]==4 {
    contained:=loop_restart_contain_style(s,table,which)
    if !contained.ok||contained.boundary!=0{return contained}
    continue
   }
   if read_u32(a,0xFF324)>=116&&s.loop_checkpoint==0&&a[0x1AB+which]==3 {
    defensive:=loop_restart_defensive_style(s,table,which)
    if !defensive.ok||defensive.boundary!=0{return defensive}
    continue
   }
   //006C5C67: a manager in this signed-byte band selects neutral
   // regardless of formation. Announcement paths retain their boundary.
   if read_u32(a,0xFF324)>=116&&s.loop_checkpoint==0&&a[0x1AB+which]==2 {
    if manager:=read_u32(a,0x9051+which*0xD0);manager!=0 {
     coach,valid:=loop_record(a,manager,0x14);if !valid{return {}}
     field:=i32(i8(coach[0xE]));threshold:=i8(a[0x1AD+which])>0?i32(18):i32(15)
     previous:=s.loop_restart_previous[which]
     announcement:=read_u16(a,0x8ED0)>1&&((previous>=3&&previous<=5)||(previous==1&&s.loop_restart_flags[which]))
     if field>5&&field<=threshold&&!announcement {
      loop_restart_neutral_flags(a,which)
      continue
     }
    }
   }
   if read_u32(a,0xFF324)>=113&&s.loop_checkpoint==0&&a[0x1AB+which]==1{
    attacking:=loop_restart_attacking_style(s,table,which)
    if !attacking.ok||attacking.boundary!=0{return attacking}
    continue
   }
   // 006C5D28: without a manager, use neutral option groups.
   // 006C5D71 still announces a transition from the previous style.
   neutral := a[0x1AB+which]==2 && read_u32(a,0x9051+which*0xD0)==0 &&
              read_u32(a,0xFF324)>=110 && s.loop_checkpoint==0
   if !neutral && (read_u32(a,0xFF324)<110 || s.loop_checkpoint!=0 || a[0x1AB+which]!=2 ||
      read_u32(a,0x9051+which*0xD0)!=0 || read_u16(a,0x8ED0)<=1 ||
      s.loop_restart_previous[which]>=3 || (s.loop_restart_previous[which]==1 && s.loop_restart_flags[which])) {
    return {ok=true,boundary=0x006C5ABF}
   }
   loop_restart_neutral_flags(a,which)
   if read_u32(a,0xFF324)>=134&&read_u16(a,0x8ED0)>1{
    previous:=s.loop_restart_previous[which];code:=u32(0)
    if previous==3||previous==4||previous==5{code=0x2138
    }else if previous==1&&s.loop_restart_flags[which]{code=0x213A}
    if code!=0{
     notice:=loop_commentary_apply(s,table,0,{code,FIXTURE_BASE,255,u32(which),255,255,0,1})
     if !notice.ok||notice.boundary!=0{return notice}
     if code==0x213A{put_u16(a,0x1D2+which*2,read_u16(a,0x8ED0))}
    }
   }
  }
 }
 if s.loop_checkpoint==0x006C626A{return {ok=true,boundary=0x006C626A}}
 if a[0x8EBB]!=0&&a[0x8EB2]!=3&&a[0x8EB2]!=5{
  if a[0x8EB2]==6{
   mode:=read_u32(a,0xFF324)
   if mode<91{return {ok=true,boundary=0x006C6297}}
   side:=a[0x8EAE]
   if side>1{return {ok=true,boundary=0x006C635B}}
   distance,ok:=g.pitch_distance(i8(a[0x8EA7]),i8(a[0x8EA8]),4,side==0?i8(11):i8(0))
   if !ok{return {}}
   if distance<5 {
    if mode==91{return {ok=true,boundary=0x006C68D6}}
    return loop_restart7_prepare(s,table)
   }
   if mode<110{return {ok=true,boundary=0x006C635B}}
  }
  fixture,valid:=loop_record(a,read_u32(a,0x4792),0x50);if !valid{return {}}
  score:=g.score_context({side=0,mode=0,home=a[0xF5BD],away=a[0xF5F3],previous_home=fixture[0x4B],previous_away=fixture[0x4C],fixture_type=i16(read_u16(fixture,0x30)),flags=read_u16(fixture,0x38),period=i16(read_u16(a,0x8ED4))})
  home,away:=i32(i8(score.values[0])),i32(i8(score.values[1]));special:=score.values[2]!=0
  if home<away||(home==away&&!special){
   draw,ok:=r.bounded(&s.model.random,table,10,pc);if !ok{return {}}
   // 0084B8B0 returns false before formatting when there is no home coach.
   if draw==0{
    if s.loop_checkpoint==0x0084B8B0{return {ok=true,boundary=0x0084B8B0}}
    equal,known:=loop_restart_home_coach_name(s);if !known{return {ok=true,boundary=0x0084B8B0}}
    if equal{
     message:=loop_commentary_apply(s,table,0,{0x212A,FIXTURE_BASE,255,1,255,255,0,1});if !message.ok||message.boundary!=0{return message}
     return loop_restart_dispatch(s,table)
    }
   }
  }
  first,first_ok:=r.bounded(&s.model.random,table,away-home+1,pc);if !first_ok{return {}}
  if first==0||(away<=home&&(home!=away||special)){
   second,ok:=r.bounded(&s.model.random,table,home-away+5,pc);if !ok{return {}}
   if second!=0{
    third,ok:=r.bounded(&s.model.random,table,home-away+1,pc);if !ok{return {}}
    if third==0||(home<=away&&(home!=away||!special)){
     fourth,ok:=r.bounded(&s.model.random,table,away-home+5,pc);if !ok{return {}}
     if fourth!=0{
      if read_u32(a,0xFF324)>=46{return loop_restart_dispatch(s,table)}
      return {ok=true,boundary=read_u32(a,0xFF324)>=45?u32(0x006C68D6):u32(0x006C4290)}
     }
    }
    if s.loop_checkpoint==0x006C668E||read_u32(a,0xFF260)!=0x31444C57{return {ok=true,boundary=0x006C668E}}
    club:=loop_restart_club_story(s,read_u32(fixture,0x20))
    if !club.ok||club.boundary!=0x006C66A3||s.loop_checkpoint==0x006C66A3||read_u32(a,0xFF300)!=0x31595453{return club}
    return loop_restart_story_select(s,table,fixture)
   }
  }
  if read_u32(a,0xFF324)<110||s.loop_checkpoint!=0||read_u32(a,0xFF260)!=0x31444C57||read_u32(a,0xFF300)!=0x31595453{
   return {ok=true,boundary=0x006C6420}
  }
  club:=loop_restart_club_story(s,read_u32(fixture,0x1C))
  if !club.ok||club.boundary!=0x006C66A3{return club}
  return loop_restart_story_select(s,table,fixture,1)
 }
 if read_u32(a,0xFF320)!=0&&s.loop_checkpoint!=0x006C4290{return loop_restart_dispatch(s,table)}
 return {ok=true,boundary=0x006C4290}
}

// 006C5D28: neutral tactics without manager overrides or an announcement.
loop_restart_neutral_flags :: proc(a: []u8, side: int) {
 loop_restart_tactical_options(a,side,0x20000,0x800)
 loop_restart_neutral_runs(a,side)
}

loop_restart_tactical_options :: proc(a:[]u8,side:int,option,passing:u32) {
 tactics := 0x91E2+side*0x18E3
 team_flags := tactics+0x584
 // The three calls to 005B50D0 replace separate option groups.
 put_u32(a,team_flags,(read_u32(a,team_flags)&~u32(0x3F800))|option|passing|0x2000)
 put_u32(a,tactics+0x187F,0)
}

loop_restart_neutral_runs :: proc(a:[]u8,side:int) {
 tactics:=0x91E2+side*0x18E3
 for index in 0..<20 {
  player := PLAYERS+(side*20+index)*STRIDE
  slot := int(i8(a[player+0x19]))
  if slot<0 || slot>10 {continue}
  // 005B5290 selects the neutral movement option for each active slot.
  flags := tactics+0x188B+slot*8
  put_u32(a,flags,(read_u32(a,flags)&~u32(0xC00000))|0x400000)
 }
}

loop_restart_notify_flag :: proc(s:^Match_State,id:u32)->(u32,bool){
 a:=s.fixture.arena[:];if read_u32(a,0xFF1C0)!=0x324C4143{return 0,false}
 limit:=read_u32(a,0xFF174);count:=int(read_u32(a,0xFF1B4));index:=transmute(i32)(id-limit+16);flag:=u32(0)
 if index>=0&&int(index)<count{
  if index>=32{return 0,false};token:=read_u32(a,0xFF1C4+int(index)*4);if token==0{return 0,false}
  row,valid:=loop_record(a,token,4);if !valid{return 0,false};flag=read_u32(row,0)
 }
 return rec.notify_manager_flag(transmute(i32)id,limit,count,flag),true
}

// Reached 0069EB50: the original 00544820, 0053B900 and 005A0590 paths.
// Raw typed records, not precomputed helper results. Enabled alias traversal
// remains a boundary before its uncaptured globals are read.
loop_restart_club_story :: proc(s:^Match_State,token:u32)->Loop_Off_Ball {
 a:=s.fixture.arena[:];s.loop_restart_notify=0
 done:=Loop_Off_Ball{ok=true,boundary=0x006C66A3}
 if token==0{return done}
 count:=read_u32(a,0xFF270);if count!=2{return {}}
 entry:=-1
 for i in 0..<int(count){if read_u32(a,0xFF274+i*20)==token{entry=0xFF274+i*20;break}}
 if entry<0{return {}}
 club,ok:=loop_record(a,token,0x245);if !ok{return {}}
 nation_token:=read_u32(club,0x53);if nation_token==0{return done}
 if nation_token!=read_u32(a,entry+4){return {}}
 nation,valid:=loop_record(a,nation_token,0x120);if !valid{return {}}
 id:=read_u32(club,0);extra,total:=read_u32(a,0xFF264),read_u32(a,0xFF268)
 regular:=transmute(i32)id<transmute(i32)(total-2*extra)
 eligible:=false
 if !regular {
  eligible=transmute(i32)id<transmute(i32)(total-extra)&&transmute(i32)read_u32(nation,0x88)>150
 }else{
  league_token:=read_u32(club,0x57);if league_token==0{return done}
  if club[0x244]!=0 {
   if read_u32(a,0xFF400)!=0x31534C41{return {ok=true,boundary=0x00540AF6}}
   countries:=[3]u32{read_u32(a,0xFF404),read_u32(a,0xFF408),read_u32(a,0xFF40C)}
   pairs:[82]rec.Club_Alternate_Pair
   for &pair,index in pairs {
    offset:=0xFF410+8*index
    pair={read_u32(a,offset),read_u32(a,offset+4)}
   }
   alternate:=rec.club_alternate(id,true,read_u32(nation,0),countries,1,club[0x244],0,pairs[:])
   club[0x244]=alternate.flag
   if alternate.found&&alternate.direction==0{return done}
  }
  if read_u32(a,0xFF26C)==0{return done}
  slot_token:=read_u32(a,entry+8);if slot_token==0{return {}}
  slot,slot_ok:=loop_record(a,slot_token,4);if !slot_ok{return {}}
  eligible=read_u32(slot,0)!=0&&nation[0x11C]&2!=0
 }
 if !eligible{return done}
 // 0053B900 uses the same signed upper-partition threshold.
 if !regular{return done}
 // The eligibility check rejected a reverse alias. 005A0590 keeps the
 // original finance row for a forward alias or a null result.
 rating,rating_ok:=loop_record(a,read_u32(a,entry+12),2);if !rating_ok{return {}}
 if i16(read_u16(rating,0))>=3000{return done}
 balance,balance_ok:=loop_record(a,read_u32(a,entry+16),8);if !balance_ok{return {}}
 // Original compares a signed WORD and then a signed high DWORD. A zero
 // high DWORD cannot pass its subsequent unsigned low-DWORD comparison.
 s.loop_restart_notify=u32(transmute(i32)read_u32(balance,4)<0)
 return done
}

// 006C6435 / 006C66A3: story and commentary for the selected club.
loop_restart_story_select :: proc(s:^Match_State,table:[]i32,fixture:[]u8,story_side:u8=0)->Loop_Off_Ball {
 a:=s.fixture.arena[:];code:=u32(0);side:=u32(story_side)
 if s.loop_restart_notify!=0 {
  club,ok:=loop_record(a,read_u32(fixture,0x20-int(story_side)*4),0x57);if !ok{return {}}
  nation,valid:=loop_record(a,read_u32(club,0x53),0x78);if !valid{return {}}
  if nation[0x77]==8{code=0x2129;side=1-u32(story_side)}
 }
 if code==0 {
  club,ok:=loop_record(a,read_u32(fixture,0x1C+int(story_side)*4),0x57);if !ok{return {}}
  id:=read_u32(club,0);codes:=[7]u32{0x2127,0x2128,0x2163,0x2166,0x212B,0x212C,0x212D}
  for candidate,j in codes {
   draw,valid:=r.bounded(&s.model.random,table,2,s.model.precision);if !valid{return {}}
   if draw==0&&id==read_u32(a,0xFF304+j*4){code=candidate;break}
  }
  if code==0 {
   nation,valid:=loop_record(a,read_u32(club,0x53),0x77);if !valid{return {}}
   switch i8(nation[0x76]) {
   case 4,12,13:
    draw,draw_ok:=r.bounded(&s.model.random,table,2,s.model.precision);if !draw_ok{return {}}
    if draw!=0{code=0x216A}else if nation[0x76]==13{code=0x2167}else{code=0x216B}
   case 14:code=0x2118
   }
  }
 }
 if code!=0{
  s.loop_action_message={code,FIXTURE_BASE,255,side,255,255,0,1}
  if read_u32(a,0xFF324)<110||s.loop_checkpoint!=0{return {ok=true,boundary=0x006C68D1}}
  message:=loop_commentary_apply(s,table,0,s.loop_action_message)
  if !message.ok||message.boundary!=0{return message}
 }
 if read_u32(a,0xFF320)!=0&&s.loop_checkpoint!=0x006C4290{return loop_restart_dispatch(s,table)}
 return {ok=true,boundary=0x006C4290}
}

loop_restart_dispatch :: proc(s:^Match_State,table:[]i32)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 if a[0x8EB2]==2{return loop_restart_throwin(s)}
 if read_u32(a,0xFF324)>=110&&a[0x8EB2]==3{return loop_restart_corner(s,table)}
 if read_u32(a,0xFF324)>=110&&a[0x8EB2]==4{return loop_restart_goal_kick(s)}
 if read_u32(a,0xFF324)>=110&&a[0x8EB2]==8{return loop_restart_kickoff(s,table)}
 if (read_u32(a,0xFF324)>=46&&a[0x8EB2]==7)||(read_u32(a,0xFF324)>=110&&a[0x8EB2]==6){
  if read_u32(a,0xFF324)>=47{return loop_restart7_prepare(s,table)}
  return {ok=true,boundary=0x006C4820}
 }
 return {ok=true,boundary=0x006C4290}
}
