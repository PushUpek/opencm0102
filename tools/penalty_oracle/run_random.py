#!/usr/bin/env python3
"""Compare original table PRNG outputs and complete deterministic state."""
import json,random,struct
from datetime import datetime,timezone
from run import ROOT,TARGET,CC,ODIN,WINE,digest,run
original=ROOT/'game/cm0102.exe'
if digest(original)!=TARGET:raise RuntimeError('Unexpected EXE hash')
(ROOT/'build').mkdir(exist_ok=True)
raw=original.read_bytes();pe=struct.unpack_from('<I',raw,60)[0];section=pe+24+struct.unpack_from('<H',raw,pe+20)[0]
def va_bytes(address,length):
    rva=address-0x400000
    for i in range(struct.unpack_from('<H',raw,pe+6)[0]):
        _,va,size,offset=struct.unpack_from('<4I',raw,section+i*40+8)
        if va<=rva and rva+length<=va+size:return raw[offset+rva-va:offset+rva-va+length]
    raise RuntimeError('Unmapped VA')
table=ROOT/'build/random-table.bin';table.write_bytes(va_bytes(0xaa2454,51000*4))
if digest(table)!='e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0':raise RuntimeError('Unexpected table')
run([CC,'-O2','-Wl,--image-base,0x10000000','tools/penalty_oracle/random.c','-o',str(ROOT/'build/random_oracle.exe')])
run([ODIN,'build','tools/check_random','-o:speed','-out:build/check_random'])
sequences=[];groups={};rng=random.Random(0x90cfc0)
def add(group,mode,seed,index,cw,bounds):
    sequences.append((mode,seed,index,cw,bounds));groups[group]=groups.get(group,0)+1
edge=[0,1,-1,65535,-65535,65536,-65536,2147483647,-2147483648]
for seed in range(1,65536):add('all_nonzero_16bit_seeds',0,seed,0,0x37f,edge)
for cw in [0x7f,0x27f,0x37f]:
    for index in range(51000):add('all_table_indices',1,(index*2654435761)&0xffffffff,index,cw,edge)
    for i in range(256):
        bounds=[rng.randint(-2147483648,2147483647) if j%3==0 else rng.randint(-65535,65535) for j in range(512)]
        add('random_32bit_seeds_and_bounds',0,rng.randint(1,0xffffffff),0,cw,bounds)
    for seed in [1,0x80000000,0xffffffff]:add('long_streams',0,seed,0,cw,[edge[i%len(edge)] for i in range(160000)])
bundle=ROOT/'build/random-input.bundle';output=ROOT/'build/random-original.bin'
with bundle.open('wb') as f:
    f.write(struct.pack('<I',len(sequences)))
    for mode,seed,index,cw,bounds in sequences:f.write(struct.pack('<5I',mode,seed,index,cw,len(bounds)));f.write(struct.pack('<'+str(len(bounds))+'i',*bounds))
_,log=run([WINE,'--bottle','cm01-02','--no-update','--no-gui','--workdir',str(ROOT),str(ROOT/'build/random_oracle.exe'),str(original),str(bundle),'Z:'+str(output).replace('/','\\')])
draws=sum(len(s[4]) for s in sequences)
if 'exception' in log.lower() or 'page fault' in log.lower() or f'completed {len(sequences)} random sequences / {draws} draws' not in log:raise RuntimeError(log)
text,_=run([str(ROOT/'build/check_random'),str(bundle),str(output),str(table)])
keys=['sequences','draws','state_snapshots','observed_wraps'];counts=dict(zip(keys,map(int,text.split())))
if counts['draws']!=draws or not counts['observed_wraps']:raise RuntimeError(text)
if digest(original)!=TARGET:raise RuntimeError('Original changed')
paths=['src/sim/random/stream.odin','src/sim/numeric/dyadic.odin','tools/check_random/main.odin','tools/penalty_oracle/random.c','tools/penalty_oracle/main.c','tools/penalty_oracle/run_random.py','tools/penalty_oracle/run.py']
report={'date':datetime.now(timezone.utc).isoformat(),'target_sha256':TARGET,'counts':counts,'groups':groups,'mismatches':0,'control_words':['0x007f','0x027f','0x037f'],'original_functions':['0x0090CFC0','0x0090D0A0','0x009469FA','0x00946A04'],'table':{'va':'0x00AA2454','last_va':'0x00AD4130','count':51000,'sha256':digest(table)},'sources_sha256':{p:digest(ROOT/p) for p in paths},'bundle_sha256':digest(bundle),'output_sha256':digest(output),'harness_changes':['Rebase enumerated absolute data operands in private memory','Skip seed diagnostic sprintf call at 0x0090D0C8; algorithm and stack cleanup unchanged','Seed-zero clock path excluded; deterministic seed_explicit accepts already-resolved seed values'],'limitations':['No live match trace or call-order verification','Immutable table extracted locally from target; original table bytes not tracked','Actual in-game x87 control word remains unobserved','Other direct CRT seed/rand calls can alter state outside the bounded stream']}
(ROOT/'research/experiments/random-result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(counts))
