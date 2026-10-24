"""Asserted extension of continuous risk harness to the real low-event RET20."""
from run import ROOT
from run_decision_execution_risk import prepare as prepare_risk
from run_decision_late_step import replace_once as once

def prepare():
 prepare_risk()
 code=(ROOT/'tools/penalty_oracle/decision_execution_risk.inc').read_text()
 hooks=(ROOT/'tools/penalty_oracle/decision_low_event_hooks.inc').read_text()
 code=once(code,'#undef late_fixture','#undef late_fixture\n'+hooks)
 code=once(code,'popal\\n jmp *_severity_epilogue");}', 'popal\\n testl %esi,%esi\\n jz 1f\\n flds 0x4d(%esi)\\n jmp *_low_compare\\n 1: jmp *_low_normal_entry");}')
 code=once(code,'else risk_final_hit=1;','else {risk_final_hit=1;state(low_risk_rng);}')
 code=once(code,'base_late_setup();','base_late_setup();low_setup();')
 code=once(code,'base_late_begin(pass);','base_late_begin(pass);low_normal_hit=low_calls=low_entered=0;memset(low_args,0,16);memset(low_risk_rng,0,12);')
 code=once(code,'base_late_fixture(v,id,subject,meta);','base_late_fixture(v,id,subject,meta);')
 # Apply new source/match fields after old candidate/raw recovery initialization.
 anchor='static void exec_write(FILE *out)'
 loc=code.index(anchor);left=code[:loc];end=left.rindex('\n}')
 left=left[:end]+'''\n const uint32_t fields[]={0x4579ffff,0x457a0000,0x457a0001,0x3f800000,0x461c4000,0xc57a0000,0x00000000,0x80000000};put32(subject+0x4d,fields[cell_pattern]);
 put32(subject+0xd5,(uint32_t[]){0,0x80000000,0x37800000,0xb7800000,0x47000000,0xc7000000}[v%6]);
 put16(arena+0xf639,(uint16_t)(int16_t[]){-32768,0,3,4,5,6,7,32767}[(v/2+cell_pattern)%8]);arena[0x8eb5]=(unsigned char[]){0,1,255}[v%3];if((int16_t)get32(arena+0xf639)>6)put32(subject+0xd5,0x7fc12345);
'''+left[end:];code=left+code[loc:]
 code=once(code,'fwrite(arena+0x1c100,1240,1,out);}', 'fwrite(arena+0x1c100,1240,1,out);uint32_t low[]={low_normal_hit,low_calls,low_entered,low_args[0],low_args[1],low_args[2],low_args[3],(uint32_t)(int32_t)(int16_t)get32(arena+0xf639),arena[0x8eb5],low_risk_rng[0],low_risk_rng[1],low_risk_rng[2]};fwrite(low,4,12,out);}')
 (ROOT/'build/decision_execution_low_event.inc').write_text(code)
 pipeline=(ROOT/'build/decision_execution_risk_pipeline.inc').read_text()
 pipeline=once(pipeline,'"decision_execution_risk.inc"','"decision_execution_low_event.inc"')
 pipeline=once(pipeline,'0x47504344','0x4c504344')
 pipeline=once(pipeline,'if(memcmp(input,arena,1048576))die("pipeline unexpected arena write");','unsigned char low_before[3]={input[0xf639],input[0xf63a],input[0x8eb5]};memcpy(input+0xf639,arena+0xf639,2);input[0x8eb5]=arena[0x8eb5];if(memcmp(input,arena,1048576))die("pipeline unexpected arena write");input[0xf639]=low_before[0];input[0xf63a]=low_before[1];input[0x8eb5]=low_before[2];')
 (ROOT/'build/decision_execution_low_event_pipeline.inc').write_text(pipeline)
 package=ROOT/'build/check_decision_execution_low_event_sources';package.mkdir(exist_ok=True)
 (package/'main.odin').write_text((ROOT/'tools/check_decision_execution_low_event/main.odin').read_text())
 (package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text())
 return package
