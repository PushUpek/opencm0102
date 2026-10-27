#!/usr/bin/env python3
"""Continue the SAME frozen live entry in a private original-code process."""
import argparse
import importlib.util
import json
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
    args=parser.parse_args()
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
    assert {'angles','registry-base','grid-0','grid-1'}<=labels
    entry=source['entry'];assert entry['argument']&255==1
    graph_records=source['records']+source.get('readonly_records',[])
    data=bytearray(struct.pack('<7I',0x31474c43,len(graph_records),entry['match'],entry['cw'],entry['state'][0],(entry['state'][1]-0xAA2454)//4,entry['state'][2]))
    for record in graph_records:
        kind=int(record.get('module',False) or record['label'] in ['angles','registry-base','recovery-manager-global','recovery-count','recovery-current','recovery-scratch','recovery-initialized','recovery-statics','injury-classes'])
        data+=struct.pack('<3I',record['address'],record['size'],kind)+bytes.fromhex(record['hex'])
    graph=prefix.with_suffix('.graph.bin');graph.write_bytes(data)
    mode='--queue-run' if args.queue_run else '--action-severity' if args.action_severity else '--direction-entry' if args.direction_entry else '--position-entry' if args.position_entry else '--reaction'
    saved=sys.argv[:];sys.argv=['run_loop_prefix.py','--carrier-route' if args.carrier_route else '--uncontested-complete' if args.uncontested_complete else '--intercept-complete' if args.intercept_complete else '--intercept-reject' if args.intercept_reject else '--intercept-prefix' if args.intercept_prefix else '--strong-complete' if args.strong_complete else '--strong-skill' if args.strong_skill else '--receive-complete' if args.receive_complete else '--receive-return' if args.receive_return else '--receive-message' if args.receive_message else '--receive-owner' if args.receive_owner else '--receive-direction' if args.receive_direction else '--receive-risk' if args.receive_risk else '--receive-selected' if args.receive_selected else '--receive-admission' if args.receive_admission else '--receive-event' if args.receive_event else '--receive-score' if args.receive_score else '--receive-choice' if args.receive_choice else '--receive-prefix' if args.receive_prefix else '--root-arrival' if args.root_arrival else '--root-post' if args.root_post else '--dispatch-return' if args.dispatch_return else '--action-parent' if args.action_parent else '--action-return' if args.action_return else '--action-pending' if args.action_pending else '--action-scan-return' if args.action_scan_return else '--action-scan' if args.action_scan else '--action-ball' if args.action_ball else '--action-queue' if args.action_queue else '--action-message' if args.action_message else '--action-classify' if args.action_classify else '--special-gate' if args.special_gate else '--action-cost' if args.action_cost else '--action-correction' if args.action_correction else '--action-effects' if args.action_effects else '--risk-return' if args.risk_return else '--action-risk' if args.action_risk else '--selector-return' if args.selector_return else '--selector-gate' if args.selector_gate else '--selector-factor' if args.selector_factor else '--selector-init' if args.selector_init else '--accept-rank' if args.accept_rank else '--accept-score' if args.accept_score else '--accept-prefix' if args.accept_prefix else '--action-busy' if args.action_busy else '--action-call' if args.action_call else '--action-route' if args.action_route else '--pick-step' if args.pick_step else '--rank-step' if args.rank_step else '--late-random' if args.late_random else '--final-margin' if args.final_margin else '--direction-score' if args.direction_score else '--score-flags' if args.score_flags else '--score-gate' if args.score_gate else '--random-score' if args.random_score else '--neighbor-resolve' if args.neighbor_resolve else '--neighbor-step' if args.neighbor_step else '--neighbor-entry' if args.neighbor_entry else '--lane-step' if args.lane_step else '--post-keeper' if args.post_keeper else '--keeper-step' if args.keeper_step else '--normal-step' if args.normal_step else '--late-step' if args.late_step else '--distance-step' if args.distance_step else '--score-margin' if args.score_margin else '--action-score' if args.action_score else '--tactic-step' if args.tactic_step else '--choice-step' if args.choice_step else '--pressure-step' if args.pressure_step else '--dispatch-prefix' if args.dispatch_prefix else '--selected-complete' if args.selected_complete else '--selected-prefix' if args.selected_prefix else '--movement-complete' if args.movement_complete else '--movement-prefix' if args.movement_prefix else '--action-selection' if args.action_selection else '--first-risk' if args.first_risk else mode]
    spec=importlib.util.spec_from_file_location('loop_oracle',ROOT/'tools/penalty_oracle/run_loop_prefix.py')
    module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module);module.prepare();sys.argv=saved
    exe=ROOT/'build/loop-graph-oracle.exe'
    subprocess.run([CC,'-O0','-Wall','-Wextra','-Werror','-Wno-misleading-indentation',
        '-DFULL_CONDITION','-DQUEUE_PREP','-DNEAREST_PREP','-DLINKS_PREP','-DCANDIDATE_FULL','-DREACTION_PREFIX','-DREPLAY_GRAPH',*(['-DPOSITION_ENTRY'] if mode!='--reaction' else []),*(['-DPOSITION_NEIGHBOR','-DDIRECTION_ENTRY'] if args.direction_entry or args.action_severity or args.queue_run else []),*(['-DACTION_SEVERITY'] if args.action_severity or args.queue_run else []),*(['-DQUEUE_RUN'] if args.queue_run else []),
        *(['-DFIRST_RISK'] if args.first_risk else []),*(['-DACTION_SELECTION'] if args.action_selection else []),*(['-DMOVEMENT_PREFIX'] if args.movement_prefix else []),*(['-DMOVEMENT_COMPLETE'] if args.movement_complete else []),*(['-DSELECTED_PREFIX'] if args.selected_prefix else []),*(['-DSELECTED_COMPLETE'] if args.selected_complete else []),*(['-DDISPATCH_PREFIX'] if args.dispatch_prefix else []),*(['-DPRESSURE_STEP'] if args.pressure_step else []),*(['-DCHOICE_STEP'] if args.choice_step else []),*(['-DTACTIC_STEP'] if args.tactic_step else []),*(['-DACTION_SCORE'] if args.action_score else []),*(['-DSCORE_MARGIN'] if args.score_margin else []),*(['-DDISTANCE_STEP'] if args.distance_step else []),*(['-DLATE_STEP'] if args.late_step else []),*(['-DNORMAL_STEP'] if args.normal_step else []),*(['-DKEEPER_STEP'] if args.keeper_step else []),*(['-DPOST_KEEPER'] if args.post_keeper else []),*(['-DLANE_STEP'] if args.lane_step else []),*(['-DNEIGHBOR_ENTRY'] if args.neighbor_entry else []),*(['-DNEIGHBOR_STEP'] if args.neighbor_step else []),*(['-DNEIGHBOR_RESOLVE'] if args.neighbor_resolve else []),*(['-DRANDOM_SCORE'] if args.random_score else []),*(['-DSCORE_GATE'] if args.score_gate else []),*(['-DSCORE_FLAGS'] if args.score_flags else []),*(['-DDIRECTION_SCORE'] if args.direction_score else []),*(['-DFINAL_MARGIN'] if args.final_margin else []),*(['-DLATE_RANDOM'] if args.late_random else []),*(['-DRANK_STEP'] if args.rank_step else []),*(['-DPICK_STEP'] if args.pick_step else []),*(['-DACTION_ROUTE'] if args.action_route else []),*(['-DACTION_CALL'] if args.action_call else []),*(['-DACTION_BUSY'] if args.action_busy else []),*(['-DACCEPT_PREFIX'] if args.accept_prefix else []),*(['-DACCEPT_SCORE'] if args.accept_score else []),*(['-DACCEPT_RANK'] if args.accept_rank else []),*(['-DSELECTOR_INIT'] if args.selector_init else []),*(['-DSELECTOR_FACTOR'] if args.selector_factor else []),*(['-DSELECTOR_GATE'] if args.selector_gate else []),*(['-DSELECTOR_RETURN'] if args.selector_return else []),*(['-DACTION_RISK'] if args.action_risk else []),*(['-DRISK_RETURN'] if args.risk_return else []),*(['-DACTION_EFFECTS'] if args.action_effects else []),*(['-DACTION_CORRECTION'] if args.action_correction else []),*(['-DACTION_COST'] if args.action_cost else []),*(['-DSPECIAL_GATE'] if args.special_gate else []),*(['-DACTION_CLASSIFY'] if args.action_classify else []),*(['-DACTION_MESSAGE'] if args.action_message else []),*(['-DACTION_QUEUE'] if args.action_queue else []),*(['-DACTION_BALL'] if args.action_ball else []),*(['-DACTION_SCAN'] if args.action_scan else []),*(['-DACTION_SCAN_RETURN'] if args.action_scan_return else []),*(['-DACTION_PENDING'] if args.action_pending else []),*(['-DACTION_RETURN'] if args.action_return else []),*(['-DACTION_PARENT'] if args.action_parent else []),*(['-DDISPATCH_RETURN'] if args.dispatch_return else []),*(['-DROOT_POST'] if args.root_post else []),*(['-DROOT_ARRIVAL'] if args.root_arrival else []),*(['-DRECEIVE_PREFIX'] if args.receive_prefix else []),*(['-DRECEIVE_CHOICE'] if args.receive_choice else []),*(['-DRECEIVE_SCORE'] if args.receive_score else []),*(['-DRECEIVE_EVENT'] if args.receive_event else []),*(['-DRECEIVE_ADMISSION'] if args.receive_admission else []),*(['-DRECEIVE_SELECTED'] if args.receive_selected else []),*(['-DRECEIVE_RISK'] if args.receive_risk else []),*(['-DRECEIVE_DIRECTION'] if args.receive_direction else []),*(['-DRECEIVE_OWNER'] if args.receive_owner else []),*(['-DRECEIVE_MESSAGE'] if args.receive_message else []),*(['-DRECEIVE_RETURN'] if args.receive_return else []),*(['-DRECEIVE_COMPLETE'] if args.receive_complete else []),*(['-DSTRONG_SKILL'] if args.strong_skill else []),*(['-DSTRONG_COMPLETE'] if args.strong_complete else []),*(['-DINTERCEPT_PREFIX'] if args.intercept_prefix else []),*(['-DINTERCEPT_REJECT'] if args.intercept_reject else []),*(['-DINTERCEPT_COMPLETE'] if args.intercept_complete else []),*(['-DUNCONTESTED_COMPLETE'] if args.uncontested_complete else []),*(['-DCARRIER_ROUTE'] if args.carrier_route else []),'-Ibuild','-Wl,--image-base,0x10000000','-Wl,--disable-dynamicbase','tools/penalty_oracle/loop_prefix.c','-o',str(exe)],cwd=ROOT,check=True)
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
        observed_rows=[row for row in struct.iter_unpack('<III',raw[pos+8:]) if row[0]<0xff0 and not (args.risk_return and 0xf60<=row[0]<0xf98)]
        assert baseline_rows==observed_rows and len(baseline_rows)==baseline_header[1], 'neighbor observer changed initialized frame'
        observer_identical=True
    dispatch_bytes=raw[pos:] if args.dispatch_prefix else None
    if args.dispatch_prefix:
        magic,local_count=struct.unpack_from('<II',dispatch_bytes)
        assert magic==0x31474c44 and len(dispatch_bytes)==8+12*local_count
        if args.neighbor_resolve and boundary!=0:
            # The established carrier-movement guard predates caller ABI capture.
            assert local_count>0 or (args.uncontested_complete and boundary==0x6F0CCF), 'missing dispatch diagnostics'
        pos=len(raw)
    assert pos==len(raw)
    # The observed live prefix must be an exact beginning of this continuation.
    live=[json.loads(line) for line in prefix.with_suffix('.jsonl').read_text().splitlines()]
    live_draws=[e for e in live if e['event']=='rng']
    assert events[:len(live_draws)]==live_draws
    label=args.label+('-carrier-route' if args.carrier_route else '-uncontested-complete' if args.uncontested_complete else '-intercept-complete' if args.intercept_complete else '-intercept-reject' if args.intercept_reject else '-intercept-prefix' if args.intercept_prefix else '-strong-complete' if args.strong_complete else '-strong-skill' if args.strong_skill else '-receive-complete' if args.receive_complete else '-receive-return' if args.receive_return else '-receive-message' if args.receive_message else '-receive-owner' if args.receive_owner else '-receive-direction' if args.receive_direction else '-receive-risk' if args.receive_risk else '-receive-selected' if args.receive_selected else '-receive-admission' if args.receive_admission else '-receive-event' if args.receive_event else '-receive-score' if args.receive_score else '-receive-choice' if args.receive_choice else '-receive-prefix' if args.receive_prefix else '-root-arrival' if args.root_arrival else '-root-post' if args.root_post else '-dispatch-return' if args.dispatch_return else '-action-parent' if args.action_parent else '-action-return' if args.action_return else '-action-pending' if args.action_pending else '-action-scan-return' if args.action_scan_return else '-action-scan' if args.action_scan else '-action-ball' if args.action_ball else '-action-queue' if args.action_queue else '-action-message' if args.action_message else '-action-classify' if args.action_classify else '-special-gate' if args.special_gate else '-action-cost' if args.action_cost else '-action-correction' if args.action_correction else '-action-effects' if args.action_effects else '-risk-return' if args.risk_return else '-action-risk' if args.action_risk else '-selector-return' if args.selector_return else '-selector-gate' if args.selector_gate else '-selector-factor' if args.selector_factor else '-selector-init' if args.selector_init else '-accept-rank' if args.accept_rank else '-accept-score' if args.accept_score else '-accept-prefix' if args.accept_prefix else '-action-busy' if args.action_busy else '-action-call' if args.action_call else '-action-route' if args.action_route else '-pick-step' if args.pick_step else '-rank-step' if args.rank_step else '-late-random' if args.late_random else '-final-margin' if args.final_margin else '-direction-score' if args.direction_score else '-score-flags' if args.score_flags else '-score-gate' if args.score_gate else '-random-score' if args.random_score else '-neighbor-resolve' if args.neighbor_resolve else '-neighbor-step' if args.neighbor_step else '-neighbor-entry' if args.neighbor_entry else '-lane-step' if args.lane_step else '-post-keeper' if args.post_keeper else '-keeper-step' if args.keeper_step else '-normal-step' if args.normal_step else '-late-step' if args.late_step else '-distance-step' if args.distance_step else '-score-margin' if args.score_margin else '-action-score' if args.action_score else '-tactic-step' if args.tactic_step else '-choice-step' if args.choice_step else '-pressure-step' if args.pressure_step else '-dispatch-prefix' if args.dispatch_prefix else '-selected-complete' if args.selected_complete else '-selected-prefix' if args.selected_prefix else '-movement-complete' if args.movement_complete else '-movement' if args.movement_prefix else '-action-selection' if args.action_selection else '-first-risk' if args.first_risk else '-queue' if args.queue_run else '-severity' if args.action_severity else '-direction' if args.direction_entry else '-position' if args.position_entry else '-reaction')
    if args.calls>1:label+=f'-calls{args.calls}'
    extended=ROOT/'build'/label
    extended.with_suffix('.input.json').write_text(json.dumps(source,separators=(',',':'))+'\n')
    extended.with_suffix('.output.json').write_text(json.dumps(dict(entry=dict(entry,state=[crt,0xAA2454+index*4,bias]),records=after),separators=(',',':'))+'\n')
    extended.with_suffix('.jsonl').write_text(''.join(json.dumps(e)+'\n' for e in events+[dict(event='finished',error=0,draws=count)]))
    identity=json.loads(prefix.with_suffix('.identity.json').read_text());identity.update(endpoint=boundary,continuation='private original-code process',source_label=args.label,loop_attempts=actual_attempts,completed_invocations=completed_calls)
    if args.action_risk:identity['checkpoint_caller']=0x6FB512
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
        dispatch_path=extended.with_suffix('.dispatch.bin');dispatch_path.write_bytes(dispatch_bytes);command.append(str(dispatch_path))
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
    report=dict(dispatch_local_count=local_count if args.dispatch_prefix else 0,neighbor_flags=neighbor_flags,neighbor_scored_cells=neighbor_scored,neighbor_baseline_observer_identical=observer_identical,sources_sha256={str(p.relative_to(ROOT)):digest(p) for p in sources},label=label,source_label=args.label,readonly_regions_checked=len(source.get('readonly_records',[])),choice_context_sha256=digest(prefix.with_suffix('.choice.json')) if args.choice_step else None,instruction_proof_sha256=digest(ROOT/'build/loop-prefix-instruction-proof.json'),oracle_sha256=digest(exe),first_risk_locals=list(struct.unpack('<6I',risk_locals)) if risk_locals else None,local_mutations_detected=mutations,input_provenance=source.get('provenance',{'kind':'single held live entry'}),source_input_sha256=digest(prefix.with_suffix('.input.json')),graph_sha256=digest(graph),output_sha256=digest(output),repeat_identical=True,live_prefix_rng=len(live_draws),ordered_rng=count,boundary=f'{boundary:08X}',requested_invocations=args.calls,actual_invocations=actual_attempts,completed_invocations=completed_calls,exit=checked.returncode,stdout=checked.stdout,stderr=checked.stderr,limitations=['Private original-code execution; see input_provenance. Composite states are synthetic, not live measurements.',f'{completed_calls} complete private root invocation(s); not live acceptance.' if boundary==0 else f'{completed_calls} complete private root invocation(s); final invocation stops at the reported boundary.'])
    (ROOT/f'research/experiments/{label}-result.json').write_text(json.dumps(report,indent=2)+'\n')
    print(checked.stdout+checked.stderr+result.stderr)
    raise SystemExit(checked.returncode)


if __name__=='__main__':main()
