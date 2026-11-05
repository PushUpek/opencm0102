#!/usr/bin/env python3
"""Continue the SAME frozen live entry in a private original-code process."""
import argparse
import importlib.util
import json
import re
import os
import shutil
import struct
import subprocess
import sys
from run import ROOT, WINE, CC, TARGET, digest


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--position-entry',action='store_true')
    parser.add_argument('--direction-entry',action='store_true')
    parser.add_argument('--action-severity',action='store_true')
    parser.add_argument('--queue-run',action='store_true')
    parser.add_argument('--first-risk',action='store_true')
    parser.add_argument('--action-selection',action='store_true')
    parser.add_argument('--movement-prefix',action='store_true')
    parser.add_argument('--movement-complete',action='store_true')
    parser.add_argument('--selected-prefix',action='store_true')
    parser.add_argument('--selected-complete',action='store_true')
    parser.add_argument('--dispatch-prefix',action='store_true')
    parser.add_argument('--pressure-step',action='store_true')
    parser.add_argument('--choice-step',action='store_true')
    parser.add_argument('--tactic-step',action='store_true')
    parser.add_argument('--action-score',action='store_true')
    parser.add_argument('--score-margin',action='store_true')
    parser.add_argument('--distance-step',action='store_true')
    parser.add_argument('--late-step',action='store_true')
    parser.add_argument('--normal-step',action='store_true')
    parser.add_argument('--keeper-step',action='store_true')
    parser.add_argument('--post-keeper',action='store_true')
    parser.add_argument('--lane-step',action='store_true')
    parser.add_argument('--neighbor-entry',action='store_true')
    parser.add_argument('--neighbor-step',action='store_true')
    parser.add_argument('--neighbor-resolve',action='store_true')
    parser.add_argument('--random-score',action='store_true')
    parser.add_argument('--score-gate',action='store_true')
    parser.add_argument('--score-flags',action='store_true')
    parser.add_argument('--direction-score',action='store_true')
    parser.add_argument('--final-margin',action='store_true')
    parser.add_argument('--late-random',action='store_true')
    parser.add_argument('--rank-step',action='store_true')
    parser.add_argument('--pick-step',action='store_true')
    parser.add_argument('--action-route',action='store_true')
    parser.add_argument('--action-call',action='store_true')
    parser.add_argument('--action-busy',action='store_true')
    parser.add_argument('--accept-prefix',action='store_true')
    parser.add_argument('--accept-score',action='store_true')
    parser.add_argument('--accept-rank',action='store_true')
    parser.add_argument('--selector-init',action='store_true')
    parser.add_argument('--selector-factor',action='store_true')
    parser.add_argument('--selector-gate',action='store_true')
    parser.add_argument('--selector-return',action='store_true')
    parser.add_argument('--action-risk',action='store_true')
    parser.add_argument('--risk-return',action='store_true')
    parser.add_argument('--action-effects',action='store_true')
    parser.add_argument('--action-correction',action='store_true')
    parser.add_argument('--action-cost',action='store_true')
    parser.add_argument('--special-gate',action='store_true')
    parser.add_argument('--action-classify',action='store_true')
    parser.add_argument('--action-message',action='store_true')
    parser.add_argument('--action-queue',action='store_true')
    parser.add_argument('--action-ball',action='store_true')
    parser.add_argument('--action-scan',action='store_true')
    parser.add_argument('--action-scan-return',action='store_true')
    parser.add_argument('--action-pending',action='store_true')
    parser.add_argument('--action-return',action='store_true')
    parser.add_argument('--action-parent',action='store_true')
    parser.add_argument('--dispatch-return',action='store_true')
    parser.add_argument('--root-post',action='store_true')
    parser.add_argument('--root-arrival',action='store_true')
    parser.add_argument('--calls',type=int,default=1,choices=range(1,56))
    parser.add_argument('--receive-prefix',action='store_true')
    parser.add_argument('--receive-choice',action='store_true')
    parser.add_argument('--receive-score',action='store_true')
    parser.add_argument('--receive-event',action='store_true')
    parser.add_argument('--receive-admission',action='store_true')
    parser.add_argument('--receive-selected',action='store_true')
    parser.add_argument('--receive-risk',action='store_true')
    parser.add_argument('--receive-direction',action='store_true')
    parser.add_argument('--receive-owner',action='store_true')
    parser.add_argument('--receive-message',action='store_true')
    parser.add_argument('--receive-return',action='store_true')
    parser.add_argument('--receive-complete',action='store_true')
    parser.add_argument('--strong-skill',action='store_true')
    parser.add_argument('--strong-complete',action='store_true')
    parser.add_argument('--intercept-prefix',action='store_true')
    parser.add_argument('--intercept-reject',action='store_true')
    parser.add_argument('--intercept-complete',action='store_true')
    parser.add_argument('--uncontested-complete',action='store_true')
    parser.add_argument('--carrier-route',action='store_true')
    parser.add_argument('--carrier-score',action='store_true')
    parser.add_argument('--carrier-selected',action='store_true')
    parser.add_argument('--carrier-message',action='store_true')
    parser.add_argument('--carrier-complete',action='store_true')
    parser.add_argument('--action7-complete',action='store_true')
    parser.add_argument('--rare-complete',action='store_true')
    parser.add_argument('--intercept-event',action='store_true')
    parser.add_argument('--intercept-message',action='store_true')
    parser.add_argument('--intercept-placement',action='store_true')
    parser.add_argument('--deflection-complete',action='store_true')
    parser.add_argument('--loose-recovery',action='store_true')
    parser.add_argument('--selection-target',action='store_true')
    parser.add_argument('--selection-score',action='store_true')
    parser.add_argument('--selection-rank',action='store_true')
    parser.add_argument('--selection-classify',action='store_true')
    parser.add_argument('--selection-message',action='store_true')
    parser.add_argument('--selection-ball',action='store_true')
    parser.add_argument('--selection-complete',action='store_true')
    parser.add_argument('--selection-lookup',action='store_true')
    parser.add_argument('--selection-return',action='store_true')
    parser.add_argument('--receive-low',action='store_true')
    parser.add_argument('--receive-low-complete',action='store_true')
    parser.add_argument('--receive-direction-power',action='store_true')
    parser.add_argument('--receive-direction-complete',action='store_true')
    parser.add_argument('--receive-direction-return',action='store_true')
    parser.add_argument('--selection-phase4',action='store_true')
    parser.add_argument('--selection-phase4-score',action='store_true')
    parser.add_argument('--selection-phase4-rank',action='store_true')
    parser.add_argument('--selection-phase4-effects',action='store_true')
    parser.add_argument('--selection-phase4-ball',action='store_true')
    parser.add_argument('--selection-phase4-complete',action='store_true')
    parser.add_argument('--receive-mid-entry',action='store_true')
    parser.add_argument('--receive-mid-choice',action='store_true')
    parser.add_argument('--receive-mid-selected',action='store_true')
    parser.add_argument('--receive-mid-complete',action='store_true')
    parser.add_argument('--sideline-return',action='store_true')
    parser.add_argument('--restart-entry',action='store_true')
    parser.add_argument('--restart-rating-entry',action='store_true')
    parser.add_argument('--restart-rating-aggregate',action='store_true')
    parser.add_argument('--restart-score-context',action='store_true')
    parser.add_argument('--restart-factor',action='store_true')
    parser.add_argument('--restart-tactical-value',action='store_true')
    parser.add_argument('--restart-tactical-return',action='store_true')
    parser.add_argument('--restart-second-team',action='store_true')
    parser.add_argument('--restart-second-rating-entry',action='store_true')
    parser.add_argument('--restart-second-rating-aggregate',action='store_true')
    parser.add_argument('--restart-second-factor',action='store_true')
    parser.add_argument('--restart-second-manager-entry',action='store_true')
    parser.add_argument('--restart-second-manager-value',action='store_true')
    parser.add_argument('--restart-second-tactical-return',action='store_true')
    parser.add_argument('--restart-teams-return',action='store_true')
    parser.add_argument('--restart-coach-gate',action='store_true')
    parser.add_argument('--restart-coach-return',action='store_true')
    parser.add_argument('--restart-coach-gates',action='store_true')
    parser.add_argument('--restart7-taker',action='store_true')
    parser.add_argument('--restart7-complete',action='store_true')
    parser.add_argument('--state7-choice',action='store_true')
    parser.add_argument('--state7-action',action='store_true')
    parser.add_argument('--state7-execute',action='store_true')
    parser.add_argument('--state7-rank',action='store_true')
    parser.add_argument('--state7-complete',action='store_true')
    parser.add_argument('--rare-mid-complete',action='store_true')
    parser.add_argument('--rare-direction-return',action='store_true')
    parser.add_argument('--rare-contest-message',action='store_true')
    parser.add_argument('--rare-contest-carrier',action='store_true')
    parser.add_argument('--contest-ball-entry',action='store_true')
    parser.add_argument('--contest-ball-return',action='store_true')
    parser.add_argument('--contest-busy',action='store_true')
    parser.add_argument('--contest-complete',action='store_true')
    parser.add_argument('--restart7-mid-layout',action='store_true')
    parser.add_argument('--restart7-mid-complete',action='store_true')
    parser.add_argument('--restart7-nested-complete',action='store_true')
    parser.add_argument('--receive-skip-entry',action='store_true')
    parser.add_argument('--receive-skip-return',action='store_true')
    parser.add_argument('--receive-skip-complete',action='store_true')
    parser.add_argument('--receiver-notice-complete',action='store_true')
    parser.add_argument('--notice-carrier-entry',action='store_true')
    parser.add_argument('--notice-carrier-score',action='store_true')
    parser.add_argument('--phase4-left-complete',action='store_true')
    parser.add_argument('--phase4-left-target',action='store_true')
    parser.add_argument('--recovery-commentary-complete',action='store_true')
    parser.add_argument('--same-cell-scan',action='store_true')
    parser.add_argument('--rare-wide-complete',action='store_true')
    parser.add_argument('--opponent-end-complete',action='store_true')
    parser.add_argument('--opponent-end-target',action='store_true')
    parser.add_argument('--loose-opponent-complete',action='store_true')
    parser.add_argument('--loose-opponent-message',action='store_true')
    parser.add_argument('--receive-recovery-draw',action='store_true')
    parser.add_argument('--late-strong-cube',action='store_true')
    parser.add_argument('--late-strong-entry',action='store_true')
    parser.add_argument('--own-end-complete',action='store_true')
    parser.add_argument('--own-end-target',action='store_true')
    parser.add_argument('--state6-complete',action='store_true')
    parser.add_argument('--state6-action',action='store_true')
    parser.add_argument('--state6-choice',action='store_true')
    parser.add_argument('--restart6-resume',action='store_true')
    parser.add_argument('--restart6-taker',action='store_true')
    parser.add_argument('--restart6-layout',action='store_true')
    parser.add_argument('--restart6-dispatch',action='store_true')
    parser.add_argument('--carrier-event-resume',action='store_true')
    parser.add_argument('--carrier-event-return',action='store_true')
    parser.add_argument('--carrier-event-message',action='store_true')
    parser.add_argument('--carrier-event-taker',action='store_true')
    parser.add_argument('--carrier-prior-event',action='store_true')
    parser.add_argument('--carrier-prior-message',action='store_true')
    parser.add_argument('--carrier-prior-apply',action='store_true')
    parser.add_argument('--carrier-prior-direction',action='store_true')
    parser.add_argument('--carrier-prior-gate',action='store_true')
    parser.add_argument('--carrier-pair-resume',action='store_true')
    parser.add_argument('--carrier-pair-complete',action='store_true')
    parser.add_argument('--carrier-pair-busy',action='store_true')
    parser.add_argument('--carrier-pair-ball',action='store_true')
    parser.add_argument('--carrier-pair-turnover',action='store_true')
    parser.add_argument('--carrier-pair-effects',action='store_true')
    parser.add_argument('--carrier-pair-direction',action='store_true')
    parser.add_argument('--carrier-pair-message',action='store_true')
    parser.add_argument('--carrier-pair-risk',action='store_true')
    parser.add_argument('--notice-carrier-full',action='store_true')
    parser.add_argument('--restart7-prepare',action='store_true')
    parser.add_argument('--restart7-select',action='store_true')
    parser.add_argument('--parent-return',action='store_true')
    parser.add_argument('--parent-state7',action='store_true')
    parser.add_argument('--parent-lookup',action='store_true')
    parser.add_argument('--phase255-target',action='store_true')
    parser.add_argument('--phase255-complete',action='store_true')
    parser.add_argument('--phase255-route',action='store_true')
    parser.add_argument('--free-phase4-prefix',action='store_true')
    parser.add_argument('--free-phase4-complete',action='store_true')
    parser.add_argument('--dribble-strong-complete',action='store_true')
    parser.add_argument('--dribble-strong',action='store_true')
    parser.add_argument('--dribble-resume',action='store_true')
    parser.add_argument('--dribble-risk',action='store_true')
    parser.add_argument('--dribble-complete',action='store_true')
    parser.add_argument('--dribble-post',action='store_true')
    parser.add_argument('--dribble-target',action='store_true')
    parser.add_argument('--dribble-entry',action='store_true')
    parser.add_argument('--dribble-random',action='store_true')
    parser.add_argument('--later-backward-target',action='store_true')
    parser.add_argument('--later-backward-complete',action='store_true')
    parser.add_argument('--later-clear-complete',action='store_true')
    parser.add_argument('--later-clear-recovery',action='store_true')
    parser.add_argument('--later-selection-phase4-complete',action='store_true')
    parser.add_argument('--later-selection-phase4-target',action='store_true')
    parser.add_argument('--later-receive-source-complete',action='store_true')
    parser.add_argument('--later-receive-source-win',action='store_true')
    parser.add_argument('--later-receive-second-return',action='store_true')
    parser.add_argument('--later-receive-second-entry',action='store_true')
    parser.add_argument('--later-receive-box',action='store_true')
    parser.add_argument('--later-carrier-complete',action='store_true')
    parser.add_argument('--later-carrier-return',action='store_true')
    parser.add_argument('--later-carrier-gate',action='store_true')
    parser.add_argument('--later-carrier-factor',action='store_true')
    parser.add_argument('--direct-carrier-suppress',action='store_true')
    parser.add_argument('--direct-carrier-complete',action='store_true')
    parser.add_argument('--direct-carrier-outcome',action='store_true')
    parser.add_argument('--direct-carrier-return',action='store_true')
    parser.add_argument('--direct-carrier-gate',action='store_true')
    parser.add_argument('--direct-carrier-factor',action='store_true')
    parser.add_argument('--direct-carrier-select',action='store_true')
    parser.add_argument('--direct-carrier-prefix',action='store_true')
    parser.add_argument('--direct-carrier-score',action='store_true')
    parser.add_argument('--direct-target',action='store_true')
    parser.add_argument('--score-zero-prefix',action='store_true')
    parser.add_argument('--score-zero-return',action='store_true')
    parser.add_argument('--score-zero-complete',action='store_true')
    parser.add_argument('--restart-case2-return',action='store_true')
    parser.add_argument('--restart-case2-complete',action='store_true')
    parser.add_argument('--restart-case2-effects',action='store_true')
    parser.add_argument('--restart-case2-rank',action='store_true')
    parser.add_argument('--restart-case2-accept',action='store_true')
    parser.add_argument('--restart-case2-choice',action='store_true')
    parser.add_argument('--restart-resume',action='store_true')
    parser.add_argument('--restart-throwin-select',action='store_true')
    parser.add_argument('--restart-throwin-return',action='store_true')
    parser.add_argument('--restart-story-return',action='store_true')
    parser.add_argument('--restart-club-return',action='store_true')
    parser.add_argument('--restart-commentary-gate',action='store_true')
    parser.add_argument('--restart-prefix',action='store_true')
    parser.add_argument('--event-trials',action='store_true')
    args=parser.parse_args()
    if args.phase4_left_complete:args.phase4_left_target=True
    if args.phase4_left_target:args.recovery_commentary_complete=True
    if args.recovery_commentary_complete:args.same_cell_scan=True
    if args.same_cell_scan:args.rare_wide_complete=True
    if args.rare_wide_complete:args.opponent_end_complete=True
    if args.opponent_end_complete:args.opponent_end_target=True
    if args.opponent_end_target:args.loose_opponent_complete=True
    if args.loose_opponent_complete:args.loose_opponent_message=True
    if args.loose_opponent_message:args.receive_recovery_draw=True
    if args.receive_recovery_draw:args.late_strong_cube=True
    if args.late_strong_cube:args.late_strong_entry=True
    if args.late_strong_entry:args.own_end_complete=True
    if args.own_end_complete:args.own_end_target=True
    if args.own_end_target:args.state6_complete=True
    if args.state6_complete:args.state6_action=True
    if args.state6_action:args.state6_choice=True
    if args.state6_choice:args.restart6_resume=True
    if args.restart6_resume:args.restart6_taker=True
    if args.restart6_taker:args.restart6_layout=True
    if args.restart6_layout:args.restart6_dispatch=True
    if args.restart6_dispatch:args.carrier_event_resume=True
    if args.carrier_event_resume:args.carrier_event_return=True
    if args.carrier_event_return:args.carrier_event_message=True
    if args.carrier_event_message:args.carrier_event_taker=True
    if args.carrier_event_taker:args.carrier_prior_event=True
    if args.carrier_prior_event:args.carrier_prior_message=True
    if args.carrier_prior_message:args.carrier_prior_apply=True
    if args.carrier_prior_apply:args.carrier_prior_direction=True
    if args.carrier_prior_direction:args.carrier_prior_gate=True
    if args.carrier_prior_gate:args.carrier_pair_resume=True
    if args.carrier_pair_resume:args.carrier_pair_complete=True
    if args.carrier_pair_complete:args.carrier_pair_busy=True
    if args.carrier_pair_busy:args.carrier_pair_ball=True
    if args.carrier_pair_ball:args.carrier_pair_turnover=True
    if args.carrier_pair_turnover:args.carrier_pair_effects=True
    if args.carrier_pair_effects:args.carrier_pair_direction=True
    if args.carrier_pair_direction:args.carrier_pair_message=True
    if args.carrier_pair_message:args.carrier_pair_risk=True
    if args.carrier_pair_risk:args.notice_carrier_full=True
    if args.notice_carrier_full:args.notice_carrier_score=True
    if args.notice_carrier_score:args.notice_carrier_entry=True
    if args.notice_carrier_entry:args.receiver_notice_complete=True
    if args.receiver_notice_complete:args.receive_skip_complete=True
    if args.receive_skip_complete:args.receive_skip_return=True
    if args.receive_skip_return:args.receive_skip_entry=True
    if args.receive_skip_entry:args.restart7_nested_complete=True
    if args.restart7_nested_complete:args.restart7_mid_complete=True
    if args.restart7_mid_complete:args.restart7_mid_layout=True
    if args.restart7_mid_layout:args.contest_complete=True
    if args.contest_complete:args.contest_busy=True
    if args.contest_busy:args.contest_ball_return=True
    if args.contest_ball_return:args.contest_ball_entry=True
    if args.contest_ball_entry:args.rare_contest_carrier=True
    if args.rare_contest_carrier:args.rare_contest_message=True
    if args.rare_contest_message:args.rare_direction_return=True
    if args.rare_direction_return:args.rare_mid_complete=True
    if args.rare_mid_complete:args.state7_complete=True
    if args.state7_complete:args.state7_rank=True
    if args.state7_rank:args.state7_execute=True
    if args.state7_execute:args.state7_action=True
    if args.state7_action:args.state7_choice=True
    if args.state7_choice:args.restart7_complete=True
    if args.restart7_complete:args.restart7_taker=True
    if args.restart7_taker:args.restart7_prepare=True
    if args.restart7_prepare:args.restart7_select=True
    if args.restart7_select:args.parent_return=True
    if args.parent_return:args.parent_state7=True
    if args.parent_state7:args.parent_lookup=True
    if args.parent_lookup:args.phase255_complete=True
    if args.phase255_complete:args.phase255_target=True
    if args.phase255_target:args.phase255_route=True
    if args.phase255_route:args.free_phase4_complete=True
    if args.free_phase4_complete:args.free_phase4_prefix=True
    if args.free_phase4_prefix:args.dribble_strong_complete=True
    if args.dribble_strong_complete:args.dribble_strong=True
    if args.dribble_strong:args.dribble_resume=True
    if args.dribble_resume:args.dribble_risk=True
    if args.dribble_risk:args.dribble_complete=True
    if args.dribble_complete:args.dribble_post=True
    if args.dribble_post:args.dribble_target=True
    if args.dribble_target:args.dribble_random=True
    if args.dribble_random:args.dribble_entry=True
    if args.dribble_entry:args.later_backward_complete=True
    if args.later_backward_complete:args.later_backward_target=True
    if args.later_backward_target:args.later_clear_complete=True
    if args.later_clear_complete:args.later_clear_recovery=True
    if args.later_clear_recovery:args.later_selection_phase4_complete=True
    if args.later_selection_phase4_complete:args.later_selection_phase4_target=True
    if args.later_selection_phase4_target:args.later_receive_source_complete=True
    if args.later_receive_source_complete:args.later_receive_source_win=True
    if args.later_receive_source_win:args.later_receive_second_return=True
    if args.later_receive_second_return:args.later_receive_second_entry=True
    if args.later_receive_second_entry:args.later_receive_box=True
    if args.later_receive_box:args.later_carrier_complete=True
    if args.later_carrier_complete:args.later_carrier_return=True
    if args.later_carrier_return:args.later_carrier_gate=True
    if args.later_carrier_gate:args.later_carrier_factor=True
    if args.later_carrier_factor:args.direct_carrier_suppress=True
    if args.direct_carrier_suppress:args.direct_carrier_complete=True
    if args.direct_carrier_complete:args.direct_carrier_outcome=True
    if args.direct_carrier_outcome:args.direct_carrier_return=True
    if args.direct_carrier_return:args.direct_carrier_gate=True
    if args.direct_carrier_gate:args.direct_carrier_factor=True
    if args.direct_carrier_factor:args.direct_carrier_select=True
    if args.direct_carrier_select:args.direct_carrier_score=True
    if args.direct_carrier_score:args.direct_carrier_prefix=True
    if args.direct_carrier_prefix:args.direct_target=True
    if args.direct_target:args.score_zero_complete=True
    if args.score_zero_complete:args.score_zero_return=True
    if args.score_zero_return:args.score_zero_prefix=True
    if args.score_zero_prefix:args.restart_case2_complete=True
    if args.restart_case2_return:args.restart_case2_complete=True
    if args.restart_case2_complete:args.restart_case2_effects=True
    if args.restart_case2_effects:args.restart_case2_rank=True
    if args.restart_case2_rank:args.restart_case2_accept=True
    if args.restart_case2_accept:args.restart_case2_choice=True
    if args.restart_case2_choice:args.restart_resume=True
    if args.restart_resume:args.restart_throwin_return=True
    if args.restart_throwin_return:args.restart_throwin_select=True
    if args.restart_throwin_select:args.restart_story_return=True
    if args.restart_story_return:args.restart_club_return=True
    if args.restart_club_return:args.restart_commentary_gate=True
    if args.restart_commentary_gate:args.restart_coach_gates=True
    if args.restart_coach_gates:args.restart_coach_return=True
    if args.restart_coach_return:args.restart_coach_gate=True
    if args.restart_coach_gate:args.restart_teams_return=True
    if args.restart_teams_return:args.restart_second_tactical_return=True
    if args.restart_second_tactical_return:args.restart_second_manager_value=True
    if args.restart_second_manager_value:args.restart_second_manager_entry=True
    if args.restart_second_manager_entry:args.restart_second_factor=True
    if args.restart_second_factor:args.restart_second_rating_aggregate=True
    if args.restart_second_rating_aggregate:args.restart_second_rating_entry=True
    if args.restart_second_rating_entry:args.restart_second_team=True
    if args.restart_second_team:args.restart_tactical_return=True
    if args.restart_tactical_return:args.restart_tactical_value=True
    if args.restart_tactical_value:args.restart_factor=True
    if args.restart_factor:args.restart_score_context=True
    if args.restart_score_context:args.restart_rating_aggregate=True
    if args.restart_rating_aggregate:args.restart_rating_entry=True
    if args.restart_rating_entry:args.restart_prefix=True
    if args.restart_prefix:args.event_trials=True
    if args.event_trials:args.restart_entry=True
    if args.restart_entry:args.sideline_return=True
    if args.sideline_return:args.receive_mid_complete=True
    if args.receive_mid_complete:args.receive_mid_selected=True
    if args.receive_mid_selected:args.receive_mid_choice=True
    if args.receive_mid_choice:args.receive_mid_entry=True
    if args.receive_mid_entry:args.selection_phase4_complete=True
    if args.selection_phase4_complete:args.selection_phase4_ball=True
    if args.selection_phase4_ball:args.selection_phase4_effects=True
    if args.selection_phase4_effects:args.selection_phase4_rank=True
    if args.selection_phase4_rank:args.selection_phase4_score=True
    if args.selection_phase4_score:args.selection_phase4=True
    if args.selection_phase4:args.receive_direction_return=True
    if args.receive_direction_return:args.receive_direction_complete=True
    if args.receive_direction_complete:args.receive_direction_power=True
    if args.receive_direction_power:args.receive_low_complete=True
    if args.receive_low_complete:args.receive_low=True
    if args.receive_low:args.selection_return=True
    if args.selection_return:args.selection_lookup=True
    if args.selection_lookup:args.selection_complete=True
    if args.selection_complete:args.selection_ball=True
    if args.selection_ball:args.selection_message=True
    if args.selection_message:args.selection_classify=True
    if args.selection_classify:args.selection_rank=True
    if args.selection_rank:args.selection_score=True
    if args.selection_score:args.selection_target=True
    if args.selection_target:args.loose_recovery=True
    if args.loose_recovery:args.deflection_complete=True
    if args.deflection_complete:args.intercept_placement=True
    if args.intercept_placement:args.intercept_message=True
    if args.intercept_message:args.intercept_event=True
    if args.intercept_event:args.rare_complete=True
    if args.rare_complete:args.action7_complete=True
    if args.action7_complete:args.carrier_complete=True
    if args.carrier_complete:args.carrier_message=True
    if args.carrier_message:args.carrier_selected=True
    if args.carrier_selected:args.carrier_score=True
    if args.carrier_score:args.uncontested_complete=True
    if args.carrier_route:args.uncontested_complete=True
    if args.uncontested_complete:args.intercept_complete=True
    if args.intercept_complete:args.intercept_reject=True
    if args.intercept_reject:args.intercept_prefix=True
    if args.intercept_prefix:args.strong_complete=True
    if args.strong_complete:args.strong_skill=True
    if args.strong_skill:args.receive_complete=True
    if args.receive_complete:args.receive_return=True
    if args.receive_return:args.receive_message=True
    if args.receive_message:args.receive_owner=True
    if args.receive_owner:args.receive_direction=True
    if args.receive_direction:args.receive_risk=True
    if args.receive_risk:args.receive_selected=True
    if args.receive_selected:args.receive_admission=True
    if args.receive_admission:args.receive_event=True
    if args.receive_event:args.receive_score=True
    if args.receive_score:args.receive_choice=True
    if args.receive_choice:args.receive_prefix=True
    if args.receive_prefix:args.root_arrival=True
    if args.root_arrival:args.root_post=True
    if args.root_post:args.dispatch_return=True
    if args.dispatch_return:args.action_parent=True
    if args.action_parent:args.action_return=True
    if args.action_return:args.action_pending=True
    if args.action_pending:args.action_scan_return=True
    if args.action_scan_return:args.action_scan=True
    if args.action_scan:args.action_ball=True
    if args.action_ball:args.action_queue=True
    if args.action_queue:args.action_message=True
    if args.action_message:args.action_classify=True
    if args.action_classify:args.special_gate=True
    if args.special_gate:args.action_cost=True
    if args.action_cost:args.action_correction=True
    if args.action_correction:args.action_effects=True
    if args.action_effects:args.risk_return=True
    if args.risk_return:args.action_risk=True
    if args.action_risk:args.selector_return=True
    if args.selector_return:args.selector_gate=True
    if args.selector_gate:args.selector_factor=True
    if args.selector_factor:args.selector_init=True
    if args.selector_init:args.accept_rank=True
    if args.accept_rank:args.accept_score=True
    if args.accept_score:args.accept_prefix=True
    if args.accept_prefix:args.action_busy=True
    if args.action_busy:args.action_call=True
    if args.action_call:args.action_route=True
    if args.action_route:args.pick_step=True
    if args.pick_step:args.rank_step=True
    if args.rank_step:args.late_random=True
    if args.late_random:args.final_margin=True
    if args.final_margin:args.direction_score=True
    if args.direction_score:args.score_flags=True
    if args.score_flags:args.score_gate=True
    if args.score_gate:args.random_score=True
    if args.random_score:args.neighbor_resolve=True
    if args.neighbor_resolve:args.neighbor_step=True
    if args.neighbor_step:args.neighbor_entry=True
    if args.neighbor_entry:args.lane_step=True
    if args.lane_step:args.post_keeper=True
    if args.post_keeper:args.keeper_step=True
    if args.keeper_step:args.normal_step=True
    if args.normal_step:args.late_step=True
    if args.late_step:args.distance_step=True
    if args.distance_step:args.score_margin=True
    if args.score_margin:args.action_score=True
    if args.action_score:args.tactic_step=True
    if args.tactic_step:args.choice_step=True
    if args.choice_step:args.pressure_step=True
    if args.pressure_step:args.dispatch_prefix=True
    if args.dispatch_prefix:args.selected_complete=True
    if args.selected_complete:args.selected_prefix=True
    if args.selected_prefix:args.movement_complete=True
    if args.movement_complete:args.movement_prefix=True
    if args.movement_prefix:args.action_selection=True
    if args.action_selection:args.queue_run=True
    if args.first_risk:args.queue_run=True
    prefix=ROOT/'build'/args.label
    source=json.loads(prefix.with_suffix('.input.json').read_text())
    assert digest(ROOT/'game/cm0102.exe')==TARGET
    labels={r['label'] for r in source['records']}
    if args.receive_direction_complete:assert {'direction-human-global','direction-club-count'}<=labels, 'Capture --direction-context before the complete helper'
    assert {'angles','registry-base','grid-0','grid-1'}<=labels
    entry=source['entry'];assert entry['argument']&255==1
    if args.restart_coach_return:assert any(r['label'].startswith('restart-calendar-row-') for r in source.get('readonly_records',[])), 'Capture calendar rows or explicitly construct a classified composite first'
    if args.restart_club_return:assert any(r['label']=='restart-world-object' for r in source.get('readonly_records',[])), 'Capture explicit raw club context first'
    if args.restart_story_return:assert any(r['label'].startswith('restart-story-id-') for r in source.get('readonly_records',[])), 'Capture explicit raw story IDs first'
    graph_records=source['records']+source.get('readonly_records',[])
    data=bytearray(struct.pack('<7I',0x31474c43,len(graph_records),entry['match'],entry['cw'],entry['state'][0],(entry['state'][1]-0xAA2454)//4,entry['state'][2]))
    for record in graph_records:
        kind=int(record.get('module',False) or (args.restart_rating_aggregate and (record['label'] in ['restart-seed','restart-staff-limit'] or record['label'].startswith('restart-nation-id-'))) or record['label'] in ['angles','registry-base','recovery-manager-global','recovery-count','recovery-current','recovery-scratch','recovery-initialized','recovery-statics','injury-classes','direction-human-global','direction-club-count'])
        data+=struct.pack('<3I',record['address'],record['size'],kind)+bytes.fromhex(record['hex'])
    graph=prefix.with_suffix('.graph.bin');graph.write_bytes(data)
    mode='--queue-run' if args.queue_run else '--action-severity' if args.action_severity else '--direction-entry' if args.direction_entry else '--position-entry' if args.position_entry else '--reaction'
    saved=sys.argv[:];sys.argv=['run_loop_prefix.py','--phase4-left-complete' if args.phase4_left_complete else '--phase4-left-target' if args.phase4_left_target else '--recovery-commentary-complete' if args.recovery_commentary_complete else '--same-cell-scan' if args.same_cell_scan else '--rare-wide-complete' if args.rare_wide_complete else '--opponent-end-complete' if args.opponent_end_complete else '--opponent-end-target' if args.opponent_end_target else '--loose-opponent-complete' if args.loose_opponent_complete else '--loose-opponent-message' if args.loose_opponent_message else '--receive-recovery-draw' if args.receive_recovery_draw else '--late-strong-cube' if args.late_strong_cube else '--late-strong-entry' if args.late_strong_entry else '--own-end-complete' if args.own_end_complete else '--own-end-target' if args.own_end_target else '--state6-complete' if args.state6_complete else '--state6-action' if args.state6_action else '--state6-choice' if args.state6_choice else '--restart6-resume' if args.restart6_resume else '--restart6-taker' if args.restart6_taker else '--restart6-layout' if args.restart6_layout else '--restart6-dispatch' if args.restart6_dispatch else '--carrier-event-resume' if args.carrier_event_resume else '--carrier-event-return' if args.carrier_event_return else '--carrier-event-message' if args.carrier_event_message else '--carrier-event-taker' if args.carrier_event_taker else '--carrier-prior-event' if args.carrier_prior_event else '--carrier-prior-message' if args.carrier_prior_message else '--carrier-prior-apply' if args.carrier_prior_apply else '--carrier-prior-direction' if args.carrier_prior_direction else '--carrier-prior-gate' if args.carrier_prior_gate else '--carrier-pair-resume' if args.carrier_pair_resume else '--carrier-pair-complete' if args.carrier_pair_complete else '--carrier-pair-busy' if args.carrier_pair_busy else '--carrier-pair-ball' if args.carrier_pair_ball else '--carrier-pair-turnover' if args.carrier_pair_turnover else '--carrier-pair-effects' if args.carrier_pair_effects else '--carrier-pair-direction' if args.carrier_pair_direction else '--carrier-pair-message' if args.carrier_pair_message else '--carrier-pair-risk' if args.carrier_pair_risk else '--notice-carrier-full' if args.notice_carrier_full else '--notice-carrier-score' if args.notice_carrier_score else '--notice-carrier-entry' if args.notice_carrier_entry else '--receiver-notice-complete' if args.receiver_notice_complete else '--receive-skip-complete' if args.receive_skip_complete else '--receive-skip-return' if args.receive_skip_return else '--receive-skip-entry' if args.receive_skip_entry else '--restart7-nested-complete' if args.restart7_nested_complete else '--restart7-mid-complete' if args.restart7_mid_complete else '--restart7-mid-layout' if args.restart7_mid_layout else '--contest-complete' if args.contest_complete else '--contest-busy' if args.contest_busy else '--contest-ball-return' if args.contest_ball_return else '--contest-ball-entry' if args.contest_ball_entry else '--rare-contest-carrier' if args.rare_contest_carrier else '--rare-contest-message' if args.rare_contest_message else '--rare-direction-return' if args.rare_direction_return else '--rare-mid-complete' if args.rare_mid_complete else '--state7-complete' if args.state7_complete else '--state7-rank' if args.state7_rank else '--state7-execute' if args.state7_execute else '--state7-action' if args.state7_action else '--state7-choice' if args.state7_choice else '--restart7-complete' if args.restart7_complete else '--restart7-taker' if args.restart7_taker else '--restart7-prepare' if args.restart7_prepare else '--restart7-select' if args.restart7_select else '--parent-return' if args.parent_return else '--parent-state7' if args.parent_state7 else '--parent-lookup' if args.parent_lookup else '--phase255-complete' if args.phase255_complete else '--phase255-target' if args.phase255_target else '--phase255-route' if args.phase255_route else '--free-phase4-complete' if args.free_phase4_complete else '--free-phase4-prefix' if args.free_phase4_prefix else '--dribble-strong-complete' if args.dribble_strong_complete else '--dribble-strong' if args.dribble_strong else '--dribble-resume' if args.dribble_resume else '--dribble-risk' if args.dribble_risk else '--dribble-complete' if args.dribble_complete else '--dribble-post' if args.dribble_post else '--dribble-target' if args.dribble_target else '--dribble-random' if args.dribble_random else '--dribble-entry' if args.dribble_entry else '--later-backward-complete' if args.later_backward_complete else '--later-backward-target' if args.later_backward_target else '--later-clear-complete' if args.later_clear_complete else '--later-clear-recovery' if args.later_clear_recovery else '--later-selection-phase4-complete' if args.later_selection_phase4_complete else '--later-selection-phase4-target' if args.later_selection_phase4_target else '--later-receive-source-complete' if args.later_receive_source_complete else '--later-receive-source-win' if args.later_receive_source_win else '--later-receive-second-return' if args.later_receive_second_return else '--later-receive-second-entry' if args.later_receive_second_entry else '--later-receive-box' if args.later_receive_box else '--later-carrier-complete' if args.later_carrier_complete else '--later-carrier-return' if args.later_carrier_return else '--later-carrier-gate' if args.later_carrier_gate else '--later-carrier-factor' if args.later_carrier_factor else '--direct-carrier-suppress' if args.direct_carrier_suppress else '--direct-carrier-complete' if args.direct_carrier_complete else '--direct-carrier-outcome' if args.direct_carrier_outcome else '--direct-carrier-return' if args.direct_carrier_return else '--direct-carrier-gate' if args.direct_carrier_gate else '--direct-carrier-factor' if args.direct_carrier_factor else '--direct-carrier-select' if args.direct_carrier_select else '--direct-carrier-score' if args.direct_carrier_score else '--direct-carrier-prefix' if args.direct_carrier_prefix else '--direct-target' if args.direct_target else '--score-zero-complete' if args.score_zero_complete else '--score-zero-return' if args.score_zero_return else '--score-zero-prefix' if args.score_zero_prefix else '--restart-case2-return' if args.restart_case2_return else '--restart-case2-complete' if args.restart_case2_complete else '--restart-case2-effects' if args.restart_case2_effects else '--restart-case2-rank' if args.restart_case2_rank else '--restart-case2-accept' if args.restart_case2_accept else '--restart-case2-choice' if args.restart_case2_choice else '--restart-resume' if args.restart_resume else '--restart-throwin-return' if args.restart_throwin_return else '--restart-throwin-select' if args.restart_throwin_select else '--restart-story-return' if args.restart_story_return else '--restart-club-return' if args.restart_club_return else '--restart-commentary-gate' if args.restart_commentary_gate else '--restart-coach-gates' if args.restart_coach_gates else '--restart-coach-return' if args.restart_coach_return else '--restart-coach-gate' if args.restart_coach_gate else '--restart-teams-return' if args.restart_teams_return else '--restart-second-tactical-return' if args.restart_second_tactical_return else '--restart-second-manager-value' if args.restart_second_manager_value else '--restart-second-manager-entry' if args.restart_second_manager_entry else '--restart-second-factor' if args.restart_second_factor else '--restart-second-rating-aggregate' if args.restart_second_rating_aggregate else '--restart-second-rating-entry' if args.restart_second_rating_entry else '--restart-second-team' if args.restart_second_team else '--restart-tactical-return' if args.restart_tactical_return else '--restart-tactical-value' if args.restart_tactical_value else '--restart-factor' if args.restart_factor else '--restart-score-context' if args.restart_score_context else '--restart-rating-aggregate' if args.restart_rating_aggregate else '--restart-rating-entry' if args.restart_rating_entry else '--restart-prefix' if args.restart_prefix else '--event-trials' if args.event_trials else '--restart-entry' if args.restart_entry else '--sideline-return' if args.sideline_return else '--receive-mid-complete' if args.receive_mid_complete else '--receive-mid-selected' if args.receive_mid_selected else '--receive-mid-choice' if args.receive_mid_choice else '--receive-mid-entry' if args.receive_mid_entry else '--selection-phase4-complete' if args.selection_phase4_complete else '--selection-phase4-ball' if args.selection_phase4_ball else '--selection-phase4-effects' if args.selection_phase4_effects else '--selection-phase4-rank' if args.selection_phase4_rank else '--selection-phase4-score' if args.selection_phase4_score else '--selection-phase4' if args.selection_phase4 else '--receive-direction-return' if args.receive_direction_return else '--receive-direction-complete' if args.receive_direction_complete else '--receive-direction-power' if args.receive_direction_power else '--receive-low-complete' if args.receive_low_complete else '--receive-low' if args.receive_low else '--selection-return' if args.selection_return else '--selection-lookup' if args.selection_lookup else '--selection-complete' if args.selection_complete else '--selection-ball' if args.selection_ball else '--selection-message' if args.selection_message else '--selection-classify' if args.selection_classify else '--selection-rank' if args.selection_rank else '--selection-score' if args.selection_score else '--selection-target' if args.selection_target else '--loose-recovery' if args.loose_recovery else '--deflection-complete' if args.deflection_complete else '--intercept-placement' if args.intercept_placement else '--intercept-message' if args.intercept_message else '--intercept-event' if args.intercept_event else '--rare-complete' if args.rare_complete else '--action7-complete' if args.action7_complete else '--carrier-complete' if args.carrier_complete else '--carrier-message' if args.carrier_message else '--carrier-selected' if args.carrier_selected else '--carrier-score' if args.carrier_score else '--carrier-route' if args.carrier_route else '--uncontested-complete' if args.uncontested_complete else '--intercept-complete' if args.intercept_complete else '--intercept-reject' if args.intercept_reject else '--intercept-prefix' if args.intercept_prefix else '--strong-complete' if args.strong_complete else '--strong-skill' if args.strong_skill else '--receive-complete' if args.receive_complete else '--receive-return' if args.receive_return else '--receive-message' if args.receive_message else '--receive-owner' if args.receive_owner else '--receive-direction' if args.receive_direction else '--receive-risk' if args.receive_risk else '--receive-selected' if args.receive_selected else '--receive-admission' if args.receive_admission else '--receive-event' if args.receive_event else '--receive-score' if args.receive_score else '--receive-choice' if args.receive_choice else '--receive-prefix' if args.receive_prefix else '--root-arrival' if args.root_arrival else '--root-post' if args.root_post else '--dispatch-return' if args.dispatch_return else '--action-parent' if args.action_parent else '--action-return' if args.action_return else '--action-pending' if args.action_pending else '--action-scan-return' if args.action_scan_return else '--action-scan' if args.action_scan else '--action-ball' if args.action_ball else '--action-queue' if args.action_queue else '--action-message' if args.action_message else '--action-classify' if args.action_classify else '--special-gate' if args.special_gate else '--action-cost' if args.action_cost else '--action-correction' if args.action_correction else '--action-effects' if args.action_effects else '--risk-return' if args.risk_return else '--action-risk' if args.action_risk else '--selector-return' if args.selector_return else '--selector-gate' if args.selector_gate else '--selector-factor' if args.selector_factor else '--selector-init' if args.selector_init else '--accept-rank' if args.accept_rank else '--accept-score' if args.accept_score else '--accept-prefix' if args.accept_prefix else '--action-busy' if args.action_busy else '--action-call' if args.action_call else '--action-route' if args.action_route else '--pick-step' if args.pick_step else '--rank-step' if args.rank_step else '--late-random' if args.late_random else '--final-margin' if args.final_margin else '--direction-score' if args.direction_score else '--score-flags' if args.score_flags else '--score-gate' if args.score_gate else '--random-score' if args.random_score else '--neighbor-resolve' if args.neighbor_resolve else '--neighbor-step' if args.neighbor_step else '--neighbor-entry' if args.neighbor_entry else '--lane-step' if args.lane_step else '--post-keeper' if args.post_keeper else '--keeper-step' if args.keeper_step else '--normal-step' if args.normal_step else '--late-step' if args.late_step else '--distance-step' if args.distance_step else '--score-margin' if args.score_margin else '--action-score' if args.action_score else '--tactic-step' if args.tactic_step else '--choice-step' if args.choice_step else '--pressure-step' if args.pressure_step else '--dispatch-prefix' if args.dispatch_prefix else '--selected-complete' if args.selected_complete else '--selected-prefix' if args.selected_prefix else '--movement-complete' if args.movement_complete else '--movement-prefix' if args.movement_prefix else '--action-selection' if args.action_selection else '--first-risk' if args.first_risk else mode]
    spec=importlib.util.spec_from_file_location('loop_oracle',ROOT/'tools/penalty_oracle/run_loop_prefix.py')
    module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module);module.prepare();sys.argv=saved
    exe=ROOT/'build/loop-graph-oracle.exe'
    subprocess.run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-misleading-indentation',
        '-DFULL_CONDITION','-DQUEUE_PREP','-DNEAREST_PREP','-DLINKS_PREP','-DCANDIDATE_FULL','-DREACTION_PREFIX','-DREPLAY_GRAPH',*(['-DPOSITION_ENTRY'] if mode!='--reaction' else []),*(['-DPOSITION_NEIGHBOR','-DDIRECTION_ENTRY'] if args.direction_entry or args.action_severity or args.queue_run else []),*(['-DACTION_SEVERITY'] if args.action_severity or args.queue_run else []),*(['-DQUEUE_RUN'] if args.queue_run else []),
        *(['-DFIRST_RISK'] if args.first_risk else []),*(['-DACTION_SELECTION'] if args.action_selection else []),*(['-DMOVEMENT_PREFIX'] if args.movement_prefix else []),*(['-DMOVEMENT_COMPLETE'] if args.movement_complete else []),*(['-DSELECTED_PREFIX'] if args.selected_prefix else []),*(['-DSELECTED_COMPLETE'] if args.selected_complete else []),*(['-DDISPATCH_PREFIX'] if args.dispatch_prefix else []),*(['-DPRESSURE_STEP'] if args.pressure_step else []),*(['-DCHOICE_STEP'] if args.choice_step else []),*(['-DTACTIC_STEP'] if args.tactic_step else []),*(['-DACTION_SCORE'] if args.action_score else []),*(['-DSCORE_MARGIN'] if args.score_margin else []),*(['-DDISTANCE_STEP'] if args.distance_step else []),*(['-DLATE_STEP'] if args.late_step else []),*(['-DNORMAL_STEP'] if args.normal_step else []),*(['-DKEEPER_STEP'] if args.keeper_step else []),*(['-DPOST_KEEPER'] if args.post_keeper else []),*(['-DLANE_STEP'] if args.lane_step else []),*(['-DNEIGHBOR_ENTRY'] if args.neighbor_entry else []),*(['-DNEIGHBOR_STEP'] if args.neighbor_step else []),*(['-DNEIGHBOR_RESOLVE'] if args.neighbor_resolve else []),*(['-DRANDOM_SCORE'] if args.random_score else []),*(['-DSCORE_GATE'] if args.score_gate else []),*(['-DSCORE_FLAGS'] if args.score_flags else []),*(['-DDIRECTION_SCORE'] if args.direction_score else []),*(['-DFINAL_MARGIN'] if args.final_margin else []),*(['-DLATE_RANDOM'] if args.late_random else []),*(['-DRANK_STEP'] if args.rank_step else []),*(['-DPICK_STEP'] if args.pick_step else []),*(['-DACTION_ROUTE'] if args.action_route else []),*(['-DACTION_CALL'] if args.action_call else []),*(['-DACTION_BUSY'] if args.action_busy else []),*(['-DACCEPT_PREFIX'] if args.accept_prefix else []),*(['-DACCEPT_SCORE'] if args.accept_score else []),*(['-DACCEPT_RANK'] if args.accept_rank else []),*(['-DSELECTOR_INIT'] if args.selector_init else []),*(['-DSELECTOR_FACTOR'] if args.selector_factor else []),*(['-DSELECTOR_GATE'] if args.selector_gate else []),*(['-DSELECTOR_RETURN'] if args.selector_return else []),*(['-DACTION_RISK'] if args.action_risk else []),*(['-DRISK_RETURN'] if args.risk_return else []),*(['-DACTION_EFFECTS'] if args.action_effects else []),*(['-DACTION_CORRECTION'] if args.action_correction else []),*(['-DACTION_COST'] if args.action_cost else []),*(['-DSPECIAL_GATE'] if args.special_gate else []),*(['-DACTION_CLASSIFY'] if args.action_classify else []),*(['-DACTION_MESSAGE'] if args.action_message else []),*(['-DACTION_QUEUE'] if args.action_queue else []),*(['-DACTION_BALL'] if args.action_ball else []),*(['-DACTION_SCAN'] if args.action_scan else []),*(['-DACTION_SCAN_RETURN'] if args.action_scan_return else []),*(['-DACTION_PENDING'] if args.action_pending else []),*(['-DACTION_RETURN'] if args.action_return else []),*(['-DACTION_PARENT'] if args.action_parent else []),*(['-DDISPATCH_RETURN'] if args.dispatch_return else []),*(['-DROOT_POST'] if args.root_post else []),*(['-DROOT_ARRIVAL'] if args.root_arrival else []),*(['-DRECEIVE_PREFIX'] if args.receive_prefix else []),*(['-DRECEIVE_CHOICE'] if args.receive_choice else []),*(['-DRECEIVE_SCORE'] if args.receive_score else []),*(['-DRECEIVE_EVENT'] if args.receive_event else []),*(['-DRECEIVE_ADMISSION'] if args.receive_admission else []),*(['-DRECEIVE_SELECTED'] if args.receive_selected else []),*(['-DRECEIVE_RISK'] if args.receive_risk else []),*(['-DRECEIVE_DIRECTION'] if args.receive_direction else []),*(['-DRECEIVE_OWNER'] if args.receive_owner else []),*(['-DRECEIVE_MESSAGE'] if args.receive_message else []),*(['-DRECEIVE_RETURN'] if args.receive_return else []),*(['-DRECEIVE_COMPLETE'] if args.receive_complete else []),*(['-DSTRONG_SKILL'] if args.strong_skill else []),*(['-DSTRONG_COMPLETE'] if args.strong_complete else []),*(['-DINTERCEPT_PREFIX'] if args.intercept_prefix else []),*(['-DINTERCEPT_REJECT'] if args.intercept_reject else []),*(['-DINTERCEPT_COMPLETE'] if args.intercept_complete else []),*(['-DUNCONTESTED_COMPLETE'] if args.uncontested_complete else []),*(['-DCARRIER_ROUTE'] if args.carrier_route else []),*(['-DCARRIER_SCORE'] if args.carrier_score else []),*(['-DCARRIER_SELECTED'] if args.carrier_selected else []),*(['-DCARRIER_MESSAGE'] if args.carrier_message else []),*(['-DCARRIER_COMPLETE'] if args.carrier_complete else []),*(['-DACTION7_COMPLETE'] if args.action7_complete else []),*(['-DRARE_COMPLETE'] if args.rare_complete else []),*(['-DINTERCEPT_EVENT'] if args.intercept_event else []),*(['-DINTERCEPT_MESSAGE'] if args.intercept_message else []),*(['-DINTERCEPT_PLACEMENT'] if args.intercept_placement else []),*(['-DDEFLECTION_COMPLETE'] if args.deflection_complete else []),*(['-DLOOSE_RECOVERY'] if args.loose_recovery else []),*(['-DSELECTION_TARGET'] if args.selection_target else []),*(['-DSELECTION_SCORE'] if args.selection_score else []),*(['-DSELECTION_RANK'] if args.selection_rank else []),*(['-DSELECTION_CLASSIFY'] if args.selection_classify else []),*(['-DSELECTION_MESSAGE'] if args.selection_message else []),*(['-DSELECTION_BALL'] if args.selection_ball else []),*(['-DSELECTION_COMPLETE'] if args.selection_complete else []),*(['-DSELECTION_LOOKUP'] if args.selection_lookup else []),*(['-DSELECTION_RETURN'] if args.selection_return else []),*(['-DRECEIVE_LOW'] if args.receive_low else []),*(['-DRECEIVE_LOW_COMPLETE'] if args.receive_low_complete else []),*(['-DRECEIVE_DIRECTION_POWER'] if args.receive_direction_power else []),*(['-DRECEIVE_DIRECTION_COMPLETE'] if args.receive_direction_complete else []),*(['-DRECEIVE_DIRECTION_RETURN'] if args.receive_direction_return else []),*(['-DSELECTION_PHASE4'] if args.selection_phase4 else []),*(['-DSELECTION_PHASE4_SCORE'] if args.selection_phase4_score else []),*(['-DSELECTION_PHASE4_RANK'] if args.selection_phase4_rank else []),*(['-DSELECTION_PHASE4_EFFECTS'] if args.selection_phase4_effects else []),*(['-DSELECTION_PHASE4_BALL'] if args.selection_phase4_ball else []),*(['-DSELECTION_PHASE4_COMPLETE'] if args.selection_phase4_complete else []),*(['-DRECEIVE_MID_ENTRY'] if args.receive_mid_entry else []),*(['-DRECEIVE_MID_CHOICE'] if args.receive_mid_choice else []),*(['-DRECEIVE_MID_SELECTED'] if args.receive_mid_selected else []),*(['-DRECEIVE_MID_COMPLETE'] if args.receive_mid_complete else []),*(['-DSIDELINE_RETURN'] if args.sideline_return else []),*(['-DRESTART_ENTRY'] if args.restart_entry else []),*(['-DEVENT_TRIALS'] if args.event_trials else []),*(['-DRESTART_PREFIX'] if args.restart_prefix else []),*(['-DRESTART_RATING_ENTRY'] if args.restart_rating_entry else []),*(['-DRESTART_RATING_AGGREGATE'] if args.restart_rating_aggregate else []),*(['-DRESTART_SCORE_CONTEXT'] if args.restart_score_context else []),*(['-DRESTART_FACTOR'] if args.restart_factor else []),*(['-DRESTART_TACTICAL_VALUE'] if args.restart_tactical_value else []),*(['-DRESTART_TACTICAL_RETURN'] if args.restart_tactical_return else []),*(['-DRESTART_SECOND_TEAM'] if args.restart_second_team else []),*(['-DRESTART_SECOND_RATING_ENTRY'] if args.restart_second_rating_entry else []),*(['-DRESTART_SECOND_RATING_AGGREGATE'] if args.restart_second_rating_aggregate else []),*(['-DRESTART_SECOND_FACTOR'] if args.restart_second_factor else []),*(['-DRESTART_SECOND_MANAGER_ENTRY'] if args.restart_second_manager_entry else []),*(['-DRESTART_SECOND_MANAGER_VALUE'] if args.restart_second_manager_value else []),*(['-DRESTART_SECOND_TACTICAL_RETURN'] if args.restart_second_tactical_return else []),*(['-DRESTART_TEAMS_RETURN'] if args.restart_teams_return else []),*(['-DRESTART_COACH_GATE'] if args.restart_coach_gate else []),*(['-DRESTART_COACH_RETURN'] if args.restart_coach_return else []),*(['-DRESTART_COACH_GATES'] if args.restart_coach_gates else []),*(['-DPHASE4_LEFT_COMPLETE'] if args.phase4_left_complete else []),*(['-DPHASE4_LEFT_TARGET'] if args.phase4_left_target else []),*(['-DRECOVERY_COMMENTARY_COMPLETE'] if args.recovery_commentary_complete else []),*(['-DRARE_WIDE_COMPLETE'] if args.rare_wide_complete else []),*(['-DOPPONENT_END_COMPLETE'] if args.opponent_end_complete else []),*(['-DOPPONENT_END_TARGET'] if args.opponent_end_target else []),*(['-DLOOSE_OPPONENT_COMPLETE'] if args.loose_opponent_complete else []),*(['-DLOOSE_OPPONENT_MESSAGE'] if args.loose_opponent_message else []),*(['-DRECEIVE_RECOVERY_DRAW'] if args.receive_recovery_draw else []),*(['-DLATE_STRONG_CUBE'] if args.late_strong_cube else []),*(['-DLATE_STRONG_ENTRY'] if args.late_strong_entry else []),*(['-DOWN_END_COMPLETE'] if args.own_end_complete else []),*(['-DOWN_END_TARGET'] if args.own_end_target else []),*(['-DSTATE6_COMPLETE'] if args.state6_complete else []),*(['-DSTATE6_ACTION'] if args.state6_action else []),*(['-DSTATE6_CHOICE'] if args.state6_choice else []),*(['-DRESTART6_RESUME'] if args.restart6_resume else []),*(['-DRESTART6_TAKER'] if args.restart6_taker else []),*(['-DRESTART6_LAYOUT'] if args.restart6_layout else []),*(['-DRESTART6_DISPATCH'] if args.restart6_dispatch else []),*(['-DCARRIER_EVENT_RESUME'] if args.carrier_event_resume else []),*(['-DCARRIER_EVENT_RETURN'] if args.carrier_event_return else []),*(['-DCARRIER_EVENT_MESSAGE'] if args.carrier_event_message else []),*(['-DCARRIER_EVENT_TAKER'] if args.carrier_event_taker else []),*(['-DCARRIER_PRIOR_EVENT'] if args.carrier_prior_event else []),*(['-DCARRIER_PRIOR_MESSAGE'] if args.carrier_prior_message else []),*(['-DCARRIER_PRIOR_APPLY'] if args.carrier_prior_apply else []),*(['-DCARRIER_PRIOR_DIRECTION'] if args.carrier_prior_direction else []),*(['-DCARRIER_PRIOR_GATE'] if args.carrier_prior_gate else []),*(['-DCARRIER_PAIR_RESUME'] if args.carrier_pair_resume else []),*(['-DCARRIER_PAIR_COMPLETE'] if args.carrier_pair_complete else []),*(['-DCARRIER_PAIR_BUSY'] if args.carrier_pair_busy else []),*(['-DCARRIER_PAIR_BALL'] if args.carrier_pair_ball else []),*(['-DCARRIER_PAIR_TURNOVER'] if args.carrier_pair_turnover else []),*(['-DCARRIER_PAIR_EFFECTS'] if args.carrier_pair_effects else []),*(['-DCARRIER_PAIR_DIRECTION'] if args.carrier_pair_direction else []),*(['-DCARRIER_PAIR_MESSAGE'] if args.carrier_pair_message else []),*(['-DCARRIER_PAIR_RISK'] if args.carrier_pair_risk else []),*(['-DNOTICE_CARRIER_FULL'] if args.notice_carrier_full else []),*(['-DNOTICE_CARRIER_SCORE'] if args.notice_carrier_score else []),*(['-DNOTICE_CARRIER_ENTRY'] if args.notice_carrier_entry else []),*(['-DRECEIVER_NOTICE_COMPLETE'] if args.receiver_notice_complete else []),*(['-DRECEIVE_SKIP_COMPLETE'] if args.receive_skip_complete else []),*(['-DRECEIVE_SKIP_RETURN'] if args.receive_skip_return else []),*(['-DRECEIVE_SKIP_ENTRY'] if args.receive_skip_entry else []),*(['-DRESTART7_NESTED_COMPLETE'] if args.restart7_nested_complete else []),*(['-DRESTART7_MID_COMPLETE'] if args.restart7_mid_complete else []),*(['-DRESTART7_MID_LAYOUT'] if args.restart7_mid_layout else []),*(['-DCONTEST_COMPLETE'] if args.contest_complete else []),*(['-DCONTEST_BUSY'] if args.contest_busy else []),*(['-DCONTEST_BALL_RETURN'] if args.contest_ball_return else []),*(['-DCONTEST_BALL_ENTRY'] if args.contest_ball_entry else []),*(['-DRARE_CONTEST_CARRIER'] if args.rare_contest_carrier else []),*(['-DRARE_CONTEST_MESSAGE'] if args.rare_contest_message else []),*(['-DRARE_DIRECTION_RETURN'] if args.rare_direction_return else []),*(['-DRARE_MID_COMPLETE'] if args.rare_mid_complete else []),*(['-DSTATE7_COMPLETE'] if args.state7_complete else []),*(['-DSTATE7_RANK'] if args.state7_rank else []),*(['-DSTATE7_EXECUTE'] if args.state7_execute else []),*(['-DSTATE7_ACTION'] if args.state7_action else []),*(['-DSTATE7_CHOICE'] if args.state7_choice else []),*(['-DRESTART7_COMPLETE'] if args.restart7_complete else []),*(['-DRESTART7_TAKER'] if args.restart7_taker else []),*(['-DRESTART7_PREPARE'] if args.restart7_prepare else []),*(['-DRESTART7_SELECT'] if args.restart7_select else []),*(['-DPARENT_RETURN'] if args.parent_return else []),*(['-DPARENT_STATE7'] if args.parent_state7 else []),*(['-DPARENT_LOOKUP'] if args.parent_lookup else []),*(['-DPHASE255_COMPLETE'] if args.phase255_complete else []),*(['-DPHASE255_TARGET'] if args.phase255_target else []),*(['-DPHASE255_ROUTE'] if args.phase255_route else []),*(['-DFREE_PHASE4_COMPLETE'] if args.free_phase4_complete else []),*(['-DFREE_PHASE4_PREFIX'] if args.free_phase4_prefix else []),*(['-DDRIBBLE_STRONG_COMPLETE'] if args.dribble_strong_complete else []),*(['-DDRIBBLE_STRONG'] if args.dribble_strong else []),*(['-DDRIBBLE_RESUME'] if args.dribble_resume else []),*(['-DDRIBBLE_RISK'] if args.dribble_risk else []),*(['-DDRIBBLE_COMPLETE'] if args.dribble_complete else []),*(['-DDRIBBLE_POST'] if args.dribble_post else []),*(['-DDRIBBLE_TARGET'] if args.dribble_target else []),*(['-DDRIBBLE_RANDOM'] if args.dribble_random else []),*(['-DDRIBBLE_ENTRY'] if args.dribble_entry else []),*(['-DLATER_BACKWARD_COMPLETE'] if args.later_backward_complete else []),*(['-DLATER_BACKWARD_TARGET'] if args.later_backward_target else []),*(['-DLATER_CLEAR_COMPLETE'] if args.later_clear_complete else []),*(['-DLATER_CLEAR_RECOVERY'] if args.later_clear_recovery else []),*(['-DLATER_SELECTION_PHASE4_COMPLETE'] if args.later_selection_phase4_complete else []),*(['-DLATER_SELECTION_PHASE4_TARGET'] if args.later_selection_phase4_target else []),*(['-DLATER_RECEIVE_SOURCE_COMPLETE'] if args.later_receive_source_complete else []),*(['-DLATER_RECEIVE_SOURCE_WIN'] if args.later_receive_source_win else []),*(['-DLATER_RECEIVE_SECOND_RETURN'] if args.later_receive_second_return else []),*(['-DLATER_RECEIVE_SECOND_ENTRY'] if args.later_receive_second_entry else []),*(['-DLATER_RECEIVE_BOX'] if args.later_receive_box else []),*(['-DLATER_CARRIER_COMPLETE'] if args.later_carrier_complete else []),*(['-DLATER_CARRIER_RETURN'] if args.later_carrier_return else []),*(['-DLATER_CARRIER_GATE'] if args.later_carrier_gate else []),*(['-DLATER_CARRIER_FACTOR'] if args.later_carrier_factor else []),*(['-DDIRECT_CARRIER_SUPPRESS'] if args.direct_carrier_suppress else []),*(['-DDIRECT_CARRIER_COMPLETE'] if args.direct_carrier_complete else []),*(['-DDIRECT_CARRIER_OUTCOME'] if args.direct_carrier_outcome else []),*(['-DDIRECT_CARRIER_RETURN'] if args.direct_carrier_return else []),*(['-DDIRECT_CARRIER_GATE'] if args.direct_carrier_gate else []),*(['-DDIRECT_CARRIER_FACTOR'] if args.direct_carrier_factor else []),*(['-DDIRECT_CARRIER_SELECT'] if args.direct_carrier_select else []),*(['-DDIRECT_CARRIER_SCORE'] if args.direct_carrier_score else []),*(['-DDIRECT_CARRIER_PREFIX'] if args.direct_carrier_prefix else []),*(['-DDIRECT_TARGET'] if args.direct_target else []),*(['-DSCORE_ZERO_COMPLETE'] if args.score_zero_complete else []),*(['-DSCORE_ZERO_RETURN'] if args.score_zero_return else []),*(['-DSCORE_ZERO_PREFIX'] if args.score_zero_prefix else []),*(['-DRESTART_CASE2_RETURN'] if args.restart_case2_return else []),*(['-DRESTART_CASE2_COMPLETE'] if args.restart_case2_complete else []),*(['-DRESTART_CASE2_EFFECTS'] if args.restart_case2_effects else []),*(['-DRESTART_CASE2_RANK'] if args.restart_case2_rank else []),*(['-DRESTART_CASE2_ACCEPT'] if args.restart_case2_accept else []),*(['-DRESTART_CASE2_CHOICE'] if args.restart_case2_choice else []),*(['-DRESTART_RESUME'] if args.restart_resume else []),*(['-DRESTART_THROWIN_RETURN'] if args.restart_throwin_return else []),*(['-DRESTART_THROWIN_SELECT'] if args.restart_throwin_select else []),*(['-DRESTART_STORY_RETURN'] if args.restart_story_return else []),*(['-DRESTART_CLUB_RETURN'] if args.restart_club_return else []),*(['-DRESTART_COMMENTARY_GATE'] if args.restart_commentary_gate else []),'-Ibuild','-Wl,--image-base,0x10000000','-Wl,--disable-dynamicbase','tools/penalty_oracle/loop_prefix.c','-o',str(exe)],cwd=ROOT,check=True)
    win=lambda p:'Z:'+str(p).replace('/','\\')
    output=prefix.with_suffix('.graph-output.bin')
    command=[WINE,'--bottle','cm-analysis','--no-update','--no-gui',str(exe),win(ROOT/'game/cm0102.exe'),win(prefix.with_suffix('.table.bin')),win(graph)]
    oracle_env=dict(os.environ,CM_LOOP_CALLS=str(args.calls))
    result=subprocess.run(command+[win(output)],cwd=ROOT,text=True,capture_output=True,timeout=60,env=oracle_env)
    if result.returncode:print(result.stdout+result.stderr);raise SystemExit(result.returncode)
    repeat=prefix.with_suffix('.graph-repeat.bin')
    subprocess.run(command+[win(repeat)],cwd=ROOT,check=True,capture_output=True,timeout=60,env=oracle_env)
    assert digest(output)==digest(repeat);repeat.unlink()
    raw=output.read_bytes();boundary,crt,index,bias,count=struct.unpack_from('<5I',raw,28);pos=48
    completed_calls=int(boundary==0)
    if args.calls>1:
        completed_calls,requested_calls=struct.unpack_from('<2I',raw,pos);pos+=8;assert requested_calls==args.calls
    actual_attempts=completed_calls+int(boundary!=0)
    assert 1<=actual_attempts<=args.calls
    after=[]
    for record_index,before in enumerate(graph_records):
        address,size,kind=struct.unpack_from('<3I',raw,pos);pos+=12
        assert (address,size)==(before['address'],before['size'])
        if record_index<len(source['records']):after.append(dict(before,hex=raw[pos:pos+size].hex()))
        else:assert raw[pos:pos+size]==bytes.fromhex(before['hex']), 'read-only original context changed: '+before['label']
        pos+=size
    events=[]
    for _ in range(count):
        site,rc,ri,rb,bound,pc=struct.unpack_from('<IIIIiI',raw,pos);pos+=24
        events.append(dict(event='rng',site=site,bound=bound,cw=pc,state=[rc,0xAA2454+ri*4,rb]))
    risk_locals = raw[pos:pos+24] if args.first_risk and boundary==0x6cffbe else None
    if args.first_risk:pos+=24
    observer_identical=None
    if args.neighbor_step:
        baseline=prefix.with_suffix('.graph-baseline.bin')
        subprocess.run(command+[win(baseline)],cwd=ROOT,check=True,capture_output=True,timeout=60,env=dict(oracle_env,CM_LOOP_NEIGHBOR_OBSERVER='0',CM_LOOP_RISK_OBSERVER='0'))
        unobserved=baseline.read_bytes()
        assert raw[:pos]==unobserved[:pos], 'neighbor observer changed state or RNG'
        baseline_header=struct.unpack_from('<II',unobserved,pos);assert baseline_header[0]==0x31474c44
        baseline_rows=list(struct.iter_unpack('<III',unobserved[pos+8:]))
        observed_rows=[row for row in struct.iter_unpack('<III',raw[pos+8:]) if (row[0]<0xff0 or 0x1160<=row[0]<0x1184 or 0x1200<=row[0]<0x1228 or 0x1240<=row[0]<0x132C or 0x1340<=row[0]<0x1364 or 0x1380<=row[0]<0x13A8 or 0x13C0<=row[0]<0x13D4 or row[0]==0x13E0) and not (args.risk_return and 0xf60<=row[0]<0xf98)]
        assert baseline_rows==observed_rows and len(baseline_rows)==baseline_header[1], 'neighbor observer changed initialized frame'
        observer_identical=True
    dispatch_bytes=raw[pos:] if args.dispatch_prefix else None
    if args.dispatch_prefix:
        magic,local_count=struct.unpack_from('<II',dispatch_bytes)
        assert magic==0x31474c44 and len(dispatch_bytes)==8+12*local_count
        if args.neighbor_resolve and boundary!=0:
            # The established carrier-movement guard predates caller ABI capture.
            assert local_count>0 or (args.uncontested_complete and boundary==0x6F0CCF) or (args.deflection_complete and boundary==0x6FA490), 'missing dispatch diagnostics'
        pos=len(raw)
    assert pos==len(raw)
    # The observed live prefix must be an exact beginning of this continuation.
    live=[json.loads(line) for line in prefix.with_suffix('.jsonl').read_text().splitlines()]
    live_draws=[e for e in live if e['event']=='rng']
    assert events[:len(live_draws)]==live_draws
    label=args.label+('-phase4-left-complete' if args.phase4_left_complete else '-phase4-left-target' if args.phase4_left_target else '-recovery-commentary-complete' if args.recovery_commentary_complete else '-same-cell-scan' if args.same_cell_scan else '-rare-wide-complete' if args.rare_wide_complete else '-opponent-end-complete' if args.opponent_end_complete else '-opponent-end-target' if args.opponent_end_target else '-loose-opponent-complete' if args.loose_opponent_complete else '-loose-opponent-message' if args.loose_opponent_message else '-receive-recovery-draw' if args.receive_recovery_draw else '-late-strong-cube' if args.late_strong_cube else '-late-strong-entry' if args.late_strong_entry else '-own-end-complete' if args.own_end_complete else '-own-end-target' if args.own_end_target else '-state6-complete' if args.state6_complete else '-state6-action' if args.state6_action else '-state6-choice' if args.state6_choice else '-restart6-resume' if args.restart6_resume else '-restart6-taker' if args.restart6_taker else '-restart6-layout' if args.restart6_layout else '-restart6-dispatch' if args.restart6_dispatch else '-carrier-event-resume' if args.carrier_event_resume else '-carrier-event-return' if args.carrier_event_return else '-carrier-event-message' if args.carrier_event_message else '-carrier-event-taker' if args.carrier_event_taker else '-carrier-prior-event' if args.carrier_prior_event else '-carrier-prior-message' if args.carrier_prior_message else '-carrier-prior-apply' if args.carrier_prior_apply else '-carrier-prior-direction' if args.carrier_prior_direction else '-carrier-prior-gate' if args.carrier_prior_gate else '-carrier-pair-resume' if args.carrier_pair_resume else '-carrier-pair-complete' if args.carrier_pair_complete else '-carrier-pair-busy' if args.carrier_pair_busy else '-carrier-pair-ball' if args.carrier_pair_ball else '-carrier-pair-turnover' if args.carrier_pair_turnover else '-carrier-pair-effects' if args.carrier_pair_effects else '-carrier-pair-direction' if args.carrier_pair_direction else '-carrier-pair-message' if args.carrier_pair_message else '-carrier-pair-risk' if args.carrier_pair_risk else '-notice-carrier-full' if args.notice_carrier_full else '-notice-carrier-score' if args.notice_carrier_score else '-notice-carrier-entry' if args.notice_carrier_entry else '-receiver-notice-complete' if args.receiver_notice_complete else '-receive-skip-complete' if args.receive_skip_complete else '-receive-skip-return' if args.receive_skip_return else '-receive-skip-entry' if args.receive_skip_entry else '-restart7-nested-complete' if args.restart7_nested_complete else '-restart7-mid-complete' if args.restart7_mid_complete else '-restart7-mid-layout' if args.restart7_mid_layout else '-contest-complete' if args.contest_complete else '-contest-busy' if args.contest_busy else '-contest-ball-return' if args.contest_ball_return else '-contest-ball-entry' if args.contest_ball_entry else '-rare-contest-carrier' if args.rare_contest_carrier else '-rare-contest-message' if args.rare_contest_message else '-rare-direction-return' if args.rare_direction_return else '-rare-mid-complete' if args.rare_mid_complete else '-state7-complete' if args.state7_complete else '-state7-rank' if args.state7_rank else '-state7-execute' if args.state7_execute else '-state7-action' if args.state7_action else '-state7-choice' if args.state7_choice else '-restart7-complete' if args.restart7_complete else '-restart7-taker' if args.restart7_taker else '-restart7-prepare' if args.restart7_prepare else '-restart7-select' if args.restart7_select else '-parent-return' if args.parent_return else '-parent-state7' if args.parent_state7 else '-parent-lookup' if args.parent_lookup else '-phase255-complete' if args.phase255_complete else '-phase255-target' if args.phase255_target else '-phase255-route' if args.phase255_route else '-free-phase4-complete' if args.free_phase4_complete else '-free-phase4-prefix' if args.free_phase4_prefix else '-dribble-strong-complete' if args.dribble_strong_complete else '-dribble-strong' if args.dribble_strong else '-dribble-resume' if args.dribble_resume else '-dribble-risk' if args.dribble_risk else '-dribble-complete' if args.dribble_complete else '-dribble-post' if args.dribble_post else '-dribble-target' if args.dribble_target else '-dribble-random' if args.dribble_random else '-dribble-entry' if args.dribble_entry else '-later-backward-complete' if args.later_backward_complete else '-later-backward-target' if args.later_backward_target else '-later-clear-complete' if args.later_clear_complete else '-later-clear-recovery' if args.later_clear_recovery else '-later-selection-phase4-complete' if args.later_selection_phase4_complete else '-later-selection-phase4-target' if args.later_selection_phase4_target else '-later-receive-source-complete' if args.later_receive_source_complete else '-later-receive-source-win' if args.later_receive_source_win else '-later-receive-second-return' if args.later_receive_second_return else '-later-receive-second-entry' if args.later_receive_second_entry else '-later-receive-box' if args.later_receive_box else '-later-carrier-complete' if args.later_carrier_complete else '-later-carrier-return' if args.later_carrier_return else '-later-carrier-gate' if args.later_carrier_gate else '-later-carrier-factor' if args.later_carrier_factor else '-direct-carrier-suppress' if args.direct_carrier_suppress else '-direct-carrier-complete' if args.direct_carrier_complete else '-direct-carrier-outcome' if args.direct_carrier_outcome else '-direct-carrier-return' if args.direct_carrier_return else '-direct-carrier-gate' if args.direct_carrier_gate else '-direct-carrier-factor' if args.direct_carrier_factor else '-direct-carrier-select' if args.direct_carrier_select else '-direct-carrier-score' if args.direct_carrier_score else '-direct-carrier-prefix' if args.direct_carrier_prefix else '-direct-target' if args.direct_target else '-score-zero-complete' if args.score_zero_complete else '-score-zero-return' if args.score_zero_return else '-score-zero-prefix' if args.score_zero_prefix else '-restart-case2-return' if args.restart_case2_return else '-restart-case2-complete' if args.restart_case2_complete else '-restart-case2-effects' if args.restart_case2_effects else '-restart-case2-rank' if args.restart_case2_rank else '-restart-case2-accept' if args.restart_case2_accept else '-restart-case2-choice' if args.restart_case2_choice else '-restart-resume' if args.restart_resume else '-restart-throwin-return' if args.restart_throwin_return else '-restart-throwin-select' if args.restart_throwin_select else '-restart-story-return' if args.restart_story_return else '-restart-club-return' if args.restart_club_return else '-restart-commentary-gate' if args.restart_commentary_gate else '-restart-coach-gates' if args.restart_coach_gates else '-restart-coach-return' if args.restart_coach_return else '-restart-coach-gate' if args.restart_coach_gate else '-restart-teams-return' if args.restart_teams_return else '-restart-second-tactical-return' if args.restart_second_tactical_return else '-restart-second-manager-value' if args.restart_second_manager_value else '-restart-second-manager-entry' if args.restart_second_manager_entry else '-restart-second-factor' if args.restart_second_factor else '-restart-second-rating-aggregate' if args.restart_second_rating_aggregate else '-restart-second-rating-entry' if args.restart_second_rating_entry else '-restart-second-team' if args.restart_second_team else '-restart-tactical-return' if args.restart_tactical_return else '-restart-tactical-value' if args.restart_tactical_value else '-restart-factor' if args.restart_factor else '-restart-score-context' if args.restart_score_context else '-restart-rating-aggregate' if args.restart_rating_aggregate else '-restart-rating-entry' if args.restart_rating_entry else '-restart-prefix' if args.restart_prefix else '-event-trials' if args.event_trials else '-restart-entry' if args.restart_entry else '-sideline-return' if args.sideline_return else '-receive-mid-complete' if args.receive_mid_complete else '-receive-mid-selected' if args.receive_mid_selected else '-receive-mid-choice' if args.receive_mid_choice else '-receive-mid-entry' if args.receive_mid_entry else '-selection-phase4-complete' if args.selection_phase4_complete else '-selection-phase4-ball' if args.selection_phase4_ball else '-selection-phase4-effects' if args.selection_phase4_effects else '-selection-phase4-rank' if args.selection_phase4_rank else '-selection-phase4-score' if args.selection_phase4_score else '-selection-phase4' if args.selection_phase4 else '-receive-direction-return' if args.receive_direction_return else '-receive-direction-complete' if args.receive_direction_complete else '-receive-direction-power' if args.receive_direction_power else '-receive-low-complete' if args.receive_low_complete else '-receive-low' if args.receive_low else '-selection-return' if args.selection_return else '-selection-lookup' if args.selection_lookup else '-selection-complete' if args.selection_complete else '-selection-ball' if args.selection_ball else '-selection-message' if args.selection_message else '-selection-classify' if args.selection_classify else '-selection-rank' if args.selection_rank else '-selection-score' if args.selection_score else '-selection-target' if args.selection_target else '-loose-recovery' if args.loose_recovery else '-deflection-complete' if args.deflection_complete else '-intercept-placement' if args.intercept_placement else '-intercept-message' if args.intercept_message else '-intercept-event' if args.intercept_event else '-rare-complete' if args.rare_complete else '-action7-complete' if args.action7_complete else '-carrier-complete' if args.carrier_complete else '-carrier-message' if args.carrier_message else '-carrier-selected' if args.carrier_selected else '-carrier-score' if args.carrier_score else '-carrier-route' if args.carrier_route else '-uncontested-complete' if args.uncontested_complete else '-intercept-complete' if args.intercept_complete else '-intercept-reject' if args.intercept_reject else '-intercept-prefix' if args.intercept_prefix else '-strong-complete' if args.strong_complete else '-strong-skill' if args.strong_skill else '-receive-complete' if args.receive_complete else '-receive-return' if args.receive_return else '-receive-message' if args.receive_message else '-receive-owner' if args.receive_owner else '-receive-direction' if args.receive_direction else '-receive-risk' if args.receive_risk else '-receive-selected' if args.receive_selected else '-receive-admission' if args.receive_admission else '-receive-event' if args.receive_event else '-receive-score' if args.receive_score else '-receive-choice' if args.receive_choice else '-receive-prefix' if args.receive_prefix else '-root-arrival' if args.root_arrival else '-root-post' if args.root_post else '-dispatch-return' if args.dispatch_return else '-action-parent' if args.action_parent else '-action-return' if args.action_return else '-action-pending' if args.action_pending else '-action-scan-return' if args.action_scan_return else '-action-scan' if args.action_scan else '-action-ball' if args.action_ball else '-action-queue' if args.action_queue else '-action-message' if args.action_message else '-action-classify' if args.action_classify else '-special-gate' if args.special_gate else '-action-cost' if args.action_cost else '-action-correction' if args.action_correction else '-action-effects' if args.action_effects else '-risk-return' if args.risk_return else '-action-risk' if args.action_risk else '-selector-return' if args.selector_return else '-selector-gate' if args.selector_gate else '-selector-factor' if args.selector_factor else '-selector-init' if args.selector_init else '-accept-rank' if args.accept_rank else '-accept-score' if args.accept_score else '-accept-prefix' if args.accept_prefix else '-action-busy' if args.action_busy else '-action-call' if args.action_call else '-action-route' if args.action_route else '-pick-step' if args.pick_step else '-rank-step' if args.rank_step else '-late-random' if args.late_random else '-final-margin' if args.final_margin else '-direction-score' if args.direction_score else '-score-flags' if args.score_flags else '-score-gate' if args.score_gate else '-random-score' if args.random_score else '-neighbor-resolve' if args.neighbor_resolve else '-neighbor-step' if args.neighbor_step else '-neighbor-entry' if args.neighbor_entry else '-lane-step' if args.lane_step else '-post-keeper' if args.post_keeper else '-keeper-step' if args.keeper_step else '-normal-step' if args.normal_step else '-late-step' if args.late_step else '-distance-step' if args.distance_step else '-score-margin' if args.score_margin else '-action-score' if args.action_score else '-tactic-step' if args.tactic_step else '-choice-step' if args.choice_step else '-pressure-step' if args.pressure_step else '-dispatch-prefix' if args.dispatch_prefix else '-selected-complete' if args.selected_complete else '-selected-prefix' if args.selected_prefix else '-movement-complete' if args.movement_complete else '-movement' if args.movement_prefix else '-action-selection' if args.action_selection else '-first-risk' if args.first_risk else '-queue' if args.queue_run else '-severity' if args.action_severity else '-direction' if args.direction_entry else '-position' if args.position_entry else '-reaction')
    if args.calls>1:label+=f'-calls{args.calls}'
    extended=ROOT/'build'/label
    extended.with_suffix('.input.json').write_text(json.dumps(source,separators=(',',':'))+'\n')
    extended.with_suffix('.output.json').write_text(json.dumps(dict(entry=dict(entry,state=[crt,0xAA2454+index*4,bias]),records=after),separators=(',',':'))+'\n')
    extended.with_suffix('.jsonl').write_text(''.join(json.dumps(e)+'\n' for e in events+[dict(event='finished',error=0,draws=count)]))
    identity=json.loads(prefix.with_suffix('.identity.json').read_text());identity.update(endpoint=boundary,continuation='private original-code process',source_label=args.label,loop_attempts=actual_attempts,completed_invocations=completed_calls)
    if args.restart_rating_entry:
        identity.update(restart_rating_graph=True,raw_dispatch_hex=dispatch_bytes.hex(),dispatch_pointer_fields=[0xDB0,0xDB4,0xDB8])
    if args.restart_rating_aggregate:identity['restart_rating_aggregate']=True
    if args.restart_second_team:identity['checkpoint_restart_team1']=True
    if args.restart_second_rating_aggregate:identity['restart_rating_relations']=True
    if args.restart_coach_gate:identity['restart_calendar_entry']=True
    if args.restart_coach_return:identity['restart_calendar_rows']=True
    if args.restart_club_return:identity['restart_club_context']=True
    if args.restart_story_return:identity['restart_story_context']=True
    if args.restart_throwin_select:identity['restart_throwin']=True
    if args.restart_resume:identity['restart_resume']=True
    if args.restart_case2_choice:identity['restart_case2_choice']=True
    if args.restart_case2_accept:identity['restart_case2_accept']=True
    if args.restart_case2_rank:identity['restart_case2_rank']=True
    if args.restart_case2_effects:identity['restart_case2_effects']=True
    if args.restart_case2_complete:identity['restart_case2_complete']=True
    if args.restart_case2_return:identity['restart_case2_return']=True
    if args.score_zero_prefix:identity['score_zero_mode']=109 if args.phase4_left_complete else 108 if args.phase4_left_target else 107 if args.same_cell_scan else 106 if args.rare_wide_complete else 105 if args.opponent_end_complete else 104 if args.opponent_end_target else 103 if args.loose_opponent_complete else 102 if args.loose_opponent_message else 101 if args.receive_recovery_draw else 100 if args.late_strong_cube else 99 if args.own_end_complete else 98 if args.own_end_target else 97 if args.state6_complete else 96 if args.state6_action else 95 if args.state6_choice else 94 if args.restart6_resume else 93 if args.restart6_taker else 92 if args.restart6_layout else 91 if args.restart6_dispatch else 90 if args.carrier_event_resume else 89 if args.carrier_event_return else 88 if args.carrier_event_message else 87 if args.carrier_event_taker else 86 if args.carrier_prior_event else 85 if args.carrier_prior_message else 84 if args.carrier_prior_apply else 83 if args.carrier_prior_direction else 82 if args.carrier_prior_gate else 81 if args.carrier_pair_resume else 80 if args.carrier_pair_complete else 79 if args.carrier_pair_busy else 78 if args.carrier_pair_ball else 77 if args.carrier_pair_turnover else 76 if args.carrier_pair_effects else 75 if args.carrier_pair_direction else 74 if args.carrier_pair_message else 73 if args.carrier_pair_risk else 72 if args.notice_carrier_full else 71 if args.notice_carrier_score else 70 if args.notice_carrier_entry else 69 if args.receiver_notice_complete else 68 if args.receive_skip_complete else 67 if args.receive_skip_return else 66 if args.receive_skip_entry else 65 if args.restart7_nested_complete else 64 if args.restart7_mid_complete else 63 if args.restart7_mid_layout else 62 if args.contest_complete else 61 if args.contest_busy else 60 if args.contest_ball_return else 59 if args.contest_ball_entry else 58 if args.rare_contest_carrier else 57 if args.rare_contest_message else 56 if args.rare_direction_return else 55 if args.rare_mid_complete else 54 if args.state7_complete else 53 if args.state7_rank else 52 if args.state7_execute else 51 if args.state7_action else 50 if args.state7_choice else 49 if args.restart7_complete else 48 if args.restart7_taker else 47 if args.restart7_prepare else 46 if args.restart7_select else 45 if args.parent_return else 44 if args.parent_state7 else 43 if args.parent_lookup else 42 if args.phase255_complete else 41 if args.phase255_target else 40 if args.phase255_route else 39 if args.free_phase4_complete else 38 if args.free_phase4_prefix else 37 if args.dribble_strong_complete else 36 if args.dribble_strong else 35 if args.dribble_resume else 34 if args.dribble_risk else 33 if args.dribble_complete else 32 if args.dribble_post else 31 if args.dribble_target else 30 if args.dribble_random else 29 if args.dribble_entry else 28 if args.later_backward_complete else 27 if args.later_backward_target else 26 if args.later_clear_complete else 25 if args.later_clear_recovery else 24 if args.later_selection_phase4_complete else 23 if args.later_selection_phase4_target else 22 if args.later_receive_source_complete else 21 if args.later_receive_source_win else 20 if args.later_receive_second_return else 19 if args.later_receive_second_entry else 18 if args.later_receive_box else 17 if args.later_carrier_complete else 16 if args.later_carrier_return else 15 if args.later_carrier_gate else 14 if args.later_carrier_factor else 13 if args.direct_carrier_suppress else 12 if args.direct_carrier_complete else 11 if args.direct_carrier_outcome else 10 if args.direct_carrier_return else 9 if args.direct_carrier_gate else 8 if args.direct_carrier_factor else 7 if args.direct_carrier_select else 6 if args.direct_carrier_score else 5 if args.direct_carrier_prefix else 4 if args.direct_target else 3 if args.score_zero_complete else 2 if args.score_zero_return else 1
    if args.action_risk:identity['checkpoint_caller']=0x6FB512
    if args.selection_score:identity['checkpoint_selection']=True
    if args.receive_low:identity['checkpoint_low_angle']=True
    if args.selection_phase4:identity['checkpoint_selection_phase4']=True
    if args.receive_mid_choice:identity['checkpoint_mid_phase']=True
    if args.strong_skill and not args.strong_complete:identity['checkpoint_strong']=True
    extended.with_suffix('.identity.json').write_text(json.dumps(identity,indent=2)+'\n')
    shutil.copyfile(prefix.with_suffix('.table.bin'),extended.with_suffix('.table.bin'))
    if prefix.with_suffix('.choice.json').exists():shutil.copyfile(prefix.with_suffix('.choice.json'),extended.with_suffix('.choice.json'))
    # There is no new live attachment in this continuation.
    extended.with_suffix('.cleanup.json').write_text(json.dumps(dict(restored=[],private_original=True,source_live_cleanup_sha256=digest(prefix.with_suffix('.cleanup.json'))),indent=2)+'\n')
    subprocess.run(['python3','tools/runtime_probe/prepare_loop_entry_replay.py',label],cwd=ROOT,check=True)
    checker=ROOT/'build/check-loop-prefix'
    subprocess.run(['/opt/homebrew/bin/odin','build','tools/check_loop_prefix','-o:none','-out:'+str(checker)],cwd=ROOT,check=True)
    command=[str(checker),str(extended.with_suffix('.corpus.bin')),str(extended.with_suffix('.table.bin')),str(extended.with_suffix('.rng.bin'))]
    mutations=[]
    if risk_locals is not None:
        locals_path=extended.with_suffix('.locals.bin');locals_path.write_bytes(risk_locals);command.append(str(locals_path))
    if dispatch_bytes and (args.choice_step or struct.unpack_from('<I',dispatch_bytes,4)[0]):
        dispatch_path=extended.with_suffix('.dispatch.bin')
        if not args.restart_rating_entry:dispatch_path.write_bytes(dispatch_bytes)
        command.append(str(dispatch_path))
    if args.choice_step:command.append(str(prefix.with_suffix('.choice.json')))
    checked=subprocess.run(command,cwd=ROOT,text=True,capture_output=True)
    if risk_locals is not None and checked.returncode==0:
        mutant=extended.with_suffix('.locals-mutant.bin')
        for j in range(6):
            changed=bytearray(risk_locals);changed[j*4]^=1;mutant.write_bytes(changed)
            bad=subprocess.run(command[:-1]+[str(mutant)],cwd=ROOT,text=True,capture_output=True)
            assert bad.returncode==3,(j,bad.stderr)
            mutations.append(dict(local=j,exit=bad.returncode))
        mutant.unlink()

    proof=extended.with_suffix('.instruction-proof.json');shutil.copyfile(ROOT/'build/loop-prefix-instruction-proof.json',proof)
    sources=[ROOT/'tools/runtime_probe/replay_loop_graph.py',ROOT/'tools/penalty_oracle/loop_prefix.c',ROOT/'tools/penalty_oracle/run_loop_prefix.py',ROOT/'tools/runtime_probe/prepare_loop_entry_replay.py',ROOT/'tools/check_loop_prefix/main.odin']
    for directory in ['match','geometry','numeric','random','records']:sources+=sorted((ROOT/'src/sim'/directory).glob('*.odin'))
    neighbor_rows=list(struct.iter_unpack('<III',dispatch_bytes[8:])) if args.neighbor_step else []
    neighbor_scored=next((v for at,size,v in neighbor_rows if at==0xff0),None)
    neighbor_flags=2+int(next(v for at,size,v in neighbor_rows if at==0x68)!=0) if args.neighbor_step and any(at==0x68 for at,size,v in neighbor_rows) else None
    selection_match=re.search(r'selection caller=([0-9a-f]+) actor=([0-9a-f]+) arg0=(\d+) arg1=(\d+)',result.stderr)
    selection_entry=dict(caller=selection_match[1].upper(),actor=selection_match[2].upper(),args=[int(selection_match[3]),int(selection_match[4])]) if selection_match else None
    report=dict(selection_entry=selection_entry,dispatch_local_count=local_count if args.dispatch_prefix else 0,neighbor_flags=neighbor_flags,neighbor_scored_cells=neighbor_scored,neighbor_baseline_observer_identical=observer_identical,sources_sha256={str(p.relative_to(ROOT)):digest(p) for p in sources},label=label,source_label=args.label,readonly_regions_checked=len(source.get('readonly_records',[])),choice_context_sha256=digest(prefix.with_suffix('.choice.json')) if args.choice_step else None,instruction_proof_sha256=digest(ROOT/'build/loop-prefix-instruction-proof.json'),oracle_sha256=digest(exe),first_risk_locals=list(struct.unpack('<6I',risk_locals)) if risk_locals else None,local_mutations_detected=mutations,input_provenance=source.get('provenance',{'kind':'single held live entry'}),source_input_sha256=digest(prefix.with_suffix('.input.json')),graph_sha256=digest(graph),output_sha256=digest(output),repeat_identical=True,live_prefix_rng=len(live_draws),ordered_rng=count,boundary=f'{boundary:08X}',requested_invocations=args.calls,actual_invocations=actual_attempts,completed_invocations=completed_calls,exit=checked.returncode,stdout=checked.stdout,stderr=checked.stderr,limitations=['Private original-code execution; see input_provenance. Composite states are synthetic, not live measurements.',f'{completed_calls} complete private root invocation(s); not live acceptance.' if boundary==0 else f'{completed_calls} complete private root invocation(s); final invocation stops at the reported boundary.'])
    (ROOT/f'research/experiments/{label}-result.json').write_text(json.dumps(report,indent=2)+'\n')
    print(checked.stdout+checked.stderr+result.stderr)
    raise SystemExit(checked.returncode)


if __name__=='__main__':main()
