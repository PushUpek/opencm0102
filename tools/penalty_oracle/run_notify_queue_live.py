#!/usr/bin/env python3
"""Replay captured queue/message data privately; self-test is never live evidence."""
import argparse,json,struct
from run import ROOT,TARGET,CC,WINE,ODIN,digest,run
from run_notify_queue import audit

def main():
 parser=argparse.ArgumentParser(description=__doc__);mode=parser.add_mutually_exclusive_group(required=True);mode.add_argument('--self-test',action='store_true');mode.add_argument('--live',action='store_true');args=parser.parse_args()
 a=audit();assert digest(ROOT/'game/cm0102.exe')==TARGET
 if args.self_test:
  snapshot=ROOT/'build/notify-queue-live-self-test-input.bin';queue=bytearray(b'\xa5'*22300)
  for j in range(100):struct.pack_into('<2I',queue,j*223+214,0,1)
  raw=(ROOT/'build/notify-message-original.bin').read_bytes();queue[:222]=raw[12+72:12+72+222];queue[222]=0;struct.pack_into('<2I',queue,214,123,0)
  snapshot.write_bytes(struct.pack('<4I',0x314c514e,100,1,123)+struct.pack('<3I',0,1,1)+queue)
  origin='controlled adapter self-test; not a live game capture'
 else:
  captured=json.loads((ROOT/'research/experiments/notify-queue-live-result.json').read_text());assert captured['phase']=='live_queue_state_only' and captured['queue']['message2001_slots']>0,'Need a captured live message2001 first'
  snapshot=ROOT/'build/notify-queue-live.bin';assert digest(snapshot)==captured['corpus_sha256'];origin='live queue snapshot; private normalized replay, not live function invocation'
 run([CC,'-O2','-Wall','-Wextra','-Werror','-Wno-unused-function','-Wl,--image-base,0x10000000','tools/penalty_oracle/notify_queue_live_replay.c','-o','build/notify_queue_live_replay.exe'])
 prefix='notify-queue-live-self-test' if args.self_test else 'notify-queue-live-replay';out=ROOT/'build'/f'{prefix}-original.bin';repeat=ROOT/'build'/f'{prefix}-repeat.bin';win=lambda p:'Z:'+str(p).replace('/','\\')
 for path in [out,repeat]:run([WINE,'--bottle','cm-analysis','--no-update','--no-gui','build/notify_queue_live_replay.exe',win(ROOT/'game/cm0102.exe'),win(snapshot),win(path)])
 assert out.read_bytes()==repeat.read_bytes()
 run([ODIN,'build','tools/check_notify_queue_live','-o:none','-out:build/check_notify_queue_live']);output,_=run([str(ROOT/'build/check_notify_queue_live'),str(out)])
 sources=['tools/penalty_oracle/notify_queue_live_replay.c','tools/penalty_oracle/run_notify_queue_live.py','tools/check_notify_queue_live/main.odin','src/sim/records/notify_queue.odin','src/sim/records/notify_message.odin','src/sim/records/recovery_refresh.odin','tools/penalty_oracle/notify_queue_relocations.inc','tools/penalty_oracle/notify_gate_relocations.inc','tools/penalty_oracle/main.c','tools/penalty_oracle/run.py','tools/penalty_oracle/run_notify_queue.py','tools/penalty_oracle/run_notify_gate.py','tools/penalty_oracle/run_club_notify.py','research/functions/notify-queue-static.json','research/functions/notify-gate-static.json','research/functions/club-notify-static.json']
 case_count=struct.unpack_from('<I',out.read_bytes(),4)[0]
 report=dict(target_sha256=TARGET,origin=origin,cases=case_count,mismatches=0,repeat_identical=True,audit=a,checker_output=output,snapshot_sha256=digest(snapshot),corpus_sha256=digest(out),sources_sha256={p:digest(ROOT/p) for p in sources},limitations=['Every captured message2001 and its 100-slot partition, normalized to manager16/count32 and first partition; payload preparation checked for bytes0..213.','Mode0 preserves captured message ID; mode1 clears ID to test generating a new sequence.','Does not observe expiry/history execution in the live process; no game memory writes or remote calls.'])
 (ROOT/'research/experiments'/f'{prefix}-result.json').write_text(json.dumps(report,indent=2)+'\n');repeat.unlink();print(json.dumps({k:v for k,v in report.items() if k not in ['audit','sources_sha256']},indent=2))
if __name__=='__main__':main()
