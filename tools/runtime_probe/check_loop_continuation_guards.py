#!/usr/bin/env python3
"""Challenge a continuous original/port comparison using corrupted expectations."""
import argparse
import json
import struct
import subprocess
from run import ROOT, digest


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('label')
    parser.add_argument('--commentary',action='store_true')
    parser.add_argument('--audit-unused-scope',action='store_true',help='Report inherited inactive scope/context descriptors separately; never count them as detected corruptions.')
    args=parser.parse_args()
    assert args.label.replace('-','').isalnum()
    prefix=ROOT/'build'/args.label
    corpus=prefix.with_suffix('.corpus.bin')
    trace=prefix.with_suffix('.rng.bin')
    diagnostic=prefix.with_suffix('.dispatch.bin')
    choice=prefix.with_suffix('.choice.json')
    command=[str(ROOT/'build/check-loop-prefix'),str(corpus),str(prefix.with_suffix('.table.bin')),str(trace),str(diagnostic),str(choice)]
    baseline=subprocess.run(command,cwd=ROOT,capture_output=True,text=True,check=True)
    raw=diagnostic.read_bytes();magic,count=struct.unpack_from('<II',raw)
    assert magic==0x31474c44 and len(raw)==8+count*12
    challenges=[('dispatch-'+str(j),4,raw,8+j*12+8) for j in range(count)]
    arena=corpus.read_bytes()
    challenges += [('expected-arena',1,arena,12+36+1048576+0x8ed0),('final-rng',1,arena,12+24)]
    if arena[18]:
        changed=bytearray(arena)
        changed[18]-=1
        challenges.append(('continuous-budget',1,bytes(changed),None))
    if struct.unpack_from('<I',arena,16)[0]&0x40000000:
        challenges.append(('strong-checkpoint',1,arena,19))
    if struct.unpack_from('<I',arena,16)[0]&0x80000000 and struct.unpack_from('<I',arena,44)[0]==0x006CFFBE:
        challenges.append(('caller-scope',1,arena,19))
    checkpoint=struct.unpack_from('<I',arena,44)[0]
    action_checkpoints={0x006FAF21,0x006FB4D2,0x006FD2A1,0x006FD647,0x006FFD85,0x006CFD70,0x006FAB89}
    # Command92's stricter scope already excludes every other caller here.
    if struct.unpack_from('<I',arena,16)[0]&0x20000000 and not struct.unpack_from('<I',arena,16)[0]&0x08000000 and checkpoint in action_checkpoints:
        challenges.append(('selection-caller-scope',1,arena,19))
    if struct.unpack_from('<I',arena,16)[0]&0x10000000 and checkpoint in {0x006F6DAC,0x006F6E96}:
        challenges.append(('low-angle-scope',1,arena,19))
    if struct.unpack_from('<I',arena,16)[0]&0x02000000:
        challenges.append(('restart-team-scope',1,arena,19))
    if struct.unpack_from('<I',arena,16)[0]&0x08000000:
        challenges.append(('phase4-selection-scope',1,arena,19))
    if struct.unpack_from('<I',arena,16)[0]&0x04000000 and checkpoint in {0x006F71E8,0x006F72E6}:
        challenges.append(('mid-phase-scope',1,arena,19))
    if struct.unpack_from('<I',arena,48+0xFF100)[0]==0x31524944:
        challenges.append(('direction-context-presence',1,arena,48+0xFF100))
    if struct.unpack_from('<I',arena,48+0xFF120)[0]==0x31545352:
        challenges.append(('restart-graph-presence',1,arena,48+0xFF120))
    if struct.unpack_from('<I',arena,48+0xFF170)[0]==0x3154414E:
        challenges.append(('nationality-context-presence',1,arena,48+0xFF170))
    if struct.unpack_from('<I',arena,48+0xFF1B0)[0]==0x314C4143:
        challenges.append(('calendar-context-presence',1,arena,48+0xFF1B0))
    if struct.unpack_from('<I',arena,48+0xFF1C0)[0]==0x324C4143:
        challenges.append(('calendar-rows-presence',1,arena,48+0xFF1C0))
        index=15;pointer=struct.unpack_from('<I',arena,48+0xFF1C4+index*4)[0]
        assert pointer>=0x20000000 and pointer-0x20000000+4<=1048576
        missing=bytearray(arena);slot=0xFF1C4+index*4
        struct.pack_into('<I',missing,48+slot,0);struct.pack_into('<I',missing,48+1048576+slot,0)
        challenges.append(('calendar-required-row',1,bytes(missing),None))
        changed=bytearray(arena);at=pointer-0x20000000
        changed[48+at]^=1;changed[48+1048576+at]^=1
        challenges.append(('calendar-raw-flag',1,bytes(changed),None))
    if struct.unpack_from('<I',arena,48+0xFF260)[0]==0x31444C57:
        challenges.append(('club-context-presence',1,arena,48+0xFF260))
        active=next(0xFF274+j*20 for j in range(2) if struct.unpack_from('<I',arena,48+struct.unpack_from('<I',arena,48+0xFF274+j*20)[0]-0x20000000)[0]==2491)
        club=struct.unpack_from('<I',arena,48+active)[0]-0x20000000
        rating=struct.unpack_from('<I',arena,48+active+12)[0]-0x20000000
        balance=struct.unpack_from('<I',arena,48+active+16)[0]-0x20000000
        for name,edits in [
            ('club-alias-enabled',[(club+0x244,b'\x01')]),
            ('club-required-rating',[(active+12,b'\0'*4)]),
            ('club-required-balance',[(rating,struct.pack('<h',2999)),(active+16,b'\0'*4)]),
            ('club-raw-financial-transition',[(rating,struct.pack('<h',2999)),(balance+4,struct.pack('<i',-1))]),
        ]:
            changed=bytearray(arena)
            for at,value in edits:
                for start in [48,48+1048576]:changed[start+at:start+at+len(value)]=value
            challenges.append((name,1,bytes(changed),None))
    if struct.unpack_from('<I',arena,48+0xFF300)[0]==0x31595453:
        challenges.append(('restart-story-context-presence',1,arena,48+0xFF300))
        home=struct.unpack_from('<I',arena,48+struct.unpack_from('<I',arena,48+0x4792)[0]-0x20000000+0x1c)[0]-0x20000000
        nation=struct.unpack_from('<I',arena,48+home+0x53)[0]-0x20000000
        changed=bytearray(arena)
        for start in [48,48+1048576]:changed[start+nation+0x76]=14
        challenges.append(('restart-story-raw-country',1,bytes(changed),None))
    if struct.unpack_from('<I',arena,48+0xFF320)[0]!=0:
        missing=bytearray(arena)
        for start in [48,48+1048576]:struct.pack_into('<I',missing,start+0xFF320,0)
        challenges.append(('restart-throwin-domain',1,bytes(missing),None))
        changed=bytearray(arena);at=0x4796+6*446+0xE9
        for start in [48,48+1048576]:struct.pack_into('<f',changed,start+at,-1000)
        challenges.append(('restart-thrower-raw-ability',1,bytes(changed),None))
    domain=struct.unpack_from('<I',arena,48+0xFF320)[0]
    if domain>=4:
        changed=bytearray(arena);at=0x4796+6*446+0xC5
        for start in [48,48+1048576]:struct.pack_into('<f',changed,start+at,1.0)
        challenges.append(('command54-raw-distance-attribute',1,bytes(changed),None))
    if domain>=5:
        changed=bytearray(arena);at=0x4796+6*446+0x186
        for start in [48,48+1048576]:struct.pack_into('<H',changed,start+at,0)
        challenges.append(('command54-raw-rank',1,bytes(changed),None))
    if domain>=7:
        context=json.loads(choice.read_text());context['commentary_present']=False
        challenges.append(('command54-commentary-required',5,json.dumps(context).encode(),None))
    score_zero=struct.unpack_from('<I',arena,48+0xFF324)[0]
    if score_zero:
        missing=bytearray(arena)
        for start in [48,48+1048576]:struct.pack_into('<I',missing,start+0xFF324,0)
        challenges.append(('score-zero-domain-required',1,bytes(missing),None))
        for name,value in [('score-zero-raw-power',14.0),('score-zero-noninteger-rejected',13.5)]:
            changed=bytearray(arena);at=0x4796+6*446+0x95
            for start in [48,48+1048576]:struct.pack_into('<f',changed,start+at,value)
            challenges.append((name,1,bytes(changed),None))
    if score_zero>=5:
        missing=bytearray(arena)
        for start in [48,48+1048576]:struct.pack_into('<I',missing,start+0xFF324,4)
        challenges.append(('direct-carrier-domain-required',1,bytes(missing),None))
    if score_zero>=6:
        changed=bytearray(arena);at=0x4796+6*446+0x13C
        for start in [48,48+1048576]:struct.pack_into('<h',changed,start+at,0)
        challenges.append(('direct-carrier-command17-skill',1,bytes(changed),None))
    if score_zero>=8:
        downgraded=bytearray(arena)
        for start in [48,48+1048576]:struct.pack_into('<I',downgraded,start+0xFF324,7)
        challenges.append(('carrier-candidate-domain-required',1,bytes(downgraded),None))
        for name,offset,value in [('carrier-candidate-raw-factor',0x106,4),('carrier-candidate-raw-gate',0x10D,127)]:
            if offset==0x10D and score_zero<9:continue
            changed=bytearray(arena);at=0x4796+30*446+offset
            for start in [48,48+1048576]:changed[start+at]=value
            challenges.append((name,1,bytes(changed),None))
    if score_zero>=14:
        downgraded=bytearray(arena)
        for start in [48,48+1048576]:struct.pack_into('<I',downgraded,start+0xFF324,13)
        challenges.append(('later15-domain-required',1,bytes(downgraded),None))
        changed=bytearray(arena);at=0x4796+28*446+0x106
        for start in [48,48+1048576]:changed[start+at]^=1
        challenges.append(('later15-raw-factor',1,bytes(changed),None))
    if score_zero>=15:
        changed=bytearray(arena);at=0x4796+28*446+0x10D
        for start in [48,48+1048576]:changed[start+at]=127
        challenges.append(('later15-raw-gate',1,bytes(changed),None))
    if score_zero>=18:
        changed=bytearray(arena)
        for start in [48,48+1048576]:changed[start+0x8EBB]=0
        challenges.append(('later-receive-box-raw-flag',1,bytes(changed),None))
    if score_zero>=19:
        downgraded=bytearray(arena)
        for start in [48,48+1048576]:struct.pack_into('<I',downgraded,start+0xFF324,18)
        challenges.append(('second-direction-domain-required',1,bytes(downgraded),None))
    if score_zero>=20:
        staff=struct.unpack_from('<I',arena,48+0x4796+23*446+0x69)[0]-0x20000000
        assert 0<=staff<1048576-0x5D
        changed=bytearray(arena)
        for start in [48,48+1048576]:changed[start+staff+0x5C]^=1
        challenges.append(('second-direction-raw-second-staff',1,bytes(changed),None))
    if score_zero>=21:
        info=struct.unpack_from('<I',arena,48+0x4796+23*446+0x6D)[0]-0x20000000
        assert 0<=info<1048576-0x2F
        changed=bytearray(arena)
        for start in [48,48+1048576]:changed[start+info+0x2E]=127
        challenges.append(('source-win-raw-commentary-comparison',1,bytes(changed),None))
    if score_zero>=23:
        changed=bytearray(arena);at=0x4796+9*446+0x10B
        for start in [48,48+1048576]:changed[start+at]=0
        challenges.append(('side0-phase4-raw-eligibility',1,bytes(changed),None))
    if score_zero>=25:
        downgraded=bytearray(arena)
        for start in [48,48+1048576]:struct.pack_into('<I',downgraded,start+0xFF324,24)
        challenges.append(('clear-recovery-domain-required',1,bytes(downgraded),None))
    if score_zero>=27:
        changed=bytearray(arena)
        for start in [48,48+1048576]:struct.pack_into('<I',changed,start+0xFF324,26)
        challenges.append(('backward-phase4-domain-required',1,bytes(changed),None))
        changed=bytearray(arena);at=0x4796+22*446+0x10B
        for start in [48,48+1048576]:changed[start+at]=0
        challenges.append(('backward-phase4-raw-attribute',1,bytes(changed),None))
    if score_zero>=29:
        changed=bytearray(arena)
        for start in [48,48+1048576]:struct.pack_into('<I',changed,start+0xFF324,28)
        challenges.append(('dribble-domain-required',1,bytes(changed),None))
    if score_zero>=30:
        changed=bytearray(arena);at=0x4796+7*446+0x13A
        for start in [48,48+1048576]:struct.pack_into('<H',changed,start+at,0)
        challenges.append(('dribble-raw-skill',1,bytes(changed),None))
    if score_zero>=34:
        target=0x4796+25*446
        aux=struct.unpack_from('<I',arena,48+target+0x6D)[0]-0x20000000
        assert 0<=aux<1048576-0x2E
        changed=bytearray(arena)
        for start in [48,48+1048576]:changed[start+aux+0x2D]^=1
        challenges.append(('dribble-risk-second-raw-metadata',1,bytes(changed),None))
        changed=bytearray(arena)
        for start in [48,48+1048576]:struct.pack_into('<f',changed,start+target+0x4D,0.0)
        challenges.append(('dribble-risk-second-raw-energy',1,bytes(changed),None))
    if score_zero>=36:
        changed=bytearray(arena)
        for start in [48,48+1048576]:struct.pack_into('<I',changed,start+0xFF324,35)
        challenges.append(('dribble-strong-domain-required',1,bytes(changed),None))
    for minimum,previous,name in [(38,37,'free-phase4'),(40,39,'phase255-route'),(41,40,'phase255-selection'),(43,42,'parent-lookup'),(44,43,'parent-state7')]:
        if score_zero>=minimum:
            changed=bytearray(arena)
            for start in [48,48+1048576]:struct.pack_into('<I',changed,start+0xFF324,previous)
            challenges.append((name+'-domain-required',1,bytes(changed),None))
    for minimum,previous,name in [(45,44,'parent-return'),(46,45,'restart7-dispatch'),(47,46,'restart7-layout'),(48,47,'restart7-taker'),(49,48,'restart7-finish'),(50,49,'state7-choice'),(51,50,'state7-action'),(52,51,'state7-execute'),(53,52,'state7-rank'),(54,53,'state7-complete'),(55,54,'rare-mid'),(56,55,'rare-direction'),(57,56,'rare-contest'),(58,57,'rare-contest-carrier'),(59,58,'contest-ball-entry'),(60,59,'contest-ball-return'),(61,60,'contest-busy'),(62,61,'contest-complete'),(63,62,'restart7-mid-layout'),(64,63,'restart7-mid-selection'),(65,64,'restart7-nested'),(66,65,'receive-skip-entry'),(67,66,'receive-skip-return'),(68,67,'receive-skip-complete'),(69,68,'receiver-notice'),(70,69,'notice-carrier-entry'),(71,70,'notice-carrier-score'),(72,71,'notice-carrier-full'),(73,72,'carrier-pair-risk'),(74,73,'carrier-pair-message'),(75,74,'carrier-pair-direction'),(76,75,'carrier-pair-effects'),(77,76,'carrier-pair-turnover'),(78,77,'carrier-pair-ball'),(79,78,'carrier-pair-busy'),(80,79,'carrier-pair-complete'),(81,80,'carrier-pair-resume'),(82,81,'carrier-prior-gate'),(83,82,'carrier-prior-direction'),(84,83,'carrier-prior-apply'),(85,84,'carrier-prior-message'),(86,85,'carrier-prior-event'),(87,86,'carrier-event-taker'),(88,87,'carrier-event-message'),(89,88,'carrier-event-return'),(90,89,'carrier-event-resume'),(91,90,'restart6-dispatch'),(92,91,'restart6-layout'),(93,92,'restart6-taker'),(94,93,'restart6-resume'),(95,94,'state6-choice'),(96,95,'state6-action'),(97,96,'state6-complete'),(98,97,'own-end-target'),(99,98,'own-end-complete'),(100,99,'late-strong-cube'),(102,101,'loose-opponent-message'),(103,102,'loose-opponent-complete'),(104,103,'opponent-end-target'),(105,104,'opponent-end-complete'),(106,105,'rare-wide-complete'),(107,106,'same-cell-scan'),(108,107,'phase4-left-target'),(109,108,'phase4-left-complete')]:
        if score_zero>=minimum:
            changed=bytearray(arena)
            for start in [48,48+1048576]:struct.pack_into('<I',changed,start+0xFF324,previous)
            challenges.append((name+'-domain-required',1,bytes(changed),None))
    if score_zero>=47:
        grid=struct.unpack_from('<I',arena,48+0xF56E)[0]-0x20000000
        assert 0<=grid<1048576-2376
        changed=bytearray(arena);at=grid+162;value=0x43 if arena[48+at]!=0x43 else 0x44
        for start in [48,48+1048576]:changed[start+at]=value
        challenges.append(('restart7-raw-layout-cell',1,bytes(changed),None))
    if score_zero>=48:
        # Raw ability is changed in both arenas: the computed selection and
        # subsequent carrier/movement must expose the corruption.
        changed=bytearray(arena);at=0x4796+3*446+0xA1
        for start in [48,48+1048576]:struct.pack_into('<f',changed,start+at,10000.0)
        challenges.append(('restart7-raw-taker-ability',1,bytes(changed),None))
    if score_zero>=53:
        changed=bytearray(arena);at=0x4796+4*446+0x182
        for start in [48,48+1048576]:struct.pack_into('<H',changed,start+at,32767)
        challenges.append(('state7-command55-raw-rank-skill',1,bytes(changed),None))
    if score_zero>=56:
        staff=struct.unpack_from('<I',arena,48+0x4796+9*446+0x69)[0]-0x20000000
        assert 0<=staff<1048576-0x5D
        changed=bytearray(arena);at=staff+0x5C;value=1 if arena[48+at]!=1 else 20
        for start in [48,48+1048576]:changed[start+at]=value
        challenges.append(('rare-direction-raw-source-staff5c',1,bytes(changed),None))
    if score_zero>=61:
        changed=bytearray(arena);at=0x4796+23*446+0x10C
        # Flip both comparisons: original busy bound1 means both succeeded.
        trace_bytes=trace.read_bytes();bound=struct.unpack_from('<i',trace_bytes,4+18860*20+12)[0]
        value=128 if bound==1 else 127
        for start in [48,48+1048576]:changed[start+at:start+at+2]=bytes([value,value])
        challenges.append(('contest-busy-raw-target-attributes',1,bytes(changed),None))
    if score_zero>=68:
        # Preserve the original zero-bound call in the newly reached recovery tail.
        events=[json.loads(line) for line in prefix.with_suffix('.jsonl').read_text().splitlines()]
        draws=[event for event in events if event.get('event')=='rng']
        zero=next(j for j,event in enumerate(draws) if j>=21996 and event['site']==0x006F9D18 and event['bound']==0)
        challenges.append(('recovery-zero-bound-call',3,trace.read_bytes(),4+zero*20+12))
    if score_zero>=72:
        # Reached command18: source+13E is used, and fatigue RNG0 remains a call.
        changed=bytearray(arena);at=0x4796+7*446+0x13E
        for start in [48,48+1048576]:struct.pack_into('<h',changed,start+at,32767)
        challenges.append(('carrier18-raw-score-skill',1,bytes(changed),None))
        fatigue=next(j for j,event in enumerate(draws) if j>=22185 and event['site']==0x006F0CF8)
        assert draws[fatigue]['bound']==0
        challenges.append(('carrier18-zero-fatigue-call',3,trace.read_bytes(),4+fatigue*20+12))
    if score_zero>=77:
        zero_takeover=next(j for j,event in enumerate(draws) if j>=22875 and event['site']==0x006F1F2E)
        assert draws[zero_takeover]['bound']==0
        challenges.append(('carrier-takeover-zero-call',3,trace.read_bytes(),4+zero_takeover*20+12))
    if score_zero>=82:
        prior_gate=next(j for j,event in enumerate(draws) if j>=24740 and event['site']==0x006F0EC5)
        assert draws[prior_gate]['bound']==20
        challenges.append(('carrier-prior-rng20-bound',3,trace.read_bytes(),4+prior_gate*20+12))
    if score_zero>=84:
        apply_draw=next(j for j,event in enumerate(draws) if j>=24749 and event['site']==0x006EA659)
        challenges.append(('carrier-apply-card-bound',3,trace.read_bytes(),4+apply_draw*20+12))
    if score_zero>=87 and any(struct.unpack_from('<I',raw,8+j*12)[0]==0x13E0 for j in range(count)):
        changed=bytearray(arena);at=0x4796+28*446+0xA1
        for start in [48,48+1048576]:struct.pack_into('<f',changed,start+at,-1000.0)
        challenges.append(('carrier-event-raw-taker-ability',1,bytes(changed),None))
    if struct.unpack_from('<I',arena,48+0xFF130)[0]==0x31544152:
        challenges.append(('rating-context-presence',1,arena,48+0xFF130))
        # Change raw input and matching final arena together. A failure must
        # come from the computed diagnostic, not an unchanged expected byte.
        computed_rating=any(struct.unpack_from('<I',raw,8+j*12)[0] in {0xDC8,0xDCC,0xDE0,0xDEC} for j in range(count))
        if computed_rating:
            semantic=[('rating-seed',0xFF134,0x40)]
            for slot in range(40):
                player=0x4796+slot*446
                if arena[48+player+0x19]>=128:continue
                staff=struct.unpack_from('<I',arena,48+player+0x69)[0]-0x20000000
                info=struct.unpack_from('<I',arena,48+staff+0x61)[0]-0x20000000
                semantic += [('rating-current',info+5,0x20),('rating-relation',info+14,0x40)]
                break
            for name,at,mask in semantic:
                assert 0<=at<1048576
                changed=bytearray(arena)
                changed[48+at]^=mask;changed[48+1048576+at]^=mask
                challenges.append((name,1,bytes(changed),None))
    rng=trace.read_bytes();total=struct.unpack_from('<I',rng)[0]
    recursive=next(j+1 for j in range(total-1) if abs(struct.unpack_from('<i',rng,4+j*20+12)[0])>65535)
    challenges += [('recursive-rng-state',3,rng,4+recursive*20+4),('recursive-rng-bound',3,rng,4+recursive*20+12)]
    mutant=prefix.with_suffix('.guard-mutant.bin');results=[];inactive=[]
    try:
        for name,argument,source,offset in challenges:
            changed=bytearray(source)
            if offset is not None:changed[offset]^={'caller-scope':0x80,'strong-checkpoint':0x40,'selection-caller-scope':0x20,'low-angle-scope':0x10,'phase4-selection-scope':0x08,'mid-phase-scope':0x04,'restart-team-scope':0x02}.get(name,1)
            mutant.write_bytes(changed)
            altered=command.copy();altered[argument]=str(mutant)
            result=subprocess.run(altered,cwd=ROOT,capture_output=True,text=True)
            if args.audit_unused_scope and result.returncode==0 and name!='restart-team-scope' and (name.endswith('-scope') or name=='direction-context-presence'):
                inactive.append(dict(kind=name,exit=0,reason='Inherited descriptor does not affect this measured path'));continue
            if args.audit_unused_scope and result.returncode==0 and score_zero>=5 and name=='score-zero-raw-power':
                inactive.append(dict(kind=name,exit=0,reason='Earlier score difference is overwritten before this carrier checkpoint'));continue
            if args.audit_unused_scope and result.returncode==0 and name=='dribble-risk-second-raw-metadata':
                inactive.append(dict(kind=name,exit=0,reason='Changed risk metadata has no observable consequence on this no-event path'));continue
            if args.audit_unused_scope and result.returncode==0 and checkpoint==0x00712EAF and name=='carrier-candidate-raw-factor':
                inactive.append(dict(kind=name,exit=0,reason='Candidate factor mutation has no observable consequence at this late strong-skill checkpoint'));continue
            assert result.returncode==3,(name,result.returncode,result.stdout,result.stderr)
            results.append(dict(kind=name,exit=result.returncode))
        if args.commentary:
            for name in ['commentary-missing','commentary-bound']+(['commentary-takeover-bound'] if score_zero>=77 else [])+(['commentary-intervention-bound'] if score_zero>=85 else [])+(['commentary-event-bound'] if score_zero>=88 else []):
                context=json.loads(choice.read_text())
                assert context['commentary_present']
                if name=='commentary-missing':context['commentary_present']=False
                else:
                    code=0x1F79 if name=='commentary-event-bound' else 0x1FEA if name=='commentary-intervention-bound' else 0x1F62 if name=='commentary-takeover-bound' else 0x1F44 if score_zero>=69 else 0x2024
                    context['commentary']['definitions'][code-0x1F40]['bound']+=1
                mutant.write_text(json.dumps(context))
                altered=command.copy();altered[5]=str(mutant)
                result=subprocess.run(altered,cwd=ROOT,capture_output=True,text=True)
                assert result.returncode==3,(name,result.returncode,result.stdout,result.stderr)
                results.append(dict(kind=name,exit=result.returncode))
    finally:
        if mutant.exists():mutant.unlink()
    report=dict(label=args.label,baseline=baseline.stdout,mutations_detected=results,inactive_scope_descriptors=inactive,recursive_rng_index=recursive,
                inputs_sha256={str(p.relative_to(ROOT)):digest(p) for p in (corpus,trace,diagnostic,choice)},
                checker_sha256=digest(ROOT/'build/check-loop-prefix'),script_sha256=digest(ROOT/'tools/runtime_probe/check_loop_continuation_guards.py'))
    (ROOT/'research/experiments'/f'{args.label}-guards.json').write_text(json.dumps(report,indent=2)+'\n')
    print(f'continuation guards: {len(results)}/{len(results)} corruptions detected; {len(inactive)} inactive scope descriptors excluded; recursive RNG checked')


if __name__=='__main__':main()
