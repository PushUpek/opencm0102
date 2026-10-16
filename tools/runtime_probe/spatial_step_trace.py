#!/usr/bin/env python3
"""Strict v1 validation and first-difference comparison for the bounded spatial step."""
from run import TARGET

def require_keys(value,keys,path):
    if not isinstance(value,dict) or set(value)!=set(keys):raise ValueError(f'{path}: required fields {keys}')

def integer(value,low,high,path):
    if type(value) is not int or not low<=value<=high:raise ValueError(f'{path}: integer outside [{low},{high}]')

def validate_input(value,path='input'):
    require_keys(value,('subject_side','subject_x','subject_y','sides'),path)
    integer(value['subject_side'],0,1,path+'.subject_side')
    for field in ('subject_x','subject_y'):integer(value[field],-128,127,path+'.'+field)
    if not isinstance(value['sides'],list) or len(value['sides'])!=2:raise ValueError(path+'.sides: need 2 sides')
    for side,team in enumerate(value['sides']):
        if not isinstance(team,list) or len(team)!=20:raise ValueError(f'{path}.sides[{side}]: need 20 candidates')
        for i,c in enumerate(team):
            at=f'{path}.sides[{side}][{i}]';require_keys(c,('slot','tactical_word','busy','x','y'),at)
            for field in ('slot','x','y'):integer(c[field],-128,127,at+'.'+field)
            integer(c['tactical_word'],0,65535,at+'.tactical_word');integer(c['busy'],0,255,at+'.busy')

def state(value,path):
    if not isinstance(value,list) or len(value)!=3:raise ValueError(path+': need three raw u32 globals')
    for i,n in enumerate(value):integer(n,0,0xffffffff,f'{path}[{i}]')

def validate_cases(cases):
    if not isinstance(cases,list) or not cases:raise ValueError('cases: nonempty list required')
    ids=set()
    for i,c in enumerate(cases):
        p=f'cases[{i}]';require_keys(c,('id','precision','input','rng_before'),p)
        integer(c['id'],0,0xffffffff,p+'.id')
        if c['id'] in ids:raise ValueError(p+': duplicate id')
        ids.add(c['id'])
        integer(c['precision'],24,64,p+'.precision')
        if c['precision'] not in (24,53,64):raise ValueError(p+'.precision')
        validate_input(c['input'],p+'.input');state(c['rng_before'],p+'.rng_before')

def validate_trace(trace):
    require_keys(trace,('schema_version','target_sha256','entry','exit_before','records'),'trace')
    integer(trace['schema_version'],1,1,'trace.schema_version')
    if trace['schema_version']!=1 or trace['target_sha256']!=TARGET or trace['entry']!='0x00711046' or trace['exit_before']!='0x00711096':raise ValueError('trace: unsupported schema, target or boundaries')
    if not isinstance(trace['records'],list) or not trace['records']:raise ValueError('records: nonempty list required')
    cases=[]
    for i,r in enumerate(trace['records']):
        p=f'records[{i}]';require_keys(r,('id','precision','input','events','rng','changes','output'),p)
        require_keys(r['rng'],('before','calls','after'),p+'.rng')
        state(r['rng']['before'],p+'.rng.before');state(r['rng']['after'],p+'.rng.after')
        if not isinstance(r['rng']['calls'],list):raise ValueError(p+'.rng.calls')
        for call in r['rng']['calls']:
            require_keys(call,('site','bound','result'),p+'.rng.call')
            integer(call['site'],0,0xffffffff,p+'.rng.call.site')
            for field in ('bound','result'):integer(call[field],-0x80000000,0x7fffffff,p+'.rng.call.'+field)
        if not isinstance(r['events'],list):raise ValueError(p+'.events')
        for event in r['events']:
            require_keys(event,('site','kind','value'),p+'.event')
            integer(event['site'],0,0xffffffff,p+'.event.site');integer(event['value'],0,0xffffffff,p+'.event.value')
            if not isinstance(event['kind'],str):raise ValueError(p+'.event.kind')
        if not isinstance(r['changes'],list):raise ValueError(p+'.changes')
        for change in r['changes']:
            require_keys(change,('area','offset','before','after'),p+'.change')
            if not isinstance(change['area'],str):raise ValueError(p+'.change.area')
            for field in ('offset','before','after'):integer(change[field],0,0xffffffffffffffff,p+'.change.'+field)
        require_keys(r['output'],('distance_bits','weight'),p+'.output')
        integer(r['output']['distance_bits'],0,0xffffffff,p+'.output.distance_bits');integer(r['output']['weight'],0,255,p+'.output.weight')
        cases.append(dict(id=r['id'],precision=r['precision'],input=r['input'],rng_before=r['rng']['before']))
    validate_cases(cases)

def first_difference(expected,actual,path=''):
    if type(expected) is not type(actual):return dict(path=path,expected=expected,actual=actual)
    if isinstance(expected,dict):
        if set(expected)!=set(actual):return dict(path=path+'.fields',expected=sorted(expected),actual=sorted(actual))
        for key in expected:
            found=first_difference(expected[key],actual[key],path+'.'+key if path else key)
            if found:return found
    elif isinstance(expected,list):
        for i,(a,b) in enumerate(zip(expected,actual)):
            found=first_difference(a,b,f'{path}[{i}]')
            if found:return found
        if len(expected)!=len(actual):return dict(path=path+'.length',expected=len(expected),actual=len(actual))
    elif expected!=actual:return dict(path=path,expected=expected,actual=actual)
    return None

def main():
    import argparse,json,sys
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('expected');parser.add_argument('actual');args=parser.parse_args()
    try:
        with open(args.expected) as f:expected=json.load(f)
        with open(args.actual) as f:actual=json.load(f)
        validate_trace(expected);validate_trace(actual)
    except (ValueError,OSError) as error:
        print(json.dumps(dict(error=str(error))),file=sys.stderr);return 2
    found=first_difference(expected,actual)
    print(json.dumps(dict(first_difference=found)))
    return 1 if found else 0

if __name__=='__main__':raise SystemExit(main())
