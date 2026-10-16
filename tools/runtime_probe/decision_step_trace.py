#!/usr/bin/env python3
"""Strict v3 decision trace validation/comparison, retaining v1/v2 support."""
from spatial_step_trace import require_keys,integer,first_difference
from role_cache_trace import validate_trace as validate_old
from run import TARGET

def array(v,length,p):
    if not isinstance(v,list) or len(v)!=length:raise ValueError(f'{p}: need {length} entries')
def raw_bytes(v,length,p):
    array(v,length,p)
    for i,n in enumerate(v):integer(n,0,255,f'{p}[{i}]')
def state(v,p):
    require_keys(v,('crt','index','bias'),p)
    integer(v['crt'],0,0xffffffff,p+'.crt');integer(v['index'],0,50999,p+'.index');integer(v['bias'],0,32767,p+'.bias')
def payload_list(v,p):
    if not isinstance(v,list) or len(v)>32767:raise ValueError(p+': list required, max 32767')
    for i,raw in enumerate(v):raw_bytes(raw,446,f'{p}[{i}]')
def validate_input(v,p):
    require_keys(v,('pressure','score','match_flag','cached','frame','random'),p)
    pr=v['pressure'];require_keys(pr,('players','subject_index','candidates','existing_count','tactics','roles','count','list_present','precision'),p+'.pressure')
    array(pr['players'],40,p+'.pressure.players')
    for i,raw in enumerate(pr['players']):raw_bytes(raw,446,f'{p}.pressure.players[{i}]')
    integer(pr['subject_index'],0,39,p+'.pressure.subject_index');array(pr['candidates'],11,p+'.pressure.candidates')
    for c in pr['candidates']:integer(c,0,39,p+'.pressure.candidate')
    integer(pr['existing_count'],0,32765,p+'.pressure.existing_count');integer(pr['count'],-128,11,p+'.pressure.count')
    if pr['list_present'] is not True:raise ValueError(p+'.pressure.list_present: dispatcher passes a nonnull list')
    if type(pr['precision']) is not int or pr['precision'] not in (24,53,64):raise ValueError(p+'.pressure.precision')
    for key,width,high in (('tactics',11,65535),('roles',128,255)):
        array(pr[key],2,p+'.pressure.'+key)
        for row in pr[key]:
            array(row,width,p+'.pressure.'+key)
            for n in row:integer(n,0,high,p+'.pressure.'+key)
    sc=v['score'];require_keys(sc,('side','mode','home','away','previous_home','previous_away','fixture_type','flags','period'),p+'.score')
    for key in ('side','mode','home','away','previous_home','previous_away'):integer(sc[key],0,255,p+'.score.'+key)
    for key in ('fixture_type','period'):integer(sc[key],-32768,32767,p+'.score.'+key)
    integer(sc['flags'],0,65535,p+'.score.flags')
    if sc['mode']!=0:raise ValueError(p+'.score.mode: dispatcher passes zero')
    integer(v['match_flag'],0,255,p+'.match_flag');integer(v['cached'],-1,39,p+'.cached');raw_bytes(v['frame'],768,p+'.frame');state(v['random'],p+'.random')
def validate_cases(cases):
    if not isinstance(cases,list) or not cases:raise ValueError('cases: nonempty list required')
    ids=set()
    for i,c in enumerate(cases):
        p=f'cases[{i}]';require_keys(c,('id','input','before_list'),p);integer(c['id'],0,0xffffffff,p+'.id')
        if c['id'] in ids:raise ValueError(p+': duplicate id')
        ids.add(c['id']);validate_input(c['input'],p+'.input');payload_list(c['before_list'],p+'.before_list')
        if len(c['before_list'])!=c['input']['pressure']['existing_count']:raise ValueError(p+': missing before-list payloads')
def validate_output(v,p):
    require_keys(v,('exit_id','player_29','cached_after','bl','pressure_called','pressure_count','pressure_sum','frame','random','draws','list_count','appended_count','payloads'),p)
    for key,lo,hi in (('exit_id',0,1),('player_29',0,65535),('cached_after',-1,39),('bl',0,255),('pressure_count',-128,127),('pressure_sum',-32768,32767),('list_count',0,32767),('appended_count',0,2)):integer(v[key],lo,hi,p+'.'+key)
    if type(v['pressure_called']) is not bool:raise ValueError(p+'.pressure_called: bool required')
    raw_bytes(v['frame'],768,p+'.frame');state(v['random'],p+'.random');array(v['payloads'],2,p+'.payloads')
    for i,raw in enumerate(v['payloads']):raw_bytes(raw,446,f'{p}.payloads[{i}]')
    d=v['draws'];require_keys(d,('count','records'),p+'.draws');integer(d['count'],0,8,p+'.draws.count');array(d['records'],8,p+'.draws.records')
    for i,draw in enumerate(d['records']):
        at=f'{p}.draws.records[{i}]';require_keys(draw,('site','depth','bound','result','before','after'),at)
        integer(draw['site'],0,0xffffffff,at+'.site');integer(draw['depth'],0,7,at+'.depth')
        for key in ('bound','result'):integer(draw[key],-0x80000000,0x7fffffff,at+'.'+key)
        state(draw['before'],at+'.before');state(draw['after'],at+'.after')
def events(input,output):
    frame=output['frame'];result=[dict(site=0x7110e2,kind='score-context',values=[frame[k] for k in (0x4a,0x4b,0x6f,0x6d,0x6e)])]
    if output['pressure_called']:result.append(dict(site=0x711113,kind='pressure',values=[output['pressure_count'],output['pressure_sum'],output['list_count']]))
    for draw in output['draws']['records'][:output['draws']['count']]:result.append(dict(site=draw['site'],kind='rng-entry-order',values=[draw['depth'],draw['bound'],draw['result']]))
    if output['exit_id']==0:
        site=0x7111f3 if not output['pressure_called'] else 0x711150 if output['pressure_count']==0 else 0x7111e9
        result.append(dict(site=site,kind='store-player-word',values=[output['player_29']]))
    return result
def changes(input,output):
    subject=input['pressure']['subject_index'];raw=input['pressure']['players'][subject];word=raw[0x29]|raw[0x2a]<<8;result=[]
    if word!=output['player_29']:result.append(dict(area='player-word',index=subject,offset=0x29,before=word,after=output['player_29']))
    for offset,(a,b) in enumerate(zip(input['frame'],output['frame'])):
        if a!=b:result.append(dict(area='frame-byte',index=0,offset=offset,before=a,after=b))
    return result
def validate_trace(trace):
    if isinstance(trace,dict) and trace.get('schema_version') in (1,2):return validate_old(trace)
    require_keys(trace,('schema_version','target_sha256','entry','exits_before','records'),'trace')
    if type(trace['schema_version']) is not int or trace['schema_version']!=3 or trace['target_sha256']!=TARGET or trace['entry']!='0x007110BB' or trace['exits_before']!=['0x007111F9','0x00711339']:raise ValueError('trace: unsupported schema, target or boundaries')
    if not isinstance(trace['records'],list) or not trace['records']:raise ValueError('records: nonempty list required')
    cases=[]
    for i,r in enumerate(trace['records']):
        p=f'records[{i}]';require_keys(r,('id','input','before_list','events','changes','output','after_list'),p)
        validate_output(r['output'],p+'.output');payload_list(r['after_list'],p+'.after_list')
        if not isinstance(r['events'],list):raise ValueError(p+'.events')
        for event in r['events']:
            require_keys(event,('site','kind','values'),p+'.event');integer(event['site'],0,0xffffffff,p+'.event.site')
            if not isinstance(event['kind'],str) or not isinstance(event['values'],list):raise ValueError(p+'.event')
            for v in event['values']:integer(v,-0x80000000,0xffffffff,p+'.event.value')
        if not isinstance(r['changes'],list):raise ValueError(p+'.changes')
        for c in r['changes']:
            require_keys(c,('area','index','offset','before','after'),p+'.change')
            if c['area'] not in ('player-word','frame-byte'):raise ValueError(p+'.change.area')
            for key in ('index','offset','before','after'):integer(c[key],0,65535,p+'.change.'+key)
        cases.append(dict(id=r['id'],input=r['input'],before_list=r['before_list']))
    validate_cases(cases)
def main():
    import argparse,json,sys
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('expected');parser.add_argument('actual');a=parser.parse_args()
    try:
        with open(a.expected) as f:expected=json.load(f)
        with open(a.actual) as f:actual=json.load(f)
        validate_trace(expected);validate_trace(actual)
    except (ValueError,OSError) as e:print(json.dumps(dict(error=str(e))),file=sys.stderr);return 2
    found=first_difference(expected,actual);print(json.dumps(dict(first_difference=found)));return 1 if found else 0
if __name__=='__main__':raise SystemExit(main())
