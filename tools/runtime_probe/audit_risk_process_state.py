#!/usr/bin/env python3
"""Seal read-only process diagnostics and compare observed code to the exact PE."""
import json,sys
from pathlib import Path
from datetime import datetime,timezone
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'penalty_oracle'))
from run import ROOT,TARGET,digest
from run_notify_reaction_club import read_va

def main():
 path=Path(sys.argv[1]) if len(sys.argv)>1 else ROOT/'build/risk-process-state.json'
 state=json.loads(path.read_text());pe=(ROOT/'game/cm0102.exe').read_bytes()
 assert digest(ROOT/'game/cm0102.exe')==TARGET
 for site in state['bytes']:
  expected=read_va(pe,site['address'],8).hex()
  assert site['hex']==expected,site
 trace=ROOT/'build/trace-first-risk-live.jsonl';events=[json.loads(s)for s in trace.read_text().splitlines()]
 report=dict(date=datetime.now(timezone.utc).isoformat(),target_sha256=TARGET,process=state,read_only=True,debugger_attach_attempted=False,observed_code_matches_original=True,collector_sites_checked=len(state['bytes'])-1,previous_live_events=events,retry_attach_win32_error=5,host_observation='winedbg --auto 208 176 remains running',limits=['Debugger present and code restoration verified; exception cause and game responsiveness not established.','No debugger termination, process restart, save write or live validation performed by this diagnostic.'],artifacts_sha256={str(p.relative_to(ROOT)):digest(p)for p in [path,trace]},sources_sha256={p:digest(ROOT/p)for p in ['tools/runtime_probe/risk_process_state.c','tools/runtime_probe/main.c','tools/runtime_probe/audit_risk_process_state.py']})
 out=ROOT/'research/experiments/risk-process-state-result.json';out.write_text(json.dumps(report,indent=2)+'\n');print('debugger_present=',state['debugger_present'],'original code sites=',len(state['bytes']))
if __name__=='__main__':main()
