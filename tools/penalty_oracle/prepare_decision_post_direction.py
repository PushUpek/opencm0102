"""Continuous original pipeline extended through active direction and caller tables."""
from run import ROOT
from prepare_decision_post_helpers import prepare as prepare_helpers
from run_decision_late_step import replace_once as once
import re


def prepare():
    prepare_helpers()
    shared=ROOT/'build/decision_risk_shared.h'
    shared.write_text(shared.read_text().replace('patches[256]','patches[512]').replace('patch_count>256','patch_count>512'))
    code=(ROOT/'build/decision_execution_post_helpers.inc').read_text()
    # New observations are appended, preserving all previous checkpoint offsets.
    code=once(code,'static uint32_t helper_values[8];','static uint32_t helper_values[8];')
    code=once(code,'static uint32_t post_values[19];','static uint32_t post_values[19];\nstatic uint32_t direction_extra[14];')
    code=once(code,'post_values[1]=site;', '''direction_extra[0]=argc;
 for(unsigned j=0;j<argc;j++){direction_extra[1+j]=get32(frame-argc*4+j*4);if(site==0x70ef71&&(j==2||j==6))direction_extra[1+j]-=(uint32_t)frame;}
 direction_extra[10]=context;direction_extra[11]=get32(frame+0x28);direction_extra[12]=frame[0x1c];direction_extra[13]=(uint32_t)(int32_t)*(int16_t*)(arena+0xf5ba);
 if(argc>7)argc=0;
 post_values[1]=site;''')
    code=once(code,'memset(helper_values,0,sizeof(helper_values));','memset(helper_values,0,sizeof(helper_values));memset(direction_extra,0,sizeof(direction_extra));')
    code=once(code,'fwrite(helper_values,4,8,out);}','fwrite(helper_values,4,8,out);fwrite(direction_extra,4,14,out);}')
    code=once(code,'POST_STOP(helper_switch_stop,0x70f85b,0)','POST_STOP(helper_switch_stop,0x70fbd3,0)')
    code=once(code,'POST_STOP(helper_box_switch_stop,0x70f8b8,0)','POST_STOP(helper_box_switch_stop,0x70fa6f,7)\nPOST_STOP(direction_message_stop,0x70fbcc,7)\nPOST_STOP(direction_margin_stop,0x70f882,1)\nPOST_STOP(direction_apply_stop,0x70ef39,9)\nPOST_STOP(direction_continue_stop,0x70ef71,8)')
    code=once(code,'late_stop(0x70f85b,(unsigned char[]){0x0f,0xbe,0x44,0x24,0x18},helper_switch_stop);','')
    code=once(code,'late_stop(0x70f8b8,(unsigned char[]){0x0f,0xbe,0x44,0x24,0x18},helper_box_switch_stop);','')
    code=once(code,'late_stop(0x71019a,(unsigned char[]){0x85,0xff,0x74,0x25,0x8a},post_zero_argument_stop);','(void)post_zero_argument_stop;')
    at=code.index('static void helpers_setup(void){')
    extra='''
static void direction_rebase(uint32_t a,uint32_t b){uint32_t v=get32(va(a));if(v==b)put32(va(a),(uint32_t)va(b));else if(v!=(uint32_t)va(b))die("direction extra relocation");}
static void direction_stop(uint32_t a,uint32_t target,void*fn){unsigned char expected[5]={0xe8,0,0,0,0};put32(expected+1,target-a-5);late_stop(a,expected,fn);}
'''
    code=code[:at]+extra+code[at:]
    code=once(code,'static void helpers_setup(void){','''static void helpers_setup(void){
 const uint32_t extra[][2]={{0x70f86e,0x7102f8},{0x70f875,0x7102dc},{0x70f8cb,0x710358},{0x70f8d2,0x710328},{0x70fb9d,0x969584},{0x6c3a5e,0x9689a0},{0x6c3a72,0x968940}};
 for(unsigned j=0;j<sizeof(extra)/sizeof(*extra);j++)direction_rebase(extra[j][0],extra[j][1]);
 for(unsigned t=0;t<2;t++){uint32_t base=t?0x710328:0x7102dc;for(unsigned j=0;j<(t?12:7);j++){uint32_t value=get32(va(base+j*4));if(value>=0x400000&&value<0x1000000)direction_rebase(base+j*4,value);else die("caller jump target");}}
 #include "action_direction_complete_relocations.inc"
 for(unsigned j=0;j<sizeof(complete_relocations)/sizeof(*complete_relocations);j++)direction_rebase(complete_relocations[j][0],complete_relocations[j][1]);
 direction_stop(0x70fbd3,0x6f0630,helper_switch_stop);direction_stop(0x70fa6f,0x6d6f70,helper_box_switch_stop);direction_stop(0x70fbcc,0x6d6f70,direction_message_stop);direction_stop(0x70f882,0x70d430,direction_margin_stop);direction_stop(0x70ef39,0x6bb9a0,direction_apply_stop);direction_stop(0x70ef71,0x6cfcd0,direction_continue_stop);
''')
    # Already covered role relocations are now applied idempotently above.
    for a,b in [(0x6cb661,0x6cb680),(0x6cb668,0x6cb678),(0x6cb678,0x6cb66c),(0x6cb67c,0x6cb671)]:
        code=once(code,f'apply_extra(0x{a:x},0x{b:x});','')
    full=(ROOT/'tools/penalty_oracle/action_direction_complete.c').read_text()
    sites=re.search(r'const uint32_t sites\[\]=\{([^}]+)\}',full)[1].replace(',0x90d06e','')
    code=once(code,'const uint32_t sites[]={0x70eea9,0x70eeb8,0x70f82b,0x70f8ac};for(unsigned j=0;j<4;j++)',f'const uint32_t sites[]={{0x70eea9,0x70eeb8,0x70f82b,0x70f8ac,0x70eef7,0x70fb78,{sites}}};for(unsigned j=0;j<sizeof(sites)/sizeof(*sites);j++)')
    # Raw input, before any original pipeline execution, not a helper response seam.
    marker='\n}\nstatic void exec_write(FILE *out)'
    code=once(code,marker,'''\n put32(arena+0xf5b2,cell_pattern%2?(uint32_t)arena:0);put32(arena+0xf5b6,0);put16(arena+0x475a,0);put16(arena+0xf5ba,0);
 ((unsigned char*)get32(subject+0x69))[0x5c]=(unsigned char)(cell_pattern%2?25:1);
}\n\nstatic void exec_write(FILE *out)''')
    code=once(code,'static void exec_write(FILE *out){', '''static void exec_write(FILE *out){
 uint32_t site=post_values[1],argc=direction_extra[0];
 for(unsigned j=0;j<argc;j++){uint32_t mask=0xffffffff;
 if((site==0x70fa6f||site==0x70fbcc)&&j>=2&&j<=5)mask=255;
 if(site==0x71024e&&j>=2&&j<=5&&direction_extra[1+j]!=0xffffffff)mask=255;
 if(site==0x70eee4&&(j==2||j==3))mask=255;
 if(site==0x7100ce&&j==3)mask=255;
 if(site==0x70ef39){if(j==0)mask=65535;else if(j>=4)mask=255;}
 if(site==0x70ef71&&(j==3||j==4||j==5||j==7))mask=255;
 direction_extra[1+j]&=mask;if(argc<=7)post_values[10+j]&=mask;
 }
 direction_extra[11]=helper_values[3]?direction_extra[11]&255:0;
''')
    pipeline=(ROOT/'build/decision_execution_post_helpers_pipeline.inc').read_text().replace('"decision_execution_post_helpers.inc"','"decision_execution_post_direction.inc"').replace('0x48504344','0x44504344')
    pipeline=once(pipeline,'if(memcmp(input,arena,1048576))die("pipeline unexpected arena write");','unsigned char old_balance[2];memcpy(old_balance,input+0xf5ba,2);memcpy(input+0xf5ba,arena+0xf5ba,2);if(memcmp(input,arena,1048576))die("pipeline unexpected arena write");memcpy(input+0xf5ba,old_balance,2);')
    (ROOT/'build/decision_execution_post_direction.inc').write_text(code)
    (ROOT/'build/decision_execution_post_direction_pipeline.inc').write_text(pipeline)
    package=ROOT/'build/check_decision_execution_post_direction_sources';package.mkdir(exist_ok=True)
    (package/'main.odin').write_text((ROOT/'tools/check_decision_execution_post_direction/main.odin').read_text())
    (package/'fixture.odin').write_text((ROOT/'tools/check_choice_caller/full_replay.odin').read_text())
    return package

if __name__=='__main__':print(prepare())
