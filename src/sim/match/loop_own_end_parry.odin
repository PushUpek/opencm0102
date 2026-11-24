package match
import g "../geometry"
import r "../random"

//0070C3C9: signed integer ratio, then the ordinary62..71 parry and cap157+ own goal.
//Keeper praise, catching, corner and non-ordinary goal branches retain their boundaries.
loop_own_end_parry :: proc(s:^Match_State,table:[]i32,p,keeper:int,score,rating:i16)->Loop_Off_Ball{
 a:=s.fixture.arena[:]
 sum:=i32(score)+i32(rating);ratio:=i16(0)
 if sum!=0{ratio=i16(i32(score)*100/sum)}
 if ratio>=72{
  if read_u32(a,0xFF324)<157{return {ok=true,subject=p,boundary=0x0070C4C3}}
  return loop_own_end_goal(s,table,p,keeper)
 }
 if rating>260{return {ok=true,subject=p,boundary=0x0070C3F0}}
 if ratio<62{return {ok=true,subject=p,boundary=0x0070CE31}}
 message:=loop_commentary_apply(s,table,p,{0x1FE6,FIXTURE_BASE,u32(a[keeper+0x2E]),u32(a[keeper+0x27]),255,255,0,1})
 if !message.ok||message.boundary!=0{return message}
 put_u16(a,keeper+0x35,read_u16(a,keeper+0x35)+140)
 busy,ok:=r.bounded(&s.model.random,table,3,s.model.precision);if !ok{return {subject=p}}
 a[keeper+0x2B]+=u8(busy)+1
 input:=Action_Result_Input{x=a[0x8EA7],y=a[0x8EA8],spread=0,target=i8(a[p+0x27]),flag5=0,flag6=1,keeper= -1}
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision}
 placed,valid:=action_result(a,input,s.model.angles[:],nil,&source,203);if !valid{return {subject=p}}
 if placed.boundary==ACTION_RESULT_FOLLOW{follow:=loop_follow_ball(s,table,p,input.target);if !follow.ok||follow.boundary!=0{return follow}}
 notice:=loop_commentary_apply(s,table,p,{0x211B,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,0,1})
 if !notice.ok||notice.boundary!=0{return notice}
 a[0x1CD]=1
 return {ok=true,subject=p}
}

//0070C4C3..0070CE30: ordinary own-goal resolution (cap >= 157).
loop_own_end_goal :: proc(s:^Match_State,table:[]i32,p,keeper:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];pc:=s.model.precision;side:=a[p+0x27];opp_side:=u8(side==0)
 ordinary:=a[0x475A]==0||read_u32(a,0x4761)==0
 if !ordinary{return {ok=true,subject=p,boundary=0x0070C59B}}
 //0070C4F2..0070C59B: goalkeeper conceded-goal confidence/rating update
 if read_u32(a,keeper+0x19E)!=0&&role_query(a,0,keeper)==1 {
  a[keeper+0x0F]+=1
  staff,s_ok:=loop_record(a,read_u32(a,keeper+0x69),0x5B);if !s_ok{return {subject=p}}
  d1,ok1:=r.bounded(&s.model.random,table,i32(i8(staff[0x58]))+1,pc);if !ok1{return {subject=p}}
  if d1!=0 {
   d2,ok2:=r.bounded(&s.model.random,table,i32(i8(staff[0x5A]))+1,pc);if !ok2{return {subject=p}}
   if d2!=0 {
    g_cnt:=i32(a[keeper+0x0F])
    d3,ok3:=r.bounded(&s.model.random,table,g_cnt*g_cnt,pc);if !ok3{return {subject=p}}
    delta:=u8(d3)
    if i32(i8(delta))<i32(a[p+0x0F]){delta=a[p+0x0F]}
    a[keeper+0x100]+=delta
    if !loop_refresh_player(s,table,keeper,false){return {ok=true,subject=p,boundary=0x006EECB0}}
   }
  }
  put_u16(a,keeper+0x35,read_u16(a,keeper+0x35)+0xFE0C)
 }
 //0070C59B..0070C5F8: optional keeper error notice (1/50)
 if read_u32(a,keeper+0x19E)!=0&&role_query(a,0,keeper)==1&&keeper!=p {
  d,ok:=r.bounded(&s.model.random,table,50,pc);if !ok{return {subject=p}}
  if d==0 {
   n0:=loop_commentary_apply(s,table,p,{0x20D6,FIXTURE_BASE,u32(a[keeper+0x2E]),u32(a[keeper+0x27]),255,255,0,1})
   if !n0.ok||n0.boundary!=0{return n0}
  }
 }
 //0070C5F8..0070C760: own-goal notices 0x1FFF and 0x1FCD
 n1:=loop_commentary_apply(s,table,p,{0x1FFF,FIXTURE_BASE,u32(a[p+0x2E]),u32(opp_side),255,255,0,1})
 if !n1.ok||n1.boundary!=0{return n1}
 _,ok3:=r.bounded(&s.model.random,table,3,pc);if !ok3{return {subject=p}}
 n2:=loop_commentary_apply(s,table,p,{0x1FCD,FIXTURE_BASE,u32(a[p+0x2E]),u32(side),255,255,0,1})
 if !n2.ok||n2.boundary!=0{return n2}
 //0070C8D3..0070CC29: score context & team reserve scaling
 meta,known:=loop_record(a,read_u32(a,0x4792),0x50);if !known{return {subject=p}}
 sc:=g.score_context({side=opp_side,mode=1,home=a[0xF5BD],away=a[0xF5F3],previous_home=meta[0x4B],previous_away=meta[0x4C],fixture_type=i16(read_u16(meta,0x30)),flags=read_u16(meta,0x38),period=i16(read_u16(a,0x8ED4))})
 own:=i8(sc.values[0])+1;other:=i8(sc.values[1])
 minute:=i16(read_u16(a,0x8ED0))/11
 if a[0x1A8]!=0||sc.values[2]!=0{return {ok=true,subject=p,boundary=0x0070C8ED}}
 if minute>=60{return {ok=true,subject=p,boundary=0x0070C932}}
 if !loop_team_scale_reserve(s,PLAYERS+int(side)*20*STRIDE,0x3FA00000,uniform=true){return {subject=p}}
 if !loop_team_scale_reserve(s,p,0x3FD9999A){return {subject=p}}
 a[0xF5BD+int(opp_side)*54]+=1
 //0070CCB4..0070CDEB: trailing crowd/reaction RNG draws
 d4,ok4:=r.bounded(&s.model.random,table,5,pc);if !ok4{return {subject=p}}
 if i32(own)-i32(other)>d4+2{return {ok=true,subject=p,boundary=0x0070CCD5}}
 if own==other||i32(own)-1==i32(other) {
  d5,ok5:=r.bounded(&s.model.random,table,i32(minute),pc);if !ok5{return {subject=p}}
  d6,ok6:=r.bounded(&s.model.random,table,120,pc);if !ok6{return {subject=p}}
  if d5>d6{return {ok=true,subject=p,boundary=0x0070CD8F}}
 }
 a[0x8EAE]=side;put_u32(a,0xF582,0);a[0x8EB2]=8;a[0x1CA]=0
 return {ok=true,subject=p}
}
