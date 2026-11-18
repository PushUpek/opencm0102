package match
import r "../random"

//00707840..00707CC7, zero marking count and the supported zero first keeper flag.
loop_shot_goal_unmarked :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest,value:u8)->Loop_Off_Ball{
 a:=s.fixture.arena[:];pc:=s.model.precision
 if role_query(a,0,p)&0x30!=0{
  related:=role_query(a,0,p)&0x880!=0&&role_query_secondary(a,0,p)&0x880!=0
  if !related&&i16(read_u16(a,p+0x35))>6750&&a[p+0x0B]>1{return loop_shot_goal_unmarked_notice(s,table,p,p,shot,value,0x21C7)}
 }
 if read_u32(a,0xF5AA)==FIXTURE_BASE+u32(p)&&read_u32(a,0xF5A6)!=0{
  token:=read_u32(a,0xF5A6);if token<FIXTURE_BASE+PLAYERS||(token-FIXTURE_BASE-PLAYERS)%STRIDE!=0||(token-FIXTURE_BASE-PLAYERS)/STRIDE>=40{return {subject=p}}
  helper:=int(token-FIXTURE_BASE);related:=role_query(a,0,helper)&0x880!=0&&role_query_secondary(a,0,helper)&0x880!=0
  role:=role_query(a,0,helper);rating:=i16(read_u16(a,helper+0x35));code:=u32(0)
  kind:=read_u16(a,0x8D4A)
  if related&&role&0x38!=0&&(kind==94||kind==6||kind==7||kind==8){
   if rating>6750{
    if a[helper+3]>1&&a[helper+0x10]>1&&a[helper+1]>10{code=0x21C8
    }else if a[helper+1]>10&&a[helper+3]>1&&a[helper+0x10B]!=0{code=0x21CA}
   }
  }else if !related&&role&0x30!=0&&a[helper+2]>10&&rating>6750&&a[helper+3]>1&&a[helper+1]>10{
   draw,valid:=r.bounded(&s.model.random,table,2,pc);if !valid{return {subject=p}}
   if draw!=0&&a[helper+0x10B]!=0{code=0x21C9}
  }
  if code!=0{return loop_shot_goal_unmarked_notice(s,table,p,helper,shot,value,code)}
  return loop_shot_goal_after_marking(s,table,p,shot,value)
 }
 q:=shot.keeper
 if shot.keeper_retry||q==0||read_u32(a,q+0x19E)==0||role_query(a,0,q)!=1{return loop_shot_goal_after_marking(s,table,p,shot,value)}
 info,info_ok:=loop_record(a,read_u32(a,q+0x6D),0x1D);staff,staff_ok:=loop_record(a,read_u32(a,q+0x69),0x5B);if !info_ok||!staff_ok{return {subject=p}}
 conceded:=i32(a[q+0x0F])
 first,known:=r.bounded(&s.model.random,table,10,pc);if !known{return {subject=p}}
 if i32(i8(info[0x1C]))+conceded>first+5{
  second,valid:=r.bounded(&s.model.random,table,10,pc);if !valid{return {subject=p}}
  if i32(i8(staff[0x57]))+conceded>second+5{
   third,good:=r.bounded(&s.model.random,table,conceded,pc);if !good{return {subject=p}}
   if third!=0{
    fourth,valid:=r.bounded(&s.model.random,table,10,pc);if !valid{return {subject=p}}
    if i32(i8(a[p+0x100]))+conceded>fourth+1{return loop_shot_goal_unmarked_notice(s,table,p,q,shot,value,0x21D3)}
   }
  }
 }
 if i8(info[0x1C])<10&&i32(i8(staff[0x57]))<conceded+10{
  draw,valid:=r.bounded(&s.model.random,table,5,pc);if !valid{return {subject=p}}
  if i32(i8(staff[0x5A]))<draw+conceded*2+4&&conceded>1{
   more,known:=r.bounded(&s.model.random,table,conceded,pc);if !known{return {subject=p}}
   if more!=0{
    last,good:=r.bounded(&s.model.random,table,5,pc);if !good{return {subject=p}}
    if i8(a[p+0x100])<i8(last+1){return loop_shot_goal_unmarked_notice(s,table,p,q,shot,value,0x21D4)}
   }
  }
 }
 return loop_shot_goal_after_marking(s,table,p,shot,value)
}

loop_shot_goal_unmarked_notice :: proc(s:^Match_State,table:[]i32,p,actor:int,shot:Loop_Shot_Contest,value:u8,code:u32)->Loop_Off_Ball{
 a:=s.fixture.arena[:]
 notice:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[actor+0x2E]),u32(a[actor+0x27]),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
 return loop_shot_goal_after_marking(s,table,p,shot,value)
}
