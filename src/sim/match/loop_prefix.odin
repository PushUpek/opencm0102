package match

import g "../geometry"
import n "../numeric"
import r "../random"

// Execute from 006B98C0, never from a fabricated post-scheduler state.
// The normal route reaches the first link-preparation call at 005B57C0.
// Other paths stop before their first unintegrated instruction/call.
// A boundary is latched: repeated calls cannot consume another tick or RNG.
Match_Loop_Result :: struct {
	ok: bool,
	boundary: u32,
	return_code: u8,
	blocked_before: bool,
	unit_advanced: bool,
	energy_calls, condition_calls: int,
	player_calls: int,
	subject: int,
	clock_before, clock_after: i16,
	reason: string,
}

@(private)
loop_sync :: proc(s: ^Match_State) {
	a := s.fixture.arena[:]
	s.clock = i16(read_u16(a, 0x8ED0))
	s.period = i16(read_u16(a, 0x8ED4))
	s.score_home = i32(i8(a[0xF5BD]))
	s.score_away = i32(i8(a[0xF5F3]))
	s.possession = read_u32(a, 0xF582)
	s.model.state = i8(a[0x8EB2])
	for &p, j in s.model.players {copy(p.data[:], a[PLAYERS+j*STRIDE:PLAYERS+(j+1)*STRIDE])}
}

@(private)
loop_stop :: proc(s: ^Match_State, result: Match_Loop_Result, address: u32, reason: string, ok: bool = true) -> Match_Loop_Result {
	s.loop_boundary = address
	s.loop_failed = !ok
	s.loop_reason = reason
	out := result
	out.ok = ok
	out.boundary = address
	out.reason = reason
	out.clock_after = i16(read_u16(s.fixture.arena[:], 0x8ED0))
	return out
}

match_loop_step :: proc(s: ^Match_State, table: []i32, checkpoint: u32 = 0) -> Match_Loop_Result {
	a := s.fixture.arena[:]
	s.loop_checkpoint=checkpoint
	if s.loop_boundary != 0 {
		return {ok = !s.loop_failed, boundary = s.loop_boundary, blocked_before = true, reason = s.loop_reason, clock_before = s.clock, clock_after = s.clock}
	}
	loop_sync(s)
	defer loop_sync(s)
	out := Match_Loop_Result{clock_before = s.clock}
	if !s.loop_started {
		if a[0] != 0 {return loop_stop(s, out, 0x006BEEB0, "match-end entry is not integrated")}
		for j in 0..<40 {
			at := PLAYERS+j*STRIDE
			if i8(a[at+0x19]) >= 0 && read_u32(a, at+0x19E) == 0 {a[at+0x19] = u8(251)}
		}
		fields := [11]int{0xF576, 0xF57A, 0xF57E, 0xF5AE, 0x91DE, 0xF586, 0xF58A, 0xF5A6, 0xF5AA, 0xF58E, 0xF592}
		for field in fields {
			pointer := read_u32(a, field)
			if pointer == 0 {continue}
			if pointer < FIXTURE_BASE || u64(pointer-FIXTURE_BASE)+0x1A2 > u64(len(a)) {
				return loop_stop(s, out, 0x006B98C0, "unreadable pointer in loop entry cleanup", false)
			}
			if read_u32(a, int(pointer-FIXTURE_BASE)+0x19E) == 0 {put_u32(a, field, 0)}
		}
		s.loop_started = true
	}
	for {
		if a[0x8EB4] == 1 {return loop_stop(s, out, 0x006D1210, "pending loop event is not integrated")}
		if a[0x8EB3] >= 1 && a[0x8EB3] <= 6 {return loop_stop(s, out, 0x006BE710, "period series branch is not integrated")}
		if a[0x1CA] == 0 && a[0x8EB2] == 8 && a[0x1A8] == 0 {
			if read_u32(a,0xFF324)<110 || checkpoint==0x006D6F70 {
				return loop_stop(s, out, 0x006D6F70, "kickoff commentary must execute before the clock")
			}
			code := i16(read_u16(a,0x8ED0))>1 ? u32(0x1F74) : u32(0x212F)
			message := loop_commentary_apply(s,table,0,{code,FIXTURE_BASE,255,u32(a[0x8EAE]),255,255,0,1})
			if !message.ok || message.boundary!=0 {
				boundary := message.boundary!=0 ? message.boundary : u32(0x006D6F70)
				return loop_stop(s,out,boundary,"kickoff commentary is incomplete",message.ok)
			}
			// 006BA743 loops back with the current budget intact.
			a[0x1CA]=1
		}
		if a[0x8EB2] != 0 && a[0x8EB4] == 0 && a[0x1A8] == 0 {
	        if checkpoint==0x006B9BEC{return loop_stop(s,out,checkpoint,"requested diagnostic checkpoint")}
	        event:=loop_pre_event(s,table);if !event.ok||event.boundary!=0{return loop_stop(s,out,event.boundary,"pre-clock event effects are not integrated",event.ok)}
		}
		if a[0x8EB4] == 2 {a[0x8EB4] = 0}
		if pending := read_u32(a, 0x4761); a[0x475A] != 0 && pending != 0 {
			if a[0x8EB2] != 0 || read_u32(a, 0xFF324) < 110 || checkpoint == 0x006B9CCF {
				return loop_stop(s, out, 0x006B9CCF, "active restart phase before the clock is incomplete")
			}
			// 006B9D54: ordinary play processes a pending phase on a zero draw.
			draw, ok := r.bounded(&s.model.random, table, 7, s.model.precision)
			if !ok {return loop_stop(s, out, 0x006B9D56, "invalid pending phase RNG", false)}
			if draw == 0 {
				player, valid := loop_record(a, pending, STRIDE)
				if !valid {return loop_stop(s, out, 0x006B9CCF, "unreadable pending phase player", false)}
				message := loop_commentary_apply(s, table, 0, {0x20EF, FIXTURE_BASE, 255, u32(player[0x27]==0), 255, 255, 0, 1})
				if !message.ok || message.boundary != 0 {
					return loop_stop(s, out, message.boundary, "pending phase commentary is incomplete", message.ok)
				}
				if checkpoint == 0x006BAC40 {
					return loop_stop(s, out, 0x006BAC40, "pending phase application is incomplete")
				}
				if a[0x475A] != 8 {
					if read_u32(a,0xFF324)<113{return loop_stop(s,out,0x006BAC40,"pending phase application is incomplete")}
					applied:=loop_pending_single(s,table,int(pending-FIXTURE_BASE))
					if !applied.ok||applied.boundary!=0{return loop_stop(s,out,applied.boundary,"pending single-player phase is incomplete",applied.ok)}
					continue
				}
				side := player[0x27]
				if side > 1 {return loop_stop(s, out, 0x006BAD36, "invalid pending phase side", false)}
				message = loop_commentary_apply(s, table, 0, {0x20EE, FIXTURE_BASE, u32(player[0x2E]), u32(side), 255, 255, 0, 1})
				if !message.ok || message.boundary != 0 {
					return loop_stop(s, out, message.boundary, "free-kick phase commentary is incomplete", message.ok)
				}
				a[0xF5CA+int(side)*0x36] += 1
				player[0x13] += 1
				a[0x8EA7], a[0x8EA8] = a[0x475B], a[0x475C]
				a[0x8EB2], a[0x8EAE] = 7, u8(side == 0)
				put_u32(a, 0xF582, 0)
				clear_commentary_slot(a)
				// 006BA743 reenters before the clock while this root has budget left.
				continue
			}
		}
		if a[0x1A8] == 0 && a[0x8EB2] != 0 {
	        if checkpoint==0x006C54A0{return loop_stop(s,out,checkpoint,"requested diagnostic checkpoint")}
	        restart:=loop_restart_prefix(s,table)
	        if !restart.ok||restart.boundary!=0{return loop_stop(s,out,restart.boundary,"restart tactical preparation is not integrated",restart.ok)}
	    }
		// Pre-clock event and restart helpers can advance the arena clock.
		s.clock = i16(read_u16(a, 0x8ED0))
		c := clock_from_state(s)
		cr := clock_tick(&c)
		put_u16(a, 0x8ED2, u16(c.sub))
		if cr.kind == .ScheduledEnd {return loop_stop(s, out, 0x006B9E91, "scheduled-end effects are not integrated")}
		if cr.kind == .Flagged {
			// Literal 990 path draws no RNG; it aggregates and computes percentages.
			if !period_reset(a, 990, nil) {return loop_stop(s, out, 0x006CE460, "invalid clock-triggered period reset", false)}
			c.unit += 1;c.sub = 0
			put_u16(a, 0x8ED2, 0)
			cr.kind = .Period
		}
		if cr.kind == .Period {
			put_u16(a, 0x8ED0, u16(c.unit))
			s.clock = c.unit
			out.unit_advanced = true
			if period_meta_ptr(a) < 0 {return loop_stop(s, out, 0x006BD930, "unreadable period metadata", false)}
			p := period_from_state(s)
			pr := period_transition(&p)
			if pr.kind == .HalfTime && read_u32(a,0xFF324)>=110 && checkpoint!=0x006BD930 {
				half := loop_half_time(s,table,pr)
				if !half.ok || half.boundary!=0 {
					boundary := half.boundary!=0 ? half.boundary : u32(0x006BD930)
					return loop_stop(s,out,boundary,"half-time effects are incomplete",half.ok)
				}
				out.ok = true
				out.return_code = 4
				s.clock = pr.clock
				out.clock_after = s.clock
				return out
			}
			if pr.kind == .FullTime && p.period == 990 && pr.effects.marker == 0 &&
				(read_u32(a, 0xFF350) == 0x31524550 || read_u32(a,0xFF324)>=138&&loop_full_time_route_supported(s,period_meta_ptr(a))) && checkpoint != 0x006BD930 {
				out.return_code = 2
				full := loop_full_time(s, table, pr)
				return loop_stop(s, out, full.boundary, "full-time continuation", full.ok)
			}
			if pr.kind != .None || pr.code != 0 {
				return loop_stop(s, out, 0x006BD930, "period helper has effects or exits requiring loop integration")
			}
			for j in 0..<40 {
				at := PLAYERS+j*STRIDE
				if i8(a[at+0x19]) < 0 {continue}
				_, valid := energy_update(a, at, &s.model.random, table, s.model.precision)
				if !valid {return loop_stop(s, out, 0x006F55C0, "energy input outside the represented domain", false)}
				out.energy_calls += 1
			}
		}
		if a[0x8EB2] == 0 {
			adjust := ball_adjust(a, nil, &s.model.random, table, s.model.precision, false)
			if !adjust.ok {return loop_stop(s, out, 0x006BBE40, "invalid ball-adjust input", false)}
			if adjust.boundary != 0 {
				if read_u32(a, 0xFF324) < 110 || checkpoint == adjust.boundary || (read_u32(a,0xFF324)<111 && adjust.x >= 0 && adjust.x < 9) {
					return loop_stop(s, out, adjust.boundary, "out-of-pitch follow effects are not integrated")
				}
				follow := loop_follow_ball(s, table, 0, i8(a[0x8EAB]))
				if !follow.ok || follow.boundary != 0 {
					return loop_stop(s, out, follow.boundary, "ball-adjust follow effects are incomplete", follow.ok)
				}
			// 006B9F5F adds time. 006BA743 reenters only while the root has budget left.
				timing := loop_post_time(s, table, 0, false)
				if !timing.ok || timing.boundary != 0 {
					return loop_stop(s, out, timing.boundary, "ball-adjust time effects are incomplete", timing.ok)
				}
			if out.unit_advanced {
				out.ok = true
				out.clock_after = i16(read_u16(a, 0x8ED0))
				return out
			}
				continue
			}
		}
		break
	}
	if read_u32(a, 0xF5AA) != read_u32(a, 0xF582) && read_u32(a, 0xF582) != 0 {
		put_u32(a, 0xF5AA, 0)
		put_u32(a, 0xF5A6, 0)
	}
	if !accumulate(a, i8(a[0x8EAE]), i8(a[0x8EBB])) {return loop_stop(s, out, 0x006CF750, "invalid accumulation input", false)}
	for j in 0..<40 {
		at := PLAYERS+j*STRIDE
		if i8(a[at+0x19]) < 0 {continue}
		if checkpoint == CONDITION_BOUNDARY {
			valid, boundary := condition_prefix(a, at, nil, &s.model.random, table, s.model.precision)
			if !valid {return loop_stop(s, out, 0x006F4AA0, "condition input outside the represented domain", false)}
			out.condition_calls += 1
			return loop_stop(s, out, boundary, "requested diagnostic checkpoint")
		}
		if !condition_update(a, at, &s.model.random, table, s.model.precision) {return loop_stop(s, out, 0x006F4AA0, "condition input outside the represented domain", false)}
		out.condition_calls += 1
	}
	if checkpoint == 0x006C3AA0 {return loop_stop(s, out, checkpoint, "requested diagnostic checkpoint")}
	if !update_y_max(a, 0) {return loop_stop(s, out, 0x006C3AA0, "invalid y-bound input", false)}
	if !extreme_players(a).ok {return loop_stop(s, out, 0x006CD660, "invalid extreme-player input", false)}
	list := build_player_list(a, nil, &s.model.random, table, s.model.precision)
	if !sort_player_list(a, &list, s.model.precision) {return loop_stop(s, out, 0x006BD760, "invalid player-list input", false)}
	put_u32(a, 0x91DE, 0)
	if checkpoint == 0x006C30E0 {return loop_stop(s, out, checkpoint, "requested diagnostic checkpoint")}
	if !loop_nearest_setup(a) {return loop_stop(s, out, 0x006C30E0, "invalid nearest-player or keeper input", false)}
	pressure_rng := Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision}
	for side in 0..<2 {
		if read_u32(a, 0x9766+side*0x18E3)&0x1000 == 0 {continue}
		_, _, pressure_ok := grid_pressure(a, i8(side), nil, &pressure_rng)
		if !pressure_ok {return loop_stop(s, out, 0x006BD6B0, "invalid team pressure input", false)}
	}
	for p, j in list.list[:list.count] {
		a[p+0x18] = u8(j)
		a[p+0x101] = 0
		put_u32(a, p+0x1AA, 0)
	}
	if checkpoint == 0x005B57C0 {return loop_stop(s, out, checkpoint, "requested diagnostic checkpoint")}
	boundary, valid := loop_prepare_links(s, &list, table, checkpoint)
	if boundary != 0 {return loop_stop(s, out, boundary, "first unavailable player-link dependency", valid)}
	if checkpoint == 0x007103E0 {return loop_stop(s, out, checkpoint, "requested diagnostic checkpoint")}
	queue: [64]int
	copy(queue[:],list.list[:list.count])
	ball_x, ball_y := a[0x8EA7],a[0x8EA8]
	suppressed:=false
	for cursor := 0;cursor < int(i8(a[0x8EB8]));cursor += 1 {
		if cursor >= len(queue) {return loop_stop(s,out,0x006BA364,"queue capacity exceeded",false)}
		p := queue[cursor]
		if read_u32(a,p+0x1AA) != 0 && a[0x8EAE] != a[p+0x27] {continue}
        run_player:=true
        if suppressed {
            draw,ok:=r.bounded(&s.model.random,table,10,s.model.precision);if !ok{return loop_stop(s,out,0x006BA392,"invalid suppression draw",false)}
            run_player=i32(i8(a[p+0x104]))>draw
        }
        if run_player {
		reaction := loop_off_ball(s,table,p)
		out.player_calls += 1
		out.subject = reaction.subject
		if !reaction.ok {return loop_stop(s,out,0x007103E0,"invalid off-ball input",false)}
		if reaction.boundary == OFF_BALL_POSITION && checkpoint != OFF_BALL_POSITION {
			distance: [108]f32
			for bits, j in g.DISTANCE_BITS {distance[j] = transmute(f32)bits}
			source := Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision,stop_before=checkpoint}
			position := position_chain(a,reaction.subject,distance[:],nil,&source)
			if !position.ok || position.fatal {return loop_stop(s,out,0x00713FC0,"invalid position-chain input",false)}
			if position.state != 0 {put_u16(a,reaction.subject+0x198,position.state)}
			reaction.boundary = position.boundary
            if reaction.boundary==0x006F09F0 && checkpoint!=0x006F09F0 {
                reaction=loop_run_direction(s,table,reaction.subject,position.x,position.y,position.direction_action)
                if !reaction.ok {return loop_stop(s,out,reaction.boundary,"invalid connected direction",false)}
            }

            if reaction.boundary==0 && position.direction_action==0x100 {put_u16(a,p+0x198,0x100)}

		}
		if reaction.boundary != 0 {return loop_stop(s,out,reaction.boundary,"nested player-selection continuation is not integrated")}
        }
		if checkpoint == 0x006BA3A9 {return loop_stop(s,out,checkpoint,"requested diagnostic checkpoint")}
		action := read_u16(a,p+0x198)
        if action==17||action==18 {
            boundary:=action==17?u32(0x006BA3B9):u32(0x006BA3E2)
            if read_u32(a,0xFF324)<13||checkpoint==boundary{return loop_stop(s,out,boundary,"action-dependent suppression is not integrated")}
            field,field_ok:=n.sb_f32(read_u32(a,p+(action==17?0x71:0xC1)));if !field_ok{return loop_stop(s,out,boundary,"invalid suppression attribute",false)}
            limit,limit_ok:=n.sb_f32(0x44FB4000);if !limit_ok{return loop_stop(s,out,boundary,"invalid suppression constant",false)}
            bound:=n.sb_ftol(n.sb_sub(limit,n.sb_mul(field,n.sb_int(100),s.model.precision),s.model.precision))
            draw,draw_ok:=r.bounded(&s.model.random,table,bound,s.model.precision);if !draw_ok{return loop_stop(s,out,boundary,"invalid action suppression draw",false)}
            if draw==0{suppressed=true}
        }
		if a[0x8EB2] != 0 || a[0x1A8] != 0 {
            if checkpoint==0x006BA6F3{return loop_stop(s,out,checkpoint,"requested diagnostic checkpoint")}
            timing:=loop_post_time(s,table,p,true);if !timing.ok||timing.boundary!=0{return loop_stop(s,out,timing.boundary,"post-action event is not integrated",timing.ok)}
            out.ok=true;out.clock_after=i16(read_u16(a,0x8ED0));return out
        }
		if a[0x1C5] != 0 {
            s.loop_return_source=FIXTURE_BASE+u32(p)
            if checkpoint==0x006BA431{return loop_stop(s,out,checkpoint,"requested diagnostic checkpoint")}
            a[0x1C5]-=1
            if a[0x1C5]==0&&a[0x8EA9]==4&&read_u32(a,0x477E)==0{
                arrival:=loop_unclaimed(s,table,p)
                if !arrival.ok||arrival.boundary!=0{return loop_stop(s,out,arrival.boundary,"unclaimed ball arrival continuation is not integrated",arrival.ok)}
            }
        }
        if a[0x1C5]==0 && read_u32(a,0x477E)!=0 {
            actor,actor_ok:=link_pointer(a,0x477E,STRIDE);if !actor_ok{return loop_stop(s,out,0x006BA468,"unreadable pending ball actor",false)}
            if a[actor+0x102]==a[0x8EA7]&&a[actor+0x103]==a[0x8EA8] {
                s.loop_return_source=FIXTURE_BASE+u32(actor)
                s.loop_arrival_args={u32(read_u16(a,0x8ED6)),u32(a[0x1C8]),u32(a[0x1C9])}
                if checkpoint==0x006F6C00{return loop_stop(s,out,checkpoint,"requested diagnostic checkpoint")}
                reception:=loop_receive(s,table,actor)
                if !reception.ok||reception.boundary!=0{return loop_stop(s,out,reception.boundary,"ball reception continuation is not integrated",reception.ok)}
            }else if read_u32(a,0x477E)==read_u32(a,0xF57A)&&a[actor+0x2B]==0&&a[actor+0x105]!=0&&a[actor+0x107]!=0{
                if checkpoint==0x006BA4DF{return loop_stop(s,out,checkpoint,"requested diagnostic checkpoint")}
                a[0x1C5]=1
                distance: [108]f32
                for bits,j in g.DISTANCE_BITS{distance[j]=transmute(f32)bits}
                source:=Match_Random_Source{state=&s.model.random,table=table,precision=s.model.precision,stop_before=checkpoint}
                position:=position_chain(a,actor,distance[:],nil,&source)
                if !position.ok||position.fatal{return loop_stop(s,out,0x00713FC0,"invalid pending actor positioning",false)}
                if position.state!=0{put_u16(a,actor+0x198,position.state)}
                moved:=Loop_Off_Ball{ok=true,subject=actor,boundary=position.boundary}
                if moved.boundary==0x006F09F0 && checkpoint!=0x006F09F0{moved=loop_run_direction(s,table,actor,position.x,position.y,position.direction_action)}
                if !moved.ok||moved.boundary!=0{return loop_stop(s,out,moved.boundary,"pending actor positioning continuation is not integrated",moved.ok)}
                //007140EB writes state100 after the pending actor direction call.
                if read_u32(a,0xFF324)>=137&&position.direction_action==0x100{put_u16(a,actor+0x198,0x100)}
                a[0x1C5]=0
                if read_u32(a,0x477E)==FIXTURE_BASE+u32(actor)&&a[actor+0x102]==a[0x8EA7]&&a[actor+0x103]==a[0x8EA8]{
                    s.loop_return_source=FIXTURE_BASE+u32(actor)
                    s.loop_arrival_args={u32(read_u16(a,0x8ED6)),u32(a[0x1C8]),u32(a[0x1C9])}
                    reception:=loop_receive(s,table,actor)
                    if !reception.ok||reception.boundary!=0{return loop_stop(s,out,reception.boundary,"positioned actor reception is not integrated",reception.ok)}
                }
            }
        }
        action=read_u16(a,p+0x198)
        if a[0x8EB2]!=0||a[0x1A8]!=0{
            if checkpoint==0x006BA6B2{return loop_stop(s,out,checkpoint,"requested diagnostic checkpoint")}
            timing:=loop_post_time(s,table,p,false);if !timing.ok||timing.boundary!=0{return loop_stop(s,out,timing.boundary,"post-reception time effects failed",timing.ok)}
            out.ok=true;out.clock_after=i16(read_u16(a,0x8ED0));return out
        }
		if read_u32(a,0x91DE) != 0 {return loop_stop(s,out,0x006BA743,"queue interruption is not integrated")}
		if (action == 0x104 || action == 0x76) && cursor < 22 {
			count := int(i8(a[0x8EB8]));if count < 0 || count >= len(queue) {return loop_stop(s,out,0x006BA642,"invalid repeated-player queue",false)}
			queue[count] = p
			put_u32(a,PLAYER_LIST_BASE+count*4,FIXTURE_BASE+u32(p))
			a[0x8EB8] = u8(count+1)
		}
		if !update_y_max(a,0) {return loop_stop(s,out,0x006C3AA0,"invalid post-player bounds",false)}
		if a[0x8EA7] != ball_x || a[0x8EA8] != ball_y {
			if !loop_nearest_setup(a,false) {return loop_stop(s,out,0x006C30E0,"invalid post-player nearest input",false)}
			ball_x,ball_y = a[0x8EA7],a[0x8EA8]
		}
	}
	out.ok = true
	out.clock_after = i16(read_u16(a,0x8ED0))
	return out
}
