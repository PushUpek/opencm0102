"""Continue the original continuous caller through real commentary calls."""
from run import ROOT
from prepare_decision_post_direction import prepare as previous
from run_decision_late_step import replace_once as once


def prepare():
    previous()
    code=(ROOT/'build/decision_execution_post_direction.inc').read_text()
    at=code.index('static void helpers_setup(void){');code=code[:at]+(ROOT/'tools/penalty_oracle/decision_commentary_hooks.inc').read_text()+'\n'+code[at:]
    # Remove bounded exits before the five real commentary calls.
    code=once(code,'direction_stop(0x70fa6f,0x6d6f70,helper_box_switch_stop);','(void)helper_box_switch_stop;')
    code=once(code,'direction_stop(0x70fbcc,0x6d6f70,direction_message_stop);','(void)direction_message_stop;')
    for a,body,name in [('70eee4','0xe8,0x87,0x80,0xfc,0xff','helper_comment_stop'),('7100ce','0xe8,0x9d,0x6e,0xfc,0xff','post_energy_message_stop'),('71024e','0xe8,0x1d,0x6d,0xfc,0xff','post_tail_message_stop')]:
        code=once(code,f'late_stop(0x{a},(unsigned char[]){{{body}}},{name});',f'(void){name};')
    # Setup after all previous caller boundaries were installed.
    code=once(code,'call_hook(0x70edb7,0x90cfc0,observe_tactic_rng);','commentary_setup();call_hook(0x70edb7,0x90cfc0,observe_tactic_rng);')
    code=once(code,'memset(direction_extra,0,sizeof(direction_extra));','memset(direction_extra,0,sizeof(direction_extra));commentary_calls=0;')
    code=once(code,'fwrite(direction_extra,4,14,out);}','fwrite(direction_extra,4,14,out);commentary_write(out);}')
    code=once(code,'((unsigned char*)get32(subject+0x69))[0x5c]=(unsigned char)(cell_pattern%2?25:1);','''((unsigned char*)get32(subject+0x69))[0x5c]=(unsigned char)(cell_pattern%2?25:1);
 memset(arena+0x25000,0,0x2d6c);arena[0x25001]=255;put32(arena+0x25000+0x2d68,(uint32_t)(int32_t)(int16_t)get32(arena+0x8ed4));put32(arena+0x8f7a,(uint32_t)arena+0x25000);''')
    pipeline=(ROOT/'build/decision_execution_post_direction_pipeline.inc').read_text().replace('"decision_execution_post_direction.inc"','"decision_execution_commentary.inc"').replace('0x44504344','0x43504344')
    marker='if(memcmp(input,arena,1048576))die("pipeline unexpected arena write");'
    pipeline=once(pipeline,marker,'''unsigned char comment_before[0x2d6c],marks_before[5416];memcpy(comment_before,input+0x25000,0x2d6c);memcpy(input+0x25000,arena+0x25000,0x2d6c);
 for(unsigned s=0;s<2;s++){unsigned a=4*(0x1f40+1000*s)-0x7ae2;memcpy(marks_before+s*2708,input+a,2708);memcpy(input+a,arena+a,2708);}
 if(memcmp(input,arena,1048576))die("pipeline unexpected arena write");memcpy(input+0x25000,comment_before,0x2d6c);for(unsigned s=0;s<2;s++){unsigned a=4*(0x1f40+1000*s)-0x7ae2;memcpy(input+a,marks_before+s*2708,2708);}''')
    (ROOT/'build/decision_execution_commentary.inc').write_text(code);(ROOT/'build/decision_execution_commentary_pipeline.inc').write_text(pipeline)
    package=ROOT/'build/check_decision_execution_commentary_sources';package.mkdir(exist_ok=True)
    (package/'main.odin').write_text((ROOT/'tools/check_decision_execution_commentary/main.odin').read_text());(package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text());return package

if __name__=='__main__':print(prepare())
