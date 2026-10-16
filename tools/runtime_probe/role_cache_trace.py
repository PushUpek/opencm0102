#!/usr/bin/env python3
"""Strict v2 decision traces, with v1 delegated to its unchanged validator."""
from spatial_step_trace import require_keys,integer,state,first_difference,validate_trace as validate_v1
from run import TARGET
PLAYER_FIELDS=('slot','alternate_slot','field_20','side','busy','x','y','has_match')
def validate_state(v,p):
    require_keys(v,('players','tactics','cached'),p)
    if not isinstance(v['players'],list) or len(v['players'])!=40:raise ValueError(p+'.players: need 40')
    for i,player in enumerate(v['players']):
        at=f'{p}.players[{i}]';require_keys(player,PLAYER_FIELDS,at)
        for f in PLAYER_FIELDS:
            lo,hi=(0,1) if f in ('side','has_match') else (0,255) if f=='busy' else (-128,127)
            integer(player[f],lo,hi,at+'.'+f)
    if not isinstance(v['tactics'],list) or len(v['tactics'])!=2:raise ValueError(p+'.tactics: need 2')
    for side in v['tactics']:
        if not isinstance(side,list) or len(side)!=11:raise ValueError(p+'.tactics: need 11')
        for word in side:integer(word,0,65535,p+'.tactics.word')
    if not isinstance(v['cached'],list) or len(v['cached'])!=2:raise ValueError(p+'.cached: need 2')
    for c in v['cached']:integer(c,-1,39,p+'.cached.index')
def validate_input(v,p):
    require_keys(v,('subject_index','state'),p);integer(v['subject_index'],0,39,p+'.subject_index');validate_state(v['state'],p+'.state')
    if v['state']['players'][v['subject_index']]['has_match']!=1:raise ValueError(p+': subject match required')
def validate_cases(cases):
    if not isinstance(cases,list) or not cases:raise ValueError('cases: nonempty list required')
    ids=set()
    for i,c in enumerate(cases):
        p=f'cases[{i}]';require_keys(c,('id','precision','input','rng_before'),p)
        integer(c['id'],0,0xffffffff,p+'.id')
        if c['id'] in ids:raise ValueError(p+': duplicate id')
        ids.add(c['id'])
        if type(c['precision']) is not int or c['precision'] not in (24,53,64):raise ValueError(p+'.precision')
        validate_input(c['input'],p+'.input');state(c['rng_before'],p+'.rng_before')
def net_changes(before,after):
    changes=[]
    for i,(a,b) in enumerate(zip(before['players'],after['players'])):
        for f,offset in (('slot',0x19),('alternate_slot',0x1a)):
            if a[f]!=b[f]:changes.append(dict(area='match-byte',offset=0x4796+i*0x1be+offset,before=a[f]&255,after=b[f]&255))
    for side,(a,b) in enumerate(zip(before['cached'],after['cached'])):
        if a!=b:changes.append(dict(area='roster-index',offset=0xf59e+side*4,before=a,after=b))
    return changes

def validate_trace(trace):
    if isinstance(trace,dict) and trace.get('schema_version')==1:return validate_v1(trace)
    require_keys(trace,('schema_version','target_sha256','entry','exit_before','records'),'trace')
    if trace['schema_version']!=2 or type(trace['schema_version']) is not int or trace['target_sha256']!=TARGET or trace['entry']!='0x00711046' or trace['exit_before']!='0x007110BB':raise ValueError('trace: unsupported schema, target or boundaries')
    if not isinstance(trace['records'],list) or not trace['records']:raise ValueError('records: nonempty list required')
    cases=[]
    for i,r in enumerate(trace['records']):
        p=f'records[{i}]';require_keys(r,('id','precision','input','events','rng','changes','output','after'),p)
        validate_state(r['after'],p+'.after')
        require_keys(r['rng'],('before','calls','after'),p+'.rng');state(r['rng']['before'],p+'.rng.before');state(r['rng']['after'],p+'.rng.after')
        if not isinstance(r['rng']['calls'],list):raise ValueError(p+'.rng.calls')
        for call in r['rng']['calls']:
            require_keys(call,('site','bound','result'),p+'.rng.call');integer(call['site'],0,0xffffffff,p+'.rng.call.site')
            for f in ('bound','result'):integer(call[f],-0x80000000,0x7fffffff,p+'.rng.call.'+f)
        if not isinstance(r['events'],list):raise ValueError(p+'.events')
        for event in r['events']:
            require_keys(event,('site','kind','value'),p+'.event');integer(event['site'],0,0xffffffff,p+'.event.site');integer(event['value'],-1,0xffffffff,p+'.event.value')
            if not isinstance(event['kind'],str):raise ValueError(p+'.event.kind')
        if not isinstance(r['changes'],list):raise ValueError(p+'.changes')
        for change in r['changes']:
            require_keys(change,('area','offset','before','after'),p+'.change')
            if change['area'] not in ('match-byte','roster-index'):raise ValueError(p+'.change.area')
            integer(change['offset'],0,0xffff,p+'.change.offset')
            for f in ('before','after'):integer(change[f],-1,255,p+'.change.'+f)
        require_keys(r['output'],('distance_bits','weight','selected','local_49','local_4c'),p+'.output')
        for f,lo,hi in (('distance_bits',0,0xffffffff),('weight',0,255),('selected',-1,39),('local_49',0,255),('local_4c',0,0xffffffff)):integer(r['output'][f],lo,hi,p+'.output.'+f)
        cases.append(dict(id=r['id'],precision=r['precision'],input=r['input'],rng_before=r['rng']['before']))
    validate_cases(cases)
def main():
    import argparse,json,sys
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('expected');parser.add_argument('actual');args=parser.parse_args()
    try:
        with open(args.expected) as f:expected=json.load(f)
        with open(args.actual) as f:actual=json.load(f)
        validate_trace(expected);validate_trace(actual)
    except (ValueError,OSError) as error:print(json.dumps(dict(error=str(error))),file=sys.stderr);return 2
    found=first_difference(expected,actual);print(json.dumps(dict(first_difference=found)));return 1 if found else 0
if __name__=='__main__':raise SystemExit(main())
