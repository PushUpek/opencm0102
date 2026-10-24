#!/usr/bin/env python3
"""Audit observed entry ordering and a matching delivered payload; no full replay claim."""
import hashlib,json,struct
from pathlib import Path
from collections import Counter
ROOT=Path(__file__).resolve().parents[2]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def words(row):return struct.unpack('<16I',bytes.fromhex(row['stack_hex']))
def main():
 trace=ROOT/'build/trace-recovery-live.jsonl';rows=[json.loads(l)for l in trace.read_text().splitlines()]
 final=rows[-1];assert final==dict(event='finished',hits=110,restored=4,detached=True,error=0)
 events=[r for r in rows if r['event']=='entry'];assert [e['sequence']for e in events]==list(range(len(events)))
 reaction=next(e for e in events if e['site']==0x630ee0);idx=reaction['sequence'];expiry,archive,delivery=events[idx-2],events[idx-1],events[idx+1]
 assert [e['site']for e in [expiry,archive,reaction,delivery]]==[0x62e700,0x58e340,0x630ee0,0x786090]
 assert archive['return']==0x62e7c2 and reaction['return']==0x62e7fa and delivery['return']==0x63152a
 assert expiry['tid']==archive['tid']==reaction['tid']==delivery['tid']
 assert expiry['ecx']==reaction['ecx'] and expiry['arg1_address']==reaction['arg1_address']
 reaction_type=words(reaction)[3]&255;assert reaction_type==6
 staff_id=struct.unpack_from('<I',bytes.fromhex(reaction['arg1_hex']))[0]
 snap=ROOT/'build/recovery-event-aftermath.bin';b=snap.read_bytes();magic,id,manager,staff,injury,pathlen=struct.unpack_from('<6I',b)
 assert magic==0x31505245 and id==staff_id and manager==reaction['ecx'] and staff==reaction['arg1_address'] and injury==words(archive)[3]
 assert struct.unpack_from('<I',b,164)[0]==0xffffffff
 first,last=struct.unpack_from('<2I',b,170);assert first==last
 record_size=struct.unpack_from('<I',b,233)[0];assert record_size==44 and len(b)==237+pathlen
 history_name=b[237:].decode('ascii');assert history_name=='injury_history.tmp'
 history=ROOT/'build/runtime-game'/history_name;raw=history.read_bytes();record=raw[first:first+record_size];assert len(record)==record_size and record[0]==reaction_type and raw[first+record_size:first+record_size+4]==b'\xff'*4
 archive_copy=ROOT/'build/recovery-observed-history-record.bin';archive_copy.write_bytes(record)
 queue=ROOT/'build/notify-queue-live.bin';q=queue.read_bytes();magic,n,m,counter=struct.unpack_from('<4I',q);assert magic==0x314c514e
 payload=bytes.fromhex(delivery['arg1_hex']);assert len(payload)==223 and struct.unpack_from('<I',payload)[0]==2001
 matches=[]
 for k in range(n):
  slot=q[16+m*12+k*223:16+m*12+(k+1)*223]
  if slot[:214]==payload[:214]:matches.append(dict(slot=k,id=struct.unpack_from('<I',slot,214)[0]))
 assert len(matches)==1
 queue_copy=ROOT/'build/recovery-observed-queue.bin';queue_copy.write_bytes(q)
 selftest=ROOT/'build/trace-recovery-self-test.jsonl';test=[json.loads(l)for l in selftest.read_text().splitlines()];assert test[-1]==dict(event='finished',hits=40,restored=4,detached=True,error=0)
 sources=['tools/runtime_probe/trace_recovery.c','tools/runtime_probe/recovery_event_snapshot.c','tools/runtime_probe/audit_recovery_trace.py']
 report=dict(target_sha256=sha(ROOT/'game/cm0102.exe'),scope='live entry sequence and later aftermath, not a differential replay',hits=len(events),entry_counts={f'{a:08x}':n for a,n in Counter(e['site']for e in events).items()},chain=[dict(sequence=e['sequence'],site=f"{e['site']:08x}",caller_return=f"{e['return']:08x}")for e in [expiry,archive,reaction,delivery]],staff_id=staff_id,reaction_type=reaction_type,history=dict(record_size=record_size,offset=first,kind=record[0],snapshot_sha256=sha(archive_copy)),aftermath=dict(row_index_invalidated=True,injury_record_may_have_been_reused=True),queue=dict(counter=counter,message_type=2001,payload_prefix_bytes_compared=214,matches=matches,snapshot_sha256=sha(queue_copy)),cleanup=final,self_test=test[-1],trace_sha256=sha(trace),aftermath_sha256=sha(snap),sources_sha256={p:sha(ROOT/p)for p in sources},limitations=['Only entry breakpoints; no function-exit trace or full RNG/state capture.','The archived payload was not captured at archive entry; later history content is corroboration, not byte-for-byte proof of the original argument.','Aftermath collected after user continued days; injury slot contents may be reused. Row index is invalidated; current injury bytes do not establish immediate return state.','Type6 observed; no active81 observed.62E700 skips archive for type81, so archive and81 are separate scenarios.','No complete match port or two complete match traces.'])
 (ROOT/'research/experiments/recovery-observed-live-result.json').write_text(json.dumps(report,indent=2)+'\n')
 print(json.dumps({k:report[k]for k in ['hits','entry_counts','staff_id','reaction_type','history','queue','cleanup']},indent=2))
if __name__=='__main__':main()
