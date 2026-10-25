package match

import g "../geometry"

// One slice step. The decision/choice chain is real; action execution is the
// explicit boundary, so the caller must not invent rows after it.
Match_Step_Result :: struct {
	advanced: bool,
	decision_called: bool,
	exit_id: u32,
	winner: u32,
	score: i32,
	draws: int,
	boundary: u32,
	reason: string,
	period_called: bool,
	period_kind: Period_Kind,
	period_code: u8,
}

match_step :: proc(s: ^Match_State, table: []i32) -> Match_Step_Result {
	if s.clock >= 495 {
		p := period_from_state(s)
		pr := period_transition(&p)
		switch pr.kind {
		case .HalfTime, .FullTime, .ExtraTime:
			_ = copy_period_scores(s.fixture.arena[:], p.period)
			s.period = pr.period
			s.clock = pr.clock
			s.model.state = pr.state
			return Match_Step_Result{
				period_called = true,
				period_kind = pr.kind,
				period_code = pr.code,
				boundary = 0,
				reason = pr.reason,
			}
		case .Unported:
			return Match_Step_Result{period_called = true, period_kind = .Unported, boundary = pr.address, reason = pr.reason}
		case .None:
		}
	}

	subject := s.model.subject
	if subject >= 40 {return Match_Step_Result{boundary = 0x007109f0, reason = "subject out of roster"}}
	side := s.model.players[subject].data[0x27]
	if side > 1 {return Match_Step_Result{boundary = 0x007109f0, reason = "subject side invalid"}}

	score := g.Score_Context_Input{
		side = side,
		mode = 0,
		home = u8(s.score_home),
		away = u8(s.score_away),
		previous_home = 255,
		previous_away = 255,
		fixture_type = 0,
		flags = 0,
		period = s.period,
	}
	decision := g.Decision_Input{
		score = score,
		match_flag = u8(s.model.state),
		cached = s.fixture.cached,
		frame = s.fixture.frame,
		random = s.model.random,
	}
	input := g.Decision_Choice_Step_Input{
		decision = decision,
		choice = s.model,
		roster_base = FIXTURE_BASE + PLAYERS,
	}
	res, ok := g.decision_choice_step(input, table)
	if !ok {
		return Match_Step_Result{boundary = 0x007109f0, reason = "decision_choice_step rejected the captured domain"}
	}

	s.model.random = res.followup.random
	if res.followup.choice_called {
		s.fixture.frame = res.followup.frame
		best := res.followup.choice.best
		if best.candidate_token != 0 {
			s.possession = FIXTURE_BASE + PLAYERS + (best.candidate_token-1)*STRIDE
		}
	} else {
		s.fixture.frame = res.decision.frame
	}
	s.clock += 1

	draws := int(res.decision.draws.count)
	if res.followup.choice_called {draws += res.followup.choice.draw_count}
	return Match_Step_Result{
		advanced = true,
		decision_called = true,
		exit_id = res.decision.exit_id,
		winner = res.followup.choice.best.candidate_token,
		score = res.followup.choice.best.score,
		draws = draws,
		boundary = 0x006cfe10,
		reason = "action execution and the next scheduler step are not ported",
	}
}
