ODIN ?= $(shell command -v odin 2>/dev/null || echo /opt/homebrew/bin/odin)
PYTHON ?= python3
BUNDLE_VERSION ?= 1.0.0

PACKAGES = src/platform/vfs src/sim/db src/sim/geometry src/sim/numeric src/sim/penalty src/sim/random \
           src/sim/records src/sim/match src/sim/day src/sim/season src/sim/save src/legacy/date src/legacy/db src/legacy/iso src/legacy/match src/legacy/tactics

.PHONY: audit audit-all audit-known-red restore-corpora pack-corpora check check-wasm web web-serve extract-iso annotations install-hooks \
        fixture state slice clock clock-advance loop-control period period-step period-scores candidate dispatch-first dispatch-second dispatch-third dispatch-tail dispatch-state dispatch-case2 dispatch-case3 dispatch-case4 dispatch-case5 dispatch-case6 dispatch-case7 dispatch-case8 dispatch-default cleanup-entry pass-target pass-validity path-distance choice-angle match-tables table-distance player-side ball-cell tactic-cell tactic-side tactic-lookup boundary-reaction selection-trigger boundary-event boundary-effect player-lookup team-stats period-reset role tactic-resolve default-predicates last-event default-prologue action-result action-follow action-chain candidate-gate loop-helpers extreme-players player-list ball-adjust off-ball difficulty energy selection-helpers grid-move attempt-roll best-player find-role-player selection-entry set-carrier selection-helpers2 accumulate selection-entry2 nearest-player arena-state neighbor-arena selection-tail selection-target selection-effort selection-y position-chain selection-payload live-clock-jsonl accept-ball active-queue queue-walk group-pressure group-pressure-arena ball-out ball-out-apply ball-place apply-ball-place ball-place-rng ball-after-action ball-jitter ball-jitter-rng ball-jitter-place ball-player-loop ball-player-loop-rng ball-full ball-full-rng ball-fixture ball-full-fixture player-busy apply-player-loop penalty-prefix penalty-fixture carrier-release commentary-gate trace-selftest trace-compare

audit:
	$(PYTHON) tools/audit/run_checks.py --profile core --hash

audit-all:
	$(PYTHON) tools/audit/run_checks.py --profile all --hash

audit-known-red:
	$(PYTHON) tools/audit/run_checks.py --profile known-red --hash

restore-corpora:
	$(PYTHON) tools/audit/corpora.py restore

pack-corpora:
	$(PYTHON) tools/audit/corpora.py pack

check:
	@set -e; for p in $(PACKAGES); do echo "odin check $$p"; $(ODIN) check $$p -no-entry-point; done
	@echo "odin check src/app"
	@$(ODIN) check src/app

app:
	mkdir -p build
	$(ODIN) build src/app -o:speed -out:build/opencm0102

extract-iso:
	mkdir -p build
	$(ODIN) build tools/extract_iso -o:speed -out:build/cm0102-extract

check-wasm:
	@echo "odin check src/platform/vfs (js_wasm32)"
	@$(ODIN) check src/platform/vfs -target:js_wasm32 -no-entry-point
	@echo "odin check src/app (js_wasm32)"
	@$(ODIN) check src/app -target:js_wasm32 -no-entry-point

web:
	ODIN="$(ODIN)" ./tools/build_web.sh

web-serve:
	@echo "Serving build/web at http://localhost:8080"
	$(PYTHON) -m http.server -d build/web 8080

annotations:
	$(PYTHON) tools/ghidra/apply_annotations.py --dry-run

install-hooks:
	git config core.hooksPath tools/audit/hooks
	@echo "hooks installed: tools/audit/hooks/pre-commit"

fixture:
	$(PYTHON) tools/match_fixture/extract.py --corpus build/evidence-g0/decision-follow-seed0-pass-f178.bin --case 20

state:
	$(ODIN) run tools/run_match_state -o:speed -- build/fixtures/match-snapshot-v1.bin build/random-table.bin

slice:
	mkdir -p build/traces
	$(ODIN) run tools/run_match_slice -o:speed -- build/fixtures/match-snapshot-v1.bin build/random-table.bin build/traces/slice-v1.jsonl research/experiments/g1-slice-result.json

trace-selftest:
	$(PYTHON) tools/trace/compare_trace.py --selftest

trace-compare:
	$(PYTHON) tools/trace/compare_trace.py build/traces/slice-v1.jsonl build/traces/slice-v1.jsonl --until-first-unported

clock:
	$(ODIN) run tools/check_clock -o:speed
	$(ODIN) run tools/run_match_clock -o:speed -- build/fixtures/match-snapshot-v1.bin build/random-table.bin research/experiments/g2-clock-result.json

period:
	$(ODIN) run tools/check_period -o:speed -- research/experiments/g2-period-result.json

period-step:
	$(ODIN) run tools/check_match_period_step -o:speed -- build/fixtures/match-snapshot-v1.bin build/random-table.bin

clock-advance:
	$(ODIN) run tools/check_clock_advance -o:speed

candidate:
	$(ODIN) run tools/check_candidate_eligible -o:speed

dispatch-first:
	$(ODIN) run tools/check_dispatch_first -o:speed

commentary-gate:
	$(ODIN) run tools/check_commentary_gate -o:speed

dispatch-second:
	$(ODIN) run tools/check_dispatch_second -o:speed

dispatch-third:
	$(ODIN) run tools/check_dispatch_third -o:speed

dispatch-tail:
	$(ODIN) run tools/check_dispatch_tail -o:speed

active-queue:
	$(ODIN) run tools/check_active_queue -o:speed

queue-walk:
	$(ODIN) run tools/check_queue_walk -o:speed

ball-out:
	$(ODIN) run tools/check_ball_out -o:speed

carrier-release:
	$(ODIN) run tools/check_carrier_release -o:speed

ball-out-apply:
	$(ODIN) run tools/check_apply_ball_out -o:speed

ball-place:
	$(ODIN) run tools/check_ball_place -o:speed

ball-after-action:
	$(ODIN) run tools/check_ball_after_action -o:speed

ball-jitter:
	$(ODIN) run tools/check_ball_jitter -o:speed

ball-jitter-place:
	$(ODIN) run tools/check_ball_jitter_place -o:speed

ball-player-loop:
	$(ODIN) run tools/check_ball_player_loop -o:speed

ball-full:
	$(ODIN) run tools/check_ball_full -o:speed

ball-jitter-rng:
	$(ODIN) run tools/check_ball_jitter_rng -o:speed

ball-place-rng:
	$(ODIN) run tools/check_ball_place_rng -o:speed

ball-player-loop-rng:
	$(ODIN) run tools/check_ball_player_loop_rng -o:speed

player-busy:
	$(ODIN) run tools/check_player_busy -o:speed

apply-player-loop:
	$(ODIN) run tools/check_apply_player_loop -o:speed

ball-full-rng:
	$(ODIN) run tools/check_ball_full_rng -o:speed

ball-fixture:
	$(ODIN) run tools/run_match_ball -o:speed -- build/fixtures/match-snapshot-v1.bin build/random-table.bin

ball-full-fixture:
	$(ODIN) run tools/run_match_full -o:speed -- build/fixtures/match-snapshot-v1.bin build/random-table.bin

period-scores:
	$(ODIN) run tools/check_period_scores -o:speed

group-pressure:
	$(ODIN) run tools/check_group_pressure -o:speed

group-pressure-arena:
	$(ODIN) run tools/check_group_pressure_arena -o:speed

penalty-prefix:
	$(ODIN) run tools/check_penalty_prefix -o:speed

penalty-fixture:
	$(ODIN) run tools/run_match_penalty -o:speed -- build/fixtures/match-snapshot-v1.bin build/random-table.bin

apply-ball-place:
	$(ODIN) run tools/check_apply_ball_place -o:speed

dispatch-case3:
	$(ODIN) run tools/check_dispatch_case3 -o:speed

dispatch-case4:
	$(ODIN) run tools/check_dispatch_case4 -o:speed

dispatch-case7:
	$(ODIN) run tools/check_dispatch_case7 -o:speed

dispatch-case2:
	$(ODIN) run tools/check_dispatch_case2 -o:speed

dispatch-case5:
	$(ODIN) run tools/check_dispatch_case5 -o:speed

dispatch-case6:
	$(ODIN) run tools/check_dispatch_case6 -o:speed

dispatch-state:
	$(ODIN) run tools/check_dispatch_state -o:speed

dispatch-case8:
	$(ODIN) run tools/check_dispatch_case8 -o:speed

dispatch-default:
	$(ODIN) run tools/check_dispatch_default -o:speed

cleanup-entry:
	$(ODIN) run tools/check_cleanup_entry -o:speed

pass-target:
	$(ODIN) run tools/check_pass_target -o:speed

pass-validity:
	$(ODIN) run tools/check_pass_validity -o:speed

loop-control:
	$(ODIN) run tools/check_loop_control -o:speed

accept-ball:
	$(ODIN) run tools/check_accept_ball -o:speed

path-distance:
	$(ODIN) run tools/check_path_distance -o:speed

choice-angle:
	$(ODIN) run tools/check_choice_angle -o:speed

match-tables:
	$(ODIN) run tools/check_match_tables -o:speed

table-distance:
	$(ODIN) run tools/check_table_distance -o:speed

player-side:
	$(ODIN) run tools/check_player_side -o:speed

ball-cell:
	$(ODIN) run tools/check_ball_cell -o:speed

tactic-cell:
	$(ODIN) run tools/check_tactic_cell -o:speed

tactic-side:
	$(ODIN) run tools/check_tactic_side -o:speed

tactic-lookup:
	$(ODIN) run tools/check_tactic_lookup -o:speed

boundary-reaction:
	$(ODIN) run tools/check_boundary_reaction -o:speed

selection-trigger:
	$(ODIN) run tools/check_selection_trigger -o:speed

boundary-event:
	$(ODIN) run tools/check_boundary_event -o:speed

boundary-effect:
	$(ODIN) run tools/check_boundary_effect -o:speed

player-lookup:
	$(ODIN) run tools/check_player_lookup -o:speed

team-stats:
	$(ODIN) run tools/check_team_stats -o:speed

period-reset:
	$(ODIN) run tools/check_period_reset -o:speed

role:
	$(ODIN) run tools/check_role -o:speed

tactic-resolve:
	$(ODIN) run tools/check_tactic_resolve -o:speed

default-predicates:
	$(ODIN) run tools/check_default_predicates -o:speed

last-event:
	$(ODIN) run tools/check_last_event -o:speed

default-prologue:
	$(ODIN) run tools/check_default_prologue -o:speed

action-result:
	$(ODIN) run tools/check_action_result -o:speed

action-follow:
	$(ODIN) run tools/check_action_follow -o:speed

action-chain:
	$(ODIN) run tools/check_action_chain -o:speed

candidate-gate:
	$(ODIN) run tools/check_candidate_gate -o:speed

loop-helpers:
	$(ODIN) run tools/check_loop_helpers -o:speed

extreme-players:
	$(ODIN) run tools/check_extreme_players -o:speed

player-list:
	$(ODIN) run tools/check_player_list -o:speed

ball-adjust:
	$(ODIN) run tools/check_ball_adjust -o:speed

off-ball:
	$(ODIN) run tools/check_off_ball -o:speed

difficulty:
	$(ODIN) run tools/check_difficulty -o:speed

energy:
	$(ODIN) run tools/check_energy -o:speed

selection-helpers:
	$(ODIN) run tools/check_selection_helpers -o:speed

grid-move:
	$(ODIN) run tools/check_grid_move -o:speed

attempt-roll:
	$(ODIN) run tools/check_attempt_roll -o:speed

best-player:
	$(ODIN) run tools/check_best_player -o:speed

find-role-player:
	$(ODIN) run tools/check_find_role_player -o:speed

selection-entry:
	$(ODIN) run tools/check_selection_entry -o:speed

set-carrier:
	$(ODIN) run tools/check_set_carrier -o:speed

selection-helpers2:
	$(ODIN) run tools/check_selection_helpers2 -o:speed

accumulate:
	$(ODIN) run tools/check_accumulate -o:speed

selection-entry2:
	$(ODIN) run tools/check_selection_entry2 -o:speed

nearest-player:
	$(ODIN) run tools/check_nearest_player -o:speed

arena-state:
	$(ODIN) run tools/check_arena_state -o:speed

neighbor-arena:
	$(ODIN) run tools/check_neighbor_arena -o:speed

selection-tail:
	$(ODIN) run tools/check_selection_tail -o:speed

selection-target:
	$(ODIN) run tools/check_selection_target -o:speed

selection-effort:
	$(ODIN) run tools/check_selection_effort -o:speed

selection-y:
	$(ODIN) run tools/check_selection_y -o:speed

position-chain:
	$(ODIN) run tools/check_position_chain -o:speed

selection-payload:
	$(ODIN) run tools/check_selection_payload -o:speed

action-rolls:
	$(ODIN) run tools/check_action_rolls -o:speed

action-risk-scale:
	$(ODIN) run tools/check_action_risk_scale -o:speed

action-risk-modifier:
	$(ODIN) run tools/check_action_risk_modifier -o:speed

action-risk-player:
	$(ODIN) run tools/check_action_risk_player -o:speed

role-slots:
	$(ODIN) run tools/check_role_slots -o:speed

role-pair-indices:
	$(ODIN) run tools/check_role_pair_indices -o:speed

find-role-match:
	$(ODIN) run tools/check_find_role_match -o:speed

y-bounds:
	$(ODIN) run tools/check_y_bounds -o:speed

condition-prefix:
	$(ODIN) run tools/check_condition_prefix -o:speed

scale-energy:
	$(ODIN) run tools/check_scale_energy -o:speed

step-attempts:
	$(ODIN) run tools/check_step_attempts -o:speed

attempt2-effects:
	$(ODIN) run tools/check_attempt2_effects -o:speed

attempt34-effects:
	$(ODIN) run tools/check_attempt34_effects -o:speed

resolve-attempt:
	$(ODIN) run tools/check_resolve_attempt -o:speed

pull-players:
	$(ODIN) run tools/check_pull_players -o:speed

final-commentary:
	$(ODIN) run tools/check_final_commentary -o:speed

queue-entry:
	$(ODIN) run tools/check_queue_entry -o:speed

emit-action:
	$(ODIN) run tools/check_emit_action -o:speed

live-clock-jsonl:
	python3 tools/check_live_clock_jsonl.py

units55:
	$(ODIN) run tools/run_units_55 -- build/fixtures/match-snapshot-v1.bin build/random-table.bin build/units55.json

.PHONY: loop-prefix loop-oracle loop-condition loop-queue loop-nearest loop-live
loop-prefix:
	$(PYTHON) tools/audit/run_checks.py --only loop_prefix --hash

loop-oracle:
	$(PYTHON) tools/penalty_oracle/run_loop_prefix.py

loop-condition:
	$(PYTHON) tools/penalty_oracle/run_loop_prefix.py --condition

loop-queue:
	$(PYTHON) tools/penalty_oracle/run_loop_prefix.py --queue

loop-nearest:
	$(PYTHON) tools/penalty_oracle/run_loop_prefix.py --nearest

loop-live:
	$(PYTHON) tools/runtime_probe/check_loop_entry_capture.py loop-live-20261026

.PHONY: loop-linked-oracle loop-linked-live loop-linked-replay loop-recovery-fixture
loop-linked-oracle:
	$(PYTHON) tools/penalty_oracle/run_loop_prefix.py --queue-run

loop-linked-live:
	$(PYTHON) tools/runtime_probe/check_loop_entry_capture.py loop-full-links-live-20261026

loop-linked-replay:
	$(PYTHON) tools/runtime_probe/replay_loop_graph.py loop-full-links-live-20261026 --queue-run

# Explicitly synthetic integration fixture, never an additional live result.
loop-recovery-fixture:
	$(PYTHON) tools/runtime_probe/prepare_loop_recovery_composite.py loop-full-links-live-20261026 loop-recovery2-live-20261026 loop-recovery-composite-20261026
	$(PYTHON) tools/runtime_probe/replay_loop_graph.py loop-recovery-composite-20261026 --first-risk

.PHONY: loop-restore bundle
loop-restore:
	$(PYTHON) tools/runtime_probe/restore_loop_scenarios.py

bundle: app
	rm -rf build/OpenCM0102.app
	mkdir -p build/OpenCM0102.app/Contents/MacOS build/OpenCM0102.app/Contents/Resources
	cp build/opencm0102 build/OpenCM0102.app/Contents/MacOS/opencm0102
	printf '<?xml version="1.0" encoding="UTF-8"?>\n<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">\n<plist version="1.0">\n<dict>\n  <key>CFBundleName</key><string>OpenCM0102</string>\n  <key>CFBundleDisplayName</key><string>OpenCM 01/02</string>\n  <key>CFBundleIdentifier</key><string>org.opencm0102.app</string>\n  <key>CFBundleShortVersionString</key><string>$(BUNDLE_VERSION)</string>\n  <key>CFBundleVersion</key><string>$(BUNDLE_VERSION)</string>\n  <key>CFBundleExecutable</key><string>opencm0102</string>\n  <key>CFBundlePackageType</key><string>APPL</string>\n  <key>NSHighResolutionCapable</key><true/>\n</dict>\n</plist>\n' > build/OpenCM0102.app/Contents/Info.plist
	@echo "Built macOS app bundle: build/OpenCM0102.app"
