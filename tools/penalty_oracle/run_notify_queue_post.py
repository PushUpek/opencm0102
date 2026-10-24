#!/usr/bin/env python3
"""Original route-0 queue with an existing allocated 100-message partition."""
import json,re,struct,subprocess
from collections import Counter
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_gate import audit as gate_audit

def audit():
 d=json.loads((ROOT/'research/functions/notify-queue-static.json').read_text());assert d['target_sha256']==TARGET
 relocs=set();count=0
 for block in d['blocks']:
  out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f"--start-address={block['start']:#x}",f"--stop-address={block['end']:#x}",str(ROOT/'game/cm0102.exe')],text=True)
  decoded={int(m[1],16):m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
  assert decoded=={i['address']:i['bytes'] for i in block['items']};count+=len(decoded)
  for i in block['items']:
   if i['instruction'].startswith(('call','j')):continue
   b=bytes.fromhex(i['bytes'])
   for token in re.findall(r'0x([0-9a-f]+)',i['instruction']):
    t=int(token,16)
    if 0x400000<=t<0xe00000 and t.to_bytes(4,'little') in b:relocs.add((i['address']+b.index(t.to_bytes(4,'little')),t))
 relocs.add((0x7860a7,0x7861c8)) # indirect JMP table operand is absolute
 relocs.update((0x7861c8+j*4,t) for j,t in enumerate([0x7860ab,0x7860c9,0x7860e7,0x786105,0x786141,0x786123]))
 assert ''.join('{0x%08x,0x%08x},\n'%r for r in sorted(relocs))==(ROOT/'tools/penalty_oracle/notify_queue_relocations.inc').read_text()
 return dict(instructions=count,relocations=len(relocs),flag_reader_audit=gate_audit(),snapshot_source='Local objdump; GhidraMCP unavailable during acquisition.')

def main():
 a=audit()
 for block in json.loads((ROOT/'research/functions/notify-queue-post-static.json').read_text())['blocks']:
  out=subprocess.check_output(['/opt/homebrew/bin/i686-w64-mingw32-objdump','-d','-Mintel','--insn-width=16',f"--start-address={block['start']:#x}",f"--stop-address={block['end']:#x}",str(ROOT/'game/cm0102.exe')],text=True)
  decoded={int(m[1],16):m[2].replace(' ','') for line in out.splitlines() if (m:=re.match(r'\s*([0-9a-f]+):\t([0-9a-f ]+)\t',line))}
  assert decoded=={i['address']:i['bytes'] for i in block['items']}
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/notify_queue_post.c','-o','build/notify_queue_post_oracle.exe'])
 paths=[ROOT/'build'/f'notify-queue-post-{s}.bin' for s in ['original','repeat']];win=lambda p:'Z:'+str(p).replace('/','\\')
 for p in paths:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/notify_queue_post_oracle.exe',win(ROOT/'game/cm0102.exe'),win(p)])
 raw=paths[0].read_bytes();assert raw==paths[1].read_bytes() and len(raw)==12+4096*1167
 run([ODIN,'build','tools/check_notify_queue_post','-o:none','-out:build/check_notify_queue_post']);checker=ROOT/'build/check_notify_queue_post';output,_=run([str(checker),str(paths[0])]);counts=Counter()
 for k in range(4096):
  b=raw[12+k*1167:12+(k+1)*1167];pos=struct.unpack_from('<I',b,4)[0];next_pos=struct.unpack_from('<I',b,20)[0]
  counts['copied' if next_pos!=pos else 'duplicate']+=1
  counts['wrap']+=pos==99 and next_pos==0
  calls=struct.unpack_from('<I',b,44)[0];counts['post_calls']+=calls;counts['post_cases']+=calls>0
  counts['counter_wrap']+=struct.unpack_from('<I',b,12)[0]==0xffffffff and struct.unpack_from('<I',b,28)[0]==0
 assert counts['copied']>0 and counts['duplicate']>0 and counts['wrap']>0 and counts['counter_wrap']>0
 bad=ROOT/'build/notify-queue-post-mutated.bin';mutations={}
 for k in [0,1,99,100,400,800,1600,3200]:
  for name,offset in [('post_calls',44),('text',48),('result',16),('next',20),('unread',24),('counter',28),('message',725),('slot',949),('tail',1166)]:
   mutated=bytearray(raw);mutated[12+k*1167+offset]^=1;bad.write_bytes(mutated);p=subprocess.run([str(checker),str(bad)],capture_output=True,text=True);assert p.returncode==3,(k,name,p.stdout,p.stderr);mutations[f'{k}_{name}']=True
 sources=['src/sim/records/notify_queue.odin','src/sim/records/notify_queue_post.odin','src/sim/records/recovery_refresh.odin','tools/check_notify_queue_post/main.odin','tools/penalty_oracle/notify_queue_post.c','tools/penalty_oracle/notify_queue_relocations.inc','tools/penalty_oracle/notify_queue_post_relocations.inc','tools/penalty_oracle/club_notify_relocations.inc','research/functions/notify-queue-post-static.json','tools/penalty_oracle/notify_gate_relocations.inc','tools/penalty_oracle/run_notify_queue_post.py','tools/penalty_oracle/run_notify_gate.py','tools/penalty_oracle/run_club_notify.py','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','research/functions/notify-queue-static.json','research/functions/notify-gate-static.json','research/functions/club-notify-static.json']
 report=dict(target_sha256=TARGET,cases=4096,mismatches=0,repeat_identical=True,counts=dict(counts),audit=a,checker_output=output,mutations_detected=mutations,real_dispatcher_route_writer_classification_copy=True,no_reached_helper_stubs=True,actual_private_ring_writes=True,native_ABI_x87_SEH_preserved=True,other_ring_slots_unchanged=True,corpus_sha256=digest(paths[0]),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Route low byte0; present club/direct manager16 count32; one existing allocated 100-slot partition, start0.','MessageID2001: actual postprocessor and renderer execute when enabled, renderer returns0 for this ID; no text template is rendered.','Allocation/new partition, rendering other message IDs, other routes and composition with message preparation/expiry/history/live remain open.','Only private fixtures and mapped image; no live game queue changes.'])
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 (ROOT/'research/experiments/notify-queue-post-result.json').write_text(json.dumps(report,indent=2)+'\n');paths[1].unlink();bad.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['audit','sources_sha256','mutations_detected']},indent=2));print('mutations_detected='+str(len(mutations)))
if __name__=='__main__':main()
