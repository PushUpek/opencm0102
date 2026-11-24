package match

import g "../geometry"
import n "../numeric"
import r "../random"

// 00703916 and the ordinary grid traversal through 006CC540.
// The shot outcome after traversal is a separate continuation.
loop_shot_goal_line :: proc(s: ^Match_State, table: []i32, shooter: int, shot: Loop_Shot_Contest) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
	y := int(i8(a[shooter+0x103]))
	side := a[shooter+0x27]
	end, step := 11, 1
	if side == 1 {end, step = 0, -1}
	if side > 1 || a[shooter+0x102] > 8 || y < 0 || y > 11 || (y == end && read_u32(a,0xFF324)<111) ||
		(side == 0 && read_u32(a, 0xFF324) < 110) {
		return {ok=true, subject=shooter, boundary=0x00703916}
	}
	a[0x8EAE] = 255
	a[0x1A7] = 0
	previous_control := i16(read_u16(a, shooter+0x29))
	put_u16(a, shooter+0x29, 0)
	put_u16(a, shooter+0x19C, 0)
	put_u32(a, 0xF5AE, 0)
	x,row:=int(i8(a[shooter+0x102])),y
	dx,dy:=abs(4-x),abs(end-y);error:=0;step_x:=x<=4?1:-1
	for _ in 0..=max(dx,dy) {
		if dx==0&&dy==0{break}
		if dx>=dy{if error>=dx{error-=dx;row+=step}}else{if error>=dy{error-=dy;x+=step_x}}
		if x<0||x>8||row<0||row>11{break}
		distance,known:=g.pitch_distance(i8(x),i8(row),i8(a[shooter+0x102]),i8(y))
		if !known{return {subject=shooter}}
		first, ok := r.bounded(&s.model.random, table, 2, s.model.precision)
		if !ok {return {subject=shooter}}
		cell := 0x215E+(x*12+row)*90
		for turn in 0..<2 {
			side := int(first) ~ turn
			count := int(i8(a[cell+0x58+side]))
			if count > 11 {return {subject=shooter}}
			for index in 0..<max(0, count) {
				player, valid := link_pointer(a, cell+side*44+index*4, STRIDE)
				if !valid {return {subject=shooter}}
				if i8(a[player+0x2B]) > 1 || i8(a[player+0x19]) < 0 {continue}
				result := loop_shot_intercept(s, table, player, max(0, shot.score),(s.loop_dispatch_frame[0x88]==0x39||s.loop_dispatch_frame[0x88]==3)?i8(5):i8(6),transmute(u32)distance,s.loop_dispatch_frame[0x88]==0x35)
				if !result.ok || result.boundary != 0 {return result}
				if result.accepted{
					// 006CD471: the bucket caller adds a second interception count.
					a[player+0x12]+=1;put_u32(a,0xF5AE,FIXTURE_BASE+u32(player))
					return loop_shot_blocked(s,table,shooter,shot)
				}
			}
		}
		if dx>=dy{x+=step_x;error+=dy}else{row+=step;error+=dx}
	}
	return loop_shot_saved(s, table, shooter, shot, previous_control, y, end)
}

// The ordinary on-target shot with an intermediate keeper rating and a clear trajectory.
loop_shot_saved :: proc(s: ^Match_State, table: []i32, shooter: int, shot: Loop_Shot_Contest, previous_control: i16, y, end: int) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
	if s.loop_checkpoint == 0x00703A83 || s.loop_dispatch_frame[0x88] != 0x17 || shot.keeper == 0 || (shot.keeper_rating <= 260 || shot.keeper_retry) || (read_u32(a,0xFF324)>=111&&(shot.keeper_rating>375&&!shot.keeper_retry)) || shot.score <= 120 {
		if read_u32(a,0xFF324)>=110&&s.loop_checkpoint!=0x00703A83{return loop_shot_outcome_prefix(s,table,shooter,shot,y,end,previous_control)}
		return {ok=true, subject=shooter, boundary=0x00703A83}
	}
	if a[0x8EB2] != 0 {return {ok=true, subject=shooter, boundary=0x00704B02}}
	if read_u32(a, 0xF582) == FIXTURE_BASE+u32(shooter) {put_u32(a, 0xF582, 0)}
	score, keeper_rating := i32(shot.score), i32(shot.keeper_rating)
	keeper := shot.keeper
	pc := s.model.precision
	draw, ok := r.bounded(&s.model.random, table, score, pc)
	if !ok {return {subject=shooter}}
	a[shooter+0xA] += 1
	a[shooter+0xB] += 1
	activity := n.shot_target_bonus(draw<10?u8(14):u8(1),s.loop_dispatch_frame[0x88])
	put_u16(a, shooter+0x35, read_u16(a, shooter+0x35)+activity-150)
	a[0x8EA7], a[0x8EA8] = 4, u8(end)

	distance, known := g.pitch_distance(4, i8(y), 4, i8(end))
	if !known {return {subject=shooter}}
	distance_class := i32(i8(i32(f64(distance)*9+2.5)))/5*5
	draw, ok = r.bounded(&s.model.random, table, 15, pc)
	if !ok {return {subject=shooter}}
	if distance_class > 25+draw {
  reactions:=loop_shot_long_reactions(s,table,shooter);if !reactions.ok||reactions.boundary!=0{return reactions}
 }

	margin := keeper_rating-i32(i16(read_u16(a, shooter+0x39)))+score-100
	intensity := margin*2
	if margin < 0 {intensity = margin/2}
	put_u32(a, 0x4786, read_u32(a, 0x4786)+u32(intensity))
	ratio_bits, ratio_ok := n.shot_keeper_ratio(shot.score, shot.keeper_rating, read_u32(a,shooter+0x19E)!=0, a[1], pc)
	if !ratio_ok {return {subject=shooter}}
	ratio := transmute(f32)ratio_bits
	if ratio > 71 {return {ok=true, subject=shooter, boundary=0x00706DFD}}
	if role_query(a, 0, keeper) != 1 {return {ok=true, subject=shooter, boundary=0x00706D8D}}
	put_u16(a, keeper+0x35, read_u16(a, keeper+0x35)+350)
	draw, ok = r.bounded(&s.model.random, table, 50+20*i32(i8(a[keeper+0x17])), pc)
	if !ok {return {subject=shooter}}
	if draw == 0 {return {ok=true, subject=shooter, boundary=0x00706D6B}}
	if ratio > 51 {
  if read_u32(a,0xFF324)<154||s.loop_checkpoint==0x00708E84{return {ok=true,subject=shooter,boundary=0x00708E84}}
  //00708E84 compares61; keeper reward and its draw already executed above.
  return loop_shot_keeper_outcome(s,table,shooter,shot,previous_control,1,true)
 }

	draw, ok = r.bounded(&s.model.random, table, 3, pc)
	if !ok {return {subject=shooter}}
	a[keeper+0x2B] += u8(draw)
	put_u16(a, keeper+0x35, read_u16(a, keeper+0x35)+200)
	message := loop_commentary_apply(s, table, shooter, {0x2110, FIXTURE_BASE, u32(a[keeper+0x2E]), u32(a[keeper+0x27]), 255, 255, 0, 1})
	if !message.ok || message.boundary != 0 {return message}
	actor := loop_shot_save_actor(s, table, shooter)
	if !actor.ok || actor.boundary != 0 {return actor}
	if read_i32(a, 0x4782) > 1680 {
		if read_u32(a, 0xFF324) < 157 || s.loop_checkpoint == 0x0070A54B {return {ok=true, subject=shooter, boundary=0x0070A54B}}
		notice := loop_commentary_apply(s, table, shooter, {0x2020, FIXTURE_BASE, u32(a[shooter+0x2E]), u32(a[shooter+0x27]), 255, 255, 0, 1})
		if !notice.ok || notice.boundary != 0 {return notice}
		if shot.caller_flag == 5 || shot.caller_flag == 6 {return {ok=true, subject=shooter, boundary=0x00704A57}}
		if !set_carrier(a, keeper) {return {subject=shooter}}
		return loop_dispatch_finish(s, shooter)
	}
	if i16(read_u16(a, shooter+0x39)) > 500 {return {ok=true, subject=shooter, boundary=0x0070A042}}
	if previous_control < -135 {return {ok=true, subject=shooter, boundary=0x00709BE3}}
	if !set_carrier(a, keeper) {return {subject=shooter}}
	return loop_dispatch_finish(s, shooter)
}

// 00717470 after a save. The actor port reports when it needs the story registry.
loop_shot_save_actor :: proc(s: ^Match_State, table: []i32, shooter: int) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
 if read_u32(a,0xFF324)>=135{
  player:[446]u8;copy(player[:],a[shooter:shooter+STRIDE])
  for code in ([2]i16{0x21A1,0x21A2}){
   present,step:=loop_shot_actor_value(s,table,shooter,player,code);if !step.ok||step.boundary!=0{return step}
   if present{
    notice:=loop_commentary_apply(s,table,shooter,{u32(code),FIXTURE_BASE,u32(a[shooter+0x2E]),u32(a[shooter+0x27]),255,255,0,1});if !notice.ok||notice.boundary!=0{return notice}
   }
  }
  return {ok=true,subject=shooter}
 }

	input := g.Commentary_Actor_Input{
		clock=i16(read_u16(a, 0x8ED0)),
		assist_self=read_u32(a, 0xF5AA)==FIXTURE_BASE+u32(shooter),
		assist_present=read_u32(a, 0xF5A6)!=0,
		precision=s.model.precision,
	}
	copy(input.player[:], a[shooter:shooter+STRIDE])
	current, current_ok := loop_record(a, read_u32(a, 0xFF01C), 8)
	if !current_ok {return {ok=true, subject=shooter, boundary=0x00717470}}
	copy(input.current[:], current)
	if ptr := read_u32(a, shooter+0x69); ptr != 0 {
		staff, staff_ok := loop_record(a, ptr, 4)
		count, count_ok := loop_record(a, read_u32(a, 0xFF018), 4)
		if !staff_ok || !count_ok {return {ok=true, subject=shooter, boundary=0x00717470}}
		input.staff_present, input.staff_id, input.staff_count = true, read_i32(staff, 0), read_i32(count, 0)
	}
	side := u32(a[shooter+0x27])
	codes := [2]i16{0x21A1, 0x21A2}
	for code in codes {
		input.code = code
		input.marked = read_u32(a, 4*(int(code)+int(side)*1000)-0x7AE2)
		input.random = s.model.random
		result, ok := g.commentary_actor(input, table)
		if !ok {return {subject=shooter}}
		s.model.random = result.random
		if result.queries != 0 {return {ok=true, subject=shooter, boundary=0x007179E4}}
		if result.value {
			message:=loop_commentary_apply(s,table,shooter,{u32(code),FIXTURE_BASE,u32(a[shooter+0x2E]),u32(side),255,255,0,1})
			if !message.ok||message.boundary!=0{return message}
		}
	}
	return {ok=true, subject=shooter}
}

// 0070DFD0 admission and the opposing outfield player's rejection path.
loop_shot_intercept :: proc(s: ^Match_State, table: []i32, player: int, score: i16,style:i8=6,distance:u32=0,free_kick:bool=false) -> Loop_Off_Ball {
	a := s.fixture.arena[:]
	side := a[player+0x27]
	if side > 1 {return {subject=player}}
	keeper, ok := loop_keeper(a, int(side))
	if !ok {return {subject=player}}
	if keeper == player || read_u32(a, 0xF582) == FIXTURE_BASE+u32(player) || (a[0x8EAE]!=side&&a[player+0x10D] == 0) {
		return {ok=true, subject=player}
	}
	mode := a[0x8EA9]
	if mode > 4 {return {ok=true, subject=player, boundary=0x0070EBE5}}
	bounds := [5]i32{300, 400, 500, 1000, 1800}
	initial, drawn := r.bounded(&s.model.random, table, bounds[mode], s.model.precision)
	if !drawn {return {subject=player}}
	scaled,scaled_ok:=n.shot_intercept_roll(initial,distance,s.model.precision);if !scaled_ok{return {subject=player}}
	if side == a[0x8EAB] {
		if read_u32(a,0xFF324)<110||s.loop_checkpoint==0x0070E0B8{return {ok=true, subject=player, boundary=0x0070E0B8}}
		roll,valid_draw:=r.bounded(&s.model.random,table,i32(i16(scaled))+100,s.model.precision);if !valid_draw{return {subject=player}}
		if roll==0{
			if read_u32(a,0xFF324)<157||s.loop_checkpoint==0x0070E0CF{return {ok=true,subject=player,boundary=0x0070E0CF}}
			message:=loop_commentary_apply(s,table,player,{0x1F5E,FIXTURE_BASE,u32(a[player+0x2E]),u32(side),255,255,0,0})
			if !message.ok||message.boundary!=0{return message}
			put_u32(a,0x4782,read_u32(a,0x4782)-300)
			spread,valid:=r.bounded(&s.model.random,table,i32(i8(a[0x8EAA])),s.model.precision);if !valid{return {subject=player}}
			source:=Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision}
			input:=Action_Result_Input{x=a[player+0x102],y=a[player+0x103],spread=i8(u8(spread)+1),target=i8(side),flag5=0,flag6=1,keeper=player}
			placed,good:=action_result(a,input,s.model.angles[:],nil,&source,203);if !good{return {subject=player}}
			if placed.keeper_branch!=0{
				if placed.keeper_branch!=2{return {ok=true,subject=player,boundary=0x0070A910}}
				keeper_res:=loop_goal_line_keeper(s,table,input.keeper,true,0x3F800000)
				if !keeper_res.ok||keeper_res.boundary!=0{return keeper_res}
			}
			if placed.boundary==ACTION_RESULT_FOLLOW&&a[0x8EB2]==0{
				follow:=loop_follow_ball(s,table,player,input.target);if !follow.ok||follow.boundary!=0{return follow}
			}
			return {ok=true,subject=player,accepted=true}
		}
		return {ok=true,subject=player}
	}

	role := role_query(a, 0, player)
	in_box := g.position_box_target(side, i8(a[player+0x102]), i8(a[player+0x103]))
	rating, modifier := i16(0), i32(0)
	if !(in_box && role == 1) {
		staff, valid := loop_record(a, read_u32(a, player+0x69), 110)
		if !valid {return {subject=player}}
		bound := 100+200*i32(i8(staff[0x5C]))+500*i32(in_box)
		bonus, valid_draw := r.bounded(&s.model.random, table, bound, s.model.precision)
		if !valid_draw {return {subject=player}}
		if bonus == 0 {
			rating = i16(read_u16(a, player+0x164)*2)
			modifier = 37
		}
	}
	if modifier == 0 {
		if role == 1 {return {ok=true, subject=player, boundary=0x0070E228}}
		if mode == 4 {
			rating = i16(read_u16(a, player+0x144))
			modifier = 21
		} else {
			rating = i16(read_u16(a, player+0x162))
			modifier = 36
		}
	}
 // 0070E2A7: a nonzero fourth argument scales the interception
 // skill by the original binary64 0.85 before the low-word draw.
 if free_kick{rating=i16(n.sb_ftol(n.sb_mul(n.sb_int(i32(rating)),n.sb_f64(0x3FEB333333333333),s.model.precision)))}
	attempt, valid := r.bounded(&s.model.random, table, i32(rating), s.model.precision)
	if !valid {return {subject=player}}
	// 0070E2E2 reads the scaled initial roll while the RNG argument
	// still occupies the stack, rather than the command at the next local.
	margin := n.shot_intercept_margin(score,attempt,scaled)
	if margin >= 0 {return loop_shot_intercept_result(s,table,player,i16(modifier),margin,style,free_kick)}
	if margin < -100 {
		delay, delay_ok := r.bounded(&s.model.random, table, 2, s.model.precision)
		if !delay_ok {return {subject=player}}
		a[player+0x2B] += u8(delay)
	}
	return {ok=true, subject=player}
}

// 0070E324: reached outfield block without a referee event, below control threshold.
loop_shot_intercept_result :: proc(s:^Match_State,table:[]i32,p:int,command,margin:i16,style:i8,free_kick:bool=false)->Loop_Off_Ball {
 a:=s.fixture.arena[:];pc:=s.model.precision
 _,ok:=r.bounded(&s.model.random,table,150,pc);if !ok{return {subject=p}}
 event:=loop_event(s,table,p,command);if !event.ok{return {subject=p}}
 if event.event{return {ok=true,subject=p,boundary=0x0070E35A}}
 if margin>=400{return {ok=true,subject=p,boundary=0x0070EB0F}}
 code:=u32(0x1F84)
 if a[p+0x102]==4&&(a[p+0x103]==0||a[p+0x103]==11)&&margin>200{return {ok=true,subject=p,boundary=0x0070E9E8}}
 if free_kick{code=0x21D8}else if style==5{code=0x1F85}
 message:=loop_commentary_apply(s,table,p,{code,FIXTURE_BASE,u32(a[p+0x2E]),u32(a[p+0x27]),255,255,transmute(u32)i32(style),1})
 if !message.ok||message.boundary!=0{return message}
 put_u32(a,0x4782,read_u32(a,0x4782)-300)
 spread,valid:=r.bounded(&s.model.random,table,3,pc);if !valid{return {subject=p}}
 source:=Match_Random_Source{state=&s.model.random,table=table,precision=pc}
 input:=Action_Result_Input{x=a[p+0x102],y=a[p+0x103],spread=i8(spread),target=i8(a[p+0x27]),flag5=0,flag6=1,keeper=p}
 placed,good:=action_result(a,input,s.model.angles[:],nil,&source,203);if !good{return {subject=p}}
 if placed.keeper_branch!=0{
  if placed.keeper_branch!=2||read_u32(a,0xFF324)<130{return {ok=true,subject=p,boundary=placed.keeper_branch==1?u32(0x0070A910):u32(0x0070C040)}}
  keeper:=loop_goal_line_keeper(s,table,input.keeper,true,0x3F800000)
  if !keeper.ok||keeper.boundary!=0{return keeper}
 }
 //006CDA02/13 also follows placements which did not enter a keeper body.
 if placed.boundary==ACTION_RESULT_FOLLOW&&a[0x8EB2]==0{
  follow:=loop_follow_ball(s,table,p,input.target);if !follow.ok||follow.boundary!=0{return follow}
 }
 a[p+0x12]+=1;put_u16(a,p+0x35,read_u16(a,p+0x35)+20)
 busy,known:=r.bounded(&s.model.random,table,2,pc);if !known{return {subject=p}}
 a[p+0x2B]+=u8(busy)+1;put_u16(a,p+0x198,u16(command))
 return {ok=true,subject=p,accepted=true}
}

// 00703A83..00703DCE: AL=1 from the trajectory preserves the deflected ball.
loop_shot_blocked :: proc(s:^Match_State,table:[]i32,p:int,shot:Loop_Shot_Contest)->Loop_Off_Ball {
 a:=s.fixture.arena[:]
 if s.loop_checkpoint==0x00703A83{return {ok=true,subject=p,boundary=0x00703A83}}
 if a[0x8EB2]!=0{
  if read_u32(a,0xFF324)<131||s.loop_checkpoint==0x00704B02{return {ok=true,subject=p,boundary=0x00704B02}}
  //00704B02 is the immediate shot epilogue; resume its dispatcher caller.
  return loop_dispatch_finish(s,p)
 }
 if read_u32(a,0xF582)==FIXTURE_BASE+u32(p){put_u32(a,0xF582,0)}
 action:=s.loop_dispatch_frame[0x88]
 if action==0x33||shot.score<=240&&read_u32(a,0xFF324)<113{return {ok=true,subject=p,boundary=0x00703B25}}
 value,bound,needs_draw:=n.shot_result_choice(shot.score,240,shot.style,0)
 if needs_draw{
  draw,ok:=r.bounded(&s.model.random,table,bound,s.model.precision);if !ok{return {subject=p}}
  value,_,_=n.shot_result_choice(shot.score,240,shot.style,draw)
 }
 // The reached dispatcher caller passes the pending-comment gate result (1).
 blocker,known:=loop_record(a,read_u32(a,0xF5AE),STRIDE);if !known{return {subject=p}}
 on_target:=value==1||value==14||value==15
 if blocker[0x102]==4&&(blocker[0x103]==0||blocker[0x103]==11){
  a[p+0xA]+=1;put_u16(a,p+0x35,read_u16(a,p+0x35)-150)
  if on_target{
   a[p+0xB]+=1
   put_u16(a,p+0x35,read_u16(a,p+0x35)+n.shot_target_bonus(value,action))
  }
 }
 if !on_target{
  // 00703CE6: this penalty is outside the central-blocker statistics gate.
  delta:=i16(read_u16(a,p+0x39))-shot.score
  penalty:=clamp(i32(i16(u16(delta)+240)),0,200)
  put_u16(a,p+0x35,read_u16(a,p+0x35)-u16(penalty))
  staff,staff_ok:=loop_record(a,read_u32(a,p+0x69),0x5B);if !staff_ok{return {subject=p}}
  draw,ok:=r.bounded(&s.model.random,table,i32(i8(staff[0x5A])),s.model.precision);if !ok{return {subject=p}}
  if draw==0{
   if read_u32(a,0xFF324)<117||s.loop_checkpoint!=0{return {ok=true,subject=p,boundary=0x00703D3B}}
   // Signed multiply-high sequence at00703D3B truncates -penalty/50.
   changed,known_change:=loop_attribute17(s,table,p,i8(-penalty/50));if !known_change{return {subject=p}}
   if changed&&!loop_refresh_player(s,table,p,false){return {subject=p}}
  }
 }
 if i8(a[0x8EA7])<0||i8(a[0x8EA7])>=9||i8(a[0x8EA8])<0||i8(a[0x8EA8])>=12{
  follow:=loop_follow_ball(s,table,p,i8(a[p+0x27]==0));if !follow.ok||follow.boundary!=0{return follow}
 }
 a[0x1CD]=1
 return loop_dispatch_finish(s,p)
}
