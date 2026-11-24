package match
import rec "../records"
import n "../numeric"
import r "../random"

// PUB2 binds the publication inputs to the same held match entry.
// Explicit stops retain unsupported list/callback/manager paths for diagnosis.
loop_late_publication :: proc(s:^Match_State,table:[]i32,meta:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:];stop:=Loop_Off_Ball{ok=true,boundary=0x006D1CC0}
 capability:=read_u32(a,0xFF324)
 league_pub:=capability>=139&&read_u32(a,0xFF884)==0x33425550&&a[meta+0x40]<=1
 if (capability!=138&&!league_pub)||read_u32(a,0xFF368)!=0x32425550||(!league_pub&&a[meta+0x40]!=1){return stop}
 list,known:=loop_record(a,read_u32(a,0xFF394),14);if !known||read_u16(list,0)!=0{return stop}
 // Empty initial list still receives the native cursor=head assignment.
 copy(list[10:14],list[2:6])
 comp,good:=loop_record(a,read_u32(a,meta+0x14),0x6B);if !good{return stop}
 history,found:=loop_record(a,read_u32(a,0xFF808),52);if !found{return stop}
 mode:=a[0];history_at:=0x10;if mode!=0{history_at=0x20}
 for side in 0..<2{
  own,own_ok:=loop_record(a,read_u32(a,meta+0x1C+side*4),581)
  other,other_ok:=loop_record(a,read_u32(a,meta+0x1C+(1-side)*4),581)
  if !own_ok||!other_ok{return stop}
  minutes,weighted:i32
  for slot in 0..<20{
   p:=PLAYERS+(side*20+slot)*STRIDE
   if slot>10&&a[p+0x1F]==255{continue}
   staff_token:=read_u32(a,p+0x69);info_token:=read_u32(a,p+0x6D)
   if staff_token!=0&&info_token!=0{
    staff,staff_ok:=loop_record(a,staff_token,110);info,info_ok:=loop_record(a,info_token,70)
    if !staff_ok||!info_ok{return stop}
    if read_i32(staff,0)<read_i32(a,0xFF36C){
     if read_u32(staff,0x61)!=info_token{return {ok=true,boundary=0x006D26B0}}
     score_bits,score_ok:=n.action_risk_store(n.sb_int(i32(i8(a[p+0x1B]))));if !score_ok{return stop}
     input:=rec.Late_Player_Publication_Input{
      precision=s.model.precision,random=s.model.random,score_bits=score_bits,
      fixture_id=read_i32(a,meta),fixture40=a[meta+0x40],stage=a[meta+0x3A],force_floor=1,
      competition_strength=i16(read_u16(comp,0x69)),opposition_strength=i16(read_u16(other,0x80)),
      staff_country=read_u32(staff,0x1A),club_country=read_u32(own,0x53),competition_country=read_u32(comp,0x5D),
      relation9=i16(read_u16(info,9)),relation11=i16(read_u16(info,11)),relation13=i16(read_u16(info,13)),potential=i16(read_u16(info,5)),
      temperament=i8(staff[0x58]),attribute17=i8(a[p+0x17]),activity=i16(read_u16(a,p+0x35)),
      history_sum=u64(read_u32(history,history_at))|u64(read_u32(history,history_at+4))<<32,
      history_count=u64(read_u32(history,history_at+8))|u64(read_u32(history,history_at+12))<<32,
      man_of_match=read_u32(a,0x477A),club_id=read_i32(own,0),club_limit_235c=read_i32(a,0xFF370),partition_2350=read_i32(a,0xFF374),
      world_pointer=0xFFFFFFFF /*unread sentinel: captured fixture40=1*/,staff_id=read_i32(staff,0),staff_limit=read_i32(a,0xFF36C),
     }
     if league_pub{
      input.world_pointer=read_u32(a,0xFF888);input.league_inputs_present=true;input.competition_id=read_i32(a,0xFF88C)
      for j in 0..<9{input.classification_ids[j]=read_i32(a,0xFF890+4*j)}
      input.staff_age=i8(staff[0x18]);input.club_strength=i16(read_u16(own,0x80));input.quality_head=read_u32(a,0xFF8BC)
      count:=int(read_u32(a,0xFF8B8));if count>40{return {ok=true,boundary=0x004CF5F0}}
      rows,rows_ok:=loop_record(a,read_u32(a,0xFF8B4),count*16);if !rows_ok{return {ok=true,boundary=0x004CF5F0}}
      for j in 0..<count{
       row:=rows[j*16:][:16];if read_i32(row,0)!=input.staff_id{continue}
       db,db_ok:=loop_record(a,read_u32(row,4),79);if !db_ok{return {ok=true,boundary=0x004CF5F0}}
       copy(input.database_row[:],db);input.database_row_present=true
       for k in 0..<2{
        token:=read_u32(row,8+4*k);if token==0{continue}
        link,link_ok:=loop_record(a,token,80);if !link_ok{return {ok=true,boundary=0x004CF5F0}}
        copy(input.quality_records[k][:],link);input.quality_records_present[k]=true
       }
       break
      }
     }
     result,valid:=rec.late_player_publication(input,table);if !valid{return {ok=true,boundary=0x006D26B0}}
     s.model.random=result.random;a[p+0x17]=u8(result.attribute17)
     for rating,j in result.ratings{put_u16(a,p+0x47+2*j,u16(rating))}
     if read_u32(a,0xFF398)!=0&&a[meta+0x40]!=0{
      // The new record proves these immutable traits; an emitting case stays open.
      if i8(staff[0x5B])<6&&i8(staff[0x5D])<10{return {ok=true,boundary=0x006D233F}}
      callback:=loop_publication_sub_complaint(s,table,p,meta,own,staff,info)
      if !callback.ok||callback.boundary!=0{return callback}
     }
    }
   }
   duration:u8
   if mode==0&&slot<11{
    duration=a[p+0x21];if i8(duration)<0{duration=a[p+0x20];if i8(duration)<0{duration=u8(i32(i16(read_u16(a,0x8ED0)))/11)}}
   }else if slot<11{duration=90
   }else{
    if a[p+0x1F]==255{continue}
    end:=a[p+0x21];if i8(end)<0{end=a[p+0x20];if i8(end)<0{end=u8(i32(i16(read_u16(a,0x8ED0)))/11)}}
    duration=end-a[p+0x1F]
   }
   if duration!=0{minutes+=i32(i8(duration));weighted+=i32(i8(a[p+0x1B]))*i32(i8(duration))}
  }
  if minutes==0{return {ok=true,boundary=0x006D25B0}}
  mean,valid:=n.sb_div(n.sb_int(weighted),n.sb_int(minutes),s.model.precision);if !valid{return stop}
  if read_u32(a,meta+0x18)==read_u32(own,0x69){mean=n.sb_sub(mean,n.sb_f64(0x3FB999999999999A),s.model.precision)
  }else{mean=n.sb_add(mean,n.sb_f64(0x3FC999999999999A),s.model.precision)}
  // Original caller stores the weighted venue-adjusted mean as f64 then f32.
  mean=n.sb_normal(u128(mean.mantissa),mean.exponent,mean.negative,.Bits_53)
  score,valid_score:=n.action_risk_store(mean);if !valid_score{return stop};_=score
  team:=a[0x9032+side*0xD0:][:0xD0]
  manager_token:=read_u32(team,0x1B);manager_info_token:u32;manager_country:u32
  if manager_token!=0{
   manager,manager_ok:=loop_record(a,manager_token,110);if !manager_ok{return {ok=true,boundary=0x006D3610}}
   manager_info_token=read_u32(manager,0x69);manager_country=read_u32(manager,0x1A)
  }
  relation:[3]i16
  if manager_info_token!=0{
   info,info_ok:=loop_record(a,manager_info_token,34);if !info_ok{return {ok=true,boundary=0x006D3610}}
   relation={i16(read_u16(info,8)),i16(read_u16(info,10)),i16(read_u16(info,12))}
  }
  input:=rec.Late_Team_Publication_Input{
   precision=s.model.precision,score_bits=score,fixture_id=read_i32(a,meta),fixture40=a[meta+0x40],stage=a[meta+0x3A],force_floor=1,side=u8(side),
   competition_strength=i16(read_u16(comp,0x69)),opposition_strength=i16(read_u16(other,0x80)),club_strength=i16(read_u16(own,0x80)),
   manager_country=manager_country,club_country=read_u32(own,0x53),competition_country=read_u32(comp,0x5D),
   history_sum=u64(read_u32(history,history_at))|u64(read_u32(history,history_at+4))<<32,
   history_count=u64(read_u32(history,history_at+8))|u64(read_u32(history,history_at+12))<<32,
   manager_present=manager_token!=0,manager_info_present=manager_info_token!=0,manager_relation=relation,
   previous_manager={i16(read_u16(team,0)),i16(read_u16(team,2)),i16(read_u16(team,4))},
   previous_clubs={i16(read_u16(a,0x1D6)),i16(read_u16(a,0x1D8))},
   club_id=read_i32(own,0),club_limit_235c=read_i32(a,0xFF370),partition_2350=read_i32(a,0xFF374),
  }
  result,accepted:=rec.late_team_publication(input);if !accepted{return {ok=true,boundary=0x006D3610}}
  for value,j in result.manager{put_u16(team,2*j,u16(value))}
  for value,j in result.clubs{put_u16(a,0x1D6+2*j,u16(value))}
 }
 if capability>=157{
  if diff:=loop_full_time_difficulty(s,table,meta);!diff.ok||diff.boundary!=0{return diff}
 }
 return {ok=true}
}

// 006D4A20 called at 006BAAE0 after 006D1CC0 before Full Time return (status 2).
@(private)
loop_full_time_difficulty :: proc(s:^Match_State,table:[]i32,meta:int)->Loop_Off_Ball{
 a:=s.fixture.arena[:]
 other_ptr:=read_u32(a,0xF5B6)
 if other_ptr==0{return {ok=true}}
 official,ok:=loop_record(a,other_ptr,4);if !ok{return {ok=true,boundary=0x006D4A20}}
 if read_i32(official,0)==-1{return {ok=true}}
 comp_ptr:=read_u32(a,meta+0x14);if comp_ptr==0{return {ok=true}}
 if read_u32(a,0xFF100)!=0x31524944{return {ok=true,boundary=0x006D4A58}}
 if ctx_ptr:=read_u32(a,0xFF104);ctx_ptr!=0{
  ctx,valid:=loop_record(a,ctx_ptr,8);if !valid{return {ok=true,boundary=0x006D4A58}}
  comp,good:=loop_record(a,comp_ptr,4);if !good{return {ok=true,boundary=0x006D4A58}}
  if comp_ptr==read_u32(ctx,4)||read_i32(comp,0)>=read_i32(a,0xFF108)-127{return {ok=true}}
 }
 l4:=i8(u8(i32(i8(a[0xF601]))+i32(i8(a[0xF5CB]))))
 l3:=i8(u8(i32(i8(a[0xF602]))+i32(i8(a[0xF5CC]))))
 level:=i8(i32(i16(read_u16(a,0xF5BA)))/1000)
 if l4>2{level=i8(i32(level)-2)}else if l4>1{level=i8(i32(level)-1)}else if l4==0{level=i8(i32(level)+1)}
 if l3>5{level=i8(i32(level)-1)}else if l3<3{level=i8(i32(level)+1)}
 if level<4{
  _,drawn:=r.bounded(&s.model.random,table,500,s.model.precision);if !drawn{return {}}
 }else if level>8{
  _,drawn:=r.bounded(&s.model.random,table,25,s.model.precision);if !drawn{return {}}
 }
 return {ok=true}
}

//006D217D..006D233F. This raw graph has both emitting trait gates false.
loop_publication_sub_complaint :: proc(s:^Match_State,table:[]i32,p,meta:int,own,staff,info:[]u8)->Loop_Off_Ball{
 a:=s.fixture.arena[:];stop:=Loop_Off_Ball{ok=true,boundary=0x006D21E4}
 if i8(staff[0x5B])<6&&i8(staff[0x57])>10{return stop}
 if read_u32(a,0xFF814)==0{return stop}
 link,_,_,known:=loop_team_link(s,p);if !known{return stop}
 if len(link)==0||read_u32(own,0xCF)==read_u32(a,p+0x69)||read_u32(a,meta+0x14)==0{return {ok=true}}
 if read_u32(a,0xFF100)!=0x31524944{return stop}
 ctx,valid:=loop_record(a,read_u32(a,0xFF104),8);if !valid{return stop}
 comp,good:=loop_record(a,read_u32(a,meta+0x14),4);if !good{return stop}
 if read_u32(a,meta+0x14)==read_u32(ctx,4)||read_i32(comp,0)>=read_i32(a,0xFF108)-127{return {ok=true}}
 if a[p+0x20]==255||a[p+0x22]!=255||i8(link[0x3D])<=0||i16(read_u16(info,0xB))<=4250||a[meta+0x40]==0{return {ok=true}}
 reserve,reserve_ok:=n.sb_f32(read_u32(a,p+0x1A2));if !reserve_ok{return stop}
 first,ok:=r.bounded(&s.model.random,table,n.sb_ftol(reserve),s.model.precision);if !ok{return {}}
 second,ok2:=r.bounded(&s.model.random,table,100,s.model.precision);if !ok2{return {}}
 if first<=second{return {ok=true}}
 third,ok3:=r.bounded(&s.model.random,table,i32(i8(staff[0x5D])),s.model.precision);if !ok3{return {}}
 fourth,ok4:=r.bounded(&s.model.random,table,10,s.model.precision);if !ok4{return {}}
 if third>=fourth{return {ok=true}}
 fifth,ok5:=r.bounded(&s.model.random,table,1500,s.model.precision);if !ok5{return {}}
 energy,energy_ok:=n.sb_f32(read_u32(a,p+0x4D));if !energy_ok{return stop}
 //006D22AE trait conjunction is false, so no following draws or list push.
 _=fifth;_=energy
 return {ok=true}
}
