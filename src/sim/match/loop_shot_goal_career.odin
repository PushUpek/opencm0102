package match

//0070808B..0070821F: ordered signed16 milestone checks, one notice at most.
loop_shot_goal_career :: proc(s:^Match_State,table:[]i32,p:int)->Loop_Off_Ball {
 a:=s.fixture.arena[:];c3d:=i16(read_u16(a,p+0x3D));c3f:=i16(read_u16(a,p+0x3F))
 c41:=i16(read_u16(a,p+0x41));c43:=i16(read_u16(a,p+0x43));c45:=i16(read_u16(a,p+0x45))
 code:=u32(0);value:=i16(1)
 if c3d==1{code=0x200F
 }else if c3f==1{code=0x200B
 }else if c43==1{code=0x2012
 }else if c3f>=10&&c3f%10==0{code=0x200B;value=c3f
 }else if c3d==50||c3d>=100&&c3d%100==0{code=0x200A;value=c3d
 }else if c41!=c3d&&(c41==50||c41>=100&&c41%100==0){code=0x200C;value=c41
 }else if c43!=c41&&c43>=100&&c43%100==0{code=0x200D;value=c43
 }else if c45==1||c45>=5&&c45%5==0{code=0x200E;value=c45}
 if code==0{return {ok=true,subject=p}}
 return loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,transmute(u32)i32(value),1})
}
