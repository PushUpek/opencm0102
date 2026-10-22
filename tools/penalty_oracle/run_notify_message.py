#!/usr/bin/env python3
"""Notification preparation to dispatcher boundary; queue creation excluded."""
import json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run

def audit():
 d=json.loads((ROOT/'research/functions/notify-message-static.json').read_text());pe=(ROOT/'game/cm0102.exe').read_bytes();assert digest(ROOT/'game/cm0102.exe')==TARGET==d['target_sha256'];relocs=set();counts={}
 for start,block in d['functions'].items():
  assert not block['has_more'] and block['total']==len(block['items'])
  end=max(int(i['address'],16)+len(bytes.fromhex(i['bytes'])) for i in block['items'])
  out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f'--start-address=0x{start}',f'--stop-address={end:#x}',str(ROOT/'game/cm0102.exe')],text=True)
  decoded={f'{int(m[1],16):08x}':m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))};assert decoded=={i['address']:i['bytes'] for i in block['items']};counts[start]=len(decoded)
  for i in block['items']:
   if i['instruction'].startswith(('CALL','J')):continue
   raw=bytes.fromhex(i['bytes'])
   for token in re.findall(r'0x([0-9a-fA-F]+)',i['instruction']):
    target=int(token,16)
    if 0x400000<=target<0xe00000:
     offset=raw.find(target.to_bytes(4,'little'))
     if offset>=0:relocs.add((int(i['address'],16)+offset,target))
 assert ''.join('{0x%08x,0x%08x},\n'%r for r in sorted(relocs))==(ROOT/'tools/penalty_oracle/notify_message_relocations.inc').read_text()
 nt=struct.unpack_from('<I',pe,60)[0];sh=nt+24+struct.unpack_from('<H',pe,nt+20)[0]
 def read(a):
  for j in range(struct.unpack_from('<H',pe,nt+6)[0]):
   va,size,off=struct.unpack_from('<III',pe,sh+j*40+12)
   if va<=a-0x400000<va+size:return pe[off+a-0x400000-va]
  raise AssertionError(hex(a))
 categories=[read(0x9e7ad9+j*13) for j in range(128)];assert categories==d['event_categories']
 source=(ROOT/'src/sim/records/notify_message.odin').read_text();m=re.search(r'notify_event_categories :: \[128\]u8\{([^}]+)\}',source);assert list(map(int,m[1].split(',')))==categories
 assert list(map(int,(ROOT/'tools/penalty_oracle/notify_message_types.inc').read_text().strip().split(',')))==d['native_types']
 assert len(d['native_types'])==16 and all(categories[t]!=12 for t in d['native_types'])
 return dict(instructions=counts,independent_decoder_matches=True,relocations=len(relocs),category_bytes_checked=128,native_types=d['native_types'],boundary_observer='00786090; six stack args checked; RET24, no queue effects',initialized_message_bytes=222,excluded_uninitialized_tail_bytes=2)
def main():
 a=audit();run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/notify_message.c','-o','build/notify_message_oracle.exe'])
 paths=[ROOT/'build'/f'notify-message-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/notify_message_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+4096*294
 run([ODIN,'build','tools/check_notify_message','-o:none','-out:build/check_notify_message']);checker=ROOT/'build/check_notify_message';output,_=run([str(checker),str(paths[0])]);counts=Counter()
 for k in range(4096):
  b=raw[12+k*294:12+(k+1)*294];counts['type_'+str(struct.unpack_from('<I',b,8)[0])]+=1;counts['negative_first_byte']+=(struct.unpack_from('<I',b,4)[0]&128)!=0;counts['club_'+str(struct.unpack_from('<I',b,56)[0])]+=1;counts['nation_'+str(struct.unpack_from('<I',b,60)[0])]+=1
 tests=[('type_'+str(t),j*256,72+5+9*4) for j,t in enumerate(a['native_types'])]+[('parameter_'+str(j),128,72+5+j*4) for j in range(11)]+[('message_id',0,72),('message_flag',0,76)]+[('date_'+str(j),0,72+205+j) for j in range(8)]+[('global_flag',0,72+213),('zero_d6',0,72+214),('zero_da',0,72+218),('capture_count',0,68)]
 bad=ROOT/'build/notify-message-mutated.bin';mutations={}
 for name,k,offset in tests:
  mutated=bytearray(raw);mutated[12+k*294+offset]^=1;bad.write_bytes(mutated);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(name,p.stdout,p.stderr);mutations[name]=True
 sources=['src/sim/records/notify_message.odin','src/sim/records/recovery_refresh.odin','tools/check_notify_message/main.odin','tools/penalty_oracle/notify_message.c','tools/penalty_oracle/notify_message_relocations.inc','tools/penalty_oracle/notify_message_types.inc','tools/penalty_oracle/run_notify_message.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/notify-message-static.json']
 report=dict(target_sha256=TARGET,cases=4096,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,mutations_detected=mutations,original_constructor_and_parameter_setters=True,dispatcher_arguments_checked=True,native_ESP_nonvolatile_CW_TOP_SEH_preserved=True,source_names_club_nation_unchanged=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Forced low route byte=1 bypasses recipient gate; 16 nonreaction types, 256 first-byte encodings.','00786090 dispatcher is replaced by a capture boundary; NO notification is queued.','Category12 RNG/reactions, original recipient gate 007875E0, route dispatch/queue and continuous expiry remain open.','Only 222 initialized bytes compared; two bytes of stack tail are unspecified.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/notify-message-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['sources_sha256','mutations_detected']},indent=2));print('mutations_detected='+str(len(mutations)))
if __name__=='__main__':main()
